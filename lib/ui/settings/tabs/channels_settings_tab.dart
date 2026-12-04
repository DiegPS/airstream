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
          if (event is KeyDownEvent) _saveTextSettings(onlyChannel: controller);
          return KeyEventResult.handled;
        },
        child: Semantics(
          label: label,
          child: _field(
            controller,
            hint,
            focusNode: focus,
            errorText: error,
            onChanged: (_) => _mutate(() {}),
            onSubmitted: (_) => _saveTextSettings(onlyChannel: controller),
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

  String _savedChannel(SettingsModel s, Platform platform) =>
      switch (platform) {
        Platform.youtube => _SettingsSidebarState._youtubeInputValue(s),
        Platform.twitch => s.twitchChannel,
        Platform.kick => s.kickSlug,
      };

  bool _hasValidChannel(SettingsModel s, Platform platform) =>
      platform == Platform.youtube && s.youtubeDualStreamEnabled
          ? SettingsInputNormalizer.distinctYoutubeVideoUrls(
              s.youtubeHorizontalUrl, s.youtubeVerticalUrl)
          : _channelTarget(platform, _savedChannel(s, platform)) != null;

  bool _channelConfigured(SettingsModel s, Platform platform) =>
      _channelEnabled(s, platform) && _hasValidChannel(s, platform);

  void _setChannelIncluded(Platform platform, bool included) {
    final current = ref.read(settingsProvider);
    final dual =
        platform == Platform.youtube && current.youtubeDualStreamEnabled;
    unawaited(
        _saveTextSettings(onlyChannel: dual ? null : _channelField(platform)));
    final settings = ref.read(settingsProvider);
    if (_channelEnabled(settings, platform) == included ||
        (included && !_hasValidChannel(settings, platform))) {
      return;
    }
    unawaited(
        _saveChannelSettings(_enableChannel(settings, platform, included)));
  }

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
      status?.$1 == ServiceStatus.error || status?.$1 == ServiceStatus.ended;

  void _retryChannel(String id) {
    final statuses = ref.read(connectionStatusProvider).valueOrNull;
    if (!ref.read(chatConnectionProvider) ||
        _restartingChannels.containsKey(id) ||
        !_canRetryChannel(statuses?[id])) {
      return;
    }
    _showChannelRestarts([id]);
    ref.read(appControllerProvider).retryChatPlatform(id);
    _tabRevisions[0].value++;
  }

  void _setChatRequested(bool requested) {
    final connection = ref.read(chatConnectionProvider.notifier);
    if (connection.state == requested) return;
    if (requested) {
      unawaited(_saveTextSettings());
      final settings = ref.read(settingsProvider);
      if (!Platform.values
          .any((platform) => _channelConfigured(settings, platform))) {
        return;
      }
    }
    connection.state = requested;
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
    Map<String, (ServiceStatus, String?)> statuses,
    AsyncValue<YoutubeLiveMetadataSummary> youtubeMetadata,
  ) {
    final dualYoutube = s.youtubeDualStreamEnabled;
    final singlePlatforms = [
      for (final platform in Platform.values)
        if (platform != Platform.youtube || !dualYoutube) platform,
    ];
    final hasInput = singlePlatforms.any(
          (platform) => _channelField(platform).text.trim().isNotEmpty,
        ) ||
        (dualYoutube &&
            (_form.ytHorizontalUrl.text.trim().isNotEmpty ||
                _form.ytVerticalUrl.text.trim().isNotEmpty));

    (ServiceStatus, String?) platformStatus(String id) =>
        _restartingChannels.containsKey(id)
            ? (ServiceStatus.connecting, null)
            : statuses[id] ?? (ServiceStatus.connecting, null);

    Widget platformStatusRow(String id, String label) {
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
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(liveRegion: true, child: settingsStatus(message, color)),
          if (_canRetryChannel((phase, detail)))
            OutlinedButton(
              key: Key('channel-retry-$id'),
              onPressed: () => _retryChannel(id),
              style: secondarySettingsStyle(),
              child: Semantics(
                  label: l.retryPlatform(label),
                  excludeSemantics: true,
                  child: Text(l.retry)),
            ),
        ],
      );
    }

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
      final included = _channelConfigured(s, platform);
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
                    value: included,
                    onChanged: target != null || _hasValidChannel(s, platform)
                        ? (value) => _setChannelIncluded(platform, value)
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
                overflow: TextOverflow.ellipsis),
          if (chatRequested && included)
            platformStatusRow(platform.name, brand),
          const SizedBox(height: 10),
        ],
      );
    }

    final hasChannels = Platform.values.any(
          (platform) => _channelConfigured(s, platform),
        ) ||
        singlePlatforms.any((platform) {
          final target = _channelTarget(platform, _channelField(platform).text);
          return target != null && target.value != _savedChannel(s, platform);
        }) ||
        (dualYoutube &&
            _dualYoutubeUrlsAreValid &&
            (_form.ytHorizontalUrl.text.trim() != s.youtubeHorizontalUrl ||
                _form.ytVerticalUrl.text.trim() != s.youtubeVerticalUrl));
    final hasValidChannel =
        Platform.values.any((platform) => _hasValidChannel(s, platform));
    final dualModeRow = _youtubeDualModeRow(
      l: l,
      enabled: dualYoutube,
      onChanged: (enabled) => _saveChannelSettings(
        ref.read(settingsProvider).copyWith(youtubeDualStreamEnabled: enabled),
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        UiCard(
          wrapHeader: _searchHeader('connections'),
          title: l.connections,
          icon: Icons.sensors_rounded,
          children: [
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
            if (!dualYoutube)
              singleChannel(Platform.youtube, l.youtubeInputLabel,
                  l.youtubeInputHint, _form.ytFocus),
            singleChannel(Platform.twitch, l.twitchChannel, l.channelNameHint,
                _form.twitchFocus),
            singleChannel(Platform.kick, l.kickSlug, l.channelIdentifierHint,
                _form.kickFocus),
            if (dualYoutube) ...[
              dualModeRow,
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
                platformStatusRow('youtubeHorizontal', l.youtubeHorizontal),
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
                platformStatusRow('youtubeVertical', l.youtubeVertical),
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
                    value: _channelConfigured(s, Platform.youtube),
                    onChanged: _hasValidChannel(s, Platform.youtube) ||
                            _dualYoutubeUrlsAreValid
                        ? (value) =>
                            _setChannelIncluded(Platform.youtube, value)
                        : null,
                    activeThumbColor: settingsAccentColor,
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                ],
              ),
              if (!s.youtubeEnabled && !_dualYoutubeUrlsAreValid)
                Text(l.settingsDualYoutubeHelp, style: settingsHintStyle),
            ],
            if (dualYoutube) const SizedBox(height: 12),
            ElevatedButton.icon(
              key: const Key('channels-chat-action'),
              onPressed: chatRequested || hasChannels
                  ? () => _setChatRequested(!chatRequested)
                  : null,
              style: primarySettingsStyle(destructive: chatRequested),
              icon: Icon(chatRequested
                  ? Icons.stop_circle_rounded
                  : Icons.play_arrow_rounded),
              label: Text(chatRequested ? l.stopChat : l.startChat),
            ),
            if (!chatRequested && !hasChannels)
              Text(
                !hasInput
                    ? l.channelEmptyHelp
                    : hasValidChannel
                        ? l.settingsStartChatHelp
                        : l.channelTargetRequired,
                style: settingsHintStyle,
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
            if (!dualYoutube) dualModeRow,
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
