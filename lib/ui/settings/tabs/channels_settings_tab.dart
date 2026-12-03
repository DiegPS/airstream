part of 'package:airstream/ui/chat_screen.dart';

final _channelSlug = RegExp(r'^[a-zA-Z0-9_]+$');
final _kickSlug = RegExp(r'^[a-zA-Z0-9_-]+$');
final _channelUrl = RegExp(r'^[^/\s]+\.[^/\s]+/');

({String value, String preview})? _channelTarget(
    Platform platform, String raw) {
  var input = raw.trim();
  if (input.isEmpty) return null;
  if (input.startsWith('//')) {
    input = 'https:$input';
  } else if (platform == Platform.youtube && input.startsWith('/')) {
    input = 'https://youtube.com$input';
  } else if (_channelUrl.hasMatch(input) && !input.contains('://')) {
    input = 'https://$input';
  }
  final uri = Uri.tryParse(input);
  if (uri == null ||
      (uri.hasScheme && !{'http', 'https'}.contains(uri.scheme))) {
    return null;
  }
  if (platform == Platform.youtube) {
    final id = YoutubeId.tryParse(input) ??
        (uri.hasScheme ? null : YoutubeId.tryParse('@$input'));
    if (id == null) return null;
    final preview = id.handle.isNotEmpty
        ? id.handle
        : id.channelId.isNotEmpty
            ? id.channelId
            : id.liveId;
    return (value: input, preview: preview);
  }

  if (uri.hasScheme) {
    final domain = platform == Platform.kick ? 'kick.com' : 'twitch.tv';
    if ((uri.host != domain &&
            uri.host != 'www.$domain' &&
            !(platform == Platform.twitch && uri.host == 'm.$domain')) ||
        uri.pathSegments.where((part) => part.isNotEmpty).length != 1) {
      return null;
    }
  }
  final slug = SettingsInputNormalizer.platformChannel(input);
  final valid =
      (platform == Platform.kick ? _kickSlug : _channelSlug).hasMatch(slug);
  return valid ? (value: slug, preview: slug) : null;
}

extension _ChannelsSettingsTabBuilder on _SettingsSidebarState {
  Future<void> _saveChannelSettings(SettingsModel settings) => widget
      .onChannelSave(ref.read(settingsProvider.notifier).update(settings));

  void _showChannelRestarts(Iterable<String> ids) {
    for (final id in ids) {
      _restartingChannels[id]?.cancel();
      // Fall back to the last service status if no different status arrives.
      _restartingChannels[id] = Timer(const Duration(seconds: 5), () {
        _restartingChannels.remove(id);
        _tabRevisions[0].value++;
      });
    }
  }

  Widget _channelInput(
    Platform platform,
    TextEditingController controller,
    FocusNode focus,
    String label,
    String hint, {
    String? error,
  }) =>
      Focus(
        canRequestFocus: false,
        skipTraversal: true,
        onKeyEvent: (_, event) {
          if (!focus.hasPrimaryFocus ||
              (event.logicalKey != LogicalKeyboardKey.enter &&
                  event.logicalKey != LogicalKeyboardKey.numpadEnter)) {
            return KeyEventResult.ignored;
          }
          if (event is KeyDownEvent) _changeChannel(platform);
          return KeyEventResult.handled;
        },
        child: Semantics(
          label: label,
          child: _field(
            controller,
            hint,
            focusNode: focus,
            errorText: error,
            onChanged: (_) => _channelEdited(),
            onSubmitted: (_) => _changeChannel(platform),
            onClear: () => _clearChannel(
                controller,
                platform,
                platform == Platform.youtube && controller != _form.ytHandle
                    ? label
                    : platform.displayName),
          ),
        ),
      );

  bool _channelEnabled(SettingsModel s, Platform platform) =>
      switch (platform) {
        Platform.youtube => s.youtubeEnabled,
        Platform.twitch => s.twitchEnabled,
        Platform.kick => s.kickEnabled,
      };

