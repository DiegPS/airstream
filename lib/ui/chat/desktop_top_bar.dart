part of 'package:airstream/ui/chat_screen.dart';

class _DesktopTopBar extends ConsumerWidget implements PreferredSizeWidget {
  const _DesktopTopBar({
    required this.sidebarVisible,
    required this.onToggleSidebar,
    required this.sidebarButtonFocus,
    required this.onSilenceTts,
    required this.onSearch,
    required this.separateStatuses,
  });

  static const _barHeight = 38.0;
  static const inlineStatusMinWidth = 900.0;
  static const _accent = Color(0xFF53FC18);

  final bool sidebarVisible;
  final VoidCallback onToggleSidebar;
  final FocusNode sidebarButtonFocus;
  final Future<void> Function() onSilenceTts;
  final VoidCallback onSearch;
  final bool separateStatuses;

  @override
  Size get preferredSize => Size.fromHeight(
        _barHeight + (separateStatuses ? 24 : 0),
      );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final overlayUrl = ref.watch(overlayUrlProvider);
    final l = AppLocalizations.of(context)!;
    final chatRequested = ref.watch(chatConnectionProvider);
    final sessionPhase = ref.watch(chatSessionPhaseProvider);
    final isRunning = sessionPhase == ChatSessionPhase.connecting ||
        sessionPhase == ChatSessionPhase.connected ||
        sessionPhase == ChatSessionPhase.partiallyConnected;
    // Only whether a chat can start matters here, not every setting.
    final hasChannels = ref.watch(settingsProvider.select(hasStartableChat));
    final ttsSpeaking = ref.watch(ttsBusyProvider).valueOrNull ?? false;
    final width = MediaQuery.sizeOf(context).width;
    final compact = width < 460;
    final canToggle = hasChannels || isRunning;
    final actionGap = compact ? 4.0 : 6.0;

