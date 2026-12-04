part of 'package:airstream/ui/chat_screen.dart';

class _DesktopTopBar extends ConsumerWidget implements PreferredSizeWidget {
  const _DesktopTopBar({
    required this.sidebarVisible,
    required this.onToggleSidebar,
    required this.sidebarButtonFocus,
    required this.onSilenceTts,
    required this.onSearch,
    required this.compact,
    required this.showActionLabel,
    required this.actionLabel,
    required this.isRunning,
    required this.hasFailed,
    required this.ttsSpeaking,
    required this.statusWidth,
    required this.separateStatuses,
  });

  factory _DesktopTopBar.fit({
    required BuildContext context,
    required WidgetRef ref,
    required double width,
    required bool sidebarVisible,
    required VoidCallback onToggleSidebar,
    required FocusNode sidebarButtonFocus,
    required Future<void> Function() onSilenceTts,
    required VoidCallback onSearch,
  }) {
    final l = AppLocalizations.of(context)!;
    final phase = ref.watch(chatSessionPhaseProvider);
    final isRunning = phase == ChatSessionPhase.connecting ||
        phase == ChatSessionPhase.connected ||
        phase == ChatSessionPhase.partiallyConnected;
    final hasFailed = phase == ChatSessionPhase.failed;
    final ttsSpeaking = ref.watch(ttsBusyProvider).valueOrNull ?? false;
    final actionLabel = isRunning ? l.stop : (hasFailed ? l.retry : l.start);
    final compact = width < 460;
    final safeWidth = width - MediaQuery.paddingOf(context).horizontal;
    final iconCount = 2 + (hasFailed ? 1 : 0) + (ttsSpeaking ? 1 : 0);
    final gap = _actionGap(compact);
    // WindowControlBar has three toggles and, on desktop, three native
    // buttons separated from the toggles by a 9 px divider and gaps.
    final windowControlsWidth = 3 * (compact ? 24 : 28) +
        (io.Platform.isWindows || io.Platform.isMacOS || io.Platform.isLinux
            ? 9 + 3 * (compact ? 24 : 32)
            : 0);
    final controlsWidth = _leadingSpace(compact) +
        _captionGap +
        _TopBarActionButton.iconOnlyWidth +
        iconCount * (_TopBarIconButton.width + gap) +
        gap +
        windowControlsWidth +
        _trailingSpace(compact);
    final labelWidth = _TopBarActionButton.labelGap +
        _topBarTextWidth(context, actionLabel, _TopBarActionButton.labelStyle);
    final showActionLabel =
        (!compact || (width >= 380 && !ttsSpeaking && !hasFailed)) &&
            controlsWidth + labelWidth <= safeWidth;
    final captionWidth =
        safeWidth - controlsWidth - (showActionLabel ? labelWidth : 0);
    final statusWidth = _platformStatusWidth(context, ref);

    return _DesktopTopBar(
      sidebarVisible: sidebarVisible,
      onToggleSidebar: onToggleSidebar,
      sidebarButtonFocus: sidebarButtonFocus,
      onSilenceTts: onSilenceTts,
      onSearch: onSearch,
      compact: compact,
      showActionLabel: showActionLabel,
      actionLabel: actionLabel,
      isRunning: isRunning,
      hasFailed: hasFailed,
      ttsSpeaking: ttsSpeaking,
      statusWidth: statusWidth,
      separateStatuses: statusWidth > 0 &&
          _TitleBarCaption.markWidth + statusWidth > captionWidth,
    );
  }

  static const _barHeight = 38.0;
  static const _statusRowHeight = 23.0;
  static const _accent = settingsAccentColor;
  static const _captionGap = 8.0;

  static double _leadingSpace(bool compact) => compact ? 8 : 12;
  static double _trailingSpace(bool compact) => compact ? 4 : 8;
  static double _actionGap(bool compact) => compact ? 4 : 6;

  final bool sidebarVisible;
  final VoidCallback onToggleSidebar;
  final FocusNode sidebarButtonFocus;
  final Future<void> Function() onSilenceTts;
  final VoidCallback onSearch;
  final bool compact;
  final bool showActionLabel;
  final String actionLabel;
  final bool isRunning;
  final bool hasFailed;
  final bool ttsSpeaking;
  final double statusWidth;
  final bool separateStatuses;

