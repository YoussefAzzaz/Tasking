import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'desktop_updater_scripts.dart';

/// Outcome of attempting an automated desktop in-place self-update.
enum DesktopSelfUpdateOutcome {
  /// Detached updater script was spawned and the running app is exiting to swap.
  scheduledRestart,

  /// Auto-install is not applicable (e.g., debug/dev run or unsupported archive),
  /// so caller should fall back to opening the downloaded file normally.
  fallbackToManual,

  /// Staging, archive verification, or script launch failed with an actionable error.
  failed,
}

class DesktopSelfUpdateResult {
  const DesktopSelfUpdateResult({
    required this.outcome,
    this.error,
    this.stagedBundlePath,
    this.scriptPath,
  });

  final DesktopSelfUpdateOutcome outcome;
  final String? error;
  final String? stagedBundlePath;
  final String? scriptPath;
}

typedef DesktopProcessRunner = Future<ProcessResult> Function(
  String executable,
  List<String> arguments,
);

typedef DesktopProcessStarter = Future<Process> Function(
  String executable,
  List<String> arguments, {
  ProcessStartMode mode,
});

/// Handles automatic in-place extraction, bundle validation, detached atomic swap,
/// rollback protection, and auto-relaunch for Linux (`.tar.gz`) and Windows (`.zip`)
/// desktop builds downloaded via GitHub Releases.
class DesktopSelfUpdater {
  DesktopSelfUpdater({
    DesktopProcessRunner? runProcess,
    DesktopProcessStarter? startProcess,
    void Function(int code)? exitApp,
    this.resolvedExecutableOverride,
    this.isLinuxOverride,
    this.isWindowsOverride,
    this.currentPidOverride,
    this.tempDirOverride,
    this.skipRelaunchForTesting = false,
  })  : _runProcess = runProcess ?? Process.run,
        _startProcess = startProcess ??
            ((exe, args, {mode = ProcessStartMode.normal}) =>
                Process.start(exe, args, mode: mode)),
        _exitApp = exitApp ?? exit;

  final DesktopProcessRunner _runProcess;
  final DesktopProcessStarter _startProcess;
  final void Function(int code) _exitApp;
  final String? resolvedExecutableOverride;
  final bool? isLinuxOverride;
  final bool? isWindowsOverride;
  final int? currentPidOverride;
  final Directory? tempDirOverride;
  final bool skipRelaunchForTesting;

  bool get _isLinux => isLinuxOverride ?? Platform.isLinux;
  bool get _isWindows => isWindowsOverride ?? Platform.isWindows;
  String get _resolvedExecutable =>
      resolvedExecutableOverride ?? Platform.resolvedExecutable;
  int get _currentPid => currentPidOverride ?? pid;

  /// Verifies that the currently running executable is a packaged AXIS desktop
  /// bundle (`axis` on Linux or `axis.exe` on Windows alongside a `data/` folder)
  /// so debug/test SDK runners are never overwritten.
  bool isPackagedDesktopBundle(String executablePath) {
    final exeFile = File(executablePath);
    if (!exeFile.existsSync()) return false;
    final exeName = p.basename(executablePath).toLowerCase();
    final expectedName = _isWindows ? 'axis.exe' : 'axis';
    if (exeName != expectedName) return false;
    final dataDir = Directory(p.join(exeFile.parent.path, 'data'));
    return dataDir.existsSync();
  }

  /// Locates the root directory of an extracted AXIS bundle inside [stageDir],
  /// supporting both flat archives (`axis` / `axis.exe` at root) and single-folder
  /// wrapped archives.
  Directory? locateExtractedBundleDir(Directory stageDir) {
    final expectedName = _isWindows ? 'axis.exe' : 'axis';
    if (File(p.join(stageDir.path, expectedName)).existsSync()) {
      return stageDir;
    }
    for (final entity in stageDir.listSync(followLinks: false)) {
      if (entity is Directory) {
        if (File(p.join(entity.path, expectedName)).existsSync()) {
          return entity;
        }
      }
    }
    return null;
  }

