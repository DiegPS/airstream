import 'package:airstream/application/chat_giveaway.dart';
import 'package:airstream/application/live_clock.dart';
import 'package:airstream/application/saved_poll.dart';
import 'package:airstream/application/chat_queue.dart';
import 'package:airstream/models/chat_message.dart';
import 'chat_fonts.dart';
import 'chat_reading_options.dart';
import 'name_color_mode.dart';
import 'settings_model_codec.dart';

const defaultProviderEventBannerKinds = <String>[
  'raid',
  'unraid',
  'pinnedMessage',
  'unpinnedMessage',
  'poll',
  'reward',
  'support',
  'host',
  'goal',
  'notice',
  'modiversary',
  'viewerMilestone',
  'watchStreak',
  'sharedChat',
  'roomState',
  'streamOnline',
  'streamOffline',
  'unknown',
];

const allAlertPlatforms = {'youtube', 'twitch', 'kick'};

/// All persisted settings for the app.
class SettingsModel {
  final bool rulesEnabled;
  final bool rulesWebhookEnabled;
  final String rulesWebhookToken;
  final List<Map<String, dynamic>> rules;
  final Map<String, int> ruleCounters;
  final String appLanguageCode;

  // Platform connections
  final String youtubeHandle;
  final String youtubeLiveId;
  final bool youtubeDualStreamEnabled;
  final String youtubeHorizontalUrl;
  final String youtubeVerticalUrl;
  final String twitchChannel;
  final String kickSlug;
  final bool youtubeEnabled;
  final bool twitchEnabled;
  final bool kickEnabled;

  // Overlay visual
  final double fontSize;
  final double bgOpacity;
  final double messageOpacity;
  final bool showAvatars;
  final bool showPlatformIcons;
  final bool showBadges;
  final bool showYoutubeStreamBadges;
  final bool showTimestamp;

  // Message design
  final bool showBubble;
  final bool showBubbleShadow;
  final double borderRadius;
  final double messageGap;
  final String chatTextAlign;
  final double chatMaxMessageWidth;
  final double chatHorizontalPadding;
  final double chatLineHeight;
  final double chatFontWeight;
  final String chatFontFamily;
  final bool chatFontInstalledOnly;
  final NameColorMode nameColorMode;
  final String nameColorSingle;
  final bool nameRoleColors;
  final bool nameReadability;
  final bool chatTextShadow;
  final double chatTextStroke;
  final int maxMessages;
  final List<String> providerEventBannerKinds;
  final int providerEventBannerSeconds;

  // Filtering
  final List<String> blockedUsers;
  final List<String> blockedWords;
  final bool highlightMentions;
  final List<String> highlightWords;
  final Map<HighlightKind, String> highlightSounds;
  final bool highlightFirstMessages;
  final bool saveChatLog;
  final String shortcutSilenceTts;
  final String shortcutToggleTts;
  final Map<String, Map<String, dynamic>> profiles;

  // TTS
  final bool ttsEnabled;
  final Set<TtsRole> ttsRoles;
  final bool ttsAlwaysReadSupport;
  final Set<Platform> ttsPlatforms;
  final TtsLinks ttsLinks;
  final bool ttsSkipEmoteOnly;
  final bool ttsCommandMode;
  final bool ttsCommandIgnoreCase;
  final String ttsCommandPrefix;
  final String ttsSeparatorText;
  final String ttsModelId;
  final String ttsVoice;
  final String ttsLanguage;
  final double ttsSpeed;
  final int ttsSteps;
  final int ttsUserCooldownSeconds;
  final List<String> ttsIgnoredUsers;
  final int ttsMaxCharacters;
  final String ttsReferenceAudioPath;
  final String ttsReferenceText;

  // Local speech tools
  final bool liveCaptionsEnabled;
  final String liveCaptionsModelId;
  final String liveCaptionsSourceLanguage;
  final String liveCaptionsTargetLanguage;
  final bool liveCaptionsOverlayEnabled;
  final bool liveCaptionsDenoiseEnabled;
  final bool voiceCommandsEnabled;
  final String voiceCommandsWakeWord;