    final controls = SizedBox(
      height: _barHeight,
      child: Stack(
        children: [
          const Positioned.fill(
            child: DragToMoveArea(
              child: ColoredBox(color: Colors.transparent),
            ),
          ),
          Positioned.fill(
            child: Row(
              children: [
                SizedBox(width: compact ? 8 : 12),
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      if (constraints.maxWidth < 28) {
                        return const SizedBox.shrink();
                      }
                      return Align(
                        alignment: Alignment.centerLeft,
                        child: DragToMoveArea(
                          child: _TitleBarCaption(
                            overlayUrl: overlayUrl,
                            showStatuses: !separateStatuses,
                            showAppName: sidebarVisible &&
                                (separateStatuses ||
                                    !hasChannels ||
                                    constraints.maxWidth >= 400),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(width: 8),
                _TopBarActionButton(
                  showLabel: !compact ||
                      (width >= 380 &&
                          !ttsSpeaking &&
                          sessionPhase != ChatSessionPhase.failed),
                  label: isRunning
                      ? l.stop
                      : sessionPhase == ChatSessionPhase.failed
                          ? l.retry
                          : l.start,
                  icon: isRunning
                      ? Icons.stop_circle_rounded
                      : Icons.play_arrow_rounded,
                  enabled: canToggle,
                  accentColor: isRunning ? const Color(0xFFFF6B6B) : _accent,
                  onTap: canToggle
                      ? () {
                          // Commits a channel still being edited.
                          final focus = FocusManager.instance.primaryFocus;
                          if (focus?.context?.findAncestorWidgetOfExactType<
                                  EditableText>() !=
                              null) {
                            focus?.unfocus();
                          }
                          if (isRunning) {
                            ref.read(chatConnectionProvider.notifier).state =
                                false;
                          } else if (chatRequested) {
                            ref
                                .read(appControllerProvider)
                                .retryChatConnections();
                          } else {
                            ref.read(chatConnectionProvider.notifier).state =
                                true;
                          }
                        }
                      : null,
                ),
                if (sessionPhase == ChatSessionPhase.failed) ...[
                  SizedBox(width: actionGap),
                  _TopBarIconButton(
                    tooltip: l.stop,
                    icon: Icons.stop_circle_outlined,
                    active: false,
                    onTap: () =>
                        ref.read(chatConnectionProvider.notifier).state = false,
                  ),
                ],
                if (ttsSpeaking) ...[
                  SizedBox(width: actionGap),
                  _TopBarIconButton(
                    key: const Key('silence-tts-button'),
                    tooltip: l.silenceTts,
                    icon: Icons.voice_over_off_rounded,
                    active: false,
                    onTap: () => unawaited(onSilenceTts()),
                  ),
                ],
                SizedBox(width: actionGap),
                _ChatFilterButton(onSearch: onSearch),
                SizedBox(width: actionGap),
                _TopBarIconButton(
                  focusNode: sidebarButtonFocus,
                  tooltip: sidebarVisible
                      ? l.hideSidebarTooltip
                      : l.showSidebarTooltip,
                  icon: sidebarVisible
                      ? Icons.menu_open_rounded
                      : Icons.menu_rounded,
                  active: sidebarVisible,
                  onTap: onToggleSidebar,
                ),
                SizedBox(width: actionGap),
                WindowControlBar(compact: compact),
                SizedBox(width: compact ? 4 : 8),
              ],
            ),
          ),
        ],
      ),
    );

    return Material(
      color: Colors.transparent,
      child: Container(
        decoration: const BoxDecoration(
          color: Color(0xFF141414),
          border: Border(
            bottom: BorderSide(color: Color(0xFF222222)),
          ),
        ),
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              Expanded(child: FocusTraversalGroup(child: controls)),
              if (separateStatuses)
                const SizedBox(
                  height: 23,
                  width: double.infinity,
                  child: Center(
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: _ConnectionDots(),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TitleBarCaption extends StatelessWidget {
  const _TitleBarCaption({
    required this.overlayUrl,
    required this.showAppName,
    required this.showStatuses,
  });

  final String? overlayUrl;
  final bool showAppName;
  final bool showStatuses;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 20,
          height: 20,
          decoration: BoxDecoration(
            color: const Color(0xFF53FC18).withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(5),
            border: Border.all(
              color: const Color(0xFF53FC18).withValues(alpha: 0.4),
              width: 1,
            ),
          ),
          child: const Center(
            child: Icon(
              Icons.forum_rounded,
              color: Color(0xFF53FC18),
              size: 11,
            ),
          ),
        ),
        if (showAppName) ...[
          const SizedBox(width: 8),
          const Text(
            'AIRSTREAM',
            style: TextStyle(
              color: Colors.white,
              fontSize: 11,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.3,
            ),
          ),
          const SizedBox(width: 12),
        ] else
          const SizedBox(width: 8),
        if (showStatuses)
          Flexible(child: _TitleBarCenterStatus(overlayUrl: overlayUrl)),
      ],
    );
  }
}

class _TitleBarCenterStatus extends ConsumerWidget {
  const _TitleBarCenterStatus({required this.overlayUrl});

  final String? overlayUrl;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 420),
      child: LayoutBuilder(
        // Platform status comes first: the overlay URL (also shown and
        // copied in the OBS tab) only appears when there is room left, so
        // a narrow window no longer clips the Twitch and Kick dots.
        builder: (context, constraints) => Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Flexible(
              flex: 3,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: _ConnectionDots(),
              ),
            ),
            if (overlayUrl != null && constraints.maxWidth >= 340) ...[
              const SizedBox(width: 8),
              const Text(
                '•',
                style: TextStyle(
                  color: Color(0xFF555555),
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  overlayUrl!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFF888888),
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    fontFamily: 'monospace',
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _TopBarActionButton extends StatelessWidget {
  const _TopBarActionButton({
    required this.label,
    required this.icon,
    required this.enabled,
    required this.accentColor,
    required this.showLabel,
    this.onTap,
  });

  final String label;
  final IconData icon;
  final bool enabled;
  final Color accentColor;
  final bool showLabel;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final backgroundColor =
        enabled ? accentColor.withValues(alpha: 0.16) : Colors.transparent;
    final foregroundColor = enabled ? accentColor : const Color(0xFF5E5E5E);

    return Tooltip(
      // Greyed out, the button says why instead of repeating its label.
      message: enabled
          ? label
          : AppLocalizations.of(context)!
              .noChannelsConfigured
              .replaceAll('\n', ' '),
      child: Semantics(
        button: true,
        enabled: enabled,
        label: showLabel ? null : label,
        child: Material(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(8),
          child: InkWell(
            focusColor: settingsFocusColor,
            borderRadius: BorderRadius.circular(8),
            onTap: onTap,
            child: Ink(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: enabled
                      ? accentColor.withValues(alpha: 0.3)
                      : Colors.transparent,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, size: 15, color: foregroundColor),
                  if (showLabel) ...[
                    const SizedBox(width: 5),
                    Text(
                      label,
                      style: TextStyle(
                        color: foregroundColor,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TopBarIconButton extends StatelessWidget {
  const _TopBarIconButton({
    super.key,
    required this.tooltip,
    required this.icon,
    required this.active,
    required this.onTap,
    this.focusNode,
  });

  final String tooltip;
  final IconData icon;
  final bool active;
  final VoidCallback onTap;
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    final backgroundColor = active
        ? const Color(0xFF53FC18).withValues(alpha: 0.15)
        : Colors.transparent;
    final foregroundColor =
        active ? const Color(0xFF53FC18) : const Color(0xFFAAAAAA);

    return LabeledIconControl(
      label: tooltip,
      child: Material(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(8),
        child: InkWell(
          focusNode: focusNode,
          focusColor: settingsFocusColor,
          borderRadius: BorderRadius.circular(8),
          onTap: onTap,
          child: Ink(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: active
                    ? const Color(0xFF53FC18).withValues(alpha: 0.3)
                    : const Color(0xFF2E2E2E),
              ),
            ),
            child: Icon(icon, size: 15, color: foregroundColor),
          ),
        ),
      ),
    );
  }
}

class _DesktopResizeFrame extends StatelessWidget {
  const _DesktopResizeFrame({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DragToResizeArea(
      resizeEdgeSize: 8,
      resizeEdgeColor: Colors.transparent,
      child: child,
    );
  }
}

/// Filters what Airstream's chat window shows.
class _ChatFilterButton extends ConsumerWidget {
  const _ChatFilterButton({required this.onSearch});

  final VoidCallback onSearch;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    final filter = ref.watch(chatViewFilterProvider);
    void update(ChatViewFilter next) =>
        ref.read(chatViewFilterProvider.notifier).state = next;

    return MenuAnchor(
      style: const MenuStyle(
        backgroundColor: WidgetStatePropertyAll(Color(0xFF1E1E1E)),
      ),
      menuChildren: [
        _menuHeader(l.chatFilterPlatforms),
        for (final platform in Platform.values)
          CheckboxMenuButton(
            key: Key('chat-filter-${platform.name}'),
            value: !filter.hiddenPlatforms.contains(platform),
            closeOnActivate: false,
            onChanged: (_) => update(filter.togglePlatform(platform)),
            child: Text(chatFilterPlatformName(platform)),
          ),
        const Divider(height: 8),
        MenuItemButton(
          key: const Key('chat-search-open'),
          leadingIcon: const Icon(Icons.search_rounded, size: 16),
          shortcut:
              const SingleActivator(LogicalKeyboardKey.keyF, control: true),
          onPressed: onSearch,
          child: Text(l.chatSearch),
        ),
        const Divider(height: 8),
        _menuHeader(l.chatFilterShowOnly),
        // One choice at a time: radio buttons, not check boxes.
        for (final role in ChatViewRole.values)
          RadioMenuButton<ChatViewRole>(
            key: Key('chat-filter-${role.name}'),
            value: role,
            groupValue: filter.role,
            closeOnActivate: false,
            onChanged: (next) {
              if (next != null) update(filter.withRole(next));
            },
            child: Text(chatFilterRoleName(l, role)),
          ),
      ],
      builder: (context, controller, _) => _TopBarIconButton(
        key: const Key('chat-filter-button'),
        tooltip: l.chatFilterTooltip,
        icon: Icons.filter_list_rounded,
        active: filter.isActive,
        onTap: () => controller.isOpen ? controller.close() : controller.open(),
      ),
    );
  }

  static Widget _menuHeader(String text) => Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
        child: Text(
          text,
          style: const TextStyle(
            color: Colors.white54,
            fontSize: 11,
            fontWeight: FontWeight.w700,
          ),
        ),
      );
}
