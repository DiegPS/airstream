import 'package:airstream/application/rules/rule_model.dart';
import 'dart:convert';

import 'package:airstream/models/chat_message.dart';
import 'chat_reading_options.dart';
import 'settings_model.dart';
import 'chat_fonts.dart';
import 'name_color_mode.dart';
import 'settings_input_normalizer.dart';
import 'alert_type_options.dart';
import 'goals.dart';
import 'package:airstream/application/chat_giveaway.dart';
import 'package:airstream/application/live_clock.dart';
import 'package:airstream/application/saved_poll.dart';
import 'package:airstream/application/chat_queue.dart';
import 'media_library_entries.dart';

abstract final class SettingsModelCodec {
  static Map<String, dynamic> toJson(SettingsModel model) => {
        'appLanguageCode': model.appLanguageCode,
        'youtubeHandle': model.youtubeHandle,
        'youtubeLiveId': model.youtubeLiveId,
        'youtubeDualStreamEnabled': model.youtubeDualStreamEnabled,
        'youtubeHorizontalUrl': model.youtubeHorizontalUrl,
        'youtubeVerticalUrl': model.youtubeVerticalUrl,
        'twitchChannel': model.twitchChannel,
        'kickSlug': model.kickSlug,
        'youtubeEnabled': model.youtubeEnabled,
        'twitchEnabled': model.twitchEnabled,
        'kickEnabled': model.kickEnabled,
        'fontSize': model.fontSize,
        'bgOpacity': model.bgOpacity,
        'messageOpacity': model.messageOpacity,
        'showAvatars': model.showAvatars,
        'showPlatformIcons': model.showPlatformIcons,
        'showBadges': model.showBadges,
        'showYoutubeStreamBadges': model.showYoutubeStreamBadges,
        'showTimestamp': model.showTimestamp,
        'showBubble': model.showBubble,
        'showBubbleShadow': model.showBubbleShadow,
        'borderRadius': model.borderRadius,
        'messageGap': model.messageGap,
        'chatTextAlign': model.chatTextAlign,
        'chatMaxMessageWidth': model.chatMaxMessageWidth,
        'chatHorizontalPadding': model.chatHorizontalPadding,
        'chatLineHeight': model.chatLineHeight,
        'chatFontWeight': model.chatFontWeight,
        'chatFontFamily': ChatFonts.normalize(model.chatFontFamily),
        'chatFontInstalledOnly': model.chatFontInstalledOnly,
        'nameColorMode': model.nameColorMode.name,
        'nameColorSingle': SettingsInputNormalizer.hexColor(
            model.nameColorSingle,
            fallback: defaultNameColorSingle),
        'nameRoleColors': model.nameRoleColors,
        'nameReadability': model.nameReadability,
        'chatTextShadow': model.chatTextShadow,
        'chatTextStroke': model.chatTextStroke,
        'maxMessages': model.maxMessages,
        'providerEventBannerKinds': model.providerEventBannerKinds,
        'providerEventBannerSeconds': model.providerEventBannerSeconds,
        'blockedUsers': model.blockedUsers,
        'blockedWords': model.blockedWords,
        'highlightMentions': model.highlightMentions,
        'highlightWords': model.highlightWords,
        'highlightSounds': {
          for (final kind in HighlightKind.values)
            kind.name:
                HighlightSounds.sanitizeSource(model.highlightSounds[kind]),
        },
        'highlightFirstMessages': model.highlightFirstMessages,
        'saveChatLog': model.saveChatLog,
        'shortcutSilenceTts': model.shortcutSilenceTts,
        'shortcutToggleTts': model.shortcutToggleTts,
        'profiles': model.profiles,
        'ttsEnabled': model.ttsEnabled,
        'ttsRoles': [
          for (final role in TtsRole.values)
            if (model.ttsRoles.contains(role)) role.name
        ],
        'ttsAlwaysReadSupport': model.ttsAlwaysReadSupport,
        'ttsPlatforms': [
          for (final platform in Platform.values)
            if (model.ttsPlatforms.contains(platform)) platform.name
        ],
        'ttsLinks': model.ttsLinks.name,
        'ttsSkipEmoteOnly': model.ttsSkipEmoteOnly,
        'ttsCommandMode': model.ttsCommandMode,
        'ttsCommandIgnoreCase': model.ttsCommandIgnoreCase,
        'ttsCommandPrefix': model.ttsCommandPrefix,
        'ttsSeparatorText': model.ttsSeparatorText,
        'ttsModelId': model.ttsModelId,
        'ttsVoice': model.ttsVoice,
        'ttsLanguage': model.ttsLanguage,
        'ttsSpeed': model.ttsSpeed,
        'ttsSteps': model.ttsSteps,
        'ttsUserCooldownSeconds': model.ttsUserCooldownSeconds,
        'ttsIgnoredUsers': model.ttsIgnoredUsers,
        'ttsMaxCharacters': model.ttsMaxCharacters,
        'ttsReferenceAudioPath': model.ttsReferenceAudioPath,
        'ttsReferenceText': model.ttsReferenceText,
        'liveCaptionsEnabled': model.liveCaptionsEnabled,
        'liveCaptionsModelId': model.liveCaptionsModelId,
        'liveCaptionsSourceLanguage': model.liveCaptionsSourceLanguage,
        'liveCaptionsTargetLanguage': model.liveCaptionsTargetLanguage,
        'liveCaptionsOverlayEnabled': model.liveCaptionsOverlayEnabled,
        'liveCaptionsDenoiseEnabled': model.liveCaptionsDenoiseEnabled,
        'voiceCommandsEnabled': model.voiceCommandsEnabled,
        'voiceCommandsWakeWord': model.voiceCommandsWakeWord,
        'overlayPort': model.overlayPort,
        'overlayEnabled': model.overlayEnabled,
        'overlayChromaMode': model.overlayChromaMode,
        'overlayChromaColor': model.overlayChromaColor,
        'overlayShowGrid': model.overlayShowGrid,
        'overlayHideScrollbar': model.overlayHideScrollbar,
        'overlayFontSize': model.overlayFontSize,
        'overlayBgOpacity': model.overlayBgOpacity,
        'overlayMessageOpacity': model.overlayMessageOpacity,
        'overlayShowAvatars': model.overlayShowAvatars,
        'overlayShowPlatformIcons': model.overlayShowPlatformIcons,
        'overlayShowBadges': model.overlayShowBadges,
        'overlayShowYoutubeStreamBadges': model.overlayShowYoutubeStreamBadges,
        'overlayShowTimestamp': model.overlayShowTimestamp,
        'overlayTextStroke': model.overlayTextStroke,
        'overlayTextStrokeColor': model.overlayTextStrokeColor,
        'overlayLineHeight': model.overlayLineHeight,
        'overlayMessageGap': model.overlayMessageGap,
        'overlayFontWeight': model.overlayFontWeight,
        'overlayBorderRadius': model.overlayBorderRadius,
        'overlayTextShadow': model.overlayTextShadow,
        'overlayShowBubble': model.overlayShowBubble,
        'overlaySuperChatBarEnabled': model.overlaySuperChatBarEnabled,
        'overlaySuperChatBarColor': model.overlaySuperChatBarColor,
        'overlaySuperChatBarWidth': model.overlaySuperChatBarWidth,
        'overlayMaxMessages': model.overlayMaxMessages,
        'overlayMessageTtlSeconds': model.overlayMessageTtlSeconds,
        'overlayAnimation': model.overlayAnimation,
        'overlayAnimationDuration': model.overlayAnimationDuration,
        'overlayTextAlign': model.overlayTextAlign,
        'overlayTwitchBubbleAccent': model.overlayTwitchBubbleAccent,
        'overlayKickBubbleAccent': model.overlayKickBubbleAccent,
        'overlayThreeDEnabled': model.overlayThreeDEnabled,
        'overlayPerspective': model.overlayPerspective,
        'overlayRotateX': model.overlayRotateX,
        'overlayRotateY': model.overlayRotateY,
        'overlayRotateZ': model.overlayRotateZ,
        'overlaySkewX': model.overlaySkewX,
        'overlayScale': model.overlayScale,
        'alertFontSize': model.alertFontSize,
        'alertDisplaySeconds': model.alertDisplaySeconds,
        'alertPlatforms':
            allAlertPlatforms.where(model.alertPlatforms.contains).toList(),
        'featuredPosition': model.featuredPosition,
        'featuredFontScale': model.featuredFontScale,
        'featuredSeconds': model.featuredSeconds,
        'alertShowAvatars': model.alertShowAvatars,
        'alertDisabledTypes': model.alertDisabledTypes,
        'alertPosition': model.alertPosition,
        'alertLayout': model.alertLayout,
        'alertAnimation': model.alertAnimation,
        'subathonSecondsPerSub': model.subathonSecondsPerSub,
        'subathonSecondsPer100Bits': model.subathonSecondsPer100Bits,
        'subathonSecondsPer100Kicks': model.subathonSecondsPer100Kicks,
        'subathonMaxRemainingMinutes': model.subathonMaxRemainingMinutes,
        'subathonStartMinutes': model.subathonStartMinutes,
        'subathonPhase': model.subathonPhase,
        'subathonEndsAtMs': model.subathonEndsAtMs,
        'subathonRemainingMs': model.subathonRemainingMs,
        'mediaLibrary': MediaLibraryEntries.sanitize(model.mediaLibrary),
        'goals': Goals.sanitize(model.goals),
        'clock': model.clock.toJson(),
        'savedPolls': [for (final poll in model.savedPolls) poll.toJson()],
        'giveawayHistory': [
          for (final round in model.giveawayHistory) round.toJson()
        ],
        'queueOptions': model.queueOptions.toJson(),
        'queueState': model.queueState.toJson(),
        'rulesEnabled': model.rulesEnabled,
        'rulesWebhookEnabled': model.rulesWebhookEnabled,
        'rulesWebhookToken': model.rulesWebhookToken,
        'rules': RuleSchema.sanitize(model.rules),
        'ruleCounters': RuleSchema.counters(model.ruleCounters),
        'alertTypeOptions': model.alertTypeOptions,
        'alertSoundVolume': model.alertSoundVolume,
        'audioOutputDevice': model.audioOutputDevice,
        'connectChatOnLaunch': model.connectChatOnLaunch,
        'obsEnabled': model.obsEnabled,
        'obsConnectOnLaunch': model.obsConnectOnLaunch,
        'obsHost': model.obsHost,
        'obsShowStreamState': model.obsShowStreamState,
        'obsShowCurrentScene': model.obsShowCurrentScene,
        'obsShowBitrate': model.obsShowBitrate,
        'obsShowFps': model.obsShowFps,
        'obsShowDroppedFrames': model.obsShowDroppedFrames,
        'obsShowRecordingState': model.obsShowRecordingState,
        'obsShowRecordingDuration': model.obsShowRecordingDuration,
        'obsShowRecordingSize': model.obsShowRecordingSize,
      };