  /// Returns true if the current user can write directly inside [dir].
  bool isDirectoryWritable(Directory dir) {
    final probe = File(
      p.join(dir.path, '.axis_update_write_probe_${DateTime.now().microsecondsSinceEpoch}'),
    );
    try {
      probe.writeAsStringSync('ok', flush: true);
      probe.deleteSync();
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Extracts, validates, and schedules an automatic swap + restart for [archivePath].
  Future<DesktopSelfUpdateResult> applyUpdate(String archivePath) async {
    final lower = archivePath.toLowerCase();
    final isSupportedLinuxArchive = _isLinux && lower.endsWith('.tar.gz');
    final isSupportedWindowsArchive = _isWindows && lower.endsWith('.zip');
    if (!isSupportedLinuxArchive && !isSupportedWindowsArchive) {
      return const DesktopSelfUpdateResult(
        outcome: DesktopSelfUpdateOutcome.fallbackToManual,
      );
    }

    final exePath = _resolvedExecutable;
    if (!isPackagedDesktopBundle(exePath)) {
      debugPrint(
        '[DesktopSelfUpdater] Non-bundle executable ($exePath); falling back to manual open.',
      );
      return const DesktopSelfUpdateResult(
        outcome: DesktopSelfUpdateOutcome.fallbackToManual,
      );
    }

    final archiveFile = File(archivePath);
    if (!await archiveFile.exists()) {
      return const DesktopSelfUpdateResult(
        outcome: DesktopSelfUpdateOutcome.failed,
        error: 'Downloaded update archive not found.',
      );
    }

    final installDir = File(exePath).parent;
    final tempBase = tempDirOverride ?? Directory.systemTemp;
    final stagingRoot = Directory(
      p.join(
        tempBase.path,
        'axis_update_stage_${DateTime.now().millisecondsSinceEpoch}',
      ),
    );
    final extractedDir = Directory(p.join(stagingRoot.path, 'extracted'));

    try {
      await extractedDir.create(recursive: true);

      if (isSupportedLinuxArchive) {
        return await _applyLinuxTarball(
          archivePath: archivePath,
          installDir: installDir,
          exePath: exePath,
          stagingRoot: stagingRoot,
          extractedDir: extractedDir,
        );
      } else {
        return await _applyWindowsZip(
          archivePath: archivePath,
          installDir: installDir,
          exePath: exePath,
          stagingRoot: stagingRoot,
          extractedDir: extractedDir,
        );
      }
    } catch (e) {
      await _safeDeleteDir(stagingRoot);
      debugPrint('[DesktopSelfUpdater] Auto-install error: $e');
      return DesktopSelfUpdateResult(
        outcome: DesktopSelfUpdateOutcome.failed,
        error: e.toString(),
      );
    }
  }

  Future<File> _writeTempScript(String prefix, String ext, String contents) async {
    final file = File(p.join(
      (tempDirOverride ?? Directory.systemTemp).path,
      '${prefix}_${DateTime.now().millisecondsSinceEpoch}$ext',
    ));
    await file.writeAsString(contents, flush: true);
    return file;
  }

  Future<DesktopSelfUpdateResult> _applyLinuxTarball({
    required String archivePath,
    required Directory installDir,
    required String exePath,
    required Directory stagingRoot,
    required Directory extractedDir,
  }) async {
    // 1. Inspect archive entries first to block any Tar-Slip path traversal
    final listRes = await _runProcess('tar', ['-tzf', archivePath]);
    if (listRes.exitCode != 0) {
      throw Exception('Unable to inspect update archive: ${listRes.stderr}');
    }
    DesktopUpdaterScripts.validateArchiveEntries(
      listRes.stdout.toString().split('\n').map((l) => l.trim()).where((l) => l.isNotEmpty),
    );

    // 2. Extract into isolated staging directory
    final extractRes = await _runProcess('tar', ['-xzf', archivePath, '-C', extractedDir.path]);
    if (extractRes.exitCode != 0) {
      throw Exception('Failed to extract update archive: ${extractRes.stderr}');
    }
    final bundleDir = locateExtractedBundleDir(extractedDir);
    if (bundleDir == null) {
      throw Exception('Extracted Linux archive is missing the axis executable.');
    }

    // 3. Write detached swap script outside stagingRoot so it can clean stagingRoot
    final scriptFile = await _writeTempScript(
      'axis_apply_update', '.sh', DesktopUpdaterScripts.buildLinuxSwapScript(),
    );
    await _runProcess('chmod', ['+x', scriptFile.path]);

    final launchFlag = skipRelaunchForTesting ? '0' : '1';
    if (isDirectoryWritable(installDir)) {
      await _startProcess(
        '/bin/sh',
        [scriptFile.path, '$_currentPid', installDir.path, bundleDir.path, exePath, archivePath, stagingRoot.path, launchFlag],
        mode: ProcessStartMode.detached,
      );
    } else {
      final hasPkexec = (await _runProcess('which', ['pkexec'])).exitCode == 0;
      if (!hasPkexec) {
        await _safeDeleteDir(stagingRoot);
        if (await scriptFile.exists()) await scriptFile.delete();
        return const DesktopSelfUpdateResult(outcome: DesktopSelfUpdateOutcome.fallbackToManual);
      }
      final wrapperFile = await _writeTempScript(
        'axis_apply_wrapper', '.sh', DesktopUpdaterScripts.buildLinuxPkexecWrapperScript(),
      );
      await _runProcess('chmod', ['+x', wrapperFile.path]);
      await _startProcess(
        '/bin/sh',
        [wrapperFile.path, scriptFile.path, '$_currentPid', installDir.path, bundleDir.path, exePath, archivePath, stagingRoot.path],
        mode: ProcessStartMode.detached,
      );
    }

    _exitApp(0);
    return DesktopSelfUpdateResult(
      outcome: DesktopSelfUpdateOutcome.scheduledRestart,
      stagedBundlePath: bundleDir.path,
      scriptPath: scriptFile.path,
    );
  }

  Future<DesktopSelfUpdateResult> _applyWindowsZip({
    required String archivePath,
    required Directory installDir,
    required String exePath,
    required Directory stagingRoot,
    required Directory extractedDir,
  }) async {
    // 1. Inspect ZIP entries via PowerShell .NET ZipFile to block Zip-Slip traversal
    const inspectCmd = r'Add-Type -AssemblyName System.IO.Compression.FileSystem; '
        r'$z = [System.IO.Compression.ZipFile]::OpenRead($args[0]); '
        r'try { $z.Entries | ForEach-Object { $_.FullName } } finally { $z.Dispose() }';
    final listRes = await _runProcess(
      'powershell.exe',
      ['-NoProfile', '-NonInteractive', '-Command', inspectCmd, archivePath],
    );
    if (listRes.exitCode != 0) {
      throw Exception('Unable to inspect Windows update ZIP: ${listRes.stderr}');
    }
    DesktopUpdaterScripts.validateArchiveEntries(
      listRes.stdout.toString().split(RegExp(r'\r?\n')).map((l) => l.trim()).where((l) => l.isNotEmpty),
    );

    // 2. Extract into isolated staging directory
    const extractCmd = r'Expand-Archive -LiteralPath $args[0] -DestinationPath $args[1] -Force';
    final extractRes = await _runProcess(
      'powershell.exe',
      ['-NoProfile', '-NonInteractive', '-Command', extractCmd, archivePath, extractedDir.path],
    );
    if (extractRes.exitCode != 0) {
      throw Exception('Failed to extract Windows update ZIP: ${extractRes.stderr}');
    }
    final bundleDir = locateExtractedBundleDir(extractedDir);
    if (bundleDir == null) {
      throw Exception('Extracted Windows archive is missing axis.exe.');
    }

    // 3. Write detached PowerShell swap script
    final scriptFile = await _writeTempScript(
      'axis_apply_update', '.ps1', DesktopUpdaterScripts.buildWindowsSwapScript(),
    );
    final psArgs = <String>[
      '-NoProfile', '-ExecutionPolicy', 'Bypass', '-WindowStyle', 'Hidden',
      '-File', scriptFile.path,
      '-OldPid', '$_currentPid',
      '-InstallDir', installDir.path,
      '-StagedDir', bundleDir.path,
      '-ExePath', exePath,
      '-ArchivePath', archivePath,
      '-StagingRoot', stagingRoot.path,
      if (skipRelaunchForTesting) '-SkipRelaunch',
    ];

    if (isDirectoryWritable(installDir)) {
      await _startProcess('powershell.exe', psArgs, mode: ProcessStartMode.detached);
    } else {
      const elevateCmd = r'$argList = @($args); '
          r'Start-Process -FilePath "powershell.exe" -ArgumentList $argList -Verb RunAs -WindowStyle Hidden';
      await _startProcess(
        'powershell.exe',
        ['-NoProfile', '-WindowStyle', 'Hidden', '-Command', elevateCmd, ...psArgs],
        mode: ProcessStartMode.detached,
      );
    }

    _exitApp(0);
    return DesktopSelfUpdateResult(
      outcome: DesktopSelfUpdateOutcome.scheduledRestart,
      stagedBundlePath: bundleDir.path,
      scriptPath: scriptFile.path,
    );
  }

  Future<void> _safeDeleteDir(Directory dir) async {
    try {
      if (await dir.exists()) {
        await dir.delete(recursive: true);
      }
    } catch (_) {}
  }
}
