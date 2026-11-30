import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:axis/core/typography.dart';
import 'package:window_manager/window_manager.dart';

import '../../../core/theme.dart';
import '../core/desktop_layout.dart';
import 'desktop_titlebar_widgets.dart';

/// Top desktop titlebar (44px) with sidebar toggle, window drag, omnibar trigger,
/// clock, sync status, and native window controls pinned to the far right.
class DesktopTitlebar extends StatefulWidget {
  const DesktopTitlebar({
    super.key,
    this.onOpenOmnibar,
    this.isSidebarVisible = true,
    this.onToggleSidebar,
  });

  final VoidCallback? onOpenOmnibar;
  final bool isSidebarVisible;
  final VoidCallback? onToggleSidebar;

  @override
  State<DesktopTitlebar> createState() => _DesktopTitlebarState();
}

class _DesktopTitlebarState extends State<DesktopTitlebar> with WindowListener {
  bool _isMaximized = false;
  bool _isFullScreen = false;

  @override
  void initState() {
    super.initState();
    if (!kIsWeb &&
        (Platform.isWindows || Platform.isLinux || Platform.isMacOS)) {
      try {
        windowManager.addListener(this);
        _checkWindowState();
      } catch (_) {}
    }
  }

  @override
  void dispose() {
    if (!kIsWeb &&
        (Platform.isWindows || Platform.isLinux || Platform.isMacOS)) {
      try {
        windowManager.removeListener(this);
      } catch (_) {}
    }
    super.dispose();
  }

  Future<void> _checkWindowState() async {
    try {
      if (!kIsWeb &&
          (Platform.isWindows || Platform.isLinux || Platform.isMacOS)) {
        final max = await windowManager.isMaximized();
        final fs = await windowManager.isFullScreen();
        if (mounted) {
          setState(() {
            _isMaximized = max;
            _isFullScreen = fs;
          });
        }
      }
    } catch (_) {}
  }

  @override
  void onWindowMaximize() {
    if (mounted) setState(() => _isMaximized = true);
  }

  @override
  void onWindowUnmaximize() {
    if (mounted) setState(() => _isMaximized = false);
  }

  @override
  void onWindowEnterFullScreen() {
    if (mounted) setState(() => _isFullScreen = true);
  }

  @override
  void onWindowLeaveFullScreen() {
    if (mounted) setState(() => _isFullScreen = false);
  }

  @override
  void onWindowRestore() => _checkWindowState();

  @override
  void onWindowResized() => _checkWindowState();

  Future<void> _handleMinimize() async {
    try {
      if (!kIsWeb &&
          (Platform.isWindows || Platform.isLinux || Platform.isMacOS)) {
        final isMin = await windowManager.isMinimized();
        if (isMin) {
          await windowManager.restore();
        } else {
          await windowManager.minimize();
        }
      }
    } catch (e) {
      debugPrint('[Titlebar] Minimize error: $e');
    }
  }

  Future<void> _handleMaximizeOrFullscreen() async {
    try {
      if (!kIsWeb &&
          (Platform.isWindows || Platform.isLinux || Platform.isMacOS)) {
        if (_isFullScreen) {
          await windowManager.setFullScreen(false);
          if (mounted) setState(() => _isFullScreen = false);
        } else {
          final isMax = await windowManager.isMaximized();
          if (isMax) {
            await windowManager.unmaximize();
            if (mounted) setState(() => _isMaximized = false);
          } else {
            await windowManager.maximize();
            if (mounted) setState(() => _isMaximized = true);
          }
        }
      } else if (mounted) {
        setState(() {
          _isMaximized = !_isMaximized;
          _isFullScreen = _isMaximized;
        });
      }
    } catch (e) {
      debugPrint('[Titlebar] Maximize/Fullscreen error: $e');
      if (mounted) {
        setState(() => _isMaximized = !_isMaximized);
      }
    }
  }

  Future<void> _handleClose() async {
    try {
      if (!kIsWeb &&
          (Platform.isWindows || Platform.isLinux || Platform.isMacOS)) {
        await windowManager.close();
      } else {
        await SystemNavigator.pop();
      }
    } catch (e) {
      debugPrint('[Titlebar] Close error: $e');
      try {
        await SystemNavigator.pop();
      } catch (_) {}
    }
  }