  static SettingsModel fromJson(Map<String, dynamic> source) {
    final j = _sanitizeJson(source);
    return SettingsModel(
      subathonSecondsPerSub: j['subathonSecondsPerSub'] as int? ?? 60,
      subathonSecondsPer100Bits: j['subathonSecondsPer100Bits'] as int? ?? 60,
      subathonSecondsPer100Kicks: j['subathonSecondsPer100Kicks'] as int? ?? 60,
      subathonMaxRemainingMinutes:
          j['subathonMaxRemainingMinutes'] as int? ?? 0,
      subathonStartMinutes: j['subathonStartMinutes'] as int? ?? 60,
      subathonPhase: j['subathonPhase'] as String? ?? 'idle',
      subathonEndsAtMs: j['subathonEndsAtMs'] as int? ?? 0,
      subathonRemainingMs: j['subathonRemainingMs'] as int? ?? 0,
      mediaLibrary: MediaLibraryEntries.sanitize(j['mediaLibrary']),
      goals: Goals.sanitize(j['goals']),
      clock: LiveClock.fromJson(j['clock']),
      savedPolls: SavedPoll.sanitize(j['savedPolls']),
      giveawayHistory: GiveawayRound.sanitize(j['giveawayHistory']),
      queueOptions: QueueOptions.fromJson(j['queueOptions']),
      queueState: QueueState.fromJson(j['queueState']),
      rulesEnabled: j['rulesEnabled'] as bool? ?? true,
      rulesWebhookEnabled: j['rulesWebhookEnabled'] as bool? ?? false,
      rulesWebhookToken: j['rulesWebhookToken'] as String? ?? '',
      rules: RuleSchema.sanitize(j['rules']),
      ruleCounters: RuleSchema.counters(j['ruleCounters']),
      appLanguageCode: j['appLanguageCode'] as String? ?? 'en',
      youtubeHandle: j['youtubeHandle'] as String? ?? '',
      youtubeLiveId: j['youtubeLiveId'] as String? ?? '',
      youtubeDualStreamEnabled: j['youtubeDualStreamEnabled'] as bool? ?? false,
      youtubeHorizontalUrl: j['youtubeHorizontalUrl'] as String? ?? '',
      youtubeVerticalUrl: j['youtubeVerticalUrl'] as String? ?? '',
      twitchChannel: j['twitchChannel'] as String? ?? '',
      kickSlug: j['kickSlug'] as String? ?? '',
      youtubeEnabled: j['youtubeEnabled'] as bool? ?? true,
      twitchEnabled: j['twitchEnabled'] as bool? ?? true,
      kickEnabled: j['kickEnabled'] as bool? ?? true,
      fontSize: (j['fontSize'] as num?)?.toDouble() ?? 14.0,
      bgOpacity: (j['bgOpacity'] as num?)?.toDouble() ?? 0.4,
      messageOpacity: (j['messageOpacity'] as num?)?.toDouble() ?? 1.0,
      showAvatars: j['showAvatars'] as bool? ?? true,
      showPlatformIcons: j['showPlatformIcons'] as bool? ?? true,
      showBadges: j['showBadges'] as bool? ?? true,
      showYoutubeStreamBadges: j['showYoutubeStreamBadges'] as bool? ?? true,
      showTimestamp: j['showTimestamp'] as bool? ?? false,
      showBubble: j['showBubble'] as bool? ?? true,
      showBubbleShadow: j['showBubbleShadow'] as bool? ?? true,
      borderRadius: (j['borderRadius'] as num?)?.toDouble() ?? 8.0,
      messageGap: (j['messageGap'] as num?)?.toDouble() ?? 4.0,
      chatTextAlign: j['chatTextAlign'] as String? ?? 'left',
      chatMaxMessageWidth:
          (j['chatMaxMessageWidth'] as num?)?.toDouble() ?? 0.82,
      chatHorizontalPadding:
          (j['chatHorizontalPadding'] as num?)?.toDouble() ?? 24.0,
      chatLineHeight: (j['chatLineHeight'] as num?)?.toDouble() ?? 1.5,
      chatFontWeight: (j['chatFontWeight'] as num?)?.toDouble() ?? 400.0,
      chatFontFamily: ChatFonts.normalize(j['chatFontFamily']),
      chatFontInstalledOnly: j['chatFontInstalledOnly'] == true,
      nameColorMode: NameColorMode.values.asNameMap()[j['nameColorMode']] ??
          NameColorMode.platform,
      nameColorSingle: SettingsInputNormalizer.hexColor(
          j['nameColorSingle'] is String ? j['nameColorSingle'] as String : '',
          fallback: defaultNameColorSingle),
      nameRoleColors: j['nameRoleColors'] != false,
      nameReadability: j['nameReadability'] != false,
      chatTextShadow: j['chatTextShadow'] as bool? ?? false,
      chatTextStroke: (j['chatTextStroke'] as num?)?.toDouble() ?? 0.0,
      maxMessages: j['maxMessages'] as int? ?? 200,
      providerEventBannerKinds: List<String>.from(
        j['providerEventBannerKinds'] as List? ??
            defaultProviderEventBannerKinds,
      ),
      providerEventBannerSeconds: j['providerEventBannerSeconds'] as int? ?? 6,
      blockedUsers: List<String>.from(j['blockedUsers'] as List? ?? []),
      blockedWords: List<String>.from(j['blockedWords'] as List? ?? []),
      highlightMentions: j['highlightMentions'] as bool? ?? true,
      highlightWords: List<String>.from(j['highlightWords'] as List? ?? []),
      highlightSounds: HighlightSounds.fromJson(
        j['highlightSounds'],
        legacy: source['highlightSound'] == true,
      ),
      highlightFirstMessages: j['highlightFirstMessages'] as bool? ?? true,
      saveChatLog: j['saveChatLog'] as bool? ?? false,
      shortcutSilenceTts: j['shortcutSilenceTts'] as String? ?? '',
      shortcutToggleTts: j['shortcutToggleTts'] as String? ?? '',
      profiles: {
        for (final e in ((j['profiles'] as Map?) ?? const {}).entries)
          if (e.value is Map)
            e.key.toString(): Map<String, dynamic>.from(e.value as Map),
      },
      ttsEnabled: j['ttsEnabled'] as bool? ?? false,
      ttsRoles: _enumSet(j['ttsRoles'], TtsRole.values,
          fallback: source['ttsMembersOnly'] == true
              ? const {TtsRole.member}
              : const {TtsRole.everyone}),
      ttsAlwaysReadSupport: j['ttsAlwaysReadSupport'] == true,
      ttsPlatforms: _enumSet(j['ttsPlatforms'], Platform.values,
          fallback: const {Platform.youtube, Platform.twitch, Platform.kick}),
      ttsLinks: TtsLinks.values.asNameMap()[j['ttsLinks']] ?? TtsLinks.read,
      ttsSkipEmoteOnly: j['ttsSkipEmoteOnly'] == true,
      ttsCommandMode: j['ttsCommandMode'] as bool? ?? false,
      ttsCommandIgnoreCase: j['ttsCommandIgnoreCase'] as bool? ?? true,
      ttsCommandPrefix: j['ttsCommandPrefix'] as String? ?? '!v',
      ttsSeparatorText: j['ttsSeparatorText'] as String? ?? '',
      ttsModelId: j['ttsModelId'] as String? ?? 'supertonic-3-hybrid',
      ttsVoice: j['ttsVoice'] as String? ?? 'M1',
      ttsLanguage: j['ttsLanguage'] as String? ?? 'es',
      ttsSpeed: (j['ttsSpeed'] as num?)?.toDouble() ?? 1.05,
      ttsSteps: (j['ttsSteps'] as num?)?.round() ?? 8,
      ttsUserCooldownSeconds:
          (j['ttsUserCooldownSeconds'] as num?)?.round() ?? 0,
      ttsIgnoredUsers: List<String>.from(j['ttsIgnoredUsers'] as List? ?? []),
      ttsMaxCharacters:
          (j['ttsMaxCharacters'] as num?)?.round() ?? ttsMaxCharactersLimit,
      ttsReferenceAudioPath: j['ttsReferenceAudioPath'] as String? ?? '',
      ttsReferenceText: j['ttsReferenceText'] as String? ?? '',
      liveCaptionsEnabled: j['liveCaptionsEnabled'] as bool? ?? false,
      liveCaptionsModelId:
          j['liveCaptionsModelId'] as String? ?? 'canary-180m-int8',
      liveCaptionsSourceLanguage:
          j['liveCaptionsSourceLanguage'] as String? ?? 'es',
      liveCaptionsTargetLanguage:
          j['liveCaptionsTargetLanguage'] as String? ?? 'es',
      liveCaptionsOverlayEnabled:
          j['liveCaptionsOverlayEnabled'] as bool? ?? true,
      liveCaptionsDenoiseEnabled:
          j['liveCaptionsDenoiseEnabled'] as bool? ?? true,
      voiceCommandsEnabled: j['voiceCommandsEnabled'] as bool? ?? false,
      voiceCommandsWakeWord:
          j['voiceCommandsWakeWord'] as String? ?? 'airstream',
      overlayPort: j['overlayPort'] as int? ?? defaultOverlayPort,
      overlayEnabled: j['overlayEnabled'] as bool? ?? true,
      overlayChromaMode: j['overlayChromaMode'] as bool? ?? false,
      overlayChromaColor: j['overlayChromaColor'] as String? ?? '#00FF00',
      overlayShowGrid: j['overlayShowGrid'] as bool? ?? false,
      overlayHideScrollbar: j['overlayHideScrollbar'] as bool? ?? false,
      overlayFontSize: (j['overlayFontSize'] as num?)?.toDouble() ?? 14.0,
      overlayBgOpacity: (j['overlayBgOpacity'] as num?)?.toDouble() ?? 0.0,
      overlayMessageOpacity:
          (j['overlayMessageOpacity'] as num?)?.toDouble() ?? 0.45,
      overlayShowAvatars: j['overlayShowAvatars'] as bool? ?? true,
      overlayShowPlatformIcons: j['overlayShowPlatformIcons'] as bool? ?? true,
      overlayShowBadges: j['overlayShowBadges'] as bool? ?? true,
      overlayShowYoutubeStreamBadges:
          j['overlayShowYoutubeStreamBadges'] as bool? ?? true,
      overlayShowTimestamp: j['overlayShowTimestamp'] as bool? ?? false,
      overlayTextStroke: (j['overlayTextStroke'] as num?)?.toDouble() ?? 0.0,
      overlayTextStrokeColor:
          j['overlayTextStrokeColor'] as String? ?? '#000000',
      overlayLineHeight: (j['overlayLineHeight'] as num?)?.toDouble() ?? 1.5,
      overlayMessageGap: (j['overlayMessageGap'] as num?)?.toDouble() ?? 15.0,
      overlayFontWeight: (j['overlayFontWeight'] as num?)?.toDouble() ?? 400.0,
      overlayBorderRadius:
          (j['overlayBorderRadius'] as num?)?.toDouble() ?? 16.0,
      overlayTextShadow: j['overlayTextShadow'] as bool? ?? false,
      overlayShowBubble: j['overlayShowBubble'] as bool? ?? true,
      overlaySuperChatBarEnabled:
          j['overlaySuperChatBarEnabled'] as bool? ?? true,
      overlaySuperChatBarColor:
          j['overlaySuperChatBarColor'] as String? ?? '#1DE9B6',
      overlaySuperChatBarWidth:
          (j['overlaySuperChatBarWidth'] as num?)?.toDouble() ?? 3.0,
      overlayMaxMessages: j['overlayMaxMessages'] as int? ?? 100,
      overlayMessageTtlSeconds:
          (j['overlayMessageTtlSeconds'] as num?)?.round() ?? 20,
      overlayAnimation: j['overlayAnimation'] as String? ?? 'slide-up',
      overlayAnimationDuration:
          (j['overlayAnimationDuration'] as num?)?.toDouble() ?? 0.4,
      overlayTextAlign: j['overlayTextAlign'] as String? ?? 'left',
      overlayTwitchBubbleAccent:
          j['overlayTwitchBubbleAccent'] as bool? ?? true,
      overlayKickBubbleAccent: j['overlayKickBubbleAccent'] as bool? ?? true,
      overlayThreeDEnabled: j['overlayThreeDEnabled'] as bool? ?? false,
      overlayPerspective:
          (j['overlayPerspective'] as num?)?.toDouble() ?? 1000.0,
      overlayRotateX: (j['overlayRotateX'] as num?)?.toDouble() ?? 0.0,
      overlayRotateY: (j['overlayRotateY'] as num?)?.toDouble() ?? 0.0,
      overlayRotateZ: (j['overlayRotateZ'] as num?)?.toDouble() ?? 0.0,
      overlaySkewX: (j['overlaySkewX'] as num?)?.toDouble() ?? 0.0,
      overlayScale: (j['overlayScale'] as num?)?.toDouble() ?? 1.0,
      alertFontSize: (j['alertFontSize'] as num?)?.toDouble() ?? 28.0,
      alertDisplaySeconds: (j['alertDisplaySeconds'] as num?)?.round() ?? 7,
      alertPlatforms: j['alertPlatforms'] is List
          ? allAlertPlatforms
              .where((j['alertPlatforms'] as List).contains)
              .toSet()
          : allAlertPlatforms,
      featuredPosition: j['featuredPosition'] as String,
      featuredFontScale: j['featuredFontScale'] as int,
      featuredSeconds: j['featuredSeconds'] as int,
      alertShowAvatars: j['alertShowAvatars'] as bool? ?? true,
      alertDisabledTypes:
          List<String>.from(j['alertDisabledTypes'] as List? ?? []),
      alertPosition:
          const ['top', 'center', 'bottom'].contains(j['alertPosition'])
              ? j['alertPosition'] as String
              : 'center',
      alertLayout: const ['row', 'stacked'].contains(j['alertLayout'])
          ? j['alertLayout'] as String
          : 'row',
      alertAnimation: const ['pop', 'slide-up', 'slide-down', 'fade', 'zoom']
              .contains(j['alertAnimation'])
          ? j['alertAnimation'] as String
          : 'pop',
      alertTypeOptions: AlertTypeOptions.sanitize(j['alertTypeOptions']),
      alertSoundVolume: j['alertSoundVolume'] as int? ?? 70,
      audioOutputDevice: j['audioOutputDevice'] as String? ?? '',
      connectChatOnLaunch: j['connectChatOnLaunch'] as bool? ?? false,
      obsEnabled: j['obsEnabled'] as bool? ?? false,
      obsConnectOnLaunch: j['obsConnectOnLaunch'] as bool? ?? false,
      obsHost: j['obsHost'] as String? ?? 'localhost:4455',
      obsPassword: j['obsPassword'] as String? ?? '',
      obsShowStreamState: j['obsShowStreamState'] as bool? ?? true,
      obsShowCurrentScene: j['obsShowCurrentScene'] as bool? ?? true,
      obsShowBitrate: j['obsShowBitrate'] as bool? ?? true,
      obsShowFps: j['obsShowFps'] as bool? ?? true,
      obsShowDroppedFrames: j['obsShowDroppedFrames'] as bool? ?? true,
      obsShowRecordingState: j['obsShowRecordingState'] as bool? ?? true,
      obsShowRecordingDuration: j['obsShowRecordingDuration'] as bool? ?? true,
      obsShowRecordingSize: j['obsShowRecordingSize'] as bool? ?? false,
    );
  }

