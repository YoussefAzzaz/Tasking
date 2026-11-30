/// Pure script builders and archive path-traversal validators for desktop
/// self-updating on Linux (`.tar.gz`) and Windows (`.zip`).
abstract final class DesktopUpdaterScripts {
  /// Returns true only when [entryPath] stays strictly inside its extraction root.
  /// Rejects absolute paths, Windows drive letters, NUL bytes, and `..` traversal.
  static bool isSafeArchiveEntry(String entryPath) {
    final trimmed = entryPath.trim();
    if (trimmed.isEmpty) return true;
    if (trimmed.contains('\x00')) return false;

    final normalized = trimmed.replaceAll('\\', '/');
    if (normalized.startsWith('/')) return false;
    if (RegExp(r'^[a-zA-Z]:').hasMatch(normalized)) return false;

    final segments = normalized.split('/');
    for (final seg in segments) {
      if (seg == '..') return false;
    }
    return true;
  }

  /// Validates every entry path reported by `tar -tzf` or ZIP inspection.
  /// Throws a [FormatException] on the first unsafe entry.
  static void validateArchiveEntries(Iterable<String> entries) {
    for (final entry in entries) {
      if (!isSafeArchiveEntry(entry)) {
        throw FormatException(
          'Security verification failed: unsafe archive entry "$entry".',
        );
      }
    }
  }

  /// POSIX `sh` script that swaps a Linux Flutter bundle in place after the
  /// running AXIS process exits, rolls back on failure, cleans temporary files,
  /// and relaunches the updated binary.
  ///
  /// Positional arguments:
  ///   $1 = old PID
  ///   $2 = installDir
  ///   $3 = stagedBundleDir
  ///   $4 = executablePath
  ///   $5 = archivePath
  ///   $6 = stagingRootDir
  ///   $7 = launchAfterSwap ('1' to relaunch, '0' to skip relaunch e.g. in tests)
  static String buildLinuxSwapScript() {
    return r'''#!/bin/sh
set -u

OLD_PID="$1"
INSTALL_DIR="$2"
STAGED_DIR="$3"
EXE_PATH="$4"
ARCHIVE_PATH="$5"
STAGING_ROOT="$6"
LAUNCH_AFTER="${7:-1}"

# Wait up to 30s for the running AXIS process to exit cleanly
WAITED=0
while [ "$OLD_PID" -gt 0 ] 2>/dev/null && kill -0 "$OLD_PID" 2>/dev/null; do
  if [ "$WAITED" -ge 150 ]; then
    break
  fi
  sleep 0.2
  WAITED=$((WAITED + 1))
done
sleep 0.3

BACKUP_DIR="${INSTALL_DIR}.axis_bak_$$"

rollback() {
  if [ -d "$BACKUP_DIR" ]; then
    rm -rf "$INSTALL_DIR" 2>/dev/null || true
    mv "$BACKUP_DIR" "$INSTALL_DIR" 2>/dev/null || true
  fi
}

# Preserve a rollback copy of the existing installation before mutating it
if [ -d "$INSTALL_DIR" ]; then
  if ! cp -a "$INSTALL_DIR" "$BACKUP_DIR"; then
    rm -rf "$BACKUP_DIR" 2>/dev/null || true
    exit 1
  fi
fi

# Replace install contents with the staged release bundle atomically per swap
if ! (rm -rf "$INSTALL_DIR" && mkdir -p "$INSTALL_DIR" && cp -a "$STAGED_DIR"/. "$INSTALL_DIR"/); then
  rollback
  exit 1
fi

chmod +x "$EXE_PATH" 2>/dev/null || true

# Verify new executable exists before discarding rollback backup
if [ ! -f "$EXE_PATH" ]; then
  rollback
  exit 1
fi

rm -rf "$BACKUP_DIR" 2>/dev/null || true
rm -rf "$STAGING_ROOT" 2>/dev/null || true
if [ -n "$ARCHIVE_PATH" ] && [ -f "$ARCHIVE_PATH" ]; then
  rm -f "$ARCHIVE_PATH" 2>/dev/null || true
fi

if [ "$LAUNCH_AFTER" = "1" ]; then
  nohup "$EXE_PATH" >/dev/null 2>&1 &
fi

rm -f "$0" 2>/dev/null || true
exit 0
''';
  }

