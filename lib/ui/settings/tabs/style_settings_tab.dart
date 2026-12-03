part of 'package:airstream/ui/chat_screen.dart';

extension _StyleSettingsTabBuilder on _SettingsSidebarState {
  Widget _stylePage() => Column(
        children: [const _StyleChatPreview(), Expanded(child: _tabPage(2))],
      );

  Widget _buildStyleTab(
    WidgetRef ref,
    BuildContext context,
    AppLocalizations l,
    SettingsModel s,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        UiCard(
          padding: settingsInsetCardPadding,
          wrapHeader: _searchHeader('appearance'),
          title: l.appearance,
          icon: Icons.format_size_rounded,
          children: [
            StyledSliderRow(
              label: l.fontSize,
              wrapLabel: true,
              value: s.fontSize,
              min: 10,
              max: 28,
              unit: 'px',
              onChanged: (v) => _saveSetting(s.copyWith(fontSize: v)),
            ),
            _styleReset(
                l,
                (current, field) => current.copyWith(
                      fontSize: field((s) => s.fontSize),
                    )),
          ],
        ),
        UiCard(
          padding: settingsInsetCardPadding,
          wrapHeader: _searchHeader('platformDisplay'),
          title: l.platformDisplay,
          icon: Icons.account_circle_outlined,
          children: [
            _switchRow(
              l.avatars,
              s.showAvatars,
              (v) => _saveSetting(s.copyWith(showAvatars: v)),
            ),
            _switchRow(
              l.badges,
              s.showBadges,
              (v) => _saveSetting(s.copyWith(showBadges: v)),
            ),
            _switchRow(
              l.timestamp,
              s.showTimestamp,
              (v) => _saveSetting(s.copyWith(showTimestamp: v)),
            ),
            _switchRow(
              l.platformIcon,
              s.showPlatformIcons,
              (v) => _saveSetting(s.copyWith(showPlatformIcons: v)),
            ),
            if (s.youtubeDualStreamEnabled)
              _switchRow(
                l.youtubeStreamBadges,
                s.showYoutubeStreamBadges,
                (v) => _saveSetting(
                  s.copyWith(showYoutubeStreamBadges: v),
                ),
              ),
          ],
        ),
        UiCard(
          wrapHeader: _searchHeader('styleTextLayout'),
          title: l.styleTextLayout,
          icon: Icons.format_align_left,
          children: [
            StyledSliderRow(
              label: l.lineHeight,
              wrapLabel: true,
              value: s.chatLineHeight,
              min: 1,
              max: 2,
              onChanged: (v) => _saveSetting(s.copyWith(chatLineHeight: v)),
            ),
            StyledSliderRow(
              label: l.fontWeight,
              wrapLabel: true,
              value: s.chatFontWeight,
              min: 100,
              max: 900,
              divisions: 8,
              onChanged: (v) => _saveSetting(s.copyWith(chatFontWeight: v)),
            ),
            _dropdownRow(
              l.textAlignment,
              s.chatTextAlign,
              const ['left', 'center', 'right'],
              (v) => _saveSetting(s.copyWith(chatTextAlign: v)),
              stacked: true,
              optionLabel: (v) => _alignmentLabel(l, v),
            ),
            StyledSliderRow(
              label: l.maxMessageWidth,
              wrapLabel: true,
              value: s.chatMaxMessageWidth,
              min: 0.4,
              max: 1.0,
              unit: '%',
              onChanged: (v) =>
                  _saveSetting(s.copyWith(chatMaxMessageWidth: v)),
            ),
            StyledSliderRow(
              label: l.horizontalPadding,
              wrapLabel: true,
              value: s.chatHorizontalPadding,
              min: 0,
              max: 64,
              unit: 'px',
              onChanged: (v) =>
                  _saveSetting(s.copyWith(chatHorizontalPadding: v)),
            ),
            _styleReset(
                l,
                (current, field) => current.copyWith(
                      chatLineHeight: field((s) => s.chatLineHeight),
                      chatFontWeight: field((s) => s.chatFontWeight),
                      chatTextAlign: field((s) => s.chatTextAlign),
                      chatMaxMessageWidth: field((s) => s.chatMaxMessageWidth),
                      chatHorizontalPadding:
                          field((s) => s.chatHorizontalPadding),
                    )),
          ],
        ),
        UiCard(
          wrapHeader: _searchHeader('messageDesign'),
          title: l.messageDesign,
          icon: Icons.layers_outlined,
          children: [
            StyledSliderRow(
              label: l.backgroundOpacity,
              wrapLabel: true,
              value: s.bgOpacity,
              min: 0,
              max: 1,
              unit: '%',
              onChanged: (v) => _saveSetting(s.copyWith(bgOpacity: v)),
            ),
            _switchRow(
              l.bubble,
              s.showBubble,
              (v) => _saveSetting(s.copyWith(showBubble: v)),
            ),
            if (!s.showBubble)
              Text(l.styleNeedsBubbles, style: settingsHintStyle),
            StyledSliderRow(
              label: l.bubbleOpacity,
              wrapLabel: true,
              value: s.messageOpacity,
              min: 0,
              max: 1,
              unit: '%',
              onChanged: (v) => _saveSetting(s.copyWith(messageOpacity: v)),
            ),
            StyledSliderRow(
              label: l.borderRadius,
              wrapLabel: true,
              value: s.borderRadius,
              min: 0,
              max: 24,
              unit: 'px',
              onChanged: (v) => _saveSetting(s.copyWith(borderRadius: v)),
            ),
            StyledSliderRow(
              label: l.messageGap,
              wrapLabel: true,
              value: s.messageGap,
              min: 0,
              max: 16,
              unit: 'px',
              onChanged: (v) => _saveSetting(s.copyWith(messageGap: v)),
            ),
            _switchRow(
              l.bubbleShadow,
              s.showBubbleShadow,
              (v) => _saveSetting(s.copyWith(showBubbleShadow: v)),
            ),
            _switchRow(
              l.textShadow,
              s.chatTextShadow,
              (v) => _saveSetting(s.copyWith(chatTextShadow: v)),
            ),
            StyledSliderRow(
              label: l.textOutline,
              wrapLabel: true,
              value: s.chatTextStroke,
              min: 0,
              max: 4,
              unit: 'px',
              onChanged: (v) => _saveSetting(s.copyWith(chatTextStroke: v)),
            ),
            _styleReset(
                l,
                (current, field) => current.copyWith(
                      bgOpacity: field((s) => s.bgOpacity),
                      messageOpacity: field((s) => s.messageOpacity),
                      borderRadius: field((s) => s.borderRadius),
                      messageGap: field((s) => s.messageGap),
                      showBubble: field((s) => s.showBubble),
                      showBubbleShadow: field((s) => s.showBubbleShadow),
                      chatTextShadow: field((s) => s.chatTextShadow),
                      chatTextStroke: field((s) => s.chatTextStroke),
                    )),
          ],
        ),
        _searchSection('textAndNames',
            _TextAndNamesCard(settings: s, onChanged: _saveSetting)),
        _previewCard(ref, l),
      ],
    );
  }

  Widget _styleReset(AppLocalizations l, _CopyStyleSection copy) => Align(
        alignment: AlignmentDirectional.centerStart,
        child: TextButton(
          onPressed: () async {
            final notifier = ref.read(settingsProvider.notifier);
            const defaults = SettingsModel();
            SettingsModel? before;
            String? error;
            try {
              await notifier.updateLatest((current) {
                var changed = false;
                final next = copy(current, <T>(T Function(SettingsModel) read) {
                  final value = read(defaults);
                  changed |= value != read(current);
                  return value;
                });
                if (!changed) return current;
                before = current;
                return next;
              });
            } catch (_) {
              error = l.liveSaveFailed;
            }
            final previous = before;
            if (!mounted || (previous == null && error == null)) return;
            final messenger = ScaffoldMessenger.of(context);
            messenger
              ..removeCurrentSnackBar()
              ..showSnackBar(SnackBar(
                content: Text(error ?? l.styleDefaultsRestored),
                action: previous == null
                    ? null
                    : SnackBarAction(
                        label: l.overlayStyleUndo,
                        onPressed: () => saveLiveSettings(
                          context,
                          notifier.updateLatest((current) => copy(
                                current,
                                <T>(read) => read(current) == read(defaults)
                                    ? read(previous)
                                    : null,
                              )),
                        ),
                      ),
              ));
          },
          child: Text(l.styleResetDefault),
        ),
      );
}