  SettingsModel _enableChannel(
          SettingsModel s, Platform platform, bool value) =>
      s.copyWith(
        youtubeEnabled: platform == Platform.youtube ? value : null,
        twitchEnabled: platform == Platform.twitch ? value : null,
        kickEnabled: platform == Platform.kick ? value : null,
      );

  TextEditingController _channelField(Platform platform) => switch (platform) {
        Platform.youtube => _form.ytHandle,
        Platform.twitch => _form.twitch,
        Platform.kick => _form.kick,
      };

  bool _channelConfigured(SettingsModel s, Platform platform) =>
      _channelEnabled(s, platform) &&
      switch (platform) {
        Platform.youtube => hasConfiguredYoutubeChat(s),
        Platform.twitch => s.twitchChannel.trim().isNotEmpty,
        Platform.kick => s.kickSlug.trim().isNotEmpty,
      };

  List<String> _channelStatusKeys(SettingsModel s, Platform platform) =>
      platform == Platform.youtube && s.youtubeDualStreamEnabled
          ? const ['youtubeHorizontal', 'youtubeVertical']
          : [platform.name];

  bool _sameChannel(
          SettingsModel previous, SettingsModel next, Platform platform) =>
      switch (platform) {
        Platform.youtube => next.youtubeDualStreamEnabled
            ? previous.youtubeHorizontalUrl == next.youtubeHorizontalUrl &&
                previous.youtubeVerticalUrl == next.youtubeVerticalUrl
            : previous.youtubeHandle == next.youtubeHandle &&
                previous.youtubeLiveId == next.youtubeLiveId,
        Platform.twitch => previous.twitchChannel == next.twitchChannel,
        Platform.kick => previous.kickSlug == next.kickSlug,
      };

  bool _canRetryChannel((ServiceStatus, String?)? status) =>
      status?.$1 == ServiceStatus.error ||
      status?.$1 == ServiceStatus.ended ||
      status?.$2 == youtubeWaitingForLiveStatus;

  void _changeChannel(Platform platform, {bool stop = false, String? retryId}) {
    final s = ref.read(settingsProvider);
    final connection = ref.read(chatConnectionProvider.notifier);
    final requested = connection.state;
    final active = requested && _channelConfigured(s, platform);
    if (stop) {
      if (!active) return;
      final next = _enableChannel(s, platform, false);
      unawaited(_saveChannelSettings(next));
      if (!hasStartableChat(next)) connection.state = false;
      return;
    }

    final keys = _channelStatusKeys(s, platform);
    final dual = keys.length == 2;
    final field = _channelField(platform);
    final target = _channelTarget(platform, field.text);
    final valid = dual ? _dualYoutubeUrlsAreValid : target != null;
    final edited = switch (platform) {
      Platform.youtube when dual =>
        _form.ytHorizontalUrl.text.trim() != s.youtubeHorizontalUrl ||
            _form.ytVerticalUrl.text.trim() != s.youtubeVerticalUrl,
      Platform.youtube =>
        target?.value != _SettingsSidebarState._youtubeInputValue(s),
      Platform.twitch => target?.value != s.twitchChannel,
      Platform.kick => target?.value != s.kickSlug,
    };
    if (!valid) return;
    if (!active || edited) {
      // The settings notifier publishes before persisting. Apply the intent
      // now so Stop, edits and drawer dismissal can follow it immediately.
      unawaited(_saveTextSettings(
        onlyChannel: dual ? null : field,
        startPlatform: platform,
      ));
    }
    final next = ref.read(settingsProvider);
    if (!requested && _channelConfigured(next, platform)) {
      connection.state = true;
    } else if (active && _sameChannel(s, next, platform)) {
      _retryChannels(keys.where((id) => retryId == null || retryId == id));
    }
  }

  void _retryChannels(Iterable<String> keys) {
    final statuses = ref.read(connectionStatusProvider).valueOrNull;
    final retry = keys.where((id) =>
        !_restartingChannels.containsKey(id) &&
        _canRetryChannel(statuses?[id]));
    final ids = retry.toList();
    if (ids.isEmpty) return;
    _showChannelRestarts(ids);
    final controller = ref.read(appControllerProvider);
    for (final id in ids) {
      controller.retryChatPlatform(id);
    }
    _tabRevisions[0].value++;
  }