  @override
  Size get preferredSize => Size.fromHeight(
        _barHeight + (separateStatuses ? _statusRowHeight + 1 : 0),
      );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final overlayUrl = ref.watch(overlayUrlProvider);
    final l = AppLocalizations.of(context)!;
    final canToggle = statusWidth > 0 || isRunning;
    final actionGap = _actionGap(compact);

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
                SizedBox(width: _leadingSpace(compact)),
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      if (constraints.maxWidth < _TitleBarCaption.markWidth) {
                        return const SizedBox.shrink();
                      }
                      final inlineStatusWidth =
                          separateStatuses ? 0.0 : statusWidth;
                      final showAppName = sidebarVisible &&
                          constraints.maxWidth >=
                              _TitleBarCaption.markWidth +
                                  _TitleBarCaption.appNameWidth(context) +
                                  inlineStatusWidth;
                      return Align(
                        alignment: Alignment.centerLeft,
                        child: DragToMoveArea(
                          child: _TitleBarCaption(
                            overlayUrl: overlayUrl,
                            showStatuses: !separateStatuses,
                            showAppName: showAppName,
                            statusWidth: inlineStatusWidth,
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(width: _captionGap),
                _TopBarActionButton(
                  showLabel: showActionLabel,
                  label: actionLabel,
                  icon: isRunning
                      ? Icons.stop_circle_rounded
                      : Icons.play_arrow_rounded,
                  enabled: canToggle,
                  accentColor: isRunning ? settingsErrorColor : _accent,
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
                          } else if (ref.read(chatConnectionProvider)) {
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
                if (hasFailed) ...[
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
                SizedBox(width: _trailingSpace(compact)),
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
                  height: _statusRowHeight,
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

double _topBarTextWidth(BuildContext context, String text, TextStyle style) {
  // The bar and its buttons use Material's bodyMedium default text style.
  final defaultStyle = Theme.of(context).textTheme.bodyMedium!;
  final effectiveStyle = defaultStyle.merge(style);
  return TextPainter.computeWidth(
    text: TextSpan(
      text: text,
      style: MediaQuery.boldTextOf(context)
          ? effectiveStyle.merge(const TextStyle(fontWeight: FontWeight.bold))
          : effectiveStyle,
    ),
    textDirection: Directionality.of(context),
    textScaler: MediaQuery.textScalerOf(context),
    locale: Localizations.maybeLocaleOf(context),
    maxLines: 1,
  );
}

double _platformStatusWidth(BuildContext context, WidgetRef ref) {
  final channels = ref.watch(settingsProvider.select((s) => (
        youtube: hasConfiguredYoutubeChat(s),
        dualYoutube: s.youtubeDualStreamEnabled,
        twitch: s.twitchEnabled && s.twitchChannel.trim().isNotEmpty,
        kick: s.kickEnabled && s.kickSlug.trim().isNotEmpty,
      )));
  if (!channels.youtube && !channels.twitch && !channels.kick) return 0;

  // Match the padding, icons and labels in _ConnectionDots.
  const labelStyle = TextStyle(fontSize: 10, fontWeight: FontWeight.w700);
  double chipWidth(String label) =>
      6 + 10 + 2 + _topBarTextWidth(context, label, labelStyle);

  var width = 8.0;
  if (channels.youtube) {
    width += chipWidth('YT');
    // This runs in ChatScreen.build: select only what changes the width so
    // viewer polling and unrelated status updates do not rebuild the chat.
    final youtubeActive = ref.watch(connectionStatusProvider.select((async) {
      final status = async.valueOrNull;
      final youtubeStatus = channels.dualYoutube
          ? combineYoutubeChatStatuses(
              status?['youtubeHorizontal'], status?['youtubeVertical'])
          : status?['youtube'];
      return youtubeStatus?.$1 == ServiceStatus.connecting ||
          youtubeStatus?.$1 == ServiceStatus.connected;
    }));
    final label = ref.watch(youtubeMetadataProvider.select((metadata) {
      if (!metadata.hasError &&
          metadata.valueOrNull?.hasData != true &&
          !youtubeActive) {
        return null;
      }
      final total = metadata.valueOrNull?.totalViewerCount;
      return metadata.hasError
          ? '!'
          : metadata.isLoading
              ? '…'
              : total == null
                  ? '—'
                  : compactViewerCount(context, total);
    }));
    if (label != null) {
      width += 4 +
          11 +
          3 +
          _topBarTextWidth(
            context,
            label,
            settingsItemTitleStyle.copyWith(fontSize: 9),
          );
    }
  }
  if (channels.twitch) width += chipWidth('TW');
  if (channels.kick) {
    width += chipWidth('KK');
    final viewers = ref.watch(platformMetadataProvider.select((metadata) {
      final count = metadata.valueOrNull?[Platform.kick]?.viewerCount;
      return count == null ? null : compactViewerCount(context, count);
    }));
    if (viewers != null) {
      width += 4 + 11 + 2 + _topBarTextWidth(context, viewers, labelStyle);
    }
  }
  return width;
}

class _TitleBarCaption extends StatelessWidget {
  const _TitleBarCaption({
    required this.overlayUrl,
    required this.showAppName,
    required this.showStatuses,
    required this.statusWidth,
  });

  static const _markSize = 20.0;
  static const _markGap = 8.0;
  static const markWidth = _markSize + _markGap;
  static const _appName = 'AIRSTREAM';
  static const _appNameGap = 12.0;
  static const _appNameStyle = TextStyle(
    color: Colors.white,
    fontSize: 11,
    fontWeight: FontWeight.w800,
    letterSpacing: 1.3,
  );

  static double appNameWidth(BuildContext context) =>
      _topBarTextWidth(context, _appName, _appNameStyle) + _appNameGap;

  final String? overlayUrl;
  final bool showAppName;
  final bool showStatuses;
  final double statusWidth;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: _markSize,
          height: _markSize,
          decoration: BoxDecoration(
            color: settingsAccentColor.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(5),
            border: Border.all(
              color: settingsAccentColor.withValues(alpha: 0.4),
              width: 1,
            ),
          ),
          child: const Center(
            child: Icon(
              Icons.forum_rounded,
              color: settingsAccentColor,
              size: 11,
            ),
          ),
        ),
        const SizedBox(width: _markGap),
        if (showAppName) ...const [
          Text(_appName, style: _appNameStyle),
          SizedBox(width: _appNameGap),
        ],
        if (showStatuses)
          Flexible(
            child: _TitleBarCenterStatus(
              overlayUrl: overlayUrl,
              statusWidth: statusWidth,
            ),
          ),
      ],
    );
  }
}

class _TitleBarCenterStatus extends StatelessWidget {
  const _TitleBarCenterStatus({
    required this.overlayUrl,
    required this.statusWidth,
  });

  final String? overlayUrl;
  final double statusWidth;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints:
          BoxConstraints(maxWidth: statusWidth > 420 ? statusWidth : 420),
      child: LayoutBuilder(
        // Platform status comes first: the overlay URL (also shown and
        // copied in the OBS tab) only appears when there is room left, so
        // a narrow window no longer clips the Twitch and Kick dots.
        builder: (context, constraints) => Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (statusWidth > 0) const _ConnectionDots(),
            if (overlayUrl != null &&
                constraints.maxWidth >= 340 &&
                constraints.maxWidth >= statusWidth + 40) ...[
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

  static const _iconSize = 15.0;
  static const _horizontalPadding = 10.0;
  static const _border = 1.0;
  static const iconOnlyWidth = _iconSize + 2 * (_horizontalPadding + _border);
  static const labelGap = 5.0;
  static const labelStyle =
      TextStyle(fontSize: 11, fontWeight: FontWeight.w700);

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
              padding: const EdgeInsets.symmetric(
                horizontal: _horizontalPadding,
                vertical: 5,
              ),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: enabled
                      ? accentColor.withValues(alpha: 0.3)
                      : Colors.transparent,
                  width: _border,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, size: _iconSize, color: foregroundColor),
                  if (showLabel) ...[
                    const SizedBox(width: labelGap),
                    Text(
                      label,
                      style: labelStyle.copyWith(color: foregroundColor),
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

  static const width = 28.0;

  final String tooltip;
  final IconData icon;
  final bool active;
  final VoidCallback onTap;
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    final backgroundColor = active
        ? settingsAccentColor.withValues(alpha: 0.15)
        : Colors.transparent;
    final foregroundColor =
        active ? settingsAccentColor : const Color(0xFFAAAAAA);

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
            width: width,
            height: width,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: active
                    ? settingsAccentColor.withValues(alpha: 0.3)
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
