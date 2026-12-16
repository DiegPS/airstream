// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get obsPageChatTitle => 'Airstream Overlay';

  @override
  String get obsPageAlertsTitle => 'Airstream Alerts';

  @override
  String get obsPageCaptionsTitle => 'Airstream Captions';

  @override
  String get obsPageTimerTitle => 'Airstream Timer';

  @override
  String get obsPagePollTitle => 'Airstream Poll';

  @override
  String get textAndNames => 'Text and names';

  @override
  String get chatFontFamily => 'Font family';

  @override
  String get chatFontWindows => 'Windows fonts';

  @override
  String get chatFontGoogle => 'Google Fonts for OBS';

  @override
  String get chatFontOther => 'Other installed font';

  @override
  String get chatFontInvalid =>
      'Enter 1–48 letters (A–Z), numbers, spaces or hyphens.';

  @override
  String get chatFontGoogleNote =>
      'Airstream uses the font if it’s installed. OBS pages download it.';

  @override
  String get nameColorMode => 'Name colors';

  @override
  String get nameColorPlatform => 'Viewer’s color';

  @override
  String get nameColorPlatformThenGenerated => 'Viewer’s color or generated';

  @override
  String get nameColorGenerated => 'Generated for everyone';

  @override
  String get nameColorSingle => 'Single color';

  @override
  String get nameColorBrand => 'Platform brand color';

  @override
  String get nameRoleColors => 'Owner, moderator and VIP colors';

  @override
  String get nameReadability => 'Improve readability';

  @override
  String get nameColorHex => 'Hex color';

  @override
  String get nameColorUse => 'Use color';

  @override
  String get language => 'Language';

  @override
  String get english => 'English';

  @override
  String get spanish => 'Spanish';

  @override
  String get listeningForMessages =>
      'Chat connected. Waiting for the first message.';

  @override
  String get channelsSavedStartPrompt =>
      'Channels saved.\nPress Start to open chat.';

  @override
  String get noChannelsConfigured =>
      'No channels configured.\nConfigure channels in the sidebar.';

  @override
  String get start => 'Start';

  @override
  String get stop => 'Stop';

  @override
  String get hideSidebarTooltip => 'Hide sidebar (Ctrl+B)';

  @override
  String get showSidebarTooltip => 'Show sidebar (Ctrl+B)';

  @override
  String get dashboard => 'Dashboard';

  @override
  String get clear => 'Clear';

  @override
  String get connections => 'Connections';

  @override
  String get youtubeInputLabel => 'YouTube channel, video, or URL';

  @override
  String get youtubeDualMode => 'Horizontal + vertical';

  @override
  String get youtubeDualModeDescription =>
      'Connect to both YouTube streams at the same time.';

  @override
  String get youtubeHorizontalUrl => 'Horizontal stream URL';

  @override
  String get youtubeVerticalUrl => 'Vertical stream URL';

  @override
  String get youtubeStreamUrlHint => 'https://youtube.com/watch?v=...';

  @override
  String get youtubeInvalidStreamUrl =>
      'Enter the URL of a YouTube video or live stream.';

  @override
  String get youtubeDuplicateStreamUrl =>
      'Use a different URL for each stream.';

  @override
  String get youtubeStreamBadges => 'Horizontal / vertical badge';

  @override
  String get youtubeLiveAudience => 'YouTube live audience';

  @override
  String get youtubeHorizontal => 'Horizontal';

  @override
  String get youtubeVertical => 'Vertical';

  @override
  String youtubeViewers(String count) {
    return '$count viewers';
  }

  @override
  String youtubeTotalViewersPartial(String count) {
    return '$count with data available';
  }

  @override
  String youtubeTotalViewers(String count) {
    return '$count total';
  }

  @override
  String get youtubeAudienceUnavailable => 'Audience unavailable';

  @override
  String get youtubeAudienceLoading => 'Loading viewer count…';

  @override
  String get youtubeAudienceFailed => 'Could not load the viewer count.';

  @override
  String get twitchChannel => 'Twitch channel';

  @override
  String get kickSlug => 'Kick channel';

  @override
  String get startChat => 'Start chat';

  @override
  String get stopChat => 'Stop chat';

  @override
  String get appearance => 'Appearance';

  @override
  String get fontSize => 'Font size';

  @override
  String get backgroundOpacity => 'Background opacity';

  @override
  String get bubbleOpacity => 'Bubble opacity';

  @override
  String get borderRadius => 'Border radius';

  @override
  String get messageGap => 'Message gap';

  @override
  String get maxMessageWidth => 'Max message width';

  @override
  String get horizontalPadding => 'Horizontal padding';

  @override
  String get avatars => 'Avatars';

  @override
  String get platformIcon => 'Platform icon';

  @override
  String get badges => 'Badges';

  @override
  String get timestamp => 'Timestamp';

  @override
  String get bubble => 'Bubble';

  @override
  String get bubbleShadow => 'Bubble shadow';

  @override
  String get filters => 'Filters';

  @override
  String get filtersDescription =>
      'Messages from blocked users or containing blocked words are hidden in chat and the OBS overlay. TTS skips them.';

  @override
  String get blockedUsers => 'Blocked users';

  @override
  String get blockedUsersHelp => 'One per line. Prefixing with @ is optional.';

  @override
  String get blockedWordsOrPhrases => 'Blocked words or phrases';

  @override
  String get blockedWordsHelp =>
      'The filter matches whole words. Phrases are normalized before matching.';

  @override
  String get ttsDescription =>
      'Read chat messages aloud with configurable voice, language and command behavior.';

  @override
  String get enabled => 'Enabled';

  @override
  String get membersOnly => 'Members only';

  @override
  String get commandMode => 'Command mode (custom prefix)';

  @override
  String get commandPrefix => 'Command prefix';

  @override
  String get commandPrefixHint => '!v';

  @override
  String get ignoreCommandCase => 'Ignore case in the prefix';

  @override
  String get separatorText => 'Separator text';

  @override
  String get voice => 'Voice';

  @override
  String get ttsEngine => 'Voice engine';

  @override
  String get quality => 'Quality';

  @override
  String get qualityFast => 'Fast (4 steps)';

  @override
  String get qualityHigh => 'High (6 steps)';

  @override
  String get qualityBalanced => 'Balanced (8 steps)';

  @override
  String get qualityMaximum => 'Maximum (12 steps)';

  @override
  String get speed => 'Speed';

  @override
  String get removeTtsModel => 'Remove model';

  @override
  String get downloadTtsModel => 'Download model';

  @override
  String get removeTtsModelConfirmation =>
      'TTS will be disabled and the selected model will be deleted from this device. It can be downloaded again later.';

  @override
  String removeTtsModelTitle(String model) {
    return 'Remove $model?';
  }

  @override
  String removeTtsModelConfirmationNamed(String model) {
    return '$model will be deleted from this device and TTS will be turned off. You can download it again later.';
  }

  @override
  String get remove => 'Remove';

  @override
  String get cancel => 'Cancel';

  @override
  String get ttsModelRemoved => 'The TTS model was removed.';

  @override
  String get ttsModelRemovalFailed => 'The TTS model could not be removed.';

  @override
  String get testText => 'Test text';

  @override
  String get playingTts => 'Playing TTS…';

  @override
  String get loadingTts => 'Loading TTS…';

  @override
  String get testTts => 'Test voice';

  @override
  String get ttsDisabledHelp =>
      'Turn on TTS to choose the voice and language and test playback.';

  @override
  String get obsIntegration => 'OBS integration';

  @override
  String get obsDescription =>
      'Connect to OBS over WebSocket to show stream, recording and scene status inside Airstream.';

  @override
  String get webSocketHost => 'WebSocket host';

  @override
  String get password => 'Password';

  @override
  String get optionalPassword => 'Optional password';

  @override
  String get connectingToObs => 'Connecting to OBS…';

  @override
  String get disconnectObs => 'Disconnect from OBS';

  @override
  String get reconnectObs => 'Reconnect to OBS';

  @override
  String get connectObs => 'Connect to OBS';

  @override
  String get hudElements => 'HUD elements';

  @override
  String get globalHud => 'General';

  @override
  String get streamHud => 'Stream';

  @override
  String get recordingHud => 'Recording';

  @override
  String get streamState => 'Stream state';

  @override
  String get currentScene => 'Current scene';

  @override
  String get bitrate => 'Bitrate';

  @override
  String get fps => 'FPS';

  @override
  String get droppedFrames => 'Dropped frames';

  @override
  String get recordingState => 'Recording state';

  @override
  String get recordingDuration => 'Recording duration';

  @override
  String get recordingSize => 'Recording size';

  @override
  String get obsDisabledHelp =>
      'Turn on the integration to enter the OBS host and password.';

  @override
  String get overlayServer => 'Overlay server';

  @override
  String get overlayServerDescription =>
      'Turn on the server to get a URL you can add to OBS as a browser source.';

  @override
  String get port => 'Port';

  @override
  String get pageUrlForObs => 'URL for OBS';

  @override
  String get chatObsUrl => 'Chat URL for OBS';

  @override
  String get chatObsUrlDescription => 'Shows live chat on your stream.';

  @override
  String get chatOverlayUrlCopied => 'Chat overlay URL copied';

  @override
  String get alertsObsUrl => 'Alerts URL for OBS';

  @override
  String get alertsObsUrlDescription =>
      'Shows stream alerts and messages you feature.';

  @override
  String get obsBrowserHelp => 'How to add it to OBS';

  @override
  String get obsBrowserAddStep => 'In OBS, choose Sources > + > Browser.';

  @override
  String get obsBrowserPasteStep =>
      'Copy the URL and paste it into the URL field.';

  @override
  String get obsBrowserSizeStep =>
      'Enter the width and height shown, then click OK.';

  @override
  String obsBrowserSize(int width, int height) {
    return 'Recommended size (W × H): $width × $height px';
  }

  @override
  String get obsBrowserNoClients =>
      'Check that you pasted the full URL, the browser source is visible in OBS, and the server port is free.';

  @override
  String get obsTestAlert => 'Test alert';

  @override
  String get obsOtherAlertTests => 'Test other alert types';

  @override
  String get obsTestMessages => 'Show test messages';

  @override
  String get obsTestChatConnected =>
      'Chat page connected. Look for the test messages in OBS.';

  @override
  String get obsTestChatMissing =>
      'No chat page connected. Add the chat URL to OBS to see test messages there.';

  @override
  String get obsOverlayStopped =>
      'The overlay server is stopped. Turn it off and back on to restart it.';

  @override
  String get obsTemplatePurpose => 'Use this URL to show this template in OBS.';

  @override
  String get obsTemplateServerOff =>
      'Template URLs work once the overlay server is running. Check the server in OBS settings.';

  @override
  String get alertsOverlayUrlCopied => 'Alerts overlay URL copied';

  @override
  String get oneOverlayClientConnected => '1 overlay client connected';

  @override
  String overlayClientsConnected(int count) {
    return '$count overlay clients connected';
  }

  @override
  String get overlayReloadSent => 'Overlay reload sent';

  @override
  String get noOverlayClientConnected => 'No overlay client connected';

  @override
  String get reloadOverlay => 'Reload overlay';

  @override
  String get alerts => 'Alerts';

  @override
  String get alertsDescription =>
      'Shows YouTube Super Chats and memberships, Twitch Bits, subscriptions, gifts and raids, and Kick subscriptions, gifts, hosts and Kicks. Turn off individual alert types below.';

  @override
  String get alertFontSize => 'Alert font size';

  @override
  String get alertDuration => 'Alert duration';

  @override
  String get alertAvatars => 'Alert avatars';

  @override
  String get testAlertSent =>
      'Test alert sent to the alerts page. Check the source in OBS.';

  @override
  String get openAlertsOverlayFirst =>
      'Open the alerts overlay in OBS or a browser first.';

  @override
  String get overlayMode => 'Overlay mode';

  @override
  String get chromaKey => 'Chroma key';

  @override
  String get showGrid => 'Show grid';

  @override
  String get hideScrollbar => 'Hide scrollbar';

  @override
  String get chromaColor => 'Chroma color';

  @override
  String get platformDisplay => 'Platform display';

  @override
  String get twitchAccent => 'Twitch accent';

  @override
  String get kickAccent => 'Kick accent';

  @override
  String get styleSettings => 'Style settings';

  @override
  String get lineHeight => 'Line height';

  @override
  String get fontWeight => 'Font weight';

  @override
  String get overlayBg => 'Overlay background';

  @override
  String get textShadow => 'Text shadow';

  @override
  String get textOutline => 'Text outline';

  @override
  String get outlineColor => 'Outline color';

  @override
  String get messageDesign => 'Message design';

  @override
  String get bubbleBackground => 'Bubble background';

  @override
  String get textAlignment => 'Text alignment';

  @override
  String get cornerRadius => 'Corner radius';

  @override
  String get verticalGap => 'Vertical gap';

  @override
  String get maxMessages => 'Max messages';

  @override
  String get messageLifetime => 'Message lifetime';

  @override
  String get superChatColorBar => 'Super Chat color bar';

  @override
  String get superChatBarColor => 'Super Chat bar color';

  @override
  String get superChatWidth => 'Super Chat width';

  @override
  String get animation => 'Animation';

  @override
  String get entrance => 'Entrance';

  @override
  String get duration => 'Duration';

  @override
  String get transform3d => '3D transform';

  @override
  String get enable3dEffect => 'Enable 3D effect';

  @override
  String get perspective => 'Perspective';

  @override
  String get rotateX => 'Rotate X';

  @override
  String get rotateY => 'Rotate Y';

  @override
  String get rotateZ => 'Rotate Z';

  @override
  String get skewX => 'Skew X';

  @override
  String get scale => 'Scale';

  @override
  String get overlayDisabledHelp =>
      'The overlay server is off. Turn it on to get the browser source URLs.';

  @override
  String get ready => 'Ready';

  @override
  String get checking => 'Checking';

  @override
  String get downloading => 'Downloading';

  @override
  String get loading => 'Loading';

  @override
  String get error => 'Error';

  @override
  String get chatConnectionsFailed =>
      'Could not connect to any configured chats. Check the connection errors for each platform and try again.';

  @override
  String get retry => 'Retry';

  @override
  String get obsPasswordNotSaved => 'OBS password not saved';

  @override
  String get youtubeBroadcastEnded => 'YouTube stream ended';

  @override
  String get youtubePartiallyConnected =>
      'Could not connect to one of the two YouTube streams.';

  @override
  String retryPlatform(String platform) {
    return 'Retry $platform';
  }

  @override
  String get chatPartiallyConnected =>
      'Some chats are connected. Check the connection errors for each platform.';

  @override
  String get overlayStarting => 'Starting the local overlay server…';

  @override
  String overlayStartFailed(int port) {
    return 'The overlay server could not start on port $port. Free that port and restart the server, or enter a different port and press Enter.';
  }

  @override
  String get invalidOverlayPort => 'Enter a port from 1 to 65535.';

  @override
  String get ttsPlaybackFailed =>
      'The voice could not be generated or played. Check the selected model and audio output.';

  @override
  String get voiceCommandFailed =>
      'The voice command could not be completed. Check the OBS connection and try again.';

  @override
  String get idle => 'Idle';

  @override
  String assetsProgress(int loaded, int total) {
    return '$loaded/$total assets';
  }

  @override
  String currentFile(String file) {
    return 'Current file: $file';
  }

  @override
  String voiceStatus(String voice) {
    return 'Voice: $voice';
  }

  @override
  String maleVoice(String number) {
    return 'Male $number';
  }

  @override
  String femaleVoice(String number) {
    return 'Female $number';
  }

  @override
  String platformError(String platform, String error) {
    return '$platform error: $error';
  }

  @override
  String get copy => 'Copy';

  @override
  String get testAlerts => 'Test alerts';

  @override
  String get superChat => 'Super Chat';

  @override
  String get noMessage => 'No message';

  @override
  String get member => 'Member';

  @override
  String get voiceCloning => 'Voice cloning (WAV)';

  @override
  String usingBundledVoice(String voice) {
    return 'Using bundled sample: $voice';
  }

  @override
  String get chooseWav => 'Choose WAV';

  @override
  String voiceReferenceTooLarge(int limitMiB) {
    return 'Choose a reference WAV no larger than $limitMiB MiB.';
  }

  @override
  String get voiceReferenceUnreadable =>
      'Could not read the reference WAV. Choose another file.';

  @override
  String get useBundledSample => 'Use bundled sample';

  @override
  String get referenceTranscript => 'Exact WAV transcript';

  @override
  String get referenceTranscriptHint => 'Type exactly what the audio says…';

  @override
  String get localCaptions => 'Local captions';

  @override
  String get captionsDescription =>
      'Listens to your microphone, detects speech, and creates live captions or translations in real-time without sending audio to the Internet.';

  @override
  String get captionsEnabled => 'Enabled';

  @override
  String get spokenLanguage => 'Spoken language';

  @override
  String get captionOutput => 'Output / translation';

  @override
  String get sendCaptionsToObs => 'Send to OBS overlay';

  @override
  String get noiseReduction => 'Reduce microphone background noise';

  @override
  String get voiceCommandsObs => 'OBS voice commands';

  @override
  String get wakeWord => 'Wake word';

  @override
  String get voiceCommandsExamples =>
      'Try “Airstream start recording”, “Airstream pause recording”, or “Airstream switch to scene camera”. You can also use German and French commands.';

  @override
  String get voiceCommandsTranslationNote =>
      'When you turn on caption translation, Airstream interprets commands from the translated text. Recording commands work in English, Spanish, German and French. Scene names may be translated.';

  @override
  String get captionModelManual => 'Offline captions · manual download';

  @override
  String get downloadCaptionModel => 'Download caption model';

  @override
  String get captionStatusIdle => 'Checking offline speech recognition…';

  @override
  String get captionStatusMissingModel =>
      'Download offline speech recognition to begin.';

  @override
  String get captionStatusDownloading =>
      'Downloading offline speech recognition…';

  @override
  String get captionStatusLoading => 'Preparing offline speech recognition…';

  @override
  String get captionStatusListening => 'Listening to the microphone…';

  @override
  String get captionStatusTranscribing => 'Creating captions locally…';

  @override
  String get captionStatusError => 'Offline captions could not start.';

  @override
  String get obsCaptions => 'OBS captions';

  @override
  String get obsCaptionsDescription =>
      'Independent browser source for live captions and translation.';

  @override
  String get ttsAndVoice => 'TTS and voice';

  @override
  String get obsAndOverlay => 'OBS and overlay';

  @override
  String get systemTab => 'System and window';

  @override
  String get desktopWindow => 'Desktop window';

  @override
  String get clickThrough => 'Click-through';

  @override
  String get clickThroughDescription =>
      'Clicks go to the window behind Airstream. Press Ctrl+Shift+C to turn it off.';

  @override
  String get alwaysOnTop => 'Always on top';

  @override
  String get alwaysOnTopDescription => 'Keep the window above other windows.';

  @override
  String get antiCapture => 'Capture protection';

  @override
  String get antiCaptureDescription =>
      'Hide the window from screen capture and OBS.';

  @override
  String get keyboardShortcuts => 'Keyboard shortcuts';

  @override
  String get aboutHelpTitle => 'About and help';

  @override
  String get aboutHelpSearchWords => 'Airstream version build support';

  @override
  String get aboutDevelopmentBuild => 'Development build';

  @override
  String aboutVersion(String version) {
    return 'Version $version';
  }

  @override
  String aboutBuildNumber(String number) {
    return 'Build $number';
  }

  @override
  String get aboutCopyDiagnostics => 'Copy diagnostics for support';

  @override
  String get shortcutReference => 'Keyboard shortcuts reference';

  @override
  String get shortcutChatGroup => 'Chat';

  @override
  String get shortcutSettingsGroup => 'Settings';

  @override
  String get shortcutArrowKeys => 'Up / Down';

  @override
  String get shortcutEnterKeys => 'Enter / Numpad Enter';

  @override
  String get shortcutMenuKey => 'Menu key';

  @override
  String get shortcutSelectMessage => 'Select a chat message';

  @override
  String get shortcutMessageActions => 'Open actions for the selected message';

  @override
  String get shortcutCloseSettingsDrawer => 'Close the settings drawer';

  @override
  String get shortcutSelectSetting => 'Select a settings search result';

  @override
  String get shortcutOpenSetting => 'Open the selected settings result';

  @override
  String get shortcutSaveTemplate => 'Save in the template editor';

  @override
  String get shortcutCloseEditors => 'Close the template or rule editor';

  @override
  String get shortcutCancelRecording => 'Cancel shortcut recording';

  @override
  String get shortcutLeaveRecording => 'Leave recording and move focus';

  @override
  String get shortcutInvalid => 'Invalid shortcut';

  @override
  String get toggleTopBarShortcut => 'Toggle top bar';

  @override
  String get toggleSidebarShortcut => 'Toggle sidebar';

  @override
  String get toggleAlwaysOnTopShortcut => 'Toggle always on top';

  @override
  String get toggleClickThroughShortcut => 'Toggle click-through';

  @override
  String get globalClickThroughShortcutUnavailable =>
      'Another app is using Ctrl+Shift+C, the shortcut that turns off click-through. Close that app and try again.';

  @override
  String get alwaysOnTopActiveTooltip => 'Disable always on top (Ctrl+Shift+P)';

  @override
  String get alwaysOnTopInactiveTooltip => 'Always on top (Ctrl+Shift+P)';

  @override
  String get clickThroughActiveTooltip =>
      'Disable click-through (Ctrl+Shift+C)';

  @override
  String get clickThroughInactiveTooltip =>
      'Enable click-through (Ctrl+Shift+C)';

  @override
  String get antiCaptureActiveTooltip => 'Capture protection on';

  @override
  String get antiCaptureInactiveTooltip => 'Enable capture protection';

  @override
  String get minimize => 'Minimize';

  @override
  String get maximize => 'Maximize';

  @override
  String get restore => 'Restore';

  @override
  String get close => 'Close';

  @override
  String get obsStatusConnecting => 'OBS: connecting…';

  @override
  String get obsStatusDisconnected => 'OBS: disconnected';

  @override
  String get obsStatusLiveAndRec => 'OBS: live and recording';

  @override
  String get obsStatusReconnecting => 'OBS: stream reconnecting…';

  @override
  String get obsStatusLive => 'OBS: live';

  @override
  String get obsStatusRecording => 'OBS: recording';

  @override
  String get obsStatusConnected => 'OBS: connected';

  @override
  String obsScenePrefix(String scene) {
    return 'Scene: $scene';
  }

  @override
  String get obsOutputLive => 'Output: live';

  @override
  String get obsOutputOffline => 'Output: offline';

  @override
  String get obsRecordingPaused => 'Recording: paused';

  @override
  String get obsRecordingActive => 'Recording: active';

  @override
  String get ttsCardTitle => 'Voice reader (TTS)';

  @override
  String voiceStatusBadge(String status) {
    return 'Voice: $status';
  }

  @override
  String get voiceStatusNotDownloaded => 'Not downloaded';

  @override
  String get ttsSelectedModel => 'Voice model';

  @override
  String ttsModelStatusBadge(String model, String status) {
    return '$model · $status';
  }

  @override
  String ttsModelTechnicalDetails(
      String download, String installed, String license, String version) {
    return 'Download $download · Installed $installed · $license · Version $version';
  }

  @override
  String ttsModelStorageDetails(String download, String installed) {
    return 'Download $download · Disk space $installed';
  }

  @override
  String ttsModelVariant(String variant) {
    return 'Variant: $variant';
  }

  @override
  String get ttsModelSupertonicDescription =>
      '10 built-in voices optimized for quality and speed.';

  @override
  String get ttsModelPiperMexicoDescription =>
      'Fast, efficient single-speaker synthesis.';

  @override
  String get ttsModelPiperSpainDescription =>
      'Fast, efficient single-speaker synthesis.';

  @override
  String get ttsModelKittenDescription =>
      'Compact model with four female and four male voices.';

  @override
  String get ttsModelKokoroDescription =>
      'Expressive model with 11 named voices.';

  @override
  String get ttsModelMatchaDescription =>
      'Smooth, natural single-voice synthesis.';

  @override
  String get ttsModelPocketDescription =>
      'Fast zero-shot voice cloning from a reference WAV.';

  @override
  String get ttsModelZipVoiceDescription =>
      'Advanced voice cloning using a WAV and its exact transcript.';

  @override
  String get spanishMexico => 'Spanish (Mexico)';

  @override
  String get spanishSpain => 'Spanish (Spain)';

  @override
  String get ttsStatusIdleDescription =>
      'This model has no voices installed yet. Download it to use its voices.';

  @override
  String get ttsStatusCheckingDescription =>
      'Checking local model files and integrity…';

  @override
  String get ttsStatusDownloadingDescription =>
      'Downloading verified model files…';

  @override
  String get ttsStatusLoadingDescription =>
      'Loading the selected model into memory…';

  @override
  String get ttsStatusReadyDescription => 'This voice model is ready to use.';

  @override
  String get ttsStatusErrorDescription =>
      'Couldn’t prepare this voice model. Check your connection and free disk space, then retry or choose another model.';

  @override
  String ttsInferenceSteps(int count) {
    return '$count inference steps';
  }

  @override
  String get ttsTestTextHint => 'Leave blank to use the sample text.';

  @override
  String get ttsDefaultTestText =>
      'Hello, this is a test of the selected voice.';

  @override
  String get separatorTextHint => 'says';

  @override
  String get male => 'Male';

  @override
  String get female => 'Female';

  @override
  String get includedSample => 'Included sample';

  @override
  String get youtubeInputHint => '@handle, channel ID, or video ID';

  @override
  String get channelNameHint => 'channel_name';

  @override
  String get channelIdentifierHint => 'channel_identifier';

  @override
  String get blockedUsersHint => '@nightbot\n@another_user';

  @override
  String get blockedWordsHint => 'word\ncomplete phrase';

  @override
  String get chatError => 'Chat messages could not be loaded.';

  @override
  String platformConnectionFailed(String platform) {
    return 'Could not connect to $platform. Check the channel and your internet connection.';
  }

  @override
  String get obsConnectionProblem =>
      'OBS could not complete the requested action. Check that OBS is open, WebSocket is enabled, and the host and password match OBS.';

  @override
  String get defaultVoice => 'Default';

  @override
  String get newsVoice => 'News voice';

  @override
  String newsVoiceNumber(int number) {
    return 'News voice $number';
  }

  @override
  String get alignmentLeft => 'Left';

  @override
  String get alignmentCenter => 'Center';

  @override
  String get alignmentRight => 'Right';

  @override
  String get animationSlideUp => 'Slide up';

  @override
  String get animationSlideLeft => 'Slide from right';

  @override
  String get animationFadeIn => 'Fade in';

  @override
  String get animationZoomIn => 'Zoom in';

  @override
  String droppedFramesBadge(String percentage, int count) {
    return 'Dropped: $percentage% ($count)';
  }

  @override
  String get badgeOwner => 'Owner';

  @override
  String get badgeModerator => 'MOD';

  @override
  String get badgeMember => 'Member';

  @override
  String get badgeSubscriber => 'Sub';

  @override
  String get badgeVerified => 'Verified';

  @override
  String get badgeFirstMessage => 'First message';

  @override
  String get badgeReturningChatter => 'Returning';

  @override
  String get badgeReward => 'Reward';

  @override
  String get newSubscriberEvent => 'New subscriber!';

  @override
  String resubscriptionEvent(int months) {
    return 'Resubscribed for $months months';
  }

  @override
  String get giftSubscriptionEvent => 'Gift subscription';

  @override
  String get subscriptionUpdateEvent => 'Subscription update';

  @override
  String get membershipUpdateEvent => 'Membership update';

  @override
  String get chatSharedSource => 'Shared';

  @override
  String get chatEventRaid => 'Raid';

  @override
  String get chatEventDismiss => 'Dismiss chat event';

  @override
  String get chatEventUnraid => 'Raid ended';

  @override
  String get chatEventPinnedMessage => 'Pinned message';

  @override
  String get chatEventUnpinnedMessage => 'Message unpinned';

  @override
  String get chatEventPoll => 'Poll';

  @override
  String get chatEventReward => 'Reward';

  @override
  String get chatEventSupport => 'Support';

  @override
  String get chatEventHost => 'Host';

  @override
  String get chatEventGoal => 'Goal';

  @override
  String get chatEventNotice => 'Notice';

  @override
  String get chatEventModiversary => 'Moderator anniversary';

  @override
  String get chatEventViewerMilestone => 'Viewer milestone';

  @override
  String get chatEventWatchStreak => 'Watch streak';

  @override
  String get chatEventSharedChat => 'Shared chat';

  @override
  String get chatEventRoomState => 'Chat settings updated';

  @override
  String get chatEventStreamOnline => 'Stream online';

  @override
  String get chatEventStreamOffline => 'Stream offline';

  @override
  String get eventBanners => 'Event banners';

  @override
  String get eventBannersDescription =>
      'Choose which platform notices (raids, polls, pinned messages…) appear above chat.';

  @override
  String get eventBannerDuration => 'Visible duration';

  @override
  String get chatEventUnknown => 'Event';

  @override
  String get chatRoomEmoteOnly => 'Emote-only';

  @override
  String chatRoomFollowersOnly(int minutes) {
    return 'Followers only ($minutes min)';
  }

  @override
  String get chatRoomUnique => 'No repeated messages';

  @override
  String chatRoomSlowMode(int seconds) {
    return 'Slow mode $seconds s';
  }

  @override
  String get chatRoomSubscribersOnly => 'Subscribers only';

  @override
  String get languageArabic => 'Arabic';

  @override
  String get languageBulgarian => 'Bulgarian';

  @override
  String get languageChinese => 'Chinese';

  @override
  String get languageCroatian => 'Croatian';

  @override
  String get languageCzech => 'Czech';

  @override
  String get languageDanish => 'Danish';

  @override
  String get languageDutch => 'Dutch';

  @override
  String get languageEstonian => 'Estonian';

  @override
  String get languageFinnish => 'Finnish';

  @override
  String get languageFrench => 'French';

  @override
  String get languageGerman => 'German';

  @override
  String get languageGreek => 'Greek';

  @override
  String get languageHindi => 'Hindi';

  @override
  String get languageHungarian => 'Hungarian';

  @override
  String get languageIndonesian => 'Indonesian';

  @override
  String get languageItalian => 'Italian';

  @override
  String get languageJapanese => 'Japanese';

  @override
  String get languageKorean => 'Korean';

  @override
  String get languageLatvian => 'Latvian';

  @override
  String get languageLithuanian => 'Lithuanian';

  @override
  String get languagePolish => 'Polish';

  @override
  String get languagePortuguese => 'Portuguese';

  @override
  String get languageRomanian => 'Romanian';

  @override
  String get languageRussian => 'Russian';

  @override
  String get languageSlovak => 'Slovak';

  @override
  String get languageSlovenian => 'Slovenian';

  @override
  String get languageSwedish => 'Swedish';

  @override
  String get languageTurkish => 'Turkish';

  @override
  String get languageUkrainian => 'Ukrainian';

  @override
  String get languageVietnamese => 'Vietnamese';

  @override
  String get noChannelsConfiguredMenuHidden => 'No channels configured yet.';

  @override
  String get configureChannels => 'Open Connections';

  @override
  String get firstRunChannelHint =>
      'Add a channel in Connections to see its chat here. You can set up OBS and overlays later.';

  @override
  String get closeSettings => 'Close settings';

  @override
  String get settingsSearchServerOff =>
      'Turn on the overlay server to use these controls.';

  @override
  String get pausedChatCountUnavailable =>
      'Some messages may have left the chat buffer.';

  @override
  String pausedChatAtLeast(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'At least $count new messages',
      one: 'At least 1 new message',
    );
    return '$_temp0';
  }

  @override
  String get silenceTtsFailed => 'Could not silence TTS. Try again.';

  @override
  String get windowStateLoadFailed =>
      'Could not check whether the window is maximized.';

  @override
  String platformStatusConnected(String platform) {
    return '$platform: connected';
  }

  @override
  String platformStatusConnecting(String platform) {
    return '$platform: connecting…';
  }

  @override
  String platformStatusIdle(String platform) {
    return '$platform: not connected';
  }

  @override
  String get clickThroughEnabledNotice =>
      'Click-through is on. Clicks go to the window behind Airstream. Press Ctrl+Shift+C to turn it off.';

  @override
  String get chatPaused => 'Chat paused';

  @override
  String get connectingToChats => 'Connecting to chat…';

  @override
  String get chatSettingsLoadFailed =>
      'Could not load settings. Airstream is using defaults.';

  @override
  String get windowActionFailed =>
      'Windows could not complete the window action. Try again.';

  @override
  String get obsStatusLiveAndRecPaused => 'OBS: live · recording paused';

  @override
  String get obsStatusRecPaused => 'OBS: recording paused';

  @override
  String get obsStatusConnectionFailed => 'OBS: connection failed';

  @override
  String get chatResumeLive => 'Back to live chat';

  @override
  String newChatMessages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count new messages',
      one: '1 new message',
    );
    return '$_temp0';
  }

  @override
  String get silenceTts => 'Silence TTS (skip this message and the queue)';

  @override
  String get youtubeWaitingForLive =>
      'Waiting for the YouTube live stream to start…';

  @override
  String get youtubeWaitingForLiveDetail =>
      'The channel is not live yet. Airstream checks again every 30 seconds.';

  @override
  String get connectChatOnLaunch => 'Start the chat when Airstream opens';

  @override
  String get obsConnectOnLaunch => 'Connect to OBS when Airstream opens';

  @override
  String get chatPreview => 'Preview';

  @override
  String get chatPreviewDescription =>
      'Show sample messages in the chat and the OBS overlay to try styles. They disappear when the chat starts.';

  @override
  String overlayPortFallback(int requested, int port) {
    return 'Port $requested is in use. Copy the URLs below again to update your OBS sources to port $port.';
  }

  @override
  String get chatPreviewSwitch => 'Show sample messages';

  @override
  String get highlights => 'Highlights';

  @override
  String get highlightsDescription =>
      'Make mentions of your channel and words you choose stand out in Airstream\'s chat.';

  @override
  String get highlightMentions => 'Mentions of your channel';

  @override
  String get highlightMentionsDescription =>
      'Messages that name your Twitch or Kick channel or your YouTube @name.';

  @override
  String get highlightWords => 'Words to highlight';

  @override
  String get highlightWordsHint => 'One word or phrase per line';

  @override
  String get highlightWordsHelp =>
      'Whole words; uppercase and lowercase are the same.';

  @override
  String get highlightSound => 'Highlight sounds';

  @override
  String get highlightSoundDescription =>
      'Sounds play at most once every 3 seconds. They stay silent while the voice reader speaks.';

  @override
  String get badgeFirstInSession => 'First message this stream';

  @override
  String get highlightFirstMessages => 'First message of each viewer';

  @override
  String get highlightFirstMessagesDescription =>
      'Mark the first message each viewer sends after you start the chat, to welcome them.';

  @override
  String get ttsUserCooldown => 'Pause per viewer';

  @override
  String get ttsUserCooldownHelp =>
      'After reading a message, the next ones from the same viewer wait this long. 0 s turns it off.';

  @override
  String get ttsMaxCharacters => 'Longest message read';

  @override
  String get ttsIgnoredUsers => 'Users the voice reader skips';

  @override
  String get ttsIgnoredUsersHint => 'One per line, for example nightbot';

  @override
  String get chatFilterTooltip =>
      'Filter Airstream\'s chat (OBS still shows every message)';

  @override
  String get chatFilterPlatforms => 'Platforms';

  @override
  String get chatFilterShowOnly => 'Show';

  @override
  String get chatFilterAll => 'All messages';

  @override
  String get chatFilterMembers => 'Only members and subscribers';

  @override
  String get chatFilterModerators => 'Only moderators';

  @override
  String get chatFilterHighlighted => 'Only highlighted';

  @override
  String chatFilterActive(String filters) {
    return 'Showing: $filters';
  }

  @override
  String get chatFilterShowAll => 'Show all';

  @override
  String get chatFilterNoMatches => 'No messages match the filter yet.';

  @override
  String get messageShowOnStream => 'Show on stream';

  @override
  String get messageShowOnStreamNeedsOverlay =>
      'Turn on the overlay server and add the featured message or alerts URL to OBS.';

  @override
  String get messageSentToOverlay => 'Message sent to OBS';

  @override
  String get messageOverlayDisconnected =>
      'OBS closed the alerts page before showing the message';

  @override
  String get messageNoAlertsOverlay =>
      'Open the featured or alerts page as a browser source in OBS.';

  @override
  String get messageOverlayUnconfirmed =>
      'Sent, but OBS did not confirm it was shown';

  @override
  String get messageShownOnStream => 'Shown on stream';

  @override
  String get messageCopy => 'Copy message';

  @override
  String get chatMessageKeyboardHint =>
      'Use the up and down arrow keys to select a message. Press Enter or Shift+F10 for message actions.';

  @override
  String get messageCopied => 'Message copied';

  @override
  String get pollTitle => 'Poll';

  @override
  String get pollDescription =>
      'Ask viewers across all your chats and choose how they vote.';

  @override
  String get pollMode => 'Voting mode';

  @override
  String get pollModeNumbered => 'Numbered';

  @override
  String get pollModeWord => 'By word';

  @override
  String get pollModeYesNo => 'Yes or no';

  @override
  String get pollModeRating => 'Rating 1–10';

  @override
  String get pollModeFreeAnswer => 'Free answer';

  @override
  String get pollYes => 'Yes';

  @override
  String get pollNo => 'No';

  @override
  String get pollOptions => 'Voting options';

  @override
  String get pollAllowed => 'Who can vote';

  @override
  String get pollAllowChange => 'Allow vote changes';

  @override
  String get pollHideResults => 'Hide results until the end';

  @override
  String get pollResultsHidden => 'Results at the end';

  @override
  String get pollResultsHiddenOnPages =>
      'Results are hidden from pages until the poll ends.';

  @override
  String get pollCommand => 'Answer command';

  @override
  String get pollInvalidCommand =>
      'Enter a command like !r that isn’t reserved by the queue.';

  @override
  String get pollAmbiguousOptions =>
      'Enter options that differ even without accents, case or extra spaces.';

  @override
  String get pollOptionTooLong => 'Each option can have up to 40 characters.';

  @override
  String get pollInvalidInput =>
      'Enter a question and fill in at least two options if required.';

  @override
  String get pollAverage => 'Average';

  @override
  String get pollDistinctAnswers => 'Distinct answers';

  @override
  String get pollHowToVote => 'Type in chat';

  @override
  String get pollAnswerExample => 'your answer';

  @override
  String get pollNoAnswers => 'No answers yet.';

  @override
  String get galleryPollDescription =>
      'Show voting instructions, live tallies, and final results.';

  @override
  String get pollQuestionHint => 'Question';

  @override
  String pollOptionHint(int number) {
    return 'Option $number';
  }

  @override
  String get pollAddOption => 'Add option';

  @override
  String get pollRemoveOption => 'Remove option';

  @override
  String get pollNoTimeLimit => 'No time limit';

  @override
  String pollMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get pollStart => 'Start poll';

  @override
  String get pollEnd => 'End poll';

  @override
  String get pollNew => 'New poll';

  @override
  String get pollOpen => 'Voting open';

  @override
  String get pollClosed => 'Final results';

  @override
  String pollSecondsLeft(int seconds) {
    return '$seconds s left';
  }

  @override
  String pollVotes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count votes',
      one: '1 vote',
    );
    return '$_temp0';
  }

  @override
  String get pollOverlayOff =>
      'Turn on the overlay server to show the poll in OBS.';

  @override
  String pollOverlayUrl(String url) {
    return 'Add $url to OBS as a browser source to show it.';
  }

  @override
  String get pollOverlayUrlCopied => 'Poll URL copied';

  @override
  String get copyUrl => 'Copy URL';

  @override
  String get pollDuration => 'Duration';

  @override
  String get sessionSummary => 'Session summary';

  @override
  String get sessionSummaryEmpty =>
      'Once chat starts, the summary collects messages, viewers and support as they come in.';

  @override
  String sessionSummaryLine(String duration, int messages, int chatters) {
    final intl.NumberFormat messagesNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String messagesString = messagesNumberFormat.format(messages);
    final intl.NumberFormat chattersNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String chattersString = chattersNumberFormat.format(chatters);

    return '$duration · $messagesString messages · $chattersString participants';
  }

  @override
  String get sessionDuration => 'Duration';

  @override
  String sessionDurationHours(int hours, int minutes) {
    final intl.NumberFormat hoursNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String hoursString = hoursNumberFormat.format(hours);
    final intl.NumberFormat minutesNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String minutesString = minutesNumberFormat.format(minutes);

    return '$hoursString h $minutesString min';
  }

  @override
  String sessionDurationMinutes(int minutes) {
    final intl.NumberFormat minutesNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String minutesString = minutesNumberFormat.format(minutes);

    return '$minutesString min';
  }

  @override
  String get sessionMessagesLabel => 'Messages';

  @override
  String sessionMessages(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString messages',
      one: '1 message',
    );
    return '$_temp0';
  }

  @override
  String get sessionChatters => 'Participants';

  @override
  String get sessionTopChatters => 'Most active';

  @override
  String get sessionSupporters => 'Support';

  @override
  String get sessionNoSupporters => 'No support was recorded this session.';

  @override
  String sessionSupportSuperChat(String name, String amount) {
    return '$name sent a Super Chat of $amount';
  }

  @override
  String sessionSupportBits(String name, String amount) {
    return '$name cheered $amount';
  }

  @override
  String sessionSupportMember(String name, int months) {
    final intl.NumberFormat monthsNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String monthsString = monthsNumberFormat.format(months);

    String _temp0 = intl.Intl.pluralLogic(
      months,
      locale: localeName,
      other: '$name: $monthsString months as a member',
      one: '$name became a member',
    );
    return '$_temp0';
  }

  @override
  String sessionSupportSubscription(String name, int months) {
    final intl.NumberFormat monthsNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String monthsString = monthsNumberFormat.format(months);

    String _temp0 = intl.Intl.pluralLogic(
      months,
      locale: localeName,
      other: '$name: $monthsString months subscribed',
      one: '$name subscribed',
    );
    return '$_temp0';
  }

  @override
  String sessionSupportGift(String name, int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$name gifted $countString subscriptions',
      one: '$name gifted a subscription',
    );
    return '$_temp0';
  }

  @override
  String sessionSupportGiftMembership(String name, int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$name gifted $countString memberships',
      one: '$name gifted a membership',
    );
    return '$_temp0';
  }

  @override
  String sessionSupportRaid(String name, int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$name raided with $countString viewers';
  }

  @override
  String sessionSupportKicks(String name, int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$name sent $countString Kicks';
  }

  @override
  String sessionSupportOther(String name) {
    return '$name sent a gift';
  }

  @override
  String get sessionSummaryCopy => 'Copy summary';

  @override
  String get sessionSummaryCopied => 'Summary copied';

  @override
  String get profilesTitle => 'Profiles';

  @override
  String get profilesDescription =>
      'Save and reuse your style, voice reader, overlay and highlights for different streams.';

  @override
  String get profilesEmpty =>
      'Save your current setup to create your first profile.';

  @override
  String get profileNameHint => 'e.g. Gaming';

  @override
  String get profileNameLabel => 'Profile name';

  @override
  String get profileSave => 'Save';

  @override
  String get profileApply => 'Apply';

  @override
  String get profileDelete => 'Delete profile';

  @override
  String profileSaved(String name) {
    return 'Profile \"$name\" saved';
  }

  @override
  String profileApplied(String name) {
    return 'Profile \"$name\" applied';
  }

  @override
  String get settingsBackupTitle => 'Backup';

  @override
  String get settingsBackupDescription =>
      'Save all settings to a file, bring them back on another computer, or return to the defaults. The OBS password is never saved to the file.';

  @override
  String get settingsExport => 'Export';

  @override
  String get settingsImport => 'Import';

  @override
  String get settingsReset => 'Reset';

  @override
  String get settingsExported => 'Settings exported';

  @override
  String get settingsExportFailed =>
      'Could not export settings. Check the destination and try again.';

  @override
  String get settingsImported => 'Settings imported';

  @override
  String get settingsImportFailed =>
      'This file does not contain valid Airstream settings.';

  @override
  String get settingsResetTitle => 'Reset settings?';

  @override
  String get settingsResetConfirmation =>
      'Style, TTS, overlay and highlights return to their defaults. Your channels, OBS connection, language and profiles are kept.';

  @override
  String get settingsResetDone => 'Settings reset';

  @override
  String get chatSearch => 'Search the chat';

  @override
  String get chatSearchHint => 'Search messages or names';

  @override
  String get chatSearchClose => 'Close search';

  @override
  String get chatLogTitle => 'Chat log';

  @override
  String get chatLogSave => 'Save the chat of each session';

  @override
  String get chatLogDescription =>
      'Writes every message to a text file in Documents\\Airstream\\Chat while the chat runs.';

  @override
  String get chatLogOpenFolder => 'Open folder';

  @override
  String get globalShortcutsTitle => 'Global shortcuts';

  @override
  String get globalShortcutsDescription =>
      'They work from any app, for example during a game. Each one is off until you assign it, so other apps keep their shortcuts.';

  @override
  String get globalShortcutSilenceTts => 'Silence the voice reader';

  @override
  String get globalShortcutToggleTts => 'Turn the voice reader on or off';

  @override
  String get globalShortcutNone => 'Not set';

  @override
  String get globalShortcutPress => 'Press the keys…';

  @override
  String get globalShortcutClear => 'Remove shortcut';

  @override
  String get globalShortcutNeedsModifier =>
      'Use Ctrl, Alt or Win with the key.';

  @override
  String get globalShortcutReserved =>
      'Ctrl+Shift+C is reserved for click-through.';

  @override
  String get globalShortcutDuplicate =>
      'Another action uses this shortcut. Choose a different one or remove it there.';

  @override
  String get globalShortcutInUse =>
      'The system could not register this shortcut. Choose another or close the app using it.';

  @override
  String get alertTypes => 'Alert types';

  @override
  String get alertTypeSuperChat => 'YouTube Super Chats';

  @override
  String get alertTypeMembership => 'New YouTube members';

  @override
  String get alertTypeBits => 'Twitch Bits';

  @override
  String get alertTypeSubscription => 'Subscriptions (Twitch and Kick)';

  @override
  String get alertTypeGift => 'Gifted subscriptions and memberships';

  @override
  String get alertTypeRaid => 'Raids and hosts';

  @override
  String get alertTypeKicks => 'Kicks from Kick';

  @override
  String get testAlertBits => 'Bits';

  @override
  String get testAlertSubscription => 'Subscription';

  @override
  String get testAlertGift => 'Gift';

  @override
  String get testAlertRaid => 'Raid';

  @override
  String get testAlertKicks => 'Kicks';

  @override
  String get overlayStylePresetsTitle => 'Preset styles';

  @override
  String get overlayStylePresetsDescription =>
      'Choose a style for your chat and alerts in OBS.';

  @override
  String get overlayStyleCustom => 'Custom style';

  @override
  String overlayStyleApplied(String name) {
    return 'Style “$name” applied';
  }

  @override
  String get overlayStyleUndo => 'Undo';

  @override
  String get overlayStylePreviewHint =>
      'Turn on the preview to see it with sample messages.';

  @override
  String get overlayStyleClassic => 'Classic';

  @override
  String get overlayStyleClassicDescription => 'Airstream\'s default look.';

  @override
  String get overlayStyleCompactGaming => 'Compact for gaming';

  @override
  String get overlayStyleCompactGamingDescription =>
      'Small, tight messages that cover little of the game.';

  @override
  String get overlayStyleBigBubbles => 'Big bubbles';

  @override
  String get overlayStyleBigBubblesDescription =>
      'Large text in rounded bubbles, easy to read.';

  @override
  String get overlayStyleCleanTransparent => 'Clean transparent';

  @override
  String get overlayStyleCleanTransparentDescription =>
      'No bubbles: outlined text over your scene.';

  @override
  String get overlayStyleVertical => 'Vertical';

  @override
  String get overlayStyleVerticalDescription =>
      'Made for vertical streams such as Shorts or TikTok.';

  @override
  String get alertPosition => 'Position';

  @override
  String get alertPositionTop => 'Top';

  @override
  String get alertPositionCenter => 'Center';

  @override
  String get alertPositionBottom => 'Bottom';

  @override
  String get alertLayout => 'Layout';

  @override
  String get alertLayoutRow => 'Side by side';

  @override
  String get alertLayoutStacked => 'Stacked';

  @override
  String get alertEntrance => 'Entrance';

  @override
  String get alertAnimationPop => 'Pop';

  @override
  String get alertAnimationSlideUp => 'Slide up';

  @override
  String get alertAnimationSlideDown => 'Slide down';

  @override
  String get alertAnimationFade => 'Fade';

  @override
  String get alertAnimationZoom => 'Zoom';

  @override
  String get alertTypeOptions => 'Options for this type';

  @override
  String get alertTypeOwnDuration => 'Custom duration';

  @override
  String get alertTypeUseGeneral => 'Use default duration';

  @override
  String get alertTypeCustomized => 'Custom';

  @override
  String get alertSound => 'Sound';

  @override
  String get alertSoundNone => 'None';

  @override
  String get alertSoundChime => 'Chime';

  @override
  String get alertSoundCoin => 'Coin';

  @override
  String get alertSoundFanfare => 'Fanfare';

  @override
  String get alertSoundCustom => 'Custom file';

  @override
  String get alertSoundChoose => 'Choose…';

  @override
  String get alertSoundChooseFailed =>
      'Could not open the audio file picker. Try again.';

  @override
  String get alertSoundNoFile => 'No file chosen';

  @override
  String get alertSoundInvalid => 'Use a WAV, MP3 or OGG file of up to 5 MB.';

  @override
  String get alertSoundVolume => 'Alert sound volume';

  @override
  String get alertSoundObsHint =>
      'Sounds play from the alerts page. In OBS, turn on “Control audio via OBS” for that browser source so your viewers hear them.';

  @override
  String get alertTypeTest => 'Test';

  @override
  String get recentAlertsAnonymousViewer => 'Someone';

  @override
  String get recentAlertsTitle => 'Recent alerts';

  @override
  String get recentAlertsDescription =>
      'Support events from this session that appeared on stream. Show any of them again.';

  @override
  String get recentAlertsEmpty =>
      'Alerts that play on stream during this session will appear here.';

  @override
  String get recentAlertsReplay => 'Replay alert';

  @override
  String get recentAlertsReplayed => 'Alert queued for replay.';

  @override
  String get recentAlertsMember => 'New member';

  @override
  String get recentAlertsSubscription => 'Subscription';

  @override
  String recentAlertsMonths(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString months';
  }

  @override
  String recentAlertsGifted(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString gifted';
  }

  @override
  String get recentAlertsRaid => 'Raid';

  @override
  String get recentAlertsHost => 'Host';

  @override
  String recentAlertsRaidViewers(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'Raid · $countString viewers';
  }

  @override
  String recentAlertsHostViewers(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'Host · $countString viewers';
  }

  @override
  String recentAlertsKicks(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString Kicks';
  }

  @override
  String get diagnosticsTitle => 'Diagnostics';

  @override
  String get diagnosticsCopy => 'Copy report';

  @override
  String get diagnosticsCopied => 'Report copied';

  @override
  String get diagnosticsLogs => 'Open logs folder';

  @override
  String get diagnosticsLogsFailed => 'Could not open the logs folder.';

  @override
  String diagnosticsHeader(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count things need attention',
      one: '1 thing needs attention',
      zero: 'Everything looks fine',
    );
    return '$_temp0';
  }

  @override
  String diagnosticsMessage(String kind, String value) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'set': 'Configured',
        'off': 'Off',
        'idle': 'Not connected',
        'connected': 'Connected',
        'partial': 'Connected, but one of the two YouTube streams failed',
        'connecting': 'Connecting or reconnecting',
        'waiting': 'Waiting for live stream',
        'verticalWaiting':
            'Horizontal stream live; the vertical one is waiting for its broadcast',
        'horizontalWaiting':
            'Vertical stream live; the horizontal one is waiting for its broadcast',
        'ended': 'Stream ended',
        'failed': 'Failed (private details omitted)',
        'portBusy': 'Port is already in use',
        'authentication': 'Authentication failed',
        'refused': 'Connection refused',
        'timeout': 'Connection timed out',
        'listeningPort': 'Listening on port $value',
        'starting': 'Starting',
        'noAlerts': 'No alerts page connected in OBS',
        'pages': 'Pages open in OBS: $value',
        'loading': 'Loading $value',
        'ready': 'Ready: $value',
        'listening': 'Listening',
        'downloading': 'Downloading $value',
        'missingModel': 'Model download required',
        'commandsOn': 'Voice commands on',
        'commandsOff': 'Voice commands off',
        'shortcutsOk': 'All registered',
        'shortcutsNone': 'None assigned',
        'shortcutTaken': 'Shortcut taken by another app: $value',
        'silenceTts': 'Silence voice reader',
        'toggleTts': 'Toggle voice reader',
        'channelSet': 'Channel set',
        'channelUnset': 'Channel not set',
        'scene': 'Scene: $value',
        'metrics': '$value kbps / dropped frames',
        'other': '',
      },
    );
    return '$_temp0';
  }

  @override
  String diagnosticsArea(String area) {
    String _temp0 = intl.Intl.selectLogic(
      area,
      {
        'youtube': 'YouTube',
        'twitch': 'Twitch',
        'kick': 'Kick',
        'obs': 'OBS',
        'server': 'Overlay server',
        'tts': 'Voice reader (TTS)',
        'captions': 'Captions and voice commands',
        'shortcuts': 'Global shortcuts',
        'other': '',
      },
    );
    return '$_temp0';
  }

  @override
  String get giveawayTitle => 'Keyword giveaway';

  @override
  String get giveawayDescription =>
      'Viewers enter once by typing the keyword in chat.';

  @override
  String get giveawayKeyword => 'Keyword';

  @override
  String get giveawayMembersOnly => 'Members or subscribers only';

  @override
  String get giveawayStart => 'Start';

  @override
  String get giveawayClose => 'Close entries';

  @override
  String get giveawayDraw => 'Draw';

  @override
  String get giveawayRedraw => 'Draw again';

  @override
  String get giveawayClear => 'Clear';

  @override
  String get giveawayClosed => 'Entries closed';

  @override
  String get giveawayWinner => 'Winner';

  @override
  String get giveawayDrawing => 'Drawing…';

  @override
  String get giveawayPageTitle => 'Airstream Giveaway';

  @override
  String giveawayParticipants(int count) {
    return '$count participants';
  }

  @override
  String get giveawayPageOff =>
      'Turn on the overlay server to show the giveaway in OBS.';

  @override
  String giveawayPageUrl(String url) {
    return 'OBS page: $url';
  }

  @override
  String get giveawayUrlCopied => 'Giveaway page URL copied';

  @override
  String get goalsTitle => 'Goals';

  @override
  String get goalsDescription =>
      'Track support and adjust progress during your stream.';

  @override
  String get goalsAdd => 'Add goal';

  @override
  String get goalsEdit => 'Edit';

  @override
  String get goalsDelete => 'Delete';

  @override
  String goalsResetConfirm(String name) {
    return 'Reset “$name” to 0?';
  }

  @override
  String goalsDeleteConfirm(String name) {
    return 'Delete the goal “$name”?';
  }

  @override
  String get goalsReset => 'Reset to 0';

  @override
  String get goalsSave => 'Save';

  @override
  String get goalsName => 'Title';

  @override
  String get goalsType => 'Type';

  @override
  String get goalsTarget => 'Target';

  @override
  String get goalsSubs => 'Subscriptions';

  @override
  String get goalsBits => 'Bits';

  @override
  String get goalsKicks => 'Kicks';

  @override
  String get goalsManual => 'Manual';

  @override
  String get goalsReached => 'Goal reached!';

  @override
  String get goalsPageTitle => 'Airstream Goals';

  @override
  String get goalsInvalid => 'Enter a title and a target from 1 to 1,000,000.';

  @override
  String get goalsPageOff => 'Turn on the overlay server to show goals in OBS.';

  @override
  String goalsPageUrl(String url) {
    return 'OBS page: $url';
  }

  @override
  String get goalsUrlCopied => 'Goals page URL copied';

  @override
  String get subathonTitle => 'Subathon timer';

  @override
  String get subathonStartMinutes => 'Starting minutes';

  @override
  String get subathonStart => 'Start';

  @override
  String get subathonStartOver => 'Start over';

  @override
  String get subathonStartOverConfirm =>
      'Start the subathon over? The remaining time is lost.';

  @override
  String get subathonResetConfirm =>
      'Reset the subathon? The remaining time is lost.';

  @override
  String get subathonPause => 'Pause';

  @override
  String get subathonResume => 'Resume';

  @override
  String get subathonReset => 'Reset';

  @override
  String get subathonRules => 'Rules';

  @override
  String get subathonPerSub =>
      'Seconds per subscription or gifted subscription';

  @override
  String get subathonPerBits => 'Seconds per 100 Bits';

  @override
  String get subathonPerKicks => 'Seconds per 100 Kicks';

  @override
  String get subathonCap => 'Maximum remaining minutes (0 = no limit)';

  @override
  String get subathonIdle => 'Idle';

  @override
  String get subathonRunning => 'Running';

  @override
  String get subathonPaused => 'Paused';

  @override
  String get subathonEnded => 'Time\'s up!';

  @override
  String get subathonPageOff =>
      'Turn on the overlay server to show the subathon in OBS.';

  @override
  String get subathonDescription => 'Add time from support during your stream.';

  @override
  String get subathonUrlCopied => 'Timer page URL copied';

  @override
  String get mediaLibraryTitle => 'Media library';

  @override
  String mediaUsage(String used) {
    return '$used of 500 MB';
  }

  @override
  String get mediaAdd => 'Add files';

  @override
  String get mediaDelete => 'Delete';

  @override
  String get mediaRejectType =>
      'Unsupported file type or invalid file contents.';

  @override
  String get mediaRejectSize =>
      'File exceeds its size limit (images 10 MB, videos 50 MB, audio 5 MB).';

  @override
  String get mediaRejectTotal => 'The library would exceed 500 MB.';

  @override
  String get alertMedia => 'Image or video';

  @override
  String get mediaNone => 'None';

  @override
  String get alertMediaAudio => 'Play video sound';

  @override
  String mediaLibraryName(String name) {
    return 'Library: $name';
  }

  @override
  String get mediaImage => 'Image';

  @override
  String get mediaVideo => 'Video';

  @override
  String get mediaAudio => 'Audio';

  @override
  String get templatesTitle => 'Templates';

  @override
  String get templatesDescription =>
      'A template is a folder of HTML, CSS and JavaScript in Documents\\Airstream\\Templates. Each template has its own OBS URL.';

  @override
  String get templatesNew => 'New template';

  @override
  String get templatesOpenFolder => 'Open folder';

  @override
  String get templatesTest => 'Test open templates';

  @override
  String get templatesTestSent =>
      'Test message sent to open template pages. Check them in OBS.';

  @override
  String get templatesTestEmpty =>
      'Add a template URL to OBS and make the source visible to send a test message and alert.';

  @override
  String get templatesEmpty => 'No templates yet.';

  @override
  String get templatesInternet => 'Internet access';

  @override
  String get backupTemplateTrust =>
      'These templates contain code that runs in OBS. Restore only templates from people you trust.';

  @override
  String get templatesCopy => 'Copy URL';

  @override
  String get templatesCopied => 'URL copied';

  @override
  String get templatesPreviewNeedsSave =>
      'Save your changes to see them in the preview.';

  @override
  String get templatesPreview => 'Preview';

  @override
  String get templatesEdit => 'Edit code';

  @override
  String get templatesDelete => 'Delete';

  @override
  String get templatesName => 'Name';

  @override
  String get templatesRequired => 'Enter a name';

  @override
  String get templatesCreate => 'Create';

  @override
  String get templatesCancel => 'Cancel';

  @override
  String get templatesSave => 'Save';

  @override
  String get templatesSaved => 'Changes saved';

  @override
  String get templatesClose => 'Close';

  @override
  String get templatesDiscard => 'Discard changes';

  @override
  String get templatesUnsaved => 'Discard unsaved changes?';

  @override
  String get templatesLarge =>
      'This file is over 512 KB. Edit it from the folder instead.';

  @override
  String get templatesFailed =>
      'Could not complete the action. Check the template folder and try again.';

  @override
  String get templatesBlank => 'Blank';

  @override
  String get templatesChat => 'Chat';

  @override
  String get templatesAlerts => 'Alerts';

  @override
  String get templatesGoal => 'Goal bar';

  @override
  String get templatesBlankDescription => 'Show the last SDK event';

  @override
  String get templatesChatDescription =>
      'Live messages with emotes and avatars';

  @override
  String get templatesAlertsDescription => 'Animated alerts, one at a time';

  @override
  String get templatesGoalDescription => 'Progress towards one of your goals';

  @override
  String get templatesMissingIndex => 'Missing index.html';

  @override
  String get templatesInvalidManifest => 'Invalid template.json';

  @override
  String get templatesUnsupportedSdk => 'Unsupported SDK version';

  @override
  String get templatesOversizedIndex => 'index.html exceeds 2 MB';

  @override
  String templatesOpenCount(int count) {
    return 'Connected pages: $count';
  }

  @override
  String templatesError(String source, String line, String message) {
    return 'Error in $source:$line: $message';
  }

  @override
  String templatesDeleteConfirm(String name) {
    return 'Delete “$name”? This deletes its folder and cannot be undone.';
  }

  @override
  String get templatesAi => 'Create with AI';

  @override
  String get templatesAiSteps =>
      '1. Open this folder in your AI tool, for example OpenCode, Claude Code or Codex.\n2. Paste the instruction.\n3. The template appears in this list: copy its URL into OBS.';

  @override
  String get templatesAiDescriptionRequired =>
      'Describe what your template should show.';

  @override
  String get templatesAiDescription => 'What should your template show?';

  @override
  String get templatesAiCopy => 'Copy instruction';

  @override
  String get templatesAiCopied => 'Instruction copied';

  @override
  String templatesAiInstruction(String id, String description, String url) {
    return 'Read AGENTS.md in this folder first. Create a new template in a new folder named $id.\nWhat it must show:\n$description\nTest it at $url and fix browser console errors. When done, tell me its OBS URL and recommended size.';
  }

  @override
  String get templateCustomize => 'Customize';

  @override
  String get templateReset => 'Reset to defaults';

  @override
  String get templateFieldNone => 'None';

  @override
  String get templateFieldColorInvalid =>
      'Use #rrggbb or #rrggbbaa. This color has not been saved.';

  @override
  String get templateExport => 'Export ZIP';

  @override
  String get templateImport => 'Import ZIP';

  @override
  String get templatePlatformImages =>
      'Without Internet access, this template can still load images from YouTube, Twitch, Kick, 7TV, BetterTTV, and FrankerFaceZ, and code and fonts from public CDNs. It is not isolated: its code receives your chat and can open other websites.';

  @override
  String get templateDuplicate => 'Duplicate';

  @override
  String get templateCopyWord => 'copy';

  @override
  String get templateArchiveDone => 'Template saved';

  @override
  String get templateTrust =>
      'This template contains code that runs in OBS. Import only templates from people you trust.';

  @override
  String templateArchiveSummary(int count, int bytes) {
    return '$count files · $bytes bytes';
  }

  @override
  String get templateRejectZip => 'ZIP exceeds 100 MB.';

  @override
  String get templateRejectCount => 'More than 500 files.';

  @override
  String get templateRejectTotal => 'Uncompressed content exceeds 100 MB.';

  @override
  String get templateRejectFile => 'A file exceeds 50 MB.';

  @override
  String get templateRejectIndexSize =>
      'index.html exceeds 2 MB. Move large images or data into their own files.';

  @override
  String get templateRejectPath => 'Unsafe or duplicate file path.';

  @override
  String get templateRejectLink => 'Links and special files are not allowed.';

  @override
  String get templateRejectType => 'Unsupported file type.';

  @override
  String get templateRejectLayout =>
      'Use files at the ZIP root or inside one folder.';

  @override
  String get templateRejectIndex => 'Missing index.html.';

  @override
  String get templateRejectSize =>
      'Invalid ZIP, damaged content or decompression size limit exceeded.';

  @override
  String get liveTab => 'Live';

  @override
  String get liveServerOff => 'Overlay server is off';

  @override
  String get liveOpenObs => 'Open OBS settings';

  @override
  String get liveServerNotice =>
      'To show these tools in OBS, turn on the overlay server.';

  @override
  String get templatesEmptyGuide =>
      'Start from an example\nAsk an AI agent\nImport a template someone shared';

  @override
  String ruleLabel(String code) {
    String _temp0 = intl.Intl.selectLogic(
      code,
      {
        'kloadFailed': 'Could not load rules. Reopen Airstream to retry.',
        'kloading': 'Loading rules…',
        'kimporting': 'Import in progress…',
        'krulesLimit': '50-rule limit reached. Delete a rule to make room.',
        'kactionsLimit':
            '20-action limit reached. Remove an action to add another.',
        'knothingToImport': 'There are no rules to import.',
        'kimportSaveFailed': 'Could not save imported rules. Try again.',
        'ksaveSettingsFailed': 'Could not save rule settings. Try again.',
        'ksaving': 'Saving…',
        'ksaved': 'Rule saved.',
        'ksaveBeforeRun': 'Save your changes to run this rule.',
        'kcopied': 'Copied to clipboard.',
        'kcopyFailed': 'Could not copy to the clipboard. Try again.',
        'kexportFailed':
            'Could not export the rules file. Check the destination and try again.',
        'kimportReadFailed':
            'Could not open the rules file. Check the file and try again.',
        'krules': 'Rules',
        'kdescription':
            'When something happens in your stream, Airstream can do things for you.',
        'kautomation': 'Automation on',
        'knew': 'New rule',
        'krecipes': 'Recipes',
        'kempty': 'Start with Recipes for an example.',
        'kempty2': 'Or choose New rule to build your own.',
        'ktripped': 'Automation paused itself after too many runs in a minute.',
        'kresume': 'Resume',
        'kinvalid': 'This rule needs fixing',
        'kpublicObs': 'Anyone in chat can change OBS with this rule',
        'kpublicChatText': 'Chat text will appear on your stream',
        'knoCooldown': 'No cooldown: chat can repeat it as fast as it wants',
        'kedit': 'Edit',
        'kduplicate': 'Duplicate',
        'kdelete': 'Delete',
        'kcopy': 'copy',
        'kconfirmDelete': 'Delete this rule?',
        'kcancel': 'Cancel',
        'kdiscard': 'Discard changes?',
        'kclose': 'Close',
        'ksave': 'Save',
        'ksaveFailed': 'Could not save the rule. Try again.',
        'kname': 'Name',
        'kwhen': 'When',
        'kif': 'If',
        'kdo': 'Do',
        'klimits': 'Limits',
        'koverlap': 'If it is already running',
        'kaddAction': 'Add action',
        'ktest': 'Test',
        'ktestWith': 'Test with',
        'krun': 'Run now',
        'kmatched': 'Matched',
        'kaccepted': 'Run accepted',
        'khistory': 'History',
        'kclear': 'Clear',
        'knoHistory': 'No runs yet.',
        'kup': 'Move up',
        'kdown': 'Move down',
        'kfieldError': 'Check this value and its limits',
        'kcooldownSeconds': 'Cooldown (seconds, 0–3600)',
        'kuserCooldownSeconds': 'Per-person cooldown (seconds, 0–3600)',
        'kqueue': 'Queue: wait for the previous run',
        'kskip': 'Skip: ignore while already running',
        'konlyWhileStreaming': 'Only while OBS is streaming',
        'keveryone': 'Everyone',
        'kmember': 'Members/subscribers',
        'kmoderator': 'Moderators',
        'kvip': 'VIPs',
        'kowner': 'Owner',
        'kchat': 'Chat',
        'ksupport': 'Support',
        'klive': 'Live tools',
        'kobs': 'OBS',
        'ktime': 'Time',
        'kmanual': 'Manual',
        'kflow': 'Flow',
        'kvoice': 'Voice',
        'ksound': 'Sound',
        'kpages': 'Pages and templates',
        'kadd': 'Add',
        'kdone': 'Done ✓',
        'kskipped': 'Skipped',
        'kfailed': 'Failed',
        'kuncertain': 'Uncertain',
        'kcancelled': 'Cancelled',
        'kwouldRun': 'Would run',
        'kpending': 'Pending',
        'kchat_message': 'Message contains text',
        'kchat_command': 'Chat command',
        'kchat_firstMessage': 'First message',
        'ksupport_superchat': 'Super Chat',
        'ksupport_bits': 'Bits',
        'ksupport_membership': 'Membership / subscription',
        'ksupport_gift': 'Gift subscriptions',
        'ksupport_raid': 'Raid',
        'ksupport_kicks': 'Kicks',
        'kgoal_reached': 'Goal reached',
        'kgiveaway_winner': 'Giveaway winner',
        'kpoll_ended': 'Poll ended',
        'kclock_ended': 'Timer ended',
        'ksubathon_ended': 'Subathon ended',
        'kobs_streamStarted': 'Stream started',
        'kobs_streamStopped': 'Stream stopped',
        'kobs_recordingStarted': 'Recording started',
        'kobs_recordingStopped': 'Recording stopped',
        'kobs_sceneChanged': 'Scene changed',
        'kinterval': 'Every N minutes',
        'kwait': 'Wait',
        'kobs_scene': 'Switch scene',
        'kobs_previousScene': 'Return to previous scene',
        'kobs_recording': 'Recording',
        'kobs_source': 'Show / hide source',
        'kobs_mute': 'Mute / unmute input',
        'kobs_text': 'Set text',
        'kobs_filter': 'Turn filter on / off',
        'ktts_say': 'Read aloud',
        'ksound_play': 'Play sound',
        'kalert_show': 'Show alert',
        'kfeatured': 'Feature message',
        'ktemplate_trigger': 'Trigger template',
        'kgoal_adjust': 'Adjust goal',
        'kclock': 'Timer',
        'ksubathon_adjust': 'Adjust subathon',
        'kgiveaway': 'Giveaway',
        'kcounter': 'Counter',
        'kcommand': 'Command',
        'kmatch': 'Match',
        'ktext': 'Text',
        'kminAmount': 'Minimum amount',
        'kcurrency': 'Currency',
        'kmin': 'Minimum count',
        'kminMonths': 'Minimum months',
        'kgoalId': 'Goal',
        'kscene': 'Scene',
        'kminutes': 'Minutes',
        'kseconds': 'Seconds',
        'kstate': 'State',
        'ksource': 'Source',
        'kfilter': 'Filter',
        'kvisible': 'Visibility',
        'kinput': 'Audio input',
        'kmediaId': 'Library media',
        'ktitle': 'Title',
        'kdata': 'Data',
        'kdelta': 'Change',
        'kop': 'Operation',
        'kkeyword': 'Keyword',
        'kmembersOnly': 'Members only',
        'kvalue': 'Value',
        'kcontains': 'Contains',
        'kstartsWith': 'Starts with',
        'kequals': 'Equals',
        'kstart': 'Start',
        'kstop': 'Stop',
        'kshow': 'Show',
        'khide': 'Hide',
        'ktoggle': 'Toggle',
        'kmute': 'Mute',
        'kunmute': 'Unmute',
        'kenable': 'Turn on',
        'kdisable': 'Turn off',
        'kbuiltin': 'Built in',
        'klibrary': 'Library',
        'kchime': 'Chime',
        'kcoin': 'Coin',
        'kfanfare': 'Fanfare',
        'kset': 'Set',
        'kdraw': 'Draw',
        'kautomationOff': 'Automation is off',
        'kchainLimit': 'Chain limit reached',
        'kinvalidRule': 'Invalid rule',
        'kruleDisabled': 'Rule is disabled',
        'kwrongTrigger': 'Different trigger',
        'kplatform': 'Platform does not match',
        'krole': 'Role does not match',
        'knotStreaming': 'OBS is not streaming',
        'ktextMismatch': 'Text does not match',
        'kamountUnknown': 'Amount is unknown',
        'kcurrencyMismatch': 'Currency does not match',
        'kbelowMinimum': 'Below the minimum',
        'kcooldown': 'Rule is cooling down',
        'kuserCooldown': 'Person is cooling down',
        'ktrippedReason': 'Automation paused by the safety limit',
        'krunRateExceeded': 'Too many runs in a minute',
        'koverlapSkipped': 'Already running',
        'kqueueFull': 'Queue is full',
        'knoPreviousScene': 'No previous scene saved',
        'ktargetError': 'Action failed',
        'ktimeout': 'Action timed out',
        'kdisposed': 'Engine is closed',
        'knotConnected': 'OBS is disconnected',
        'kttsOff': 'Voice reader is off or not ready',
        'knoMessage': 'No chat message available',
        'kgoalNotFound': 'Goal not found',
        'ktimerNotRunning': 'Subathon is not running',
        'kclockUnchanged': 'The timer is already in that state',
        'ksubathonUnchanged': 'That time does not change the subathon',
        'knoReceiver': 'No template receiver connected',
        'kinvalidKeyword': 'Invalid keyword',
        'kalreadyOpen': 'Giveaway is already open',
        'knotOpen': 'Giveaway is not open',
        'knoEntrants': 'No eligible entrants',
        'kqueue_joined': 'Viewer joined the queue',
        'kqueue_next': 'Next players',
        'kqueue_open': 'Open the queue',
        'kqueue_close': 'Close the queue',
        'kqueue_pause': 'Pause the queue',
        'kwinnerCount': 'Winners',
        'kcount': 'Players',
        'krandom': 'Pick randomly',
        'kqueueAlreadyOpen': 'The queue is already open',
        'kqueueAlreadyPaused': 'The queue is already paused',
        'kqueueAlreadyClosed': 'The queue is already closed',
        'kqueueEmpty': 'Nobody is waiting in the queue',
        'kqueuePlayingFull': 'Ten players are already playing',
        'kcounterLimit': 'Counter limit reached',
        'krecipe1': 'Welcome a raid',
        'krecipeDesc1': 'Show Raid for 15 seconds, then return.',
        'krecipe2': 'Share your socials',
        'krecipeDesc2': 'Trigger redes and read your links aloud.',
        'krecipe3': 'Read Super Chats',
        'krecipeDesc3': 'Read messages with an amount of at least \$5.',
        'krecipe4': 'Regular reminder',
        'krecipeDesc4': 'Trigger recordatorio every 20 minutes.',
        'krecipe5': 'Celebrate a goal',
        'krecipeDesc5': 'Show Celebración for 10 seconds, then return.',
        'krecipe6': 'Count deaths',
        'krecipeDesc6': 'Moderators add to muertes and trigger a template.',
        'krecipe7': 'Counter on screen',
        'krecipeDesc7':
            'Moderators add to muertes and show it in a text source.',
        'kdiscardAction': 'Discard',
        'kbuttons': 'Rule buttons',
        'knotFound': 'Item not found',
        'knotTextSource': 'Not a text source',
        'knoAlertsPage': 'No alerts page connected',
        'kwillCheckInObs': 'Will check in OBS',
        'kwouldSkip': 'Would be skipped',
        'kwebhook': 'Webhook name (optional)',
        'kwebhookConflict': 'This webhook name is already used.',
        'kwebhookTitle': 'Stream Deck and other apps',
        'kwebhookEnable': 'Enable local rule URLs',
        'kwebhookHelp':
            'Stream Deck: use the Website action with GET request in background. Any app or script can call the URL.',
        'kwebhookSecretWarning':
            'Anyone with the URL can run these rules. Keep it private.',
        'kwebhookServerHelp':
            'Enable the local server in OBS settings to use these URLs.',
        'khideToken': 'Hide token',
        'krevealToken': 'Reveal token',
        'kcopyToken': 'Copy token',
        'kregenerate': 'Regenerate',
        'kregenerateConfirm':
            'Regenerate token? Existing buttons will stop working.',
        'kexportRules': 'Export rules',
        'kimportRules': 'Import rules',
        'kimportReview': 'Review imported rules',
        'kimportDisabled':
            'All imported rules will be disabled. Review them before enabling.',
        'kimportSkipped': 'Rules skipped (50-rule limit)',
        'kwebhookCollision': 'Webhook name removed because it is already used:',
        'kobsNames': 'Check these names exist in your OBS:',
        'kmissingMedia': 'Library media missing here (action kept):',
        'ktemplateName': 'Template trigger name:',
        'kunknownFormat': 'Unknown rules file format.',
        'kunknownVersion': 'Unsupported rules file version.',
        'kmalformedJson': 'Invalid rules JSON file.',
        'kfileTooLarge': 'Rules file exceeds 1 MB.',
        'ksharingFailed': 'Could not read or write the rules file.',
        'kobs_stream': 'Streaming',
        'kobs_replay': 'Replay buffer',
        'kobs_media': 'Control media',
        'kobs_volume': 'Volume',
        'kobs_refresh': 'Refresh browser source',
        'khttp_request': 'Call a URL',
        'kstreamStart': 'Start stream',
        'kstreamStop': 'Stop stream',
        'kreplaySave': 'Save replay',
        'kplay': 'Play',
        'kpause': 'Pause',
        'kreset': 'Reset',
        'krestart': 'Restart',
        'kmode': 'Mode',
        'kchange': 'Change',
        'kdb': 'dB',
        'kmethod': 'Method',
        'kget': 'GET',
        'kpost': 'POST',
        'kurl': 'URL',
        'kcontentType': 'Content type',
        'kjson': 'JSON',
        'kbody': 'Body',
        'kstreamAlready': 'Stream is already in that state',
        'kpublicStreamControl':
            'Viewers cannot start or stop the stream. Choose a manual, timer or stream/recording trigger, or limit a chat, queue join or support trigger to moderators or the owner.',
        'kreplayOff': 'The replay buffer is off',
        'kreplayAlready': 'Replay buffer is already in that state',
        'knotBrowserSource': 'Not a browser source',
        'knoUrl': 'Missing URL',
        'kinvalidHttpUrl': 'Enter a valid HTTP or HTTPS URL',
        'khttpStatus': 'The URL returned an error',
        'khttpError': 'Could not connect to the URL',
        'kresetHttpUrl': 'Set the URL again in:',
        'krecipe8': 'Tell Discord you are live',
        'krecipeDesc8':
            'Paste your Discord webhook URL to announce your stream.',
        'other': '…',
      },
    );
    return '$_temp0';
  }

  @override
  String ruleSummary(String trigger, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count actions',
      one: '1 action',
    );
    return 'When $trigger → $_temp0';
  }

  @override
  String get templatesGallery => 'Gallery';

  @override
  String get galleryAdd => 'Add';

  @override
  String get galleryAddAgain => 'Add again';

  @override
  String get galleryNewVersion => 'A new version is available';

  @override
  String get galleryPreviewUnavailable =>
      'Start the server to preview gallery items.';

  @override
  String get galleryRecentSupport => 'Recent support';

  @override
  String get galleryRecentSupportDescription =>
      'Show the latest support from YouTube, Twitch, and Kick.';

  @override
  String get galleryTheme => 'Theme';

  @override
  String get galleryFont => 'Font';

  @override
  String get galleryAccent => 'Accent color';

  @override
  String get galleryLogo => 'Logo';

  @override
  String get galleryLanguage => 'Language';

  @override
  String get galleryHeading => 'Custom heading';

  @override
  String get gallerySupportCount => 'Maximum entries';

  @override
  String get galleryShowEmpty => 'Show the empty message';

  @override
  String get galleryStartingSoon => 'Starting soon';

  @override
  String get galleryStartingSoonDescription =>
      'Open the stream with a countdown, rotating messages, and live chat.';

  @override
  String get galleryBeRightBack => 'Be right back';

  @override
  String get galleryBeRightBackDescription =>
      'Show a break timer alongside live chat and the latest support.';

  @override
  String get galleryStreamEnding => 'Stream ending';

  @override
  String get galleryStreamEndingDescription =>
      'Thank viewers with session totals and supporter rankings.';

  @override
  String get galleryCredits => 'Credits';

  @override
  String get galleryCreditsDescription =>
      'Roll end credits with supporters, rankings, and a farewell.';

  @override
  String get galleryBackground => 'Background';

  @override
  String get galleryBackgroundMedia => 'Background image or video';

  @override
  String get galleryMessages => 'Rotating messages (separate with |)';

  @override
  String get galleryScreenTitle => 'Title (leave blank for the default)';

  @override
  String get gallerySubtitle => 'Subtitle';

  @override
  String get galleryStartTime => 'Local start time (24-hour HH:MM)';

  @override
  String get galleryShowChat => 'Show live chat';

  @override
  String get galleryMinutes => 'Countdown minutes (0 for none)';

  @override
  String get galleryShowDuration => 'Show session duration';

  @override
  String get galleryShowMessages => 'Show message count';

  @override
  String get galleryShowChatters => 'Show chatter count';

  @override
  String get galleryShowSupporters => 'Show supporter count';

  @override
  String get galleryShowTopSupporters => 'Show top supporters';

  @override
  String get galleryShowTopChatters => 'Show top chatters';

  @override
  String get galleryCurrency => 'Super Chat currency (blank for automatic)';

  @override
  String get galleryFinalText => 'Final message';

  @override
  String get galleryCreditsSpeed => 'Roll speed (pixels per second)';

  @override
  String get galleryCreditsLoop => 'Repeat credits';

  @override
  String get galleryTicker => 'Ticker';

  @override
  String get galleryTickerDescription =>
      'Scroll messages, recent support, goals, and subathon time across the stream.';

  @override
  String get galleryLatestSupport => 'Latest support';

  @override
  String get galleryLatestSupportDescription =>
      'Spotlight the newest supporter or rotate through support types.';

  @override
  String get galleryTopSupporters => 'Top of the stream';

  @override
  String get galleryTopSupportersDescription =>
      'Show the five leading supporters or chatters in a session.';

  @override
  String get galleryTickerMessages => 'Ticker messages (separate with |)';

  @override
  String get galleryTickerSpeed => 'Scroll speed (pixels per second)';

  @override
  String get galleryTickerShowCustom => 'Show custom messages';

  @override
  String get galleryTickerShowLatest => 'Show the latest support by type';

  @override
  String get galleryTickerShowGoals => 'Show goal progress';

  @override
  String get galleryTickerShowTimer => 'Show the running subathon timer';

  @override
  String get galleryTickerShowEmpty => 'Show the ticker title when empty';

  @override
  String get galleryLatestSupportMode => 'Support display mode';

  @override
  String get galleryRotationSeconds => 'Seconds between entries';

  @override
  String get galleryRankingType => 'Leaderboard type';

  @override
  String get queueTitle => 'Queue';

  @override
  String get queueClosed => 'Closed';

  @override
  String get queueOpenStatus => 'Open';

  @override
  String get queuePaused => 'Paused';

  @override
  String get queueOpen => 'Open';

  @override
  String get queuePause => 'Pause';

  @override
  String get queueClose => 'Close';

  @override
  String queueJoinHint(String command) {
    return 'Type $command to play';
  }

  @override
  String get queueEmpty => 'Nobody is waiting';

  @override
  String get queueNext => 'Next';

  @override
  String get queueNextCount => 'Players per turn';

  @override
  String get queueRandom => 'Random';

  @override
  String get queueClear => 'Clear';

  @override
  String get queueClearConfirm =>
      'Clear the queue, current players, and play history?';

  @override
  String get queuePlaying => 'Playing now';

  @override
  String get queueNobodyPlaying => 'Nobody is playing';

  @override
  String get queueSettings => 'Queue settings';

  @override
  String get queueMax => 'Maximum queue size';

  @override
  String get queueRoles => 'Who can join';

  @override
  String get queueEveryone => 'Everyone';

  @override
  String get queueMembers => 'Members and subscribers';

  @override
  String get queueVip => 'VIPs';

  @override
  String get queueModerators => 'Moderators';

  @override
  String get queuePriority => 'Prioritize members and subscribers';

  @override
  String get queueRejoin => 'Allow joining again after playing';

  @override
  String get queueChatMods => 'Moderator chat commands';

  @override
  String get queueChatModsHint =>
      'Allows the owner and moderators to manage the queue from chat.';

  @override
  String get queueCommand => 'Join command';

  @override
  String queueJoinWhenOpen(String command) {
    return 'Type $command to play when the queue opens';
  }

  @override
  String get queueReservedCommand =>
      'This command is reserved. Choose another one.';

  @override
  String get queueInvalidCommand =>
      'Use ! followed by 1–24 letters, digits, hyphens or underscores.';

  @override
  String get queueSave => 'Save';

  @override
  String get queueRemove => 'Remove';

  @override
  String get queueDone => 'Done';

  @override
  String get queuePlayingFull =>
      'Ten players are playing. Select Done next to a name to call another player.';

  @override
  String get galleryQueueDescription =>
      'Show who is playing and who is waiting for a turn.';

  @override
  String get galleryQueueCount => 'Queue entries to show';

  @override
  String get galleryQueueHideClosed => 'Hide when the queue is closed';

  @override
  String get galleryQueueWaiting => 'Up next';

  @override
  String galleryQueueMore(String count) {
    return '+$count more';
  }

  @override
  String get alertQueuePause => 'Pause alerts';

  @override
  String get alertQueueResume => 'Resume alerts';

  @override
  String get alertQueueSkip => 'Skip alert';

  @override
  String get alertQueueClear => 'Clear pending alerts';

  @override
  String alertQueueWaiting(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString waiting';
  }

  @override
  String get alertQueueWaitingHint => 'Largest queue across open alerts pages';

  @override
  String get alertQueueNoPage => 'Open the alerts page to control its queue.';

  @override
  String get alertPlatformFilter => 'Automatic alerts by platform';

  @override
  String get alertTiers => 'Tiers by amount';

  @override
  String get alertTierCurrency =>
      'Super Chats use the original currency without conversion.';

  @override
  String get alertTierFrom => 'From amount';

  @override
  String get alertTierInvalid => 'Enter a number greater than zero.';

  @override
  String get alertTierAdd => 'Add tier';

  @override
  String get alertTierRemove => 'Remove tier';

  @override
  String get alertTierInherit => 'Use type default';

  @override
  String get alertTierAudioOn => 'Play audio';

  @override
  String get alertTierAudioOff => 'Mute audio';

  @override
  String get featuredTitle => 'Featured message';

  @override
  String get featuredDescription => 'Shows messages you feature on stream.';

  @override
  String get featuredUrlCopied => 'Featured page URL copied';

  @override
  String get featuredRemove => 'Remove featured';

  @override
  String get featuredFontScale => 'Featured text size';

  @override
  String get featuredDuration => 'Featured message duration';

  @override
  String get featuredKeepVisible => 'Keep visible until removed';

  @override
  String get audioSilenceNow => 'Silence now';

  @override
  String get ttsPreviewBusy =>
      'Voice audio is active. Wait for it to finish or select Silence now.';

  @override
  String get ttsInvalidSample =>
      'Enter some words to read. A URL by itself can’t be played.';

  @override
  String get ttsNeedsTranscript =>
      'Enter the transcript for your WAV below, or switch back to the included sample.';

  @override
  String get ttsResetSpeed => 'Reset speed';

  @override
  String get ttsRolesHelp =>
      'Turn off Everyone to read only the selected roles.';

  @override
  String get ttsPlatformsHelp =>
      'Choose which chats the voice reader can read.';

  @override
  String get ttsSupportHelp =>
      'Skips role, platform and command filters for paid support. Content filters still apply.';

  @override
  String get ttsOnlySupport =>
      'Only eligible paid support messages will be read.';

  @override
  String get ttsReadsNoChat =>
      'No chat matches the selected roles and platforms.';

  @override
  String get ttsLinksHelp =>
      'Skip the URL, say “link”, or skip the entire message.';

  @override
  String get ttsEmotesHelp =>
      'Skips messages made up entirely of emotes or emoji.';

  @override
  String get ttsBlockedWordsHelp =>
      'Blocked words and phrases from your chat filters also apply to the voice reader.';

  @override
  String get ttsMaxCharactersHelp =>
      'Longer messages are shortened before they’re read.';

  @override
  String get ttsCommandModeHelp =>
      'Read chat messages that start with your command prefix.';

  @override
  String get captionRecoveryHelp =>
      'Check microphone access and the default input in system settings. If the model didn’t download, check your connection and free disk space. Then retry.';

  @override
  String get ttsWhatToRead => 'What to read';

  @override
  String get ttsReaderRoles => 'Roles';

  @override
  String get ttsRoleEveryone => 'Everyone';

  @override
  String get ttsRoleModerator => 'Moderator';

  @override
  String get ttsRoleVip => 'VIP';

  @override
  String get ttsRoleOwner => 'Owner';

  @override
  String get ttsReaderPlatforms => 'Platforms';

  @override
  String get ttsAlwaysReadSupport => 'Always read paid support';

  @override
  String get ttsSkipEmoteOnly => 'Skip emote-only messages';

  @override
  String get ttsLinks => 'Links';

  @override
  String get ttsLinksRead => 'Read text without the URL';

  @override
  String get ttsLinksSay => 'Say “link”';

  @override
  String get ttsLinksSkip => 'Skip the message';

  @override
  String get ttsSpokenLink => 'link';

  @override
  String get highlightSoundMention => 'Mention';

  @override
  String get highlightSoundWord => 'Highlighted word';

  @override
  String get highlightSoundFirstMessage => 'First message';

  @override
  String get highlightSoundPriority =>
      'If several highlights match, the mention takes priority, then the word, then the first message.';

  @override
  String get sessionExportChat => 'Export chat (CSV)';

  @override
  String get sessionExportParticipants => 'Export participants (CSV)';

  @override
  String get sessionExportFailed =>
      'Could not save the CSV file. Check the destination and try again.';

  @override
  String sessionExportChatScope(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'The chat export is limited to the last $countString retained messages.',
      one: 'Chat export includes 1 retained message.',
      zero: 'No chat messages are retained.',
    );
    return '$_temp0';
  }

  @override
  String get clockTitle => 'Timer';

  @override
  String get clockDescription =>
      'Run a countdown, stopwatch, or local clock on stream.';

  @override
  String get clockMode => 'Mode';

  @override
  String get clockCountdown => 'Countdown';

  @override
  String get clockStopwatch => 'Stopwatch';

  @override
  String get clockLocalTime => 'Local time';

  @override
  String get clockLabel => 'Label';

  @override
  String get clockDurationNextRun =>
      'The new duration applies after a reset or on the next countdown.';

  @override
  String get clockDuration => 'Duration in seconds (1–86,400)';

  @override
  String get clockSound => 'Sound at the end';

  @override
  String get clockSoundNone => 'No sound';

  @override
  String get clockStyle => 'Page style';

  @override
  String get clockStyleBig => 'Large';

  @override
  String get clockStyleCompact => 'Compact';

  @override
  String get clockStyleRing => 'Progress ring (countdown)';

  @override
  String get clockEnded => 'Time’s up!';

  @override
  String get clockPause => 'Pause';

  @override
  String get clockReset => 'Reset';

  @override
  String get clockPlusMinute => '+1 min';

  @override
  String get clockMinusMinute => '−1 min';

  @override
  String get pollSaveSetup => 'Save poll';

  @override
  String get pollRenameSetup => 'Rename poll';

  @override
  String get pollDeleteSetup => 'Delete poll';

  @override
  String get pollSetupName => 'Poll name';

  @override
  String get pollSetupDuplicate => 'That name is already in use.';

  @override
  String get pollSavedSetups => 'Saved polls';

  @override
  String get pollSetupLimit => 'Delete a saved poll to make room for another.';

  @override
  String get giveawayDrawCount => 'Winners per draw';

  @override
  String giveawayDrawMany(int count) {
    return 'Draw $count winners';
  }

  @override
  String get giveawayHistory => 'Giveaway history';

  @override
  String get giveawayHistoryEmpty => 'No completed rounds yet.';

  @override
  String get giveawayClearHistory => 'Clear history';

  @override
  String giveawayStartedAt(String date) {
    return 'Started $date';
  }

  @override
  String giveawayEndedAt(String date) {
    return 'Ended $date';
  }

  @override
  String get giveawayNoWinners => 'No winners';

  @override
  String giveawayAllWinners(int count) {
    return 'All winners this round ($count)';
  }

  @override
  String get galleryScoreboard => 'Scoreboard';

  @override
  String get galleryScoreboardDescription =>
      'Show selected rule counters and their current values.';

  @override
  String get galleryScoreboardCounters =>
      'Counter names, separated by commas (up to 8)';

  @override
  String get galleryScoreboardLabels =>
      'Labels in the same order, separated by commas';

  @override
  String get galleryScoreboardLayout => 'Layout';

  @override
  String get galleryWordCloud => 'Word cloud';

  @override
  String get galleryWordCloudDescription =>
      'Display the most frequent words from the last five minutes of chat.';

  @override
  String get galleryWordCloudMinLength => 'Minimum word length';

  @override
  String get galleryWordCloudMaxWords => 'Maximum words';

  @override
  String get galleryWordCloudRefresh => 'Refresh interval (seconds)';

  @override
  String get galleryEmoteWall => 'Emote wall';

  @override
  String get galleryEmoteWallDescription =>
      'Float emotes from chat across the screen as they arrive.';

  @override
  String get galleryEmoteWallMax => 'Maximum emotes on screen';

  @override
  String get galleryEmoteWallSize => 'Emote size (pixels)';

  @override
  String get galleryEmoteWallLifetime => 'Time on screen (seconds)';

  @override
  String get clockPaused => 'Paused';

  @override
  String get galleryScoreboardHome => 'Home';

  @override
  String get galleryScoreboardAway => 'Away';

  @override
  String get galleryScoreboardRow => 'Row';

  @override
  String get galleryScoreboardColumn => 'Column';

  @override
  String get backupExportEverything => 'Export full backup';

  @override
  String get backupRestoreEverything => 'Restore full backup';

  @override
  String get backupFileType => 'Airstream backup';

  @override
  String get backupRestoreReview =>
      'This replaces your settings, templates and media library. Airstream saves a copy of your current data first.';

  @override
  String get backupMissingExternalAudio =>
      'These voice reference or alert sound files are missing. Choose replacements after restoring.';

  @override
  String backupRestoreContents(
      int rules, int templates, int media, String created) {
    return 'Settings\nRules: $rules\nTemplates: $templates\nMedia files: $media\nCreated: $created';
  }

  @override
  String get backupRestoreConfirm => 'Restore';

  @override
  String get backupExportDone => 'Full backup exported.';

  @override
  String get backupExportOmittedAudio =>
      'These audio files exceeded the per-file size limit and were left out of the backup.';

  @override
  String get backupExportAudioSizeLimit =>
      'These audio files exceeded the per-file limit or the remaining space in the backup and were left out.';

  @override
  String get templateLibrarySizeLimit =>
      'The template library can contain up to 100 MB.';

  @override
  String get backupRestoreDone => 'Full backup restored.';

  @override
  String get backupExportError =>
      'Could not export the full backup. Check the destination and the files in your libraries.';

  @override
  String get backupRestoreError =>
      'Could not restore the backup. Check disk space and close programs using the library files.';

  @override
  String get backupInvalid =>
      'This file is damaged or is not an Airstream full backup.';

  @override
  String get backupUnsupportedVersion =>
      'This backup version is not supported.';

  @override
  String get backupUnsafePath => 'The backup contains an unsafe file path.';

  @override
  String get backupSizeLimit =>
      'A file or library exceeds the backup size limits.';

  @override
  String get backupMediaInvalid =>
      'A media file is missing or does not match its library entry.';

  @override
  String get backupRollbackError =>
      'Restore was interrupted and automatic rollback failed. Your safety backup and original directories are still on disk.';

  @override
  String get settingsSearchHint => 'Search settings';

  @override
  String get settingsSearchEmpty =>
      'No matching settings. Try a shorter term, such as voice or profiles.';

  @override
  String get settingsSearchConnectionWords =>
      'accounts channels login streaming';

  @override
  String get settingsSearchVoiceWords => 'tts text to speech reader narration';

  @override
  String get settingsSearchCaptionWords =>
      'subtitles transcription accessibility';

  @override
  String get settingsSearchBackupWords => 'archive zip migration recovery';

  @override
  String get settingsSearchMediaWords =>
      'assets files mp3 mp4 images video sound';

  @override
  String get settingsSearchAppearanceWords => 'theme colors typography';

  @override
  String get settingsSearchRulesWords =>
      'automation webhook stream deck actions';

  @override
  String get mediaSearch => 'Search media by name';

  @override
  String get mediaNoMatches => 'No matching media';

  @override
  String get mediaPreview => 'Preview';

  @override
  String get mediaPreviewUnavailable => 'Preview unavailable for this file.';

  @override
  String get mediaPreviewPlay => 'Play';

  @override
  String get mediaPreviewStop => 'Stop';

  @override
  String get mediaRename => 'Rename';

  @override
  String get mediaDisplayName => 'Display name';

  @override
  String get mediaRenameInvalid =>
      'Enter a name without slashes or control characters.';

  @override
  String get mediaRenameFailed => 'Could not save the new name.';

  @override
  String get liveSaveFailed => 'Could not save changes to disk. Try again.';

  @override
  String get liveLoadFailed =>
      'Could not load this tool. Reopen Airstream to try again.';

  @override
  String get liveCopyFailed => 'Could not copy to the clipboard. Try again.';

  @override
  String get liveCopied => 'Copied to clipboard.';

  @override
  String liveNumberRange(int minimum, int maximum) {
    return 'Enter a number from $minimum to $maximum.';
  }

  @override
  String get pollEndConfirm => 'End the poll and stop accepting votes?';

  @override
  String get pollEndBeforeStarting =>
      'End the current poll before starting a saved poll.';

  @override
  String get pollNoSavedSetups => 'No saved polls yet.';

  @override
  String get giveawayOpen => 'Entries open';

  @override
  String giveawayJoinHint(String keyword) {
    return 'Type $keyword in chat to enter.';
  }

  @override
  String get giveawayKeywordRequired =>
      'Enter a keyword to start the giveaway.';

  @override
  String get giveawayNoEligibleEntrants =>
      'No eligible participants to draw from.';

  @override
  String get giveawayRedrawConfirm => 'Draw again and announce the new result?';

  @override
  String giveawayRedrawMany(int count) {
    return 'Draw $count more';
  }

  @override
  String get giveawayClearConfirm =>
      'Clear this giveaway from the live tools and OBS?';

  @override
  String get goalsEmpty => 'No goals yet.';

  @override
  String get clockReady => 'Ready';

  @override
  String get clockAdjustHint =>
      'Start the countdown to adjust the time remaining.';

  @override
  String get clockResetConfirm =>
      'Reset the timer and discard its current time?';

  @override
  String get subathonAdjustHint =>
      'Start the subathon to adjust the time remaining.';

  @override
  String get galleryInstalling => 'Installing…';

  @override
  String get galleryInstalled => 'Template added. Find it under the gallery.';

  @override
  String get galleryInstallFailed =>
      'Could not install the gallery template. Check the Templates folder and try again.';

  @override
  String get templateImporting => 'Importing…';

  @override
  String get templateImportFailed =>
      'Could not import the template. Check the ZIP and the Templates folder.';

  @override
  String get templateExporting => 'Exporting…';

  @override
  String get templateExportFailed =>
      'Could not export the template. Check the destination folder and try again.';

  @override
  String get templateResetConfirm =>
      'Restore the original values for all fields in this template?';

  @override
  String get templateFieldMediaEmpty =>
      'Add a compatible file in OBS and overlay → Media library.';

  @override
  String get templateFieldMediaMissing =>
      'The selected media is unavailable. Choose another file or select None.';

  @override
  String templateFieldNumberInvalid(String range, String min, String max) {
    String _temp0 = intl.Intl.selectLogic(
      range,
      {
        'both': 'Enter a number from $min to $max.',
        'min': 'Enter a number of at least $min.',
        'max': 'Enter a number of at most $max.',
        'other': 'Enter a valid number.',
      },
    );
    return '$_temp0';
  }

  @override
  String mediaDeleteConfirm(String name) {
    return 'Delete “$name” from the media library? It will also be unavailable in overlays and sounds that use it.';
  }

  @override
  String get mediaDeleteFailed =>
      'Could not delete the media file. Check the media library and try again.';

  @override
  String get mediaImportFailed =>
      'Could not add the file. Check file access and available disk space.';

  @override
  String get mediaPreviewCloseFailed => 'Could not close the audio preview.';

  @override
  String get mediaLoadFailed =>
      'Could not load the media library. Reopen Airstream to try again.';

  @override
  String get mediaWorking => 'Working…';

  @override
  String get mediaEmpty => 'Use Add files to import images, videos, or sounds.';

  @override
  String overlayStyleReplaceConfirm(String name) {
    return 'Replace the current look of chat and alerts with “$name”?';
  }

  @override
  String get overlayStyleReplace => 'Replace style';

  @override
  String settingsRemoveChannel(String channel) {
    return 'Remove the saved channel or stream for $channel?';
  }

  @override
  String get settingsStartChatHelp => 'Enable at least one platform.';

  @override
  String get settingsDualYoutubeHelp =>
      'Enter two different YouTube URLs to enable the connection.';

  @override
  String get settingsDisconnectObs => 'Disconnect from OBS?';

  @override
  String get settingsOverlayReady => 'Overlay server is running';

  @override
  String get settingsChatLogOpenFailed =>
      'Could not open the chat log folder. Check access to your Documents folder.';

  @override
  String get settingsRemoveAlertTier => 'Remove this alert tier?';

  @override
  String settingsAlertTierLimit(int count) {
    return 'Limit reached ($count tiers). Remove a tier to add another.';
  }

  @override
  String get settingsImportCouldNotApply =>
      'Could not import settings. Check that the file is readable and try again.';

  @override
  String get settingsImportReviewTitle => 'Review settings backup';

  @override
  String settingsImportSummary(
      int fields, int profiles, String channels, String obs) {
    String _temp0 = intl.Intl.selectLogic(
      channels,
      {
        'included': 'Included',
        'other': 'Not included',
      },
    );
    String _temp1 = intl.Intl.selectLogic(
      obs,
      {
        'included': 'Included',
        'other': 'Not included',
      },
    );
    return 'Settings fields: $fields\nProfiles: $profiles\nChannels: $_temp0\nOBS: $_temp1';
  }

  @override
  String get settingsImportReviewWarning =>
      'This replaces your settings and saved profiles. Settings missing from the file may return to their defaults.';

  @override
  String get settingsImportReplace => 'Replace my settings';

  @override
  String get settingsImportProfileName => 'Before import';

  @override
  String settingsImportSaveProfile(String name) {
    return 'Keep my current setup as the profile “$name”';
  }

  @override
  String get settingsImportProfileFull =>
      'The backup already fills all profile slots.';

  @override
  String get settingsImportProfileFailed =>
      'Settings were replaced, but the profile with your previous setup could not be saved.';

  @override
  String get profileOverwriteTitle => 'Replace saved profile?';

  @override
  String get profileApplyTitle =>
      'Replace your current setup with this profile?';

  @override
  String get profileNameRequired => 'Enter a profile name to save.';

  @override
  String profileLimit(int count) {
    return 'All $count profile slots are in use. Delete one or enter an existing name.';
  }

  @override
  String get shortcutRecording => 'Listening. Press Esc to cancel.';

  @override
  String get recentAlertsLoadFailed =>
      'Could not load recent alerts. Reopen Airstream to retry.';

  @override
  String get alertQueueNoActive => 'No alert is playing.';

  @override
  String get alertQueueNoPending => 'No alerts are waiting.';

  @override
  String get alertQueueClearPrompt =>
      'Remove the waiting alerts from all open alerts pages?';

  @override
  String get sessionExportSaving => 'Saving CSV…';

  @override
  String get sessionExportSaved => 'CSV saved.';

  @override
  String get sessionNoChatExport => 'No chat messages to export yet.';

  @override
  String get sessionNoParticipantsExport => 'No participants to export yet.';

  @override
  String get clockModeChangeConfirm =>
      'Change mode and discard the timer’s current time?';

  @override
  String get clockModeChange => 'Change mode';

  @override
  String pollDeleteSetupConfirm(String name) {
    return 'Delete the saved poll “$name”?';
  }

  @override
  String get giveawayClearHistoryConfirm => 'Clear all giveaway history?';

  @override
  String get queueSaveFailed => 'Could not save the queue. Try again.';

  @override
  String get giveawayHistorySaveFailed =>
      'Could not save the giveaway history. Try again.';

  @override
  String get templatePreviewServerOff =>
      'Turn on the overlay server in OBS settings to preview this template.';

  @override
  String get styleTextLayout => 'Text layout';

  @override
  String get styleResetDefault => 'Reset to default';

  @override
  String get styleDefaultsRestored => 'Defaults restored.';

  @override
  String get styleNeedsBubbles =>
      'Turn on bubbles to see their opacity, corners and shadow.';

  @override
  String get styleReadabilityHelp => 'Brightens low-contrast name colors.';

  @override
  String get styleLowContrast => 'Low contrast against the chat background.';

  @override
  String get nameColorHexFormat =>
      'Use #RGB or #RRGGBB, with or without #. In #AARRGGBB, alpha is ignored.';

  @override
  String get nameColorHexInvalid => 'Enter a valid hex color.';

  @override
  String alertTierDuplicate(String amount) {
    return 'Another tier already uses $amount.';
  }

  @override
  String get sidebarStatusConnected => 'Connected';

  @override
  String get sidebarStatusPartial => 'Partially connected';

  @override
  String get sidebarStatusFailed => 'Connection failed';

  @override
  String get channelEmptyHelp => 'Enter a channel to start.';

  @override
  String get channelTargetRequired => 'Enter a valid channel or link first.';

  @override
  String get channelInvalidYoutube =>
      'Use a YouTube @handle, channel ID, video ID, or YouTube link.';

  @override
  String channelInvalidName(String platform) {
    return 'Use a $platform channel name or a link to its channel page.';
  }

  @override
  String channelInclude(String platform) {
    return 'Include $platform when starting chat';
  }

  @override
  String channelReconnecting(String platform) {
    return '$platform: reconnecting automatically…';
  }

  @override
  String get audioOutputTitle => 'Audio output';

  @override
  String get audioOutputDescription =>
      'Where the voice reader and sounds play. With SteelSeries Sonar or a similar mixer, choose its Chat or Media device to turn AirStream down without turning the game down.';

  @override
  String get audioOutputDevice => 'Device';

  @override
  String get audioOutputDefault => 'Windows default';

  @override
  String audioOutputMissing(String device) {
    return '$device (not connected)';
  }

  @override
  String get audioOutputMissingHelp =>
      'That device is not connected, so AirStream is using the Windows default.';

  @override
  String get audioOutputFormatsHelp =>
      'WAV sounds and the voice reader use this device. MP3 and OGG files still play on the Windows default.';
}