  /// Non-root Linux wrapper that elevates ONLY the swap script via `pkexec`
  /// and relaunches the GUI executable as the original unprivileged user.
  ///
  /// Positional arguments:
  ///   $1 = swapScriptPath
  ///   $2 = old PID
  ///   $3 = installDir
  ///   $4 = stagedBundleDir
  ///   $5 = executablePath
  ///   $6 = archivePath
  ///   $7 = stagingRootDir
  static String buildLinuxPkexecWrapperScript() {
    return r'''#!/bin/sh
set -u

SWAP_SCRIPT="$1"
OLD_PID="$2"
INSTALL_DIR="$3"
STAGED_DIR="$4"
EXE_PATH="$5"
ARCHIVE_PATH="$6"
STAGING_ROOT="$7"

if pkexec /bin/sh "$SWAP_SCRIPT" "$OLD_PID" "$INSTALL_DIR" "$STAGED_DIR" "$EXE_PATH" "$ARCHIVE_PATH" "$STAGING_ROOT" "0"; then
  nohup "$EXE_PATH" >/dev/null 2>&1 &
fi

rm -f "$0" 2>/dev/null || true
exit 0
''';
  }

  /// PowerShell script that waits for the running Windows `axis.exe` PID to
  /// release file locks, backs up the install directory, mirrors the staged
  /// bundle into place via `robocopy` (rolling back on error), cleans temp
  /// artifacts, and relaunches the updated `axis.exe`.
  static String buildWindowsSwapScript() {
    return r'''param(
  [Parameter(Mandatory = $true)][int]$OldPid,
  [Parameter(Mandatory = $true)][string]$InstallDir,
  [Parameter(Mandatory = $true)][string]$StagedDir,
  [Parameter(Mandatory = $true)][string]$ExePath,
  [Parameter(Mandatory = $true)][string]$ArchivePath,
  [Parameter(Mandatory = $true)][string]$StagingRoot,
  [switch]$SkipRelaunch
)

$ErrorActionPreference = 'Stop'

# Wait up to 30s for the old AXIS process to release all executable/DLL locks
for ($i = 0; $i -lt 150; $i++) {
  if (-not (Get-Process -Id $OldPid -ErrorAction SilentlyContinue)) {
    break
  }
  Start-Sleep -Milliseconds 200
}
Start-Sleep -Milliseconds 500

$backupDir = "$InstallDir.axis_bak_$PID"

function Invoke-Rollback {
  if (Test-Path -LiteralPath $backupDir) {
    try {
      & robocopy $backupDir $InstallDir /MIR /R:5 /W:1 /NFL /NDL /NJH /NJS /NP | Out-Null
    } catch {}
    Remove-Item -LiteralPath $backupDir -Recurse -Force -ErrorAction SilentlyContinue
  }
}

try {
  if (Test-Path -LiteralPath $InstallDir) {
    & robocopy $InstallDir $backupDir /MIR /R:3 /W:1 /NFL /NDL /NJH /NJS /NP | Out-Null
    if ($LASTEXITCODE -ge 8) {
      throw "Backup robocopy failed with exit code $LASTEXITCODE"
    }
  }

  & robocopy $StagedDir $InstallDir /MIR /R:5 /W:1 /NFL /NDL /NJH /NJS /NP | Out-Null
  if ($LASTEXITCODE -ge 8) {
    throw "Install robocopy failed with exit code $LASTEXITCODE"
  }

  if (-not (Test-Path -LiteralPath $ExePath)) {
    throw "Updated executable missing after swap: $ExePath"
  }

  Remove-Item -LiteralPath $backupDir -Recurse -Force -ErrorAction SilentlyContinue
  Remove-Item -LiteralPath $StagingRoot -Recurse -Force -ErrorAction SilentlyContinue
  if ($ArchivePath -and (Test-Path -LiteralPath $ArchivePath)) {
    Remove-Item -LiteralPath $ArchivePath -Force -ErrorAction SilentlyContinue
  }

  if (-not $SkipRelaunch) {
    Start-Process -FilePath $ExePath -WorkingDirectory $InstallDir
  }
} catch {
  Invoke-Rollback
  exit 1
} finally {
  Remove-Item -LiteralPath $MyInvocation.MyCommand.Path -Force -ErrorAction SilentlyContinue
}
exit 0
''';
  }
}
