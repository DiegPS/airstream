part of 'package:airstream/ui/chat_screen.dart';

final _urlOnlyVoiceSample = RegExp(
  r'^(?:(?:https?://|www\.)\S+(?:\s+|$))+$',
  caseSensitive: false,
);

extension _AudioSettingsTabBuilder on _SettingsSidebarState {
  Widget _buildWhatToRead(
    AppLocalizations l,
    SettingsModel s,
  ) {
    final roles = {
      TtsRole.everyone: l.ttsRoleEveryone,
      TtsRole.member: l.member,
      TtsRole.moderator: l.ttsRoleModerator,
      TtsRole.vip: l.ttsRoleVip,
      TtsRole.owner: l.ttsRoleOwner,
    };
    const platforms = {
      Platform.youtube: 'YouTube',
      Platform.twitch: 'Twitch',
      Platform.kick: 'Kick',
    };
    final readsChat = s.ttsPlatforms.isNotEmpty &&
        s.ttsRoles.any((role) =>
            role != TtsRole.vip ||
            s.ttsPlatforms.contains(Platform.twitch) ||
            s.ttsPlatforms.contains(Platform.kick));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l.ttsWhatToRead, style: settingsItemTitleStyle),
        const SizedBox(height: 8),
        _label(l.ttsReaderRoles),
        Text(l.ttsRolesHelp, style: settingsHintStyle),
        Wrap(
          spacing: 6,
          children: [
            for (final role in roles.entries)
              FilterChip(
                key: Key('tts-role-${role.key.name}'),
                label: Text(role.value),
                selected: s.ttsRoles.contains(role.key),
                onSelected: (selected) => saveLiveSettings(
                  context,
                  ref.read(settingsProvider.notifier).updateLatest((current) {
                    final next = {...current.ttsRoles};
                    selected ? next.add(role.key) : next.remove(role.key);
                    return current.copyWith(ttsRoles: next);
                  }),
                ),
              ),
          ],
        ),
        const SizedBox(height: 6),
        _label(l.ttsReaderPlatforms),
        Text(l.ttsPlatformsHelp, style: settingsHintStyle),
        Wrap(
          spacing: 6,
          children: [
            for (final platform in platforms.entries)
              FilterChip(
                key: Key('tts-platform-${platform.key.name}'),
                label: Text(platform.value),
                selected: s.ttsPlatforms.contains(platform.key),
                onSelected: (selected) {
                  final next = {...s.ttsPlatforms};
                  selected ? next.add(platform.key) : next.remove(platform.key);
                  _saveSetting(s.copyWith(ttsPlatforms: next));
                },
              ),
          ],
        ),
        _switchRow(l.ttsAlwaysReadSupport, s.ttsAlwaysReadSupport,
            (v) => _saveSetting(s.copyWith(ttsAlwaysReadSupport: v)),
            help: l.ttsSupportHelp),
        if (!readsChat)
          Semantics(
            liveRegion: true,
            child: settingsStatus(
              s.ttsAlwaysReadSupport ? l.ttsOnlySupport : l.ttsReadsNoChat,
              settingsWarningColor,
            ),
          ),
        KeyedSubtree(
          key: const Key('tts-links'),
          child: _dropdownRow(
            l.ttsLinks,
            s.ttsLinks.name,
            TtsLinks.values.map((link) => link.name).toList(),
            (v) =>
                _saveSetting(s.copyWith(ttsLinks: TtsLinks.values.byName(v))),
            stacked: true,
            optionLabel: (v) => switch (TtsLinks.values.byName(v)) {
              TtsLinks.read => l.ttsLinksRead,
              TtsLinks.sayLink => l.ttsLinksSay,
              TtsLinks.skip => l.ttsLinksSkip,
            },
          ),
        ),
        Text(l.ttsLinksHelp, style: settingsHintStyle),
        _switchRow(l.ttsSkipEmoteOnly, s.ttsSkipEmoteOnly,
            (v) => _saveSetting(s.copyWith(ttsSkipEmoteOnly: v)),
            help: l.ttsEmotesHelp),
        Text(l.ttsBlockedWordsHelp, style: settingsHintStyle),
      ],
    );
  }

  Widget _buildAudioOutput(AppLocalizations l, SettingsModel s) {
    var devices = const <AudioOutputDevice>[];
    if (io.Platform.isWindows) {
      try {
        devices = WaveOutPlayer.devices();
      } catch (_) {}
    }
    final byName = {for (final device in devices) device.fullName: device};
    var selected = s.audioOutputDevice;
    // A name saved before full names were read matches its short form.
    for (final device in devices) {
      if (device.shortName == selected) selected = device.fullName;
    }
    final missing = selected.isNotEmpty && !byName.containsKey(selected);
    final options = ['', if (missing) selected, ...byName.keys];
    String title(String value) => value.isEmpty
        ? l.audioOutputDefault
        : byName[value]?.name ?? l.audioOutputMissing(value);
    return UiCard(
      wrapHeader: _searchHeader('audio-output'),
      title: l.audioOutputTitle,
      icon: Icons.speaker_rounded,
      description: l.audioOutputDescription,
      children: [
        _label(l.audioOutputDevice),
        Semantics(
          label: l.audioOutputDevice,
          child: settingsDropdown<String>(
            key: const Key('audio-output-device'),
            value: selected,
            menuMaxHeight: 420,
            selectedItemBuilder: (_) => [
              for (final option in options)
                Text(title(option),
                    maxLines: 1, overflow: TextOverflow.ellipsis),
            ],
            items: [
              for (final option in options)
                DropdownMenuItem(
                  value: option,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title(option),
                          maxLines: 1, overflow: TextOverflow.ellipsis),
                      if ((byName[option]?.detail ?? '').isNotEmpty)
                        Text(byName[option]!.detail,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: settingsHintStyle),
                    ],
                  ),
                ),
            ],
            onChanged: (v) {
              if (v != null) _saveSetting(s.copyWith(audioOutputDevice: v));
            },
          ),
        ),
        const SizedBox(height: 6),
        if (missing)
          settingsStatus(l.audioOutputMissingHelp, settingsWarningColor),
        Text(l.audioOutputFormatsHelp, style: settingsHintStyle),
      ],
    );
  }

  Widget _audioSilenceBar(AppLocalizations l) =>
      Consumer(builder: (context, ref, _) {
        if (ref.watch(ttsBusyProvider).valueOrNull != true) {
          return const SizedBox.shrink();
        }
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
          child: SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              key: const Key('audio-silence'),
              style: secondarySettingsStyle(destructive: true),
              icon: const Icon(Icons.stop_rounded, size: 16),
              label: Text(l.audioSilenceNow),
              onPressed: widget.onSilenceTts,
            ),
          ),
        );
      });

  Widget _buildAudioTab(
    WidgetRef ref,
    BuildContext context,
    AppLocalizations l,
    SettingsModel s,
    SettingsNotifier notifier,
    AppController appController,
    AsyncValue<TtsLoadState> ttsLoad,
    bool ttsBusy,
    LiveCaptionsState captionsState,
    String captionsCopyUrl,
    bool overlayReady,
  ) {
    final model = TtsModelCatalog.byId(s.ttsModelId);
    final currentLoad = ttsLoad.valueOrNull;
    final ttsLoadState = currentLoad?.modelId == model.id
        ? currentLoad!
        : TtsLoadState(
            modelId: model.id,
            phase:
                ttsLoad.hasError ? TtsLoadPhase.error : TtsLoadPhase.checking,
          );
    final canPreview = ttsLoadState.isReady && !ttsBusy;
    void preview() {
      final draft = _form.ttsTest.text.trim();
      final sample = draft.isEmpty ? l.ttsDefaultTestText : draft;
      final latest = ref.read(settingsProvider);
      final load = ref.read(ttsLoadStateProvider).valueOrNull;
      if (!latest.ttsEnabled ||
          load?.isReady != true ||
          load?.modelId != model.id ||
          latest.ttsModelId != s.ttsModelId) {
        return;
      }
      if (model.needsReferenceText &&
          latest.ttsReferenceAudioPath.isNotEmpty &&
          latest.ttsReferenceText.trim().isEmpty) {
        showLiveMessage(context, l.ttsNeedsTranscript);
      } else if (_urlOnlyVoiceSample.hasMatch(sample)) {
        showLiveMessage(context, l.ttsInvalidSample);
      } else if (!appController.testTts(sample)) {
        showLiveMessage(context, l.ttsPreviewBusy);
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildAudioOutput(l, s),
        UiCard(
          wrapHeader: _searchHeader('voice'),
          title: l.ttsCardTitle,
          icon: Icons.record_voice_over_rounded,
          description: l.ttsDescription,
          trailing: _settingsSwitch(l.ttsCardTitle, s.ttsEnabled,
              (v) => _saveSetting(s.copyWith(ttsEnabled: v))),
          children: [
            if (s.ttsEnabled) ...[
              _ttsStatusCard(
                l,
                ttsLoadState,
                onDownload: () async {
                  try {
                    await appController.downloadTtsModel();
                  } catch (_) {
                    if (context.mounted) {
                      showLiveMessage(context, l.ttsStatusErrorDescription);
                    }
                  }
                },
              ),
              const SizedBox(height: 8),
              ElevatedButton.icon(
                onPressed: canPreview ? preview : null,
                icon: const Icon(Icons.volume_up_rounded, size: 16),
                label: Text(l.testTts),
                style: primarySettingsStyle(),
              ),
              if (ttsBusy) Text(l.ttsPreviewBusy, style: settingsHintStyle),
              const SizedBox(height: 8),
              _label(l.testText),
              _field(_form.ttsTest, l.ttsTestTextHint,
                  onSubmitted: canPreview ? (_) => preview() : null),
              const SizedBox(height: 8),
              Builder(builder: (context) {
                final engineId =
                    model.family == TtsModelFamily.vits ? 'piper' : model.id;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _dropdownRow(
                      l.ttsSelectedModel,
                      engineId,
                      const [
                        'supertonic-3-hybrid',
                        'piper',
                        'kitten-nano-en-v0-8-int8',
                        'kokoro-en-v0-19-int8',
                        'matcha-ljspeech-en',
                        'pocket-tts-int8',
                        'zipvoice-distill-int8-zh-en',
                      ],
                      (id) {
                        final next = id == 'piper'
                            ? (s.ttsLanguage == 'es-ES'
                                ? TtsModelCatalog.piperSpain
                                : TtsModelCatalog.piperMexico)
                            : TtsModelCatalog.byId(id);
                        _saveSetting(s.copyWith(
                          ttsModelId: next.id,
                          ttsVoice: next.voices.first.id,
                          ttsLanguage: next.languages.first.code,
                          ttsSteps: next.defaultSteps,
                        ));
                      },
                      optionLabel: _ttsEngineName,
                      stacked: true,
                    ),
                    Padding(
                      padding: const EdgeInsets.only(top: 2, bottom: 6),
                      child: Text(
                        _ttsModelDescription(l, model.id),
                        style: settingsHintStyle,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Text(
                        l.ttsModelStorageDetails(
                          _formatByteSize(model.downloadBytes),
                          _formatByteSize(model.installedBytes),
                        ),
                        style: settingsHintStyle,
                      ),
                    ),
                    if (model.licenseNotice != null)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Text(
                          model.licenseNotice!,
                          style: const TextStyle(
                            color: settingsWarningColor,
                            fontSize: 10,
                          ),
                        ),
                      ),
                  ],
                );
              }),
              if (ttsLoadState.isReady) ...[
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    onPressed: () => _removeSelectedTtsModel(
                      context: context,
                      l: l,
                      settings: s,
                      notifier: notifier,
                      currentSettings: () => ref.read(settingsProvider),
                      appController: appController,
                    ),
                    icon: const Icon(Icons.delete_outline_rounded, size: 14),
                    label: Text(l.removeTtsModel),
                    style: destructiveSettingsTextStyle,
                  ),
                ),
                const SizedBox(height: 4),
              ],
              Builder(builder: (context) {
                final voice = model.voice(s.ttsVoice).id;
                final languageOptions = model.family == TtsModelFamily.vits
                    ? const ['es-MX', 'es-ES']
                    : model.languages.map((item) => item.code).toList();
                final language = model.family == TtsModelFamily.vits
                    ? (model.id == TtsModelCatalog.piperSpain.id
                        ? 'es-ES'
                        : 'es-MX')
                    : (model.supportsLanguage(s.ttsLanguage)
                        ? s.ttsLanguage
                        : model.languages.first.code);

                return Column(
                  children: [
                    _dropdownRow(
                      l.voice,
                      voice,
                      model.voices.map((v) => v.id).toList(),
                      (v) => _saveSetting(s.copyWith(ttsVoice: v)),
                      optionLabel: (id) => _ttsVoiceLabel(l, model, id),
                      stacked: true,
                    ),
                    _dropdownRow(
                      l.language,
                      language,
                      languageOptions,
                      (value) {
                        if (model.family != TtsModelFamily.vits) {
                          _saveSetting(s.copyWith(ttsLanguage: value));
                          return;
                        }
                        final next = value == 'es-ES'
                            ? TtsModelCatalog.piperSpain
                            : TtsModelCatalog.piperMexico;
                        _saveSetting(s.copyWith(
                          ttsModelId: next.id,
                          ttsVoice: next.voices.first.id,
                          ttsLanguage: value,
                          ttsSteps: next.defaultSteps,
                        ));
                      },
                      optionLabel: (id) => _ttsLanguageLabel(l, id),
                      stacked: true,
                    ),
                    if (model.referenceMode != TtsReferenceMode.none) ...[
                      const SizedBox(height: 8),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          s.ttsReferenceAudioPath.isEmpty
                              ? l.usingBundledVoice(
                                  _ttsVoiceLabel(l, model, voice))
                              : p.basename(s.ttsReferenceAudioPath),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: settingsHintStyle,
                        ),
                      ),
                      Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          TextButton.icon(
                            onPressed: () async {
                              try {
                                final selected = await openFile(
                                  acceptedTypeGroups: const [
                                    XTypeGroup(
                                        label: 'WAV', extensions: ['wav']),
                                  ],
                                );
                                if (selected == null || !context.mounted) {
                                  return;
                                }
                                final limit =
                                    const TemplateArchiveLimits().file;
                                final length = await selected.length();
                                if (length == 0) {
                                  if (context.mounted) {
                                    showLiveMessage(
                                        context, l.voiceReferenceUnreadable);
                                  }
                                  return;
                                }
                                if (length > limit) {
                                  if (context.mounted) {
                                    showLiveMessage(
                                        context,
                                        l.voiceReferenceTooLarge(
                                            limit ~/ (1024 * 1024)));
                                  }
                                  return;
                                }
                                if (!context.mounted) return;
                                await saveLiveSettings(
                                    context,
                                    notifier.updateLatest(
                                      (latest) => latest.copyWith(
                                          ttsReferenceAudioPath: selected.path),
                                    ));
                              } catch (_) {
                                if (context.mounted) {
                                  showLiveMessage(
                                      context, l.voiceReferenceUnreadable);
                                }
                              }
                            },
                            icon:
                                const Icon(Icons.audio_file_rounded, size: 15),
                            label: Text(l.chooseWav),
                          ),
                          if (s.ttsReferenceAudioPath.isNotEmpty)
                            IconButton(
                              tooltip: l.useBundledSample,
                              onPressed: () => _saveSetting(s.copyWith(
                                ttsReferenceAudioPath: '',
                                ttsReferenceText: '',
                              )),
                              icon: const Icon(Icons.close_rounded, size: 16),
                            ),
                        ],
                      ),
                      if (model.needsReferenceText &&
                          s.ttsReferenceAudioPath.isNotEmpty) ...[
                        const SizedBox(height: 6),
                        _label(l.referenceTranscript),
                        _field(
                          _form.ttsReferenceText,
                          l.referenceTranscriptHint,
                          focusNode: _form.ttsReferenceTextFocus,
                          onChanged: (_) => _queueTextSettingsSave(),
                          onSubmitted: (_) => _saveTextSettings(),
                        ),
                      ],
                    ],
                    if (model.family == TtsModelFamily.supertonic ||
                        model.family == TtsModelFamily.zipvoice ||
                        model.family == TtsModelFamily.pocket)
                      _dropdownRow(
                        l.quality,
                        const [3, 4, 5, 6, 8, 12].contains(s.ttsSteps)
                            ? s.ttsSteps.toString()
                            : model.defaultSteps.toString(),
                        const ['3', '4', '5', '6', '8', '12'],
                        (v) => _saveSetting(s.copyWith(ttsSteps: int.parse(v))),
                        optionLabel: (v) => l.ttsInferenceSteps(int.parse(v)),
                        stacked: true,
                      ),
                    StyledSliderRow(
                      label: l.speed,
                      wrapLabel: true,
                      value: s.ttsSpeed,
                      min: 0.6,
                      max: 1.6,
                      divisions: 20,
                      formatValue: (value) =>
                          '${NumberFormat('0.00', l.localeName).format(value)}×',
                      onChanged: (v) => _saveSetting(
                          s.copyWith(ttsSpeed: (v * 100).round() / 100)),
                    ),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton(
                        onPressed: s.ttsSpeed == const SettingsModel().ttsSpeed
                            ? null
                            : () => _saveSetting(s.copyWith(
                                ttsSpeed: const SettingsModel().ttsSpeed)),
                        child: Text(l.ttsResetSpeed),
                      ),
                    ),
                  ],
                );
              }),
              const SizedBox(height: 12),
              _buildWhatToRead(l, s),
              const SizedBox(height: 8),
              StyledSliderRow(
                label: l.ttsUserCooldown,
                wrapLabel: true,
                value: s.ttsUserCooldownSeconds.toDouble(),
                min: 0,
                max: 60,
                divisions: 12,
                unit: 's',
                onChanged: (v) => _saveSetting(
                  s.copyWith(ttsUserCooldownSeconds: v.round()),
                ),
              ),
              Text(
                l.ttsUserCooldownHelp,
                style: settingsHintStyle,
              ),
              const SizedBox(height: 8),
              StyledSliderRow(
                label: l.ttsMaxCharacters,
                wrapLabel: true,
                value: s.ttsMaxCharacters.toDouble(),
                min: 40,
                max: ttsMaxCharactersLimit.toDouble(),
                divisions: 22,
                onChanged: (v) => _saveSetting(
                  s.copyWith(ttsMaxCharacters: v.round()),
                ),
              ),
              const SizedBox(height: 8),
              Text(l.ttsMaxCharactersHelp, style: settingsHintStyle),
              _label(l.ttsIgnoredUsers),
              _field(
                _form.ttsIgnoredUsers,
                l.ttsIgnoredUsersHint,
                focusNode: _form.ttsIgnoredUsersFocus,
                onChanged: (_) => _queueTextSettingsSave(),
                onSubmitted: (_) => _saveTextSettings(),
                onClear: () {
                  _form.ttsIgnoredUsers.clear();
                  _mutate(() {});
                  _queueTextSettingsSave();
                },
                minLines: 2,
                maxLines: 4,
              ),
              const SizedBox(height: 8),
              _switchRow(
                l.commandMode,
                s.ttsCommandMode,
                (v) => _saveSetting(s.copyWith(ttsCommandMode: v)),
                help: l.ttsCommandModeHelp,
              ),
              if (s.ttsCommandMode) ...[
                const SizedBox(height: 8),
                _label(l.commandPrefix),
                _field(
                  _form.ttsPrefix,
                  l.commandPrefixHint,
                  focusNode: _form.ttsPrefixFocus,
                  onChanged: (_) => _queueTextSettingsSave(),
                  onSubmitted: (_) => _saveTextSettings(),
                ),
                _switchRow(
                  l.ignoreCommandCase,
                  s.ttsCommandIgnoreCase,
                  (v) => _saveSetting(s.copyWith(ttsCommandIgnoreCase: v)),
                ),
              ],
              const SizedBox(height: 8),
              _label(l.separatorText),
              _field(
                _form.ttsSeparator,
                l.separatorTextHint,
                focusNode: _form.ttsSeparatorFocus,
                onChanged: (_) => _queueTextSettingsSave(),
                onSubmitted: (_) => _saveTextSettings(),
              ),
            ] else ...[
              Text(
                l.ttsDisabledHelp,
                style: settingsHintStyle,
              ),
            ],
          ],
        ),
        UiCard(
          wrapHeader: _searchHeader('captions'),
          title: l.localCaptions,
          icon: Icons.subtitles_rounded,
          description: l.captionsDescription,
          trailing: _settingsSwitch(
            l.localCaptions,
            s.liveCaptionsEnabled,
            (v) => _saveSetting(
              s.copyWith(liveCaptionsEnabled: v),
            ),
          ),
          children: [
            if (s.liveCaptionsEnabled) ...[
              _buildCaptionStatus(context, l, captionsState, appController),
              const SizedBox(height: 8),
              Builder(builder: (context) {
                final model = SpeechModelCatalog.byId(s.liveCaptionsModelId);
                final source =
                    model.supportsLanguage(s.liveCaptionsSourceLanguage)
                        ? s.liveCaptionsSourceLanguage
                        : 'es';
                final targets = model.targetsFor(source);

                return Column(
                  children: [
                    _dropdownRow(
                      l.spokenLanguage,
                      source,
                      model.languages.map((item) => item.code).toList(),
                      (value) => _saveSetting(s.copyWith(
                        liveCaptionsSourceLanguage: value,
                        liveCaptionsTargetLanguage: value,
                      )),
                      optionLabel: (value) => _languageLabel(l, value),
                      stacked: true,
                    ),
                    _dropdownRow(
                      l.captionOutput,
                      model.supportsDirection(
                              source, s.liveCaptionsTargetLanguage)
                          ? s.liveCaptionsTargetLanguage
                          : source,
                      targets.map((item) => item.code).toList(),
                      (value) => _saveSetting(s.copyWith(
                        liveCaptionsTargetLanguage: value,
                      )),
                      optionLabel: (value) => _languageLabel(l, value),
                      stacked: true,
                    ),
                  ],
                );
              }),
              _switchRow(
                l.sendCaptionsToObs,
                s.liveCaptionsOverlayEnabled,
                (value) => _saveSetting(
                  s.copyWith(liveCaptionsOverlayEnabled: value),
                ),
              ),
              _switchRow(
                l.noiseReduction,
                s.liveCaptionsDenoiseEnabled,
                (value) => _saveSetting(
                  s.copyWith(liveCaptionsDenoiseEnabled: value),
                ),
              ),
              _switchRow(
                l.voiceCommandsObs,
                s.voiceCommandsEnabled,
                (value) => _saveSetting(
                  s.copyWith(voiceCommandsEnabled: value),
                ),
              ),
              if (s.voiceCommandsEnabled) ...[
                const SizedBox(height: 6),
                _label(l.wakeWord),
                _field(
                  _form.voiceWakeWord,
                  'airstream',
                  focusNode: _form.voiceWakeWordFocus,
                  onChanged: (_) => _queueTextSettingsSave(),
                  onSubmitted: (_) => _saveTextSettings(),
                ),
                const SizedBox(height: 4),
                Text(
                  l.voiceCommandsExamples,
                  style: settingsHintStyle,
                ),
                if (s.liveCaptionsSourceLanguage !=
                    s.liveCaptionsTargetLanguage) ...[
                  const SizedBox(height: 4),
                  Text(
                    l.voiceCommandsTranslationNote,
                    key: const Key('voice-commands-translation-note'),
                    style: const TextStyle(
                      color: settingsWarningColor,
                      fontSize: 10,
                    ),
                  ),
                ],
              ],
              if (s.liveCaptionsOverlayEnabled && overlayReady) ...[
                const SizedBox(height: 8),
                _overlayUrlCard(
                  l: l,
                  title: l.obsCaptions,
                  overlayUrl: captionsCopyUrl,
                  description: l.obsCaptionsDescription,
                  onCopy: () => copyLiveText(context, captionsCopyUrl,
                      success: l.liveCopied),
                ),
              ],
            ],
          ],
        ),
      ],
    );
  }

  Widget _buildCaptionStatus(
    BuildContext context,
    AppLocalizations l,
    LiveCaptionsState state,
    AppController appController,
  ) {
    final phase = state.phase;
    final color = switch (phase) {
      LiveCaptionsPhase.error => settingsErrorColor,
      LiveCaptionsPhase.listening ||
      LiveCaptionsPhase.transcribing =>
        settingsSuccessColor,
      _ => settingsWarningColor,
    };
    final needsModel = phase == LiveCaptionsPhase.missingModel;
    final failed = phase == LiveCaptionsPhase.error;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          liveRegion: true,
          child: settingsStatus(_captionStatusDescription(l, phase), color),
        ),
        if (failed) Text(l.captionRecoveryHelp, style: settingsHintStyle),
        if (state.caption.isNotEmpty)
          Text(state.caption, style: settingsItemTitleStyle),
        if ((phase == LiveCaptionsPhase.downloading ||
                phase == LiveCaptionsPhase.loading) &&
            state.progress != null)
          LinearProgressIndicator(value: state.progress, color: color),
        if (needsModel || failed) ...[
          const SizedBox(height: 6),
          OutlinedButton.icon(
            onPressed: () async {
              try {
                await appController.downloadLiveCaptionsModel();
              } catch (_) {
                if (context.mounted) {
                  showLiveMessage(context, l.captionStatusError);
                }
              }
            },
            icon: Icon(failed ? Icons.refresh_rounded : Icons.download_rounded,
                size: 16),
            label: Text(failed
                ? l.retry
                : '${l.downloadCaptionModel} (${_formatByteSize(SpeechModelCatalog.canary.package.downloadBytes)})'),
            style: secondarySettingsStyle(),
          ),
        ],
      ],
    );
  }
}