  void _startChat({required bool retry}) {
    final connection = ref.read(chatConnectionProvider.notifier);
    if (connection.state != retry) return;
    unawaited(_saveTextSettings());
    final settings = ref.read(settingsProvider);
    if (!hasStartableChat(settings)) return;
    if (retry) {
      _retryChannels([
        for (final platform in Platform.values)
          if (_channelConfigured(settings, platform))
            ..._channelStatusKeys(settings, platform),
      ]);
    } else {
      connection.state = true;
    }
  }

  Future<void> _clearChannel(
    TextEditingController controller,
    Platform platform,
    String label,
  ) async {
    final l = AppLocalizations.of(context)!;
    final original = controller.text;
    final normalized =
        platform == Platform.youtube && controller != _form.ytHandle
            ? original.trim()
            : _channelTarget(platform, original)?.value;
    final confirmed = await confirmLiveAction(
      context,
      title: l.settingsRemoveChannel(label),
      action: l.remove,
    );
    if (!mounted || !confirmed) return;
    // Losing focus to the dialog can save and normalize the same draft.
    if (controller.text != original && controller.text != normalized) return;
    _mutate(controller.clear);
    await _saveTextSettings(onlyChannel: controller);
  }

  Widget _buildHighlightSounds(
    AppLocalizations l,
    SettingsModel s,
  ) {
    final library = MediaLibraryEntries.sanitize(s.mediaLibrary)
      ..removeWhere((_, item) => item['kind'] != 'audio');
    final labels = {
      HighlightSounds.none: l.alertSoundNone,
      'chime': l.alertSoundChime,
      'coin': l.alertSoundCoin,
      'fanfare': l.alertSoundFanfare,
      for (final item in library.entries)
        item.key: l.mediaLibraryName(item.value['name'] as String),
    };
    final kinds = {
      HighlightKind.mention: l.highlightSoundMention,
      HighlightKind.word: l.highlightSoundWord,
      HighlightKind.firstMessage: l.highlightSoundFirstMessage,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _label(l.highlightSound),
        Text(l.highlightSoundDescription, style: settingsHintStyle),
        for (final entry in kinds.entries)
          KeyedSubtree(
            key: Key('highlight-sound-${entry.key.name}'),
            child: _dropdownRow(
              entry.value,
              labels.containsKey(s.highlightSounds[entry.key])
                  ? s.highlightSounds[entry.key]!
                  : HighlightSounds.none,
              labels.keys.toList(),
              (v) => _saveSetting(s.copyWith(
                highlightSounds: {...s.highlightSounds, entry.key: v},
              )),
              optionLabel: (v) => labels[v]!,
            ),
          ),
        Text(l.highlightSoundPriority, style: settingsHintStyle),
      ],
    );
  }

  Widget _buildChannelsTab(
    WidgetRef ref,
    BuildContext context,
    AppLocalizations l,
    SettingsModel s,
    bool chatRequested,
    ChatSessionPhase sessionPhase,
    Map<String, (ServiceStatus, String?)> statuses,
    AsyncValue<YoutubeLiveMetadataSummary> youtubeMetadata,
  ) {
    final dualYoutube = s.youtubeDualStreamEnabled;
    final hasInput = Platform.values.any(
          (platform) => _channelField(platform).text.trim().isNotEmpty,
        ) ||
        _form.ytHorizontalUrl.text.trim().isNotEmpty ||
        _form.ytVerticalUrl.text.trim().isNotEmpty;

    (ServiceStatus, String?) platformStatus(String id) =>
        _restartingChannels.containsKey(id)
            ? (ServiceStatus.connecting, null)
            : statuses[id] ?? (ServiceStatus.connecting, null);

    Widget status(String id, String label) {
      final (phase, detail) = platformStatus(id);
      final (message, color) = switch (phase) {
        ServiceStatus.error => (
            l.platformConnectionFailed(label),
            settingsErrorColor
          ),
        ServiceStatus.connected => (
            l.platformStatusConnected(label),
            settingsSuccessColor
          ),
        ServiceStatus.ended => (l.youtubeBroadcastEnded, settingsWarningColor),
        ServiceStatus.idle || ServiceStatus.connecting => (
            _channelConnectingText(l, label, detail),
            settingsWarningColor
          ),
      };
      return Semantics(liveRegion: true, child: settingsStatus(message, color));
    }

    Widget action(Platform platform, {required bool valid}) {
      final label = platform.displayName;
      final active = chatRequested && _channelConfigured(s, platform);
      final keys = _channelStatusKeys(s, platform);
      final retry =
          active && keys.any((id) => _canRetryChannel(platformStatus(id)));
      final stop = active && (!retry || keys.length == 2);
      final reason = !stop && !valid ? l.channelTargetRequired : null;
      final caption = stop
          ? l.stopPlatform(label)
          : retry
              ? l.retryPlatform(label)
              : l.startPlatform(label);
      return Padding(
        padding: const EdgeInsets.only(top: 4),
        child: Wrap(spacing: 8, children: [
          Tooltip(
            message: reason ?? caption,
            excludeFromSemantics: reason == null,
            child: OutlinedButton(
              key: Key('channel-action-${platform.name}'),
              onPressed: reason == null
                  ? () => _changeChannel(platform, stop: stop)
                  : null,
              style: secondarySettingsStyle(destructive: stop),
              child: Text(caption),
            ),
          ),
          if (retry && !stop)
            OutlinedButton(
              onPressed: () => _changeChannel(platform, stop: true),
              style: secondarySettingsStyle(destructive: true),
              child: Text(l.stopPlatform(label)),
            ),
        ]),
      );
    }

    Widget streamStatus(String id, String label) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            status(id, label),
            if (_canRetryChannel(platformStatus(id)))
              OutlinedButton(
                onPressed: !_dualYoutubeUrlsAreValid
                    ? null
                    : () => _changeChannel(Platform.youtube, retryId: id),
                style: secondarySettingsStyle(),
                child: Text(l.retryPlatform(label)),
              ),
          ],
        );

    Widget singleChannel(
        Platform platform, String label, String hint, FocusNode focus) {
      final controller = _channelField(platform);
      final brand = platform.displayName;
      final target = _channelTarget(platform, controller.text);
      final error = target == null && controller.text.trim().isNotEmpty
          ? platform == Platform.youtube
              ? l.channelInvalidYoutube
              : l.channelInvalidName(brand)
          : null;
      final enabled = _channelEnabled(s, platform);
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _label(label),
          Row(
            children: [
              Expanded(
                child: _channelInput(platform, controller, focus, label, hint),
              ),
              const SizedBox(width: 8),
              Tooltip(
                message: target == null
                    ? l.channelTargetRequired
                    : l.channelInclude(brand),
                child: Semantics(
                  label: brand,
                  child: Switch(
                    value: controller.text.trim().isNotEmpty && enabled,
                    onChanged:
                        (target != null || _channelConfigured(s, platform))
                            ? (value) => _saveChannelSettings(_enableChannel(
                                ref.read(settingsProvider), platform, value))
                            : null,
                    activeThumbColor: settingsAccentColor,
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                ),
              ),
            ],
          ),
          if (error != null)
            Semantics(
                liveRegion: true,
                child: settingsStatus(error, settingsErrorColor))
          else if (target != null)
            Text('$brand: ${target.preview}',
                style: settingsHintStyle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis)
          else
            // Visible (not only a tooltip) so keyboard and touch users know
            // why the switch is disabled.
            Text(l.settingsEnableChannelHelp, style: settingsHintStyle),
          if (chatRequested && _channelConfigured(s, platform))
            status(platform.name, brand),
          // An empty field has nothing to start; its hint above explains why.
          if (controller.text.trim().isNotEmpty ||
              _channelConfigured(s, platform))
            action(platform, valid: target != null),
          const SizedBox(height: 10),
        ],
      );
    }

    final hasChannels = Platform.values.any((platform) {
      if (!_channelEnabled(s, platform)) return false;
      if (platform == Platform.youtube && dualYoutube) {
        return _form.ytHorizontalUrl.text.trim().isNotEmpty &&
            _form.ytVerticalUrl.text.trim().isNotEmpty &&
            (_dualYoutubeUrlsAreValid || _channelConfigured(s, platform));
      }
      final text = _channelField(platform).text.trim();
      return text.isNotEmpty &&
          (_channelConfigured(s, platform) ||
              _channelTarget(platform, text) != null);
    });

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        UiCard(
          wrapHeader: _searchHeader('connections'),
          title: l.connections,
          icon: Icons.sensors_rounded,
          children: [
            if (!hasInput) Text(l.channelEmptyHelp, style: settingsHintStyle),
            ValueListenableBuilder<bool>(
              valueListenable: widget.channelSaveFailed,
              builder: (_, failed, __) => failed
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Semantics(
                          liveRegion: true,
                          child: settingsStatus(
                              l.liveSaveFailed, settingsErrorColor),
                        ),
                        OutlinedButton(
                          onPressed: () =>
                              _saveChannelSettings(ref.read(settingsProvider)),
                          style: secondarySettingsStyle(),
                          child: Text(l.retry),
                        ),
                      ],
                    )
                  : const SizedBox.shrink(),
            ),
            if (!chatRequested && hasInput)
              Text(l.channelIsolatedStartHint, style: settingsHintStyle),
            if (!dualYoutube)
              singleChannel(Platform.youtube, l.youtubeInputLabel,
                  l.youtubeInputHint, _form.ytFocus),
            singleChannel(Platform.twitch, l.twitchChannel, l.channelNameHint,
                _form.twitchFocus),
            singleChannel(Platform.kick, l.kickSlug, l.channelIdentifierHint,
                _form.kickFocus),
            if (!chatRequested ||
                sessionPhase == ChatSessionPhase.failed ||
                sessionPhase == ChatSessionPhase.ended) ...[
              ElevatedButton(
                onPressed:
                    hasChannels ? () => _startChat(retry: chatRequested) : null,
                style: primarySettingsStyle(),
                child: Text(chatRequested ? l.retry : l.startChat),
              ),
              if (!hasChannels && hasInput)
                Text(l.settingsStartChatHelp, style: settingsHintStyle),
            ],
            if (chatRequested)
              OutlinedButton(
                onPressed: () =>
                    ref.read(chatConnectionProvider.notifier).state = false,
                style: secondarySettingsStyle(destructive: true),
                child: Text(l.stop),
              ),
            _switchRow(
              l.connectChatOnLaunch,
              s.connectChatOnLaunch,
              (v) => _saveChannelSettings(s.copyWith(connectChatOnLaunch: v)),
            ),
            _searchSection(
              'sessionSummary',
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  key: const Key('session-summary-button'),
                  onPressed: () => showSessionSummaryDialog(context, ref),
                  icon: const Icon(Icons.insights_rounded, size: 16),
                  label: Text(l.sessionSummary),
                ),
              ),
            ),
            const SizedBox(height: 14),
            const Divider(height: 1, color: Color(0xFF2A2A2A)),
            const SizedBox(height: 14),
            _youtubeDualModeRow(
              l: l,
              enabled: dualYoutube,
              onChanged: (enabled) => _saveChannelSettings(
                s.copyWith(youtubeDualStreamEnabled: enabled),
              ),
            ),
            if (dualYoutube) ...[
              const SizedBox(height: 12),
              _youtubeStreamField(
                label: l.youtubeHorizontalUrl,
                orientation: YoutubeStreamOrientation.horizontal,
                controller: _form.ytHorizontalUrl,
                focusNode: _form.ytHorizontalFocus,
                errorText: _youtubeStreamUrlError(
                  l,
                  _form.ytHorizontalUrl.text,
                ),
              ),
              if (chatRequested && _channelConfigured(s, Platform.youtube))
                streamStatus('youtubeHorizontal', l.youtubeHorizontal),
              const SizedBox(height: 10),
              _youtubeStreamField(
                label: l.youtubeVerticalUrl,
                orientation: YoutubeStreamOrientation.vertical,
                controller: _form.ytVerticalUrl,
                focusNode: _form.ytVerticalFocus,
                errorText: _youtubeStreamUrlError(
                  l,
                  _form.ytVerticalUrl.text,
                  otherUrl: _form.ytHorizontalUrl.text,
                ),
              ),
              if (chatRequested && _channelConfigured(s, Platform.youtube))
                streamStatus('youtubeVertical', l.youtubeVertical),
              action(Platform.youtube, valid: _dualYoutubeUrlsAreValid),
              const SizedBox(height: 8),
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'YouTube',
                      style: settingsBodyStyle,
                    ),
                  ),
                  Switch(
                    value: s.youtubeEnabled,
                    onChanged: s.youtubeEnabled || _dualYoutubeUrlsAreValid
                        ? (value) => _saveChannelSettings(
                              s.copyWith(youtubeEnabled: value),
                            )
                        : null,
                    activeThumbColor: settingsAccentColor,
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                ],
              ),
              if (!s.youtubeEnabled && !_dualYoutubeUrlsAreValid)
                Text(l.settingsDualYoutubeHelp, style: settingsHintStyle),
            ],
            if (hasConfiguredYoutubeChat(s) &&
                (chatRequested ||
                    youtubeMetadata.hasError ||
                    youtubeMetadata.valueOrNull?.hasData == true)) ...[
              const SizedBox(height: 12),
              YoutubeLiveStats(
                dualStream: dualYoutube,
                summary: youtubeMetadata.valueOrNull ??
                    const YoutubeLiveMetadataSummary(),
                loading: youtubeMetadata.isLoading,
                failed: youtubeMetadata.hasError,
              ),
            ],
          ],
        ),
        UiCard(
          wrapHeader: _searchHeader('filters'),
          title: l.filters,
          icon: Icons.filter_alt_outlined,
          description: l.filtersDescription,
          isCollapsible: true,
          initiallyExpanded:
              s.blockedUsers.isNotEmpty || s.blockedWords.isNotEmpty,
          children: [
            _label(l.blockedUsers),
            _field(
              _form.blockedUsers,
              l.blockedUsersHint,
              focusNode: _form.blockedUsersFocus,
              onChanged: (_) => _queueTextSettingsSave(),
              onSubmitted: (_) => _saveTextSettings(),
              onClear: () {
                _form.blockedUsers.clear();
                _mutate(() {});
                _queueTextSettingsSave();
              },
              minLines: 2,
              maxLines: 4,
            ),
            const SizedBox(height: 4),
            Text(
              l.blockedUsersHelp,
              style: settingsHintStyle,
            ),
            const SizedBox(height: 12),
            _label(l.blockedWordsOrPhrases),
            _field(
              _form.blockedWords,
              l.blockedWordsHint,
              focusNode: _form.blockedWordsFocus,
              onChanged: (_) => _queueTextSettingsSave(),
              onSubmitted: (_) => _saveTextSettings(),
              onClear: () {
                _form.blockedWords.clear();
                _mutate(() {});
                _queueTextSettingsSave();
              },
              minLines: 2,
              maxLines: 5,
            ),
            const SizedBox(height: 4),
            Text(
              l.blockedWordsHelp,
              style: settingsHintStyle,
            ),
          ],
        ),
        UiCard(
          key: const Key('highlights-card'),
          wrapHeader: _searchHeader('highlights'),
          title: l.highlights,
          icon: Icons.auto_awesome_outlined,
          description: l.highlightsDescription,
          isCollapsible: true,
          initiallyExpanded: false,
          children: [
            _switchTileWithSubtitle(
              l.highlightMentions,
              l.highlightMentionsDescription,
              s.highlightMentions,
              (v) => _saveSetting(s.copyWith(highlightMentions: v)),
            ),
            const SizedBox(height: 8),
            _label(l.highlightWords),
            _field(
              _form.highlightWords,
              l.highlightWordsHint,
              focusNode: _form.highlightWordsFocus,
              onChanged: (_) => _queueTextSettingsSave(),
              onSubmitted: (_) => _saveTextSettings(),
              onClear: () {
                _form.highlightWords.clear();
                _mutate(() {});
                _queueTextSettingsSave();
              },
              minLines: 2,
              maxLines: 4,
            ),
            const SizedBox(height: 4),
            Text(
              l.highlightWordsHelp,
              style: settingsHintStyle,
            ),
            const SizedBox(height: 8),
            _switchTileWithSubtitle(
              l.highlightFirstMessages,
              l.highlightFirstMessagesDescription,
              s.highlightFirstMessages,
              (v) => _saveSetting(s.copyWith(highlightFirstMessages: v)),
            ),
            const SizedBox(height: 8),
            _buildHighlightSounds(l, s),
          ],
        ),
        UiCard(
          wrapHeader: _searchHeader('eventBanners'),
          title: l.eventBanners,
          icon: Icons.campaign_outlined,
          description: l.eventBannersDescription,
          isCollapsible: true,
          initiallyExpanded: false,
          children: [
            StyledSliderRow(
              label: l.eventBannerDuration,
              value: s.providerEventBannerSeconds.toDouble(),
              min: 1,
              max: 20,
              divisions: 19,
              unit: 's',
              onChanged: (value) => _saveSetting(
                s.copyWith(providerEventBannerSeconds: value.round()),
              ),
            ),
            const SizedBox(height: 6),
            for (final kind in ChatProviderEventKind.values)
              SwitchListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                visualDensity: VisualDensity.compact,
                title: Text(
                  _providerEventLabel(l, kind),
                  style: settingsBodyStyle,
                ),
                value: s.providerEventBannerKinds.contains(kind.name),
                onChanged: (enabled) {
                  final kinds = [...s.providerEventBannerKinds];
                  if (enabled) {
                    if (!kinds.contains(kind.name)) kinds.add(kind.name);
                  } else {
                    kinds.remove(kind.name);
                  }
                  _saveSetting(s.copyWith(providerEventBannerKinds: kinds));
                },
                activeThumbColor: settingsAccentColor,
              ),
          ],
        ),
      ],
    );
  }

  String _providerEventLabel(
    AppLocalizations l,
    ChatProviderEventKind kind,
  ) =>
      switch (kind) {
        ChatProviderEventKind.raid => l.chatEventRaid,
        ChatProviderEventKind.unraid => l.chatEventUnraid,
        ChatProviderEventKind.pinnedMessage => l.chatEventPinnedMessage,
        ChatProviderEventKind.unpinnedMessage => l.chatEventUnpinnedMessage,
        ChatProviderEventKind.poll => l.chatEventPoll,
        ChatProviderEventKind.reward => l.chatEventReward,
        ChatProviderEventKind.support => l.chatEventSupport,
        ChatProviderEventKind.host => l.chatEventHost,
        ChatProviderEventKind.goal => l.chatEventGoal,
        ChatProviderEventKind.notice => l.chatEventNotice,
        ChatProviderEventKind.modiversary => l.chatEventModiversary,
        ChatProviderEventKind.viewerMilestone => l.chatEventViewerMilestone,
        ChatProviderEventKind.watchStreak => l.chatEventWatchStreak,
        ChatProviderEventKind.sharedChat => l.chatEventSharedChat,
        ChatProviderEventKind.roomState => l.chatEventRoomState,
        ChatProviderEventKind.streamOnline => l.chatEventStreamOnline,
        ChatProviderEventKind.streamOffline => l.chatEventStreamOffline,
        ChatProviderEventKind.unknown => l.chatEventUnknown,
      };
}
