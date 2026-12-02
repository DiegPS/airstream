import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:window_manager/window_manager.dart';

import 'package:airstream/l10n/generated/app_localizations.dart';
import 'package:airstream/window/window_state.dart';
import 'package:airstream/ui/widgets/settings_controls.dart';

Future<void> runWindowAction(
  BuildContext context,
  Future<void> Function() action,
) async {
  try {
    await action();
  } catch (_) {
    if (context.mounted) {
      showLiveMessage(
          context, AppLocalizations.of(context)!.windowActionFailed);
    }
  }
}

/// Compact desktop controls styled like a native title bar cluster.
class WindowControlBar extends ConsumerWidget {
  const WindowControlBar({super.key, this.compact = false});

  final bool compact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(windowStateProvider);
    final notifier = ref.read(windowStateProvider.notifier);
    final l = AppLocalizations.of(context)!;

    final alwaysOnTopTooltip = state.alwaysOnTop
        ? l.alwaysOnTopActiveTooltip
        : l.alwaysOnTopInactiveTooltip;

    final clickThroughTooltip =
        state.globalClickThroughHotKeyRegistered == false
            ? l.globalClickThroughShortcutUnavailable
            : state.clickThrough
                ? l.clickThroughActiveTooltip
                : l.clickThroughInactiveTooltip;

    final antiCaptureTooltip = state.excludeFromCapture
        ? l.antiCaptureActiveTooltip
        : l.antiCaptureInactiveTooltip;

    final buttonWidth = compact ? 24.0 : 28.0;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _WindowToggleButton(
          tooltip: alwaysOnTopTooltip,
          width: buttonWidth,
          icon: Icons.push_pin_outlined,
          active: state.alwaysOnTop,
          onTap: notifier.toggleAlwaysOnTop,
        ),
        _WindowToggleButton(
          tooltip: clickThroughTooltip,
          width: buttonWidth,
          icon: state.clickThrough
              ? Icons.ads_click_outlined
              : Icons.mouse_outlined,
          active: state.clickThrough,
          activeColor: const Color(0xFFFFB15C),
          onTap: notifier.toggleClickThrough,
        ),
        _WindowToggleButton(
          tooltip: antiCaptureTooltip,
          width: buttonWidth,
          icon: state.excludeFromCapture ? Icons.shield : Icons.shield_outlined,
          active: state.excludeFromCapture,
          activeColor: const Color(0xFFBB86FC),
          onTap: notifier.toggleExcludeFromCapture,
        ),
        if (Platform.isWindows || Platform.isMacOS || Platform.isLinux) ...[
          const SizedBox(width: 4),
          Container(
            width: 1,
            height: 16,
            color: const Color(0xFF333333),
          ),
          const SizedBox(width: 4),
          _WindowManagerButtons(width: compact ? 24 : 32),
        ],
      ],
    );
  }
}

class _WindowManagerButtons extends StatefulWidget {
  const _WindowManagerButtons({required this.width});

  final double width;

  @override
  State<_WindowManagerButtons> createState() => _WindowManagerButtonsState();
}

class _WindowManagerButtonsState extends State<_WindowManagerButtons>
    with WindowListener {
  bool _isMaximized = false;

  @override
  void initState() {
    super.initState();
    windowManager.addListener(this);
    _syncWindowState();
  }

  @override
  void dispose() {
    windowManager.removeListener(this);
    super.dispose();
  }

  @override
  void onWindowMaximize() => _setMaximized(true);

  @override
  void onWindowUnmaximize() => _setMaximized(false);

  Future<void> _syncWindowState() async {
    try {
      _setMaximized(await windowManager.isMaximized());
    } catch (_) {
      // Loading can fail before the Scaffold is ready to host a snack bar.
      await WidgetsBinding.instance.endOfFrame;
      if (mounted) {
        showLiveMessage(
            context, AppLocalizations.of(context)!.windowStateLoadFailed);
      }
    }
  }

  void _setMaximized(bool value) {
    if (!mounted || _isMaximized == value) return;
    setState(() => _isMaximized = value);
  }

  Future<void> _toggleMaximize() async {
    if (_isMaximized) {
      await windowManager.unmaximize();
    } else {
      await windowManager.maximize();
    }
  }

  Future<void> _minimize() async {
    await windowManager.minimize();
  }

  Future<void> _close() async {
    await windowManager.close();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final minimizeLabel = l.minimize;
    final maximizeLabel = l.maximize;
    final restoreLabel = l.restore;
    final closeLabel = l.close;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _WindowCommandButton(
          tooltip: minimizeLabel,
          width: widget.width,
          icon: Icons.remove,
          onTap: _minimize,
        ),
        _WindowCommandButton(
          tooltip: _isMaximized ? restoreLabel : maximizeLabel,
          width: widget.width,
          icon: _isMaximized
              ? Icons.filter_none_rounded
              : Icons.crop_square_rounded,
          onTap: _toggleMaximize,
        ),
        _WindowCommandButton(
          tooltip: closeLabel,
          width: widget.width,
          icon: Icons.close,
          onTap: _close,
          hoverColor: const Color(0xFFC42B1C),
          hoverForeground: Colors.white,
        ),
      ],
    );
  }
}

class _WindowToggleButton extends StatelessWidget {
  const _WindowToggleButton({
    required this.tooltip,
    required this.icon,
    required this.width,
    required this.active,
    required this.onTap,
    this.activeColor = const Color(0xFF5B9CFF),
  });

  final String tooltip;
  final IconData icon;
  final bool active;
  final double width;
  final Color activeColor;
  final Future<void> Function() onTap;

  @override
  Widget build(BuildContext context) {
    final backgroundColor =
        active ? activeColor.withValues(alpha: 0.18) : Colors.transparent;
    final foregroundColor = active ? activeColor : const Color(0xFFB8B8B8);

    return LabeledIconControl(
      label: tooltip,
      selected: active,
      child: Material(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(6),
        child: InkWell(
          focusColor: settingsFocusColor,
          borderRadius: BorderRadius.circular(6),
          onTap: () => runWindowAction(context, onTap),
          child: SizedBox(
            width: width,
            height: 28,
            child: Icon(icon, color: foregroundColor, size: 15),
          ),
        ),
      ),
    );
  }
}

class _WindowCommandButton extends StatefulWidget {
  const _WindowCommandButton({
    required this.tooltip,
    required this.icon,
    required this.width,
    required this.onTap,
    this.hoverColor = const Color(0xFF2A2A2A),
    this.hoverForeground = Colors.white,
  });

  final String tooltip;
  final IconData icon;
  final double width;
  final Future<void> Function() onTap;
  final Color hoverColor;
  final Color hoverForeground;

  @override
  State<_WindowCommandButton> createState() => _WindowCommandButtonState();
}

class _WindowCommandButtonState extends State<_WindowCommandButton> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return LabeledIconControl(
      label: widget.tooltip,
      child: MouseRegion(
        onEnter: (_) => setState(() => _isHovered = true),
        onExit: (_) => setState(() => _isHovered = false),
        child: Material(
          color: _isHovered ? widget.hoverColor : Colors.transparent,
          child: InkWell(
            focusColor: settingsFocusColor,
            onTap: () => runWindowAction(context, widget.onTap),
            child: SizedBox(
              width: widget.width,
              height: 28,
              child: Icon(
                widget.icon,
                size: 14,
                color: _isHovered
                    ? widget.hoverForeground
                    : const Color(0xFF9E9E9E),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