  // OBS overlay server
  final int overlayPort;
  final bool overlayEnabled;
  final bool overlayChromaMode;
  final String overlayChromaColor;
  final bool overlayShowGrid;
  final bool overlayHideScrollbar;
  final double overlayFontSize;
  final double overlayBgOpacity;
  final double overlayMessageOpacity;
  final bool overlayShowAvatars;
  final bool overlayShowPlatformIcons;
  final bool overlayShowBadges;
  final bool overlayShowYoutubeStreamBadges;
  final bool overlayShowTimestamp;
  final double overlayTextStroke;
  final String overlayTextStrokeColor;
  final double overlayLineHeight;
  final double overlayMessageGap;
  final double overlayFontWeight;
  final double overlayBorderRadius;
  final bool overlayTextShadow;
  final bool overlayShowBubble;
  final bool overlaySuperChatBarEnabled;
  final String overlaySuperChatBarColor;
  final double overlaySuperChatBarWidth;
  final int overlayMaxMessages;
  final int overlayMessageTtlSeconds;
  final String overlayAnimation;
  final double overlayAnimationDuration;
  final String overlayTextAlign;
  final bool overlayTwitchBubbleAccent;
  final bool overlayKickBubbleAccent;
  final bool overlayThreeDEnabled;
  final double overlayPerspective;
  final double overlayRotateX;
  final double overlayRotateY;
  final double overlayRotateZ;
  final double overlaySkewX;
  final double overlayScale;
  final double alertFontSize;
  final int alertDisplaySeconds;
  final Set<String> alertPlatforms;
  final String featuredPosition;
  final int featuredFontScale;
  final int featuredSeconds;
  final bool alertShowAvatars;
  final List<String> alertDisabledTypes;
  final String alertPosition;
  final String alertLayout;
  final String alertAnimation;
  final int subathonSecondsPerSub;
  final int subathonSecondsPer100Bits;
  final int subathonSecondsPer100Kicks;
  final int subathonMaxRemainingMinutes;
  final int subathonStartMinutes;
  final String subathonPhase;
  final int subathonEndsAtMs;
  final int subathonRemainingMs;
  final Map<String, Map<String, dynamic>> mediaLibrary;
  final Map<String, Map<String, dynamic>> goals;
  final LiveClock clock;
  final List<SavedPoll> savedPolls;
  final List<GiveawayRound> giveawayHistory;
  final QueueOptions queueOptions;
  final QueueState queueState;
  final Map<String, Map<String, dynamic>> alertTypeOptions;
  final int alertSoundVolume;

  /// Windows playback device name for voice and sounds; empty = system default.
  final String audioOutputDevice;

  /// Starts the chat when Airstream opens.
  final bool connectChatOnLaunch;

  // OBS integration
  final bool obsEnabled;

  /// Connects to OBS when Airstream opens.
  final bool obsConnectOnLaunch;
  final String obsHost;
  final String obsPassword;
  final bool obsShowStreamState;
  final bool obsShowCurrentScene;
  final bool obsShowBitrate;
  final bool obsShowFps;
  final bool obsShowDroppedFrames;
  final bool obsShowRecordingState;
  final bool obsShowRecordingDuration;
  final bool obsShowRecordingSize;