typedef _CopyStyleSection = SettingsModel Function(
  SettingsModel current,
  T? Function<T>(T Function(SettingsModel)) field,
);

class _StyleChatPreview extends ConsumerWidget {
  const _StyleChatPreview();

  static final _samples = {
    for (final es in [false, true])
      for (final dual in [false, true])
        (es, dual): ChatMessage(
          platform: Platform.youtube,
          id: '${previewMessagePrefix}style',
          author: const ChatAuthor(name: 'Alex', channelId: ''),
          items: [
            MessageItem.text(es
                ? '¡Buen directo!\nNos vemos.'
                : 'Great stream!\nSee you soon.')
          ],
          timestamp: DateTime(2026, 1, 1, 18, 30),
          isModerator: true,
          youtubeStreamOrientation:
              dual ? YoutubeStreamOrientation.horizontal : null,
        ),
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!TickerMode.valuesOf(context).enabled) return const SizedBox.shrink();
    final (opacity, padding, dual) = ref.watch(settingsProvider.select(
      (s) => (s.bgOpacity, s.chatHorizontalPadding, s.youtubeDualStreamEnabled),
    ));
    final es = Localizations.localeOf(context).languageCode == 'es';
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 8, 14, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
              header: true,
              child: settingsLabel(AppLocalizations.of(context)!.chatPreview)),
          ClipRRect(
            borderRadius: settingsControlRadius,
            child: ColoredBox(
              // A neutral surface makes the transparent canvas visible.
              color: const Color(0xFF393939),
              child: ColoredBox(
                key: const Key('style-chat-canvas'),
                color: const Color(0xFF0D0D0D).withValues(alpha: opacity),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 126),
                  child: SingleChildScrollView(
                    primary: false,
                    padding: EdgeInsets.symmetric(horizontal: padding),
                    child: ChatBubble(message: _samples[(es, dual)]!),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