  static Set<T> _enumSet<T extends Enum>(Object? raw, List<T> values,
      {required Set<T> fallback}) {
    if (raw is! List) return fallback;
    if (raw.isEmpty) return const {};
    final selected = {
      for (final value in values)
        if (raw.contains(value.name)) value
    };
    return selected.isEmpty ? fallback : Set.unmodifiable(selected);
  }

  static Map<String, dynamic> _sanitizeJson(Map<String, dynamic> source) {
    final schema = toJson(const SettingsModel());
    final sanitized = <String, dynamic>{};

    for (final entry in source.entries) {
      final expected = schema[entry.key];
      final value = entry.value;
      if (entry.key == 'highlightSounds') {
        if (value is Map) sanitized[entry.key] = value;
        continue;
      }
      if (entry.key == 'ttsRoles' || entry.key == 'ttsPlatforms') {
        if (value is List) sanitized[entry.key] = value;
        continue;
      }
      if (entry.key == 'mediaLibrary') {
        sanitized[entry.key] = MediaLibraryEntries.sanitize(value);
        continue;
      }
      if (entry.key == 'featuredSeconds') {
        if (value is num && value.isFinite) {
          sanitized[entry.key] = value == 0 ? 0 : value.round().clamp(5, 120);
        }
        continue;
      }
      if (entry.key == 'rules' || entry.key == 'ruleCounters') {
        sanitized[entry.key] = entry.key == 'rules'
            ? RuleSchema.sanitize(value)
            : RuleSchema.counters(value);
        continue;
      }
      if (const {
        'queueOptions',
        'queueState',
        'clock',
        'savedPolls',
        'giveawayHistory'
      }.contains(entry.key)) {
        sanitized[entry.key] = value;
        continue;
      }
      if (entry.key == 'goals') {
        sanitized[entry.key] = Goals.sanitize(value);
        continue;
      }
      if (entry.key == 'alertTypeOptions') {
        sanitized[entry.key] = AlertTypeOptions.sanitize(value);
        continue;
      }
      if (entry.key == 'obsPassword') {
        if (value is String) sanitized[entry.key] = value;
        continue;
      }
      if (expected == null) continue;
      if (expected is bool && value is bool) {
        sanitized[entry.key] = value;
      } else if (expected is int && value is num && value.isFinite) {
        sanitized[entry.key] = value.round();
      } else if (expected is double && value is num && value.isFinite) {
        sanitized[entry.key] = value.toDouble();
      } else if (expected is String && value is String) {
        sanitized[entry.key] = value;
      } else if (expected is List && value is List) {
        sanitized[entry.key] = value.whereType<String>().toList();
      } else if (expected is Map && value is Map) {
        sanitized[entry.key] = {
          for (final profile in value.entries)
            if (profile.value is Map)
              profile.key.toString():
                  Map<String, dynamic>.from(profile.value as Map),
        };
      }
    }

    void clampDouble(String key, double minimum, double maximum) {
      final fallback = schema[key]! as num;
      final value = (sanitized[key] as num?) ?? fallback;
      sanitized[key] = value.toDouble().clamp(minimum, maximum);
    }

    void clampInt(String key, int minimum, int maximum) {
      final fallback = schema[key]! as num;
      final value = ((sanitized[key] as num?) ?? fallback).round();
      sanitized[key] = value.clamp(minimum, maximum);
    }

    void allow(String key, Set<String> values, String fallback) {
      if (!values.contains(sanitized[key])) sanitized[key] = fallback;
    }

    void color(String key, String fallback) {
      final value = sanitized[key];
      if (value is! String || !RegExp(r'^#[0-9a-fA-F]{6}$').hasMatch(value)) {
        sanitized[key] = fallback;
      }
    }

    allow('appLanguageCode', const {'en', 'es'}, 'en');
    allow('chatTextAlign', const {'left', 'center', 'right'}, 'left');
    allow('overlayTextAlign', const {'left', 'center', 'right'}, 'left');
    allow(
      'overlayAnimation',
      const {'slide-up', 'slide-left', 'fade-in', 'zoom-in'},
      'slide-up',
    );
    allow(
        'liveCaptionsModelId', const {'canary-180m-int8'}, 'canary-180m-int8');
    allow('liveCaptionsSourceLanguage', const {'es', 'en'}, 'es');
    allow('liveCaptionsTargetLanguage', const {'es', 'en'}, 'es');

    // Ranges match the settings sliders exactly, so a stored value always shows
    // what the app applies and every value a slider can set survives restarts.
    for (final key in [
      'subathonSecondsPerSub',
      'subathonSecondsPer100Bits',
      'subathonSecondsPer100Kicks'
    ]) {
      clampInt(key, 0, 3600);
    }
    clampInt('subathonStartMinutes', 1, 10080);
    clampInt('subathonMaxRemainingMinutes', 0, 10080);
    clampInt('subathonEndsAtMs', 0, 8640000000000000);
    clampInt('subathonRemainingMs', 0, 8640000000000000);
    if (!const ['idle', 'running', 'paused', 'ended']
        .contains(sanitized['subathonPhase'])) {
      sanitized['subathonPhase'] = 'idle';
    }
    clampInt('overlayPort', 1, 65535);
    clampInt('maxMessages', 1, 1000);
    clampInt('providerEventBannerSeconds', 1, 20);
    clampInt('overlayMaxMessages', 10, 500);
    clampInt('overlayMessageTtlSeconds', 5, 120);
    clampInt('ttsSteps', 1, 64);
    clampInt('ttsUserCooldownSeconds', 0, 60);
    clampInt('ttsMaxCharacters', 40, ttsMaxCharactersLimit);
    clampInt('alertDisplaySeconds', 3, 20);
    allow('featuredPosition', const {'top', 'center', 'bottom'}, 'bottom');
    clampInt('featuredFontScale', 80, 200);
    sanitized['featuredSeconds'] ??=
        (sanitized['alertDisplaySeconds'] as int).clamp(5, 20);
    clampInt('alertSoundVolume', 0, 100);

    clampDouble('fontSize', 10, 28);
    clampDouble('bgOpacity', 0, 1);
    clampDouble('messageOpacity', 0, 1);
    clampDouble('borderRadius', 0, 24);
    clampDouble('messageGap', 0, 16);
    clampDouble('chatMaxMessageWidth', 0.4, 1);
    clampDouble('chatHorizontalPadding', 0, 64);
    clampDouble('chatLineHeight', 1, 2);
    clampDouble('chatFontWeight', 100, 900);
    clampDouble('chatTextStroke', 0, 4);
    clampDouble('ttsSpeed', 0.6, 1.6);
    clampDouble('overlayFontSize', 12, 32);
    clampDouble('overlayBgOpacity', 0, 1);
    clampDouble('overlayMessageOpacity', 0, 1);
    clampDouble('overlayTextStroke', 0, 4);
    clampDouble('overlayLineHeight', 1, 2);
    clampDouble('overlayMessageGap', 0, 30);
    clampDouble('overlayFontWeight', 100, 900);
    clampDouble('overlayBorderRadius', 0, 30);
    clampDouble('overlaySuperChatBarWidth', 1, 8);
    clampDouble('overlayAnimationDuration', 0.1, 2);
    clampDouble('overlayPerspective', 500, 2500);
    clampDouble('overlayRotateX', -180, 180);
    clampDouble('overlayRotateY', -180, 180);
    clampDouble('overlayRotateZ', -180, 180);
    clampDouble('overlaySkewX', -45, 45);
    clampDouble('overlayScale', 0.5, 2);
    clampDouble('alertFontSize', 18, 56);

    color('overlayChromaColor', '#00FF00');
    color('overlayTextStrokeColor', '#000000');
    color('overlaySuperChatBarColor', '#1DE9B6');
    final bannerKinds = sanitized['providerEventBannerKinds'];
    sanitized['providerEventBannerKinds'] = bannerKinds is List
        ? bannerKinds
            .where(defaultProviderEventBannerKinds.contains)
            .toSet()
            .toList()
        : defaultProviderEventBannerKinds;
    return sanitized;
  }

  static SettingsModel fromJsonString(String source) {
    final decoded = jsonDecode(source);
    return decoded is Map<String, dynamic>
        ? fromJson(decoded)
        : const SettingsModel();
  }

  static String toJsonString(SettingsModel model) => jsonEncode(toJson(model));
}