  Widget _buildLeftCluster({required double totalWidth}) {
    final compactClock = totalWidth < 760;
    final showSyncPill = totalWidth >= 640;

    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        if (widget.onToggleSidebar != null)
          Padding(
            padding: const EdgeInsets.only(left: 10.0),
            child: DesktopSidebarToggleButton(
              isSidebarVisible: widget.isSidebarVisible,
              onToggle: widget.onToggleSidebar!,
            ),
          ),
        Padding(
          padding: EdgeInsets.only(
            left: widget.onToggleSidebar != null ? 10.0 : 16.0,
            right: 8.0,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(6),
                  boxShadow: [
                    BoxShadow(
                      color: AxisColors.primary.withValues(alpha: 0.35),
                      blurRadius: 6,
                      spreadRadius: 1,
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: Image.asset('assets/logo.png', fit: BoxFit.contain),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'AXIS',
                style: AxisFonts.spaceGrotesk(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.2,
                  color: AxisColors.textHigh,
                ),
              ),
            ],
          ),
        ),
        Container(
          width: 1,
          height: 16,
          margin: const EdgeInsets.symmetric(horizontal: 6),
          color: AxisColors.borderSubtle,
        ),
        DesktopTitlebarClock(compact: compactClock),
        if (showSyncPill) ...[
          const SizedBox(width: 8),
          const DesktopTitlebarSyncPill(),
        ],
      ],
    );
  }

  Widget _buildWindowControls() {
    return SizedBox(
      height: DesktopLayout.titlebarHeight,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Tooltip(
            message: 'Minimize',
            waitDuration: const Duration(milliseconds: 300),
            child: WindowCaptionButton.minimize(
              brightness: Brightness.dark,
              onPressed: _handleMinimize,
            ),
          ),
          Tooltip(
            message: (_isMaximized || _isFullScreen)
                ? 'Restore'
                : 'Maximize / Fullscreen',
            waitDuration: const Duration(milliseconds: 300),
            child: (_isMaximized || _isFullScreen)
                ? WindowCaptionButton.unmaximize(
                    brightness: Brightness.dark,
                    onPressed: _handleMaximizeOrFullscreen,
                  )
                : WindowCaptionButton.maximize(
                    brightness: Brightness.dark,
                    onPressed: _handleMaximizeOrFullscreen,
                  ),
          ),
          Tooltip(
            message: 'Exit',
            waitDuration: const Duration(milliseconds: 300),
            child: WindowCaptionButton.close(
              brightness: Brightness.dark,
              onPressed: _handleClose,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTerminalBanner() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(
          Icons.shield_outlined,
          size: 13,
          color: AxisColors.primarySoft,
        ),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            'OPERATOR ACCESS TERMINAL // POWERSYNC GATEWAY',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AxisFonts.spaceGrotesk(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: AxisColors.textMuted,
              letterSpacing: 1.2,
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    // Desktop top bar remains strictly in LTR layout so brand logo/clock stay on the left
    // and native window controls stay pinned to the top right even in Arabic RTL mode.
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Container(
        width: double.infinity,
        height: DesktopLayout.titlebarHeight,
        decoration: const BoxDecoration(
          color: AxisColors.canvasBase,
          border: Border(
            bottom: BorderSide(color: AxisColors.borderSubtle, width: 1.0),
          ),
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final totalWidth = constraints.maxWidth;
            final canCenterGlobally = totalWidth >= 1200;

            return Stack(
              fit: StackFit.expand,
              children: [
                Positioned.fill(
                  child: GestureDetector(
                    behavior: HitTestBehavior.translucent,
                    onDoubleTap: _handleMaximizeOrFullscreen,
                    child: const DragToMoveArea(child: SizedBox.expand()),
                  ),
                ),
                if (canCenterGlobally) ...[
                  Positioned(
                    left: 0,
                    top: 0,
                    bottom: 0,
                    child: _buildLeftCluster(totalWidth: totalWidth),
                  ),
                  if (widget.onOpenOmnibar != null)
                    Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 400),
                        child: DesktopTitlebarOmnibarTrigger(
                          onTap: widget.onOpenOmnibar!,
                        ),
                      ),
                    )
                  else
                    Center(child: _buildTerminalBanner()),
                  Positioned(
                    right: 0,
                    top: 0,
                    bottom: 0,
                    child: _buildWindowControls(),
                  ),
                ] else
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      _buildLeftCluster(totalWidth: totalWidth),
                      const SizedBox(width: 10),
                      Expanded(
                        child: widget.onOpenOmnibar != null
                            ? (totalWidth >= 560
                                ? Center(
                                    child: ConstrainedBox(
                                      constraints:
                                          const BoxConstraints(maxWidth: 400),
                                      child: DesktopTitlebarOmnibarTrigger(
                                        onTap: widget.onOpenOmnibar!,
                                      ),
                                    ),
                                  )
                                : const SizedBox.shrink())
                            : Center(child: _buildTerminalBanner()),
                      ),
                      const SizedBox(width: 10),
                      _buildWindowControls(),
                    ],
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}