  const SettingsModel({
    this.appLanguageCode = 'en',
    this.youtubeHandle = '',
    this.youtubeLiveId = '',
    this.youtubeDualStreamEnabled = false,
    this.youtubeHorizontalUrl = '',
    this.youtubeVerticalUrl = '',
    this.twitchChannel = '',
    this.kickSlug = '',
    this.youtubeEnabled = true,
    this.twitchEnabled = true,
    this.kickEnabled = true,
    this.fontSize = 14.0,
    this.bgOpacity = 0.4,
    this.messageOpacity = 1.0,
    this.showAvatars = true,
    this.showPlatformIcons = true,
    this.showBadges = true,
    this.showYoutubeStreamBadges = true,
    this.showTimestamp = false,
    this.showBubble = true,
    this.showBubbleShadow = true,
    this.borderRadius = 8.0,
    this.messageGap = 4.0,
    this.chatTextAlign = 'left',
    this.chatMaxMessageWidth = 0.82,
    this.chatHorizontalPadding = 24.0,
    this.chatLineHeight = 1.5,
    this.chatFontWeight = 400.0,
    this.chatFontFamily = ChatFonts.defaultFamily,
    this.chatFontInstalledOnly = false,
    this.nameColorMode = NameColorMode.platform,
    this.nameColorSingle = defaultNameColorSingle,
    this.nameRoleColors = true,
    this.nameReadability = true,
    this.chatTextShadow = false,
    this.chatTextStroke = 0.0,
    this.maxMessages = 200,
    this.providerEventBannerKinds = defaultProviderEventBannerKinds,
    this.providerEventBannerSeconds = 6,
    this.blockedUsers = const [],
    this.blockedWords = const [],
    this.highlightMentions = true,
    this.highlightWords = const [],
    this.highlightSounds = HighlightSounds.defaults,
    this.highlightFirstMessages = true,
    this.saveChatLog = false,
    this.shortcutSilenceTts = '',
    this.shortcutToggleTts = '',
    this.profiles = const {},
    this.ttsEnabled = false,
    this.ttsRoles = const {TtsRole.everyone},
    this.ttsAlwaysReadSupport = false,
    this.ttsPlatforms = const {
      Platform.youtube,
      Platform.twitch,
      Platform.kick
    },
    this.ttsLinks = TtsLinks.read,
    this.ttsSkipEmoteOnly = false,
    this.ttsCommandMode = false,
    this.ttsCommandIgnoreCase = true,
    this.ttsCommandPrefix = '!v',
    this.ttsSeparatorText = '',
    this.ttsModelId = 'supertonic-3-hybrid',
    this.ttsVoice = 'M1',
    this.ttsLanguage = 'es',
    this.ttsSpeed = 1.05,
    this.ttsSteps = 8,
    this.ttsUserCooldownSeconds = 0,
    this.ttsIgnoredUsers = const [],
    this.ttsMaxCharacters = ttsMaxCharactersLimit,
    this.ttsReferenceAudioPath = '',
    this.ttsReferenceText = '',
    this.liveCaptionsEnabled = false,
    this.liveCaptionsModelId = 'canary-180m-int8',
    this.liveCaptionsSourceLanguage = 'es',
    this.liveCaptionsTargetLanguage = 'es',
    this.liveCaptionsOverlayEnabled = true,
    this.liveCaptionsDenoiseEnabled = true,
    this.voiceCommandsEnabled = false,
    this.voiceCommandsWakeWord = 'airstream',
    this.overlayPort = defaultOverlayPort,
    this.overlayEnabled = false,
    this.overlayChromaMode = false,
    this.overlayChromaColor = '#00FF00',
    this.overlayShowGrid = false,
    this.overlayHideScrollbar = false,
    this.overlayFontSize = 14.0,
    this.overlayBgOpacity = 0.0,
    this.overlayMessageOpacity = 0.45,
    this.overlayShowAvatars = true,
    this.overlayShowPlatformIcons = true,
    this.overlayShowBadges = true,
    this.overlayShowYoutubeStreamBadges = true,
    this.overlayShowTimestamp = false,
    this.overlayTextStroke = 0.0,
    this.overlayTextStrokeColor = '#000000',
    this.overlayLineHeight = 1.5,
    this.overlayMessageGap = 15.0,
    this.overlayFontWeight = 400.0,
    this.overlayBorderRadius = 16.0,
    this.overlayTextShadow = false,
    this.overlayShowBubble = true,
    this.overlaySuperChatBarEnabled = true,
    this.overlaySuperChatBarColor = '#1DE9B6',
    this.overlaySuperChatBarWidth = 3.0,
    this.overlayMaxMessages = 100,
    this.overlayMessageTtlSeconds = 20,
    this.overlayAnimation = 'slide-up',
    this.overlayAnimationDuration = 0.4,
    this.overlayTextAlign = 'left',
    this.overlayTwitchBubbleAccent = true,
    this.overlayKickBubbleAccent = true,
    this.overlayThreeDEnabled = false,
    this.overlayPerspective = 1000.0,
    this.overlayRotateX = 0.0,
    this.overlayRotateY = 0.0,
    this.overlayRotateZ = 0.0,
    this.overlaySkewX = 0.0,
    this.overlayScale = 1.0,
    this.alertFontSize = 28.0,
    this.alertDisplaySeconds = 7,
    this.alertPlatforms = allAlertPlatforms,
    this.featuredPosition = 'bottom',
    this.featuredFontScale = 100,
    this.featuredSeconds = 7,
    this.alertShowAvatars = true,
    this.alertDisabledTypes = const [],
    this.alertPosition = 'center',
    this.alertLayout = 'row',
    this.alertAnimation = 'pop',
    this.subathonSecondsPerSub = 60,
    this.subathonSecondsPer100Bits = 60,
    this.subathonSecondsPer100Kicks = 60,
    this.subathonMaxRemainingMinutes = 0,
    this.subathonStartMinutes = 60,
    this.subathonPhase = 'idle',
    this.subathonEndsAtMs = 0,
    this.subathonRemainingMs = 0,
    this.mediaLibrary = const {},
    this.goals = const {},
    this.clock = const LiveClock(),
    this.savedPolls = const [],
    this.giveawayHistory = const [],
    this.queueOptions = const QueueOptions(),
    this.queueState = const QueueState(),
    this.rulesEnabled = true,
    this.rulesWebhookEnabled = false,
    this.rulesWebhookToken = '',
    this.rules = const [],
    this.ruleCounters = const {},
    this.alertTypeOptions = const {},
    this.alertSoundVolume = 70,
    this.audioOutputDevice = '',
    this.connectChatOnLaunch = false,
    this.obsEnabled = false,
    this.obsConnectOnLaunch = false,
    this.obsHost = 'localhost:4455',
    this.obsPassword = '',
    this.obsShowStreamState = true,
    this.obsShowCurrentScene = true,
    this.obsShowBitrate = true,
    this.obsShowFps = true,
    this.obsShowDroppedFrames = true,
    this.obsShowRecordingState = true,
    this.obsShowRecordingDuration = true,
    this.obsShowRecordingSize = false,
  });

