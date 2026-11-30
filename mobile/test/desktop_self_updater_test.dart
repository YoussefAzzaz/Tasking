import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:axis/data/updates/app_update_service.dart';
import 'package:axis/data/updates/desktop_self_updater.dart';
import 'package:axis/data/updates/desktop_updater_scripts.dart';

void main() {
  group('DesktopUpdaterScripts Security & Script Integrity Tests', () {
    test('accepts safe relative paths and rejects Tar-Slip / Zip-Slip traversal', () {
      expect(DesktopUpdaterScripts.isSafeArchiveEntry('./axis'), isTrue);
      expect(DesktopUpdaterScripts.isSafeArchiveEntry('data/flutter_assets/FontManifest.json'), isTrue);
      expect(DesktopUpdaterScripts.isSafeArchiveEntry('lib/libapp.so'), isTrue);

      expect(DesktopUpdaterScripts.isSafeArchiveEntry('../evil'), isFalse);
      expect(DesktopUpdaterScripts.isSafeArchiveEntry('data/../../etc/passwd'), isFalse);
      expect(DesktopUpdaterScripts.isSafeArchiveEntry('/etc/passwd'), isFalse);
      expect(DesktopUpdaterScripts.isSafeArchiveEntry(r'C:\Windows\System32\evil.dll'), isFalse);
      expect(DesktopUpdaterScripts.isSafeArchiveEntry(r'\Windows\evil.dll'), isFalse);
      expect(DesktopUpdaterScripts.isSafeArchiveEntry('axis\x00.sh'), isFalse);

      expect(
        () => DesktopUpdaterScripts.validateArchiveEntries(['./axis', '../escape']),
        throwsFormatException,
      );
    });

    test('Windows PowerShell script supports safe params, robocopy swap, rollback, and relaunch', () {
      final ps = DesktopUpdaterScripts.buildWindowsSwapScript();
      expect(ps, contains(r'[int]$OldPid'));
      expect(ps, contains(r'[string]$InstallDir'));
      expect(ps, contains('robocopy'));
      expect(ps, contains('Invoke-Rollback'));
      expect(ps, contains(r'Start-Process -FilePath $ExePath'));
    });
  });

  group('DesktopSelfUpdater End-to-End Linux & Windows Pipeline Tests', () {
    test('Linux real .tar.gz end-to-end swap replaces old bundle cleanly and removes staging', () async {
      if (!Platform.isLinux) return;

      final root = await Directory.systemTemp.createTemp('axis_updater_e2e_');
      addTearDown(() async {
        if (await root.exists()) await root.delete(recursive: true);
      });

      // Create mock current install dir (v1.3.4)
      final installDir = Directory(p.join(root.path, 'install_axis'));
      await Directory(p.join(installDir.path, 'data')).create(recursive: true);
      final exeFile = File(p.join(installDir.path, 'axis'));
      await exeFile.writeAsString('#!/bin/sh\necho v1.3.4\n');
      await File(p.join(installDir.path, 'data', 'version.txt')).writeAsString('1.3.4');
      await File(p.join(installDir.path, 'obsolete_old.txt')).writeAsString('old');

      // Create mock release v1.3.5 bundle and pack into .tar.gz
      final releaseSrc = Directory(p.join(root.path, 'release_v135'));
      await Directory(p.join(releaseSrc.path, 'data')).create(recursive: true);
      await File(p.join(releaseSrc.path, 'axis')).writeAsString('#!/bin/sh\necho v1.3.5\n');
      await File(p.join(releaseSrc.path, 'data', 'version.txt')).writeAsString('1.3.5');

      final archivePath = p.join(root.path, 'axis-v1.3.5-linux-x64.tar.gz');
      final tarRes = await Process.run(
        'tar',
        ['-czf', archivePath, '-C', releaseSrc.path, '.'],
      );
      expect(tarRes.exitCode, 0);

      int? exitCodeCalled;
      Process? spawnedSwapProcess;

      final updater = DesktopSelfUpdater(
        isLinuxOverride: true,
        isWindowsOverride: false,
        resolvedExecutableOverride: exeFile.path,
        // Use non-existent PID 0 so the swap script doesn't wait on the test runner PID
        currentPidOverride: 0,
        tempDirOverride: root,
        skipRelaunchForTesting: true,
        exitApp: (code) => exitCodeCalled = code,
        startProcess: (exe, args, {mode = ProcessStartMode.normal}) async {
          spawnedSwapProcess = await Process.start(exe, args);
          return spawnedSwapProcess!;
        },
      );

      final result = await updater.applyUpdate(archivePath);
      expect(result.outcome, DesktopSelfUpdateOutcome.scheduledRestart);
      expect(exitCodeCalled, 0);
      expect(spawnedSwapProcess, isNotNull);

      final scriptExit = await spawnedSwapProcess!.exitCode;
      expect(scriptExit, 0);

      // Verify v1.3.5 files replaced v1.3.4, obsolete file removed, archive cleaned up
      expect(
        await File(p.join(installDir.path, 'data', 'version.txt')).readAsString(),
        '1.3.5',
      );
      expect(await exeFile.readAsString(), contains('v1.3.5'));
      expect(await File(p.join(installDir.path, 'obsolete_old.txt')).exists(), isFalse);
      expect(await File(archivePath).exists(), isFalse);
    });

    test('falls back to manual install when running outside a packaged bundle (e.g. flutter_tester)', () async {
      final root = await Directory.systemTemp.createTemp('axis_updater_dev_');
      addTearDown(() async {
        if (await root.exists()) await root.delete(recursive: true);
      });

      final fakeArchive = File(p.join(root.path, 'axis-v1.3.5-linux-x64.tar.gz'));
      await fakeArchive.writeAsString('not extracted');

      final updater = DesktopSelfUpdater(
        isLinuxOverride: true,
        isWindowsOverride: false,
        resolvedExecutableOverride: '/usr/bin/flutter_tester',
        exitApp: (_) => fail('Must not exit in dev fallback mode'),
      );

      final result = await updater.applyUpdate(fakeArchive.path);
      expect(result.outcome, DesktopSelfUpdateOutcome.fallbackToManual);
    });

    test('Windows pipeline validates ZIP entries, extracts, and spawns detached PowerShell swap', () async {
      final root = await Directory.systemTemp.createTemp('axis_updater_win_');
      addTearDown(() async {
        if (await root.exists()) await root.delete(recursive: true);
      });

      final installDir = Directory(p.join(root.path, 'AxisWin'));
      await Directory(p.join(installDir.path, 'data')).create(recursive: true);
      final exeFile = File(p.join(installDir.path, 'axis.exe'));
      await exeFile.writeAsString('old-exe');
      final zipFile = File(p.join(root.path, 'axis-v1.3.5-windows-x64.zip'));
      await zipFile.writeAsString('mock-zip');

      String? startedExe;
      List<String>? startedArgs;
      int? exitCodeCalled;

      final updater = DesktopSelfUpdater(
        isLinuxOverride: false,
        isWindowsOverride: true,
        resolvedExecutableOverride: exeFile.path,
        currentPidOverride: 4242,
        tempDirOverride: root,
        skipRelaunchForTesting: true,
        exitApp: (code) => exitCodeCalled = code,
        runProcess: (exe, args) async {
          expect(exe, 'powershell.exe');
          if (args.any((a) => a.contains('ZipFile'))) {
            return ProcessResult(0, 0, 'axis.exe\ndata/app.so\n', '');
          }
          // Simulate Expand-Archive writing axis.exe into extracted staging dir
          final destDir = args.last;
          await Directory(p.join(destDir, 'data')).create(recursive: true);
          await File(p.join(destDir, 'axis.exe')).writeAsString('new-exe');
          return ProcessResult(0, 0, '', '');
        },
        startProcess: (exe, args, {mode = ProcessStartMode.normal}) async {
          startedExe = exe;
          startedArgs = args;
          // Return a dummy completed process
          return Process.start('/bin/true', []);
        },
      );

      final result = await updater.applyUpdate(zipFile.path);
      expect(result.outcome, DesktopSelfUpdateOutcome.scheduledRestart);
      expect(exitCodeCalled, 0);
      expect(startedExe, 'powershell.exe');
      expect(startedArgs, isNotNull);
      expect(startedArgs, containsAll(['-OldPid', '4242', '-InstallDir', installDir.path]));
      expect(await File(result.scriptPath!).exists(), isTrue);
    });

    test('AppUpdateService transitions to installing state and returns true when DesktopSelfUpdater succeeds', () async {
      if (!Platform.isLinux && !Platform.isWindows) return;

      final root = await Directory.systemTemp.createTemp('axis_updater_svc_');
      addTearDown(() async {
        if (await root.exists()) await root.delete(recursive: true);
      });

      final installDir = Directory(p.join(root.path, 'bundle'));
      await Directory(p.join(installDir.path, 'data')).create(recursive: true);
      final exeName = Platform.isWindows ? 'axis.exe' : 'axis';
      final exeFile = File(p.join(installDir.path, exeName));
      await exeFile.writeAsString('exe');

      final archiveExt = Platform.isWindows ? '.zip' : '.tar.gz';
      final archive = File(p.join(root.path, 'axis-v1.3.5$archiveExt'));
      await archive.writeAsString('mock');

      final fakeUpdater = DesktopSelfUpdater(
        resolvedExecutableOverride: exeFile.path,
        tempDirOverride: root,
        skipRelaunchForTesting: true,
        exitApp: (_) {},
        runProcess: (exe, args) async {
          if (args.contains('-tzf') || args.any((a) => a.contains('ZipFile'))) {
            return ProcessResult(0, 0, '$exeName\ndata/asset\n', '');
          }
          if (args.contains('-xzf') || args.any((a) => a.contains('Expand-Archive'))) {
            final dest = args.last;
            await Directory(p.join(dest, 'data')).create(recursive: true);
            await File(p.join(dest, exeName)).writeAsString('new');
          }
          return ProcessResult(0, 0, '', '');
        },
        startProcess: (exe, args, {mode = ProcessStartMode.normal}) =>
            Process.start(Platform.isWindows ? 'cmd' : '/bin/true', Platform.isWindows ? ['/c', 'exit', '0'] : []),
      );

      final service = AppUpdateService(desktopSelfUpdater: fakeUpdater);
      final ok = await service.installUpdate(archive.path);

      expect(ok, isTrue);
      expect(
        service.downloadProgressNotifier.value.status,
        UpdateDownloadStatus.installing,
      );
    });
  });
}
