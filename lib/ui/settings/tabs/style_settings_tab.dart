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
          style: destructiveSettingsTextStyle,
          onPressed: () => widget.onStyleReset(copy),
          child: Text(l.styleResetDefault),
        ),
      );
}

typedef _CopyStyleSection = SettingsModel Function(
  SettingsModel current,
  T? Function<T>(T Function(SettingsModel)) field,
);

class _StyleResetChange {
  _StyleResetChange(this.copy, this.before);

  static const _defaults = SettingsModel();
  final _CopyStyleSection copy;
  final SettingsModel before;
  final _untouched = <int, Object? Function(SettingsModel)>{};
  bool saved = false;

  SettingsModel reset() {
    var index = 0;
    final next = copy(before, <T>(T Function(SettingsModel) read) {
      final field = index++;
      final value = read(_defaults);
      if (value != read(before)) _untouched[field] = read;
      return value;
    });
    return _untouched.isEmpty ? before : next;
  }

  void observe(SettingsModel current) {
    // Once a field is edited, a later edit back to its default still wins.
    _untouched.removeWhere((_, read) => read(current) != read(_defaults));
  }

  SettingsModel restore(SettingsModel current) {
    if (_untouched.isEmpty) return current;
    var index = 0;
    return copy(current, <T>(T Function(SettingsModel) read) {
      return _untouched.containsKey(index++) ? read(before) : null;
    });
  }
}

typedef _StyleFeedback = ({
  String message,
  String? actionLabel,
  VoidCallback? action,
});

extension _StyleResetFeedback on _ChatScreenState {
  Future<void> _resetStyle(_CopyStyleSection copy) async {
    final notifier = ref.read(settingsProvider.notifier);
    _StyleResetChange? change;
    var failed = false;
    try {
      await notifier.updateLatest((current) {
        if (!mounted) return current;
        final candidate = _StyleResetChange(copy, current);
        final next = candidate.reset();
        if (!identical(next, current)) {
          change = candidate;
          _styleChanges.add(candidate);
        }
        return next;
      });
    } catch (_) {
      failed = true;
      final rejected = change;
      if (mounted && rejected != null) {
        _styleChanges.remove(rejected);
        // The notifier publishes before it writes. Restore untouched fields.
        try {
          await notifier.updateLatest(rejected.restore);
        } catch (_) {
          // The failure below also covers the rollback write.
        }
      }
    }
    if (!mounted || (change == null && !failed)) return;
    if (!failed) change!.saved = true;
    final l = AppLocalizations.of(context)!;
    final canUndo = _styleChanges.any((change) => change.saved);
    _styleFeedback = (
      message: failed ? l.liveSaveFailed : l.styleDefaultsRestored,
      actionLabel: canUndo ? l.overlayStyleUndo : null,
      action: canUndo ? () => _undoStyle(notifier) : null,
    );
    _showStyleFeedback();
  }

  Future<void> _undoStyle(SettingsNotifier notifier) async {
    final changes = _styleChanges.where((change) => change.saved).toList();
    _styleChanges.removeWhere((change) => change.saved);
    await _writeStyleUndo(notifier, (current) {
      for (final change in changes.reversed) {
        current = change.restore(current);
      }
      return current;
    });
  }

  Future<void> _writeStyleUndo(
    SettingsNotifier notifier,
    SettingsModel Function(SettingsModel) update,
  ) async {
    try {
      await notifier.updateLatest(update);
    } catch (_) {
      if (!mounted) return;
      final l = AppLocalizations.of(context)!;
      _styleFeedback = (
        message: l.liveSaveFailed,
        actionLabel: l.retry,
        action: () =>
            _writeStyleUndo(notifier, (current) => current.copyWith()),
      );
      _showStyleFeedback();
    }
  }

  void _showStyleFeedback() {
    final feedback = _styleFeedback!;
    final revision = ++_styleFeedbackRevision;
    final messenger = ScaffoldMessenger.of(_feedbackContext);
    final previous = _styleMessenger;
    if (previous != messenger && previous?.mounted == true) {
      previous!.removeCurrentSnackBar();
    }
    _styleMessenger = messenger;
    messenger.removeCurrentSnackBar();
    final controller = messenger.showSnackBar(SnackBar(
      content: Text(feedback.message),
      action: feedback.action == null
          ? null
          : SnackBarAction(
              label: feedback.actionLabel!,
              onPressed: feedback.action!,
            ),
    ));
    unawaited(controller.closed.then((_) {
      if (!mounted || revision != _styleFeedbackRevision) return;
      _styleFeedback = null;
      _styleMessenger = null;
      _styleChanges.removeWhere((change) => change.saved);
    }));
  }
}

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