  SettingsModel copyWith({
    String? appLanguageCode,
    String? youtubeHandle,
    String? youtubeLiveId,
    bool? youtubeDualStreamEnabled,
    String? youtubeHorizontalUrl,
    String? youtubeVerticalUrl,
    String? twitchChannel,
    String? kickSlug,
    bool? youtubeEnabled,
    bool? twitchEnabled,
    bool? kickEnabled,
    double? fontSize,
    double? bgOpacity,
    double? messageOpacity,
    bool? showAvatars,
    bool? showPlatformIcons,
    bool? showBadges,
    bool? showYoutubeStreamBadges,
    bool? showTimestamp,
    bool? showBubble,
    bool? showBubbleShadow,
    double? borderRadius,
    double? messageGap,
    String? chatTextAlign,
    double? chatMaxMessageWidth,
    double? chatHorizontalPadding,
    double? chatLineHeight,
    double? chatFontWeight,
    String? chatFontFamily,
    bool? chatFontInstalledOnly,
    NameColorMode? nameColorMode,
    String? nameColorSingle,
    bool? nameRoleColors,
    bool? nameReadability,
    bool? chatTextShadow,
    double? chatTextStroke,
    int? maxMessages,
    List<String>? providerEventBannerKinds,
    int? providerEventBannerSeconds,
    List<String>? blockedUsers,
    List<String>? blockedWords,
    bool? highlightMentions,
    List<String>? highlightWords,
    Map<HighlightKind, String>? highlightSounds,
    bool? highlightFirstMessages,
    bool? saveChatLog,
    String? shortcutSilenceTts,
    String? shortcutToggleTts,
    Map<String, Map<String, dynamic>>? profiles,
    bool? ttsEnabled,
    Set<TtsRole>? ttsRoles,
    bool? ttsAlwaysReadSupport,
    Set<Platform>? ttsPlatforms,
    TtsLinks? ttsLinks,
    bool? ttsSkipEmoteOnly,
    bool? ttsCommandMode,
    bool? ttsCommandIgnoreCase,
    String? ttsCommandPrefix,
    String? ttsSeparatorText,
    String? ttsModelId,
    String? ttsVoice,
    String? ttsLanguage,
    double? ttsSpeed,
    int? ttsSteps,
    int? ttsUserCooldownSeconds,
    List<String>? ttsIgnoredUsers,
    int? ttsMaxCharacters,
    String? ttsReferenceAudioPath,
    String? ttsReferenceText,
    bool? liveCaptionsEnabled,
    String? liveCaptionsModelId,
    String? liveCaptionsSourceLanguage,
    String? liveCaptionsTargetLanguage,
    bool? liveCaptionsOverlayEnabled,
    bool? liveCaptionsDenoiseEnabled,
    bool? voiceCommandsEnabled,
    String? voiceCommandsWakeWord,
    int? overlayPort,
    bool? overlayEnabled,
    bool? overlayChromaMode,
    String? overlayChromaColor,
    bool? overlayShowGrid,
    bool? overlayHideScrollbar,
    double? overlayFontSize,
    double? overlayBgOpacity,
    double? overlayMessageOpacity,
    bool? overlayShowAvatars,
    bool? overlayShowPlatformIcons,
    bool? overlayShowBadges,
    bool? overlayShowYoutubeStreamBadges,
    bool? overlayShowTimestamp,
    double? overlayTextStroke,
    String? overlayTextStrokeColor,
    double? overlayLineHeight,
    double? overlayMessageGap,
    double? overlayFontWeight,
    double? overlayBorderRadius,
    bool? overlayTextShadow,
    bool? overlayShowBubble,
    bool? overlaySuperChatBarEnabled,
    String? overlaySuperChatBarColor,
    double? overlaySuperChatBarWidth,
    int? overlayMaxMessages,
    int? overlayMessageTtlSeconds,
    String? overlayAnimation,
    double? overlayAnimationDuration,
    String? overlayTextAlign,
    bool? overlayTwitchBubbleAccent,
    bool? overlayKickBubbleAccent,
    bool? overlayThreeDEnabled,
    double? overlayPerspective,
    double? overlayRotateX,
    double? overlayRotateY,
    double? overlayRotateZ,
    double? overlaySkewX,
    double? overlayScale,
    double? alertFontSize,
    int? alertDisplaySeconds,
    Set<String>? alertPlatforms,
    String? featuredPosition,
    int? featuredFontScale,
    int? featuredSeconds,
    bool? alertShowAvatars,
    List<String>? alertDisabledTypes,
    String? alertPosition,
    String? alertLayout,
    String? alertAnimation,
    int? subathonSecondsPerSub,
    int? subathonSecondsPer100Bits,
    int? subathonSecondsPer100Kicks,
    int? subathonMaxRemainingMinutes,
    int? subathonStartMinutes,
    String? subathonPhase,
    int? subathonEndsAtMs,
    int? subathonRemainingMs,
    Map<String, Map<String, dynamic>>? mediaLibrary,
    Map<String, Map<String, dynamic>>? goals,
    LiveClock? clock,
    List<SavedPoll>? savedPolls,
    List<GiveawayRound>? giveawayHistory,
    QueueOptions? queueOptions,
    QueueState? queueState,
    bool? rulesEnabled,
    bool? rulesWebhookEnabled,
    String? rulesWebhookToken,
    List<Map<String, dynamic>>? rules,
    Map<String, int>? ruleCounters,
    Map<String, Map<String, dynamic>>? alertTypeOptions,
    int? alertSoundVolume,
    String? audioOutputDevice,
    bool? connectChatOnLaunch,
    bool? obsEnabled,
    bool? obsConnectOnLaunch,
    String? obsHost,
    String? obsPassword,
    bool? obsShowStreamState,
    bool? obsShowCurrentScene,
    bool? obsShowBitrate,
    bool? obsShowFps,
    bool? obsShowDroppedFrames,
    bool? obsShowRecordingState,
    bool? obsShowRecordingDuration,
    bool? obsShowRecordingSize,
  }) =>
      SettingsModel(
        appLanguageCode: appLanguageCode ?? this.appLanguageCode,
        youtubeHandle: youtubeHandle ?? this.youtubeHandle,
        youtubeLiveId: youtubeLiveId ?? this.youtubeLiveId,
        youtubeDualStreamEnabled:
            youtubeDualStreamEnabled ?? this.youtubeDualStreamEnabled,
        youtubeHorizontalUrl: youtubeHorizontalUrl ?? this.youtubeHorizontalUrl,
        youtubeVerticalUrl: youtubeVerticalUrl ?? this.youtubeVerticalUrl,
        twitchChannel: twitchChannel ?? this.twitchChannel,
        kickSlug: kickSlug ?? this.kickSlug,
        youtubeEnabled: youtubeEnabled ?? this.youtubeEnabled,
        twitchEnabled: twitchEnabled ?? this.twitchEnabled,
        kickEnabled: kickEnabled ?? this.kickEnabled,
        fontSize: fontSize ?? this.fontSize,
        bgOpacity: bgOpacity ?? this.bgOpacity,
        messageOpacity: messageOpacity ?? this.messageOpacity,
        showAvatars: showAvatars ?? this.showAvatars,
        showPlatformIcons: showPlatformIcons ?? this.showPlatformIcons,
        showBadges: showBadges ?? this.showBadges,
        showYoutubeStreamBadges:
            showYoutubeStreamBadges ?? this.showYoutubeStreamBadges,
        showTimestamp: showTimestamp ?? this.showTimestamp,
        showBubble: showBubble ?? this.showBubble,
        showBubbleShadow: showBubbleShadow ?? this.showBubbleShadow,
        borderRadius: borderRadius ?? this.borderRadius,
        messageGap: messageGap ?? this.messageGap,
        chatTextAlign: chatTextAlign ?? this.chatTextAlign,
        chatMaxMessageWidth: chatMaxMessageWidth ?? this.chatMaxMessageWidth,
        chatHorizontalPadding:
            chatHorizontalPadding ?? this.chatHorizontalPadding,
        chatLineHeight: chatLineHeight ?? this.chatLineHeight,
        chatFontWeight: chatFontWeight ?? this.chatFontWeight,
        chatFontFamily: chatFontFamily ?? this.chatFontFamily,
        chatFontInstalledOnly:
            chatFontInstalledOnly ?? this.chatFontInstalledOnly,
        nameColorMode: nameColorMode ?? this.nameColorMode,
        nameColorSingle: nameColorSingle ?? this.nameColorSingle,
        nameRoleColors: nameRoleColors ?? this.nameRoleColors,
        nameReadability: nameReadability ?? this.nameReadability,
        chatTextShadow: chatTextShadow ?? this.chatTextShadow,
        chatTextStroke: chatTextStroke ?? this.chatTextStroke,
        maxMessages: maxMessages ?? this.maxMessages,
        providerEventBannerKinds:
            providerEventBannerKinds ?? this.providerEventBannerKinds,
        providerEventBannerSeconds:
            providerEventBannerSeconds ?? this.providerEventBannerSeconds,
        blockedUsers: blockedUsers ?? this.blockedUsers,
        blockedWords: blockedWords ?? this.blockedWords,
        highlightMentions: highlightMentions ?? this.highlightMentions,
        highlightWords: highlightWords ?? this.highlightWords,
        highlightSounds: highlightSounds ?? this.highlightSounds,
        highlightFirstMessages:
            highlightFirstMessages ?? this.highlightFirstMessages,
        saveChatLog: saveChatLog ?? this.saveChatLog,
        shortcutSilenceTts: shortcutSilenceTts ?? this.shortcutSilenceTts,
        shortcutToggleTts: shortcutToggleTts ?? this.shortcutToggleTts,
        profiles: profiles ?? this.profiles,
        ttsEnabled: ttsEnabled ?? this.ttsEnabled,
        ttsRoles: ttsRoles ?? this.ttsRoles,
        ttsAlwaysReadSupport: ttsAlwaysReadSupport ?? this.ttsAlwaysReadSupport,
        ttsPlatforms: ttsPlatforms ?? this.ttsPlatforms,
        ttsLinks: ttsLinks ?? this.ttsLinks,
        ttsSkipEmoteOnly: ttsSkipEmoteOnly ?? this.ttsSkipEmoteOnly,
        ttsCommandMode: ttsCommandMode ?? this.ttsCommandMode,
        ttsCommandIgnoreCase: ttsCommandIgnoreCase ?? this.ttsCommandIgnoreCase,
        ttsCommandPrefix: ttsCommandPrefix ?? this.ttsCommandPrefix,
        ttsSeparatorText: ttsSeparatorText ?? this.ttsSeparatorText,
        ttsModelId: ttsModelId ?? this.ttsModelId,
        ttsVoice: ttsVoice ?? this.ttsVoice,
        ttsLanguage: ttsLanguage ?? this.ttsLanguage,
        ttsSpeed: ttsSpeed ?? this.ttsSpeed,
        ttsSteps: ttsSteps ?? this.ttsSteps,
        ttsUserCooldownSeconds:
            ttsUserCooldownSeconds ?? this.ttsUserCooldownSeconds,
        ttsIgnoredUsers: ttsIgnoredUsers ?? this.ttsIgnoredUsers,
        ttsMaxCharacters: ttsMaxCharacters ?? this.ttsMaxCharacters,
        ttsReferenceAudioPath:
            ttsReferenceAudioPath ?? this.ttsReferenceAudioPath,
        ttsReferenceText: ttsReferenceText ?? this.ttsReferenceText,
        liveCaptionsEnabled: liveCaptionsEnabled ?? this.liveCaptionsEnabled,
        liveCaptionsModelId: liveCaptionsModelId ?? this.liveCaptionsModelId,
        liveCaptionsSourceLanguage:
            liveCaptionsSourceLanguage ?? this.liveCaptionsSourceLanguage,
        liveCaptionsTargetLanguage:
            liveCaptionsTargetLanguage ?? this.liveCaptionsTargetLanguage,
        liveCaptionsOverlayEnabled:
            liveCaptionsOverlayEnabled ?? this.liveCaptionsOverlayEnabled,
        liveCaptionsDenoiseEnabled:
            liveCaptionsDenoiseEnabled ?? this.liveCaptionsDenoiseEnabled,
        voiceCommandsEnabled: voiceCommandsEnabled ?? this.voiceCommandsEnabled,
        voiceCommandsWakeWord:
            voiceCommandsWakeWord ?? this.voiceCommandsWakeWord,
        overlayPort: overlayPort ?? this.overlayPort,
        overlayEnabled: overlayEnabled ?? this.overlayEnabled,
        overlayChromaMode: overlayChromaMode ?? this.overlayChromaMode,
        overlayChromaColor: overlayChromaColor ?? this.overlayChromaColor,
        overlayShowGrid: overlayShowGrid ?? this.overlayShowGrid,
        overlayHideScrollbar: overlayHideScrollbar ?? this.overlayHideScrollbar,
        overlayFontSize: overlayFontSize ?? this.overlayFontSize,
        overlayBgOpacity: overlayBgOpacity ?? this.overlayBgOpacity,
        overlayMessageOpacity:
            overlayMessageOpacity ?? this.overlayMessageOpacity,
        overlayShowAvatars: overlayShowAvatars ?? this.overlayShowAvatars,
        overlayShowPlatformIcons:
            overlayShowPlatformIcons ?? this.overlayShowPlatformIcons,
        overlayShowBadges: overlayShowBadges ?? this.overlayShowBadges,
        overlayShowYoutubeStreamBadges: overlayShowYoutubeStreamBadges ??
            this.overlayShowYoutubeStreamBadges,
        overlayShowTimestamp: overlayShowTimestamp ?? this.overlayShowTimestamp,
        overlayTextStroke: overlayTextStroke ?? this.overlayTextStroke,
        overlayTextStrokeColor:
            overlayTextStrokeColor ?? this.overlayTextStrokeColor,
        overlayLineHeight: overlayLineHeight ?? this.overlayLineHeight,
        overlayMessageGap: overlayMessageGap ?? this.overlayMessageGap,
        overlayFontWeight: overlayFontWeight ?? this.overlayFontWeight,
        overlayBorderRadius: overlayBorderRadius ?? this.overlayBorderRadius,
        overlayTextShadow: overlayTextShadow ?? this.overlayTextShadow,
        overlayShowBubble: overlayShowBubble ?? this.overlayShowBubble,
        overlaySuperChatBarEnabled:
            overlaySuperChatBarEnabled ?? this.overlaySuperChatBarEnabled,
        overlaySuperChatBarColor:
            overlaySuperChatBarColor ?? this.overlaySuperChatBarColor,
        overlaySuperChatBarWidth:
            overlaySuperChatBarWidth ?? this.overlaySuperChatBarWidth,
        overlayMaxMessages: overlayMaxMessages ?? this.overlayMaxMessages,
        overlayMessageTtlSeconds:
            overlayMessageTtlSeconds ?? this.overlayMessageTtlSeconds,
        overlayAnimation: overlayAnimation ?? this.overlayAnimation,
        overlayAnimationDuration:
            overlayAnimationDuration ?? this.overlayAnimationDuration,
        overlayTextAlign: overlayTextAlign ?? this.overlayTextAlign,
        overlayTwitchBubbleAccent:
            overlayTwitchBubbleAccent ?? this.overlayTwitchBubbleAccent,
        overlayKickBubbleAccent:
            overlayKickBubbleAccent ?? this.overlayKickBubbleAccent,
        overlayThreeDEnabled: overlayThreeDEnabled ?? this.overlayThreeDEnabled,
        overlayPerspective: overlayPerspective ?? this.overlayPerspective,
        overlayRotateX: overlayRotateX ?? this.overlayRotateX,
        overlayRotateY: overlayRotateY ?? this.overlayRotateY,
        overlayRotateZ: overlayRotateZ ?? this.overlayRotateZ,
        overlaySkewX: overlaySkewX ?? this.overlaySkewX,
        overlayScale: overlayScale ?? this.overlayScale,
        alertFontSize: alertFontSize ?? this.alertFontSize,
        alertDisplaySeconds: alertDisplaySeconds ?? this.alertDisplaySeconds,
        alertPlatforms: alertPlatforms ?? this.alertPlatforms,
        featuredPosition: featuredPosition ?? this.featuredPosition,
        featuredFontScale: featuredFontScale ?? this.featuredFontScale,
        featuredSeconds: featuredSeconds ?? this.featuredSeconds,
        alertShowAvatars: alertShowAvatars ?? this.alertShowAvatars,
        alertDisabledTypes: alertDisabledTypes ?? this.alertDisabledTypes,
        alertPosition: alertPosition ?? this.alertPosition,
        alertLayout: alertLayout ?? this.alertLayout,
        alertAnimation: alertAnimation ?? this.alertAnimation,
        subathonSecondsPerSub:
            subathonSecondsPerSub ?? this.subathonSecondsPerSub,
        subathonSecondsPer100Bits:
            subathonSecondsPer100Bits ?? this.subathonSecondsPer100Bits,
        subathonSecondsPer100Kicks:
            subathonSecondsPer100Kicks ?? this.subathonSecondsPer100Kicks,
        subathonMaxRemainingMinutes:
            subathonMaxRemainingMinutes ?? this.subathonMaxRemainingMinutes,
        subathonStartMinutes: subathonStartMinutes ?? this.subathonStartMinutes,
        subathonPhase: subathonPhase ?? this.subathonPhase,
        subathonEndsAtMs: subathonEndsAtMs ?? this.subathonEndsAtMs,
        subathonRemainingMs: subathonRemainingMs ?? this.subathonRemainingMs,
        mediaLibrary: mediaLibrary ?? this.mediaLibrary,
        goals: goals ?? this.goals,
        clock: clock ?? this.clock,
        savedPolls: savedPolls ?? this.savedPolls,
        giveawayHistory: giveawayHistory ?? this.giveawayHistory,
        queueOptions: queueOptions ?? this.queueOptions,
        queueState: queueState ?? this.queueState,
        rulesEnabled: rulesEnabled ?? this.rulesEnabled,
        rulesWebhookEnabled: rulesWebhookEnabled ?? this.rulesWebhookEnabled,
        rulesWebhookToken: rulesWebhookToken ?? this.rulesWebhookToken,
        rules: rules ?? this.rules,
        ruleCounters: ruleCounters ?? this.ruleCounters,
        alertTypeOptions: alertTypeOptions ?? this.alertTypeOptions,
        alertSoundVolume: alertSoundVolume ?? this.alertSoundVolume,
        audioOutputDevice: audioOutputDevice ?? this.audioOutputDevice,
        connectChatOnLaunch: connectChatOnLaunch ?? this.connectChatOnLaunch,
        obsEnabled: obsEnabled ?? this.obsEnabled,
        obsConnectOnLaunch: obsConnectOnLaunch ?? this.obsConnectOnLaunch,
        obsHost: obsHost ?? this.obsHost,
        obsPassword: obsPassword ?? this.obsPassword,
        obsShowStreamState: obsShowStreamState ?? this.obsShowStreamState,
        obsShowCurrentScene: obsShowCurrentScene ?? this.obsShowCurrentScene,
        obsShowBitrate: obsShowBitrate ?? this.obsShowBitrate,
        obsShowFps: obsShowFps ?? this.obsShowFps,
        obsShowDroppedFrames: obsShowDroppedFrames ?? this.obsShowDroppedFrames,
        obsShowRecordingState:
            obsShowRecordingState ?? this.obsShowRecordingState,
        obsShowRecordingDuration:
            obsShowRecordingDuration ?? this.obsShowRecordingDuration,
        obsShowRecordingSize: obsShowRecordingSize ?? this.obsShowRecordingSize,
      );

  Map<String, dynamic> toJson() => SettingsModelCodec.toJson(this);

  factory SettingsModel.fromJson(Map<String, dynamic> source) =>
      SettingsModelCodec.fromJson(source);

  factory SettingsModel.fromJsonString(String source) =>
      SettingsModelCodec.fromJsonString(source);

  String toJsonString() => SettingsModelCodec.toJsonString(this);
}

/// Overlay port for new installs: 8080 is used by many other local servers.
const defaultOverlayPort = 18080;

/// The longest chat message the voice reader reads, in characters.
const ttsMaxCharactersLimit = 260;
