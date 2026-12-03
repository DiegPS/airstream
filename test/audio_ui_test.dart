import 'dart:async';

import 'package:airstream/application/app_controller.dart';
import 'package:airstream/application/app_providers.dart';
import 'package:airstream/application/audio_coordinator.dart';
import 'package:airstream/l10n/generated/app_localizations.dart';
import 'package:airstream/main.dart';
import 'package:airstream/services/speech/live_captions_service.dart';
import 'package:airstream/services/tts_service.dart';
import 'package:airstream/settings/chat_reading_options.dart';
import 'package:airstream/settings/settings_model.dart';
import 'package:airstream/settings/settings_notifier.dart';
import 'package:airstream/ui/widgets/styled_slider_row.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'application/coordinator_fakes.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('stale, missing and failed models explain the next step',
      (tester) async {
    final audio = await _open(tester,
        model: const SettingsModel(
            ttsEnabled: true, ttsModelId: 'pocket-tts-int8'));
    final l = audio.l;
    expect(find.text(l.ttsStatusCheckingDescription), findsOneWidget);
    expect(_preview(tester, l).onPressed, isNull);

    for (final (phase, message, action) in [
      (TtsLoadPhase.idle, l.ttsStatusIdleDescription, l.downloadTtsModel),
      (TtsLoadPhase.error, l.ttsStatusErrorDescription, l.retry),
    ]) {
      audio.tts
          .emitLoad(TtsLoadState(modelId: 'pocket-tts-int8', phase: phase));
      await tester.pumpAndSettle();
      expect(find.text(message), findsOneWidget);
      expect(_preview(tester, l).onPressed, isNull);
      await _tap(tester, find.text(action));
    }
    expect(audio.tts.prepareCount, 2);
  });

  testWidgets('preview rejects a second activation while speech is busy',
      (tester) async {
    final audio = await _open(tester);
    final l = audio.l;
    final start = _preview(tester, l).onPressed!;
    start();
    start(); // Two activations before the next frame can disable the button.
    await tester.pumpAndSettle();
    expect(audio.tts.spoken, [l.ttsDefaultTestText]);
    expect(_preview(tester, l).onPressed, isNull);
    expect(find.text(l.ttsPreviewBusy), findsWidgets);
  });

  testWidgets('silence stays visible while scrolling and stops the preview',
      (tester) async {
    final audio = await _open(tester);
    await _tap(tester, find.text(audio.l.testTts));
    await tester.ensureVisible(find.text(audio.l.localCaptions));
    await tester.pumpAndSettle();
    final stop = find.byKey(const Key('audio-silence'));
    expect(stop.hitTestable(), findsOneWidget);
    await tester.tap(stop);
    await tester.pumpAndSettle();
    expect(audio.tts.silenceCount, 1);
    expect(stop, findsNothing);
  });

  testWidgets('preview text submits with Enter and explains an unreadable URL',
      (tester) async {
    final audio = await _open(tester);
    final field = find.widgetWithText(TextField, audio.l.ttsTestTextHint);
    await tester.enterText(field, 'https://example.com');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(find.text(audio.l.ttsInvalidSample), findsOneWidget);
    expect(audio.tts.spoken, isEmpty);
    await tester.enterText(field, 'Testing one two');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(audio.tts.spoken, ['Testing one two']);
  });

  testWidgets('rate exposes its precise value, uses arrows and resets',
      (tester) async {
    final audio = await _open(tester);
    final row = find.widgetWithText(StyledSliderRow, audio.l.speed);
    final slider = find.descendant(of: row, matching: find.byType(Slider));
    await tester.ensureVisible(slider);
    final focus = tester.widget<FocusableActionDetector>(find.descendant(
        of: slider, matching: find.byType(FocusableActionDetector)));
    focus.focusNode!.requestFocus();
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();
    expect(audio.settings.current.ttsSpeed, closeTo(1.10, .001));
    expect(find.text('1.10×'), findsOneWidget);
    final thumb =
        tester.semantics.simulatedAccessibilityTraversal().singleWhere(
              (node) => node.label == audio.l.speed,
            );
    expect(thumb.value, '1.10×');
    await _tap(tester, find.text(audio.l.ttsResetSpeed));
    expect(audio.settings.current.ttsSpeed, const SettingsModel().ttsSpeed);
    expect(find.text('1.05×'), findsOneWidget);
  }, semanticsEnabled: true);

  testWidgets('role selection and empty filters explain what chat can be read',
      (tester) async {
    final audio = await _open(tester,
        model: const SettingsModel(
          ttsEnabled: true,
          ttsRoles: {TtsRole.everyone, TtsRole.vip},
          ttsAlwaysReadSupport: false,
        ));
    final l = audio.l;
    final vip = find.byKey(const Key('tts-role-vip'));
    expect(tester.widget<FilterChip>(vip).selected, isFalse);
    await _tap(tester, find.byKey(const Key('tts-role-member')));
    expect(audio.settings.current.ttsRoles, {TtsRole.member});
    await _tap(tester, find.byKey(const Key('tts-role-member')));
    expect(find.text(l.ttsReadsNoChat), findsOneWidget);
    final support = find.bySemanticsLabel(l.ttsAlwaysReadSupport);
    await _tap(tester, support);
    expect(audio.settings.current.ttsAlwaysReadSupport, isTrue);
    expect(find.text(l.ttsOnlySupport), findsOneWidget);
    expect(find.text(l.ttsBlockedWordsHelp), findsOneWidget);
    expect(find.text(l.ttsLinksHelp), findsOneWidget);
    expect(find.text(l.ttsEmotesHelp), findsOneWidget);
  }, semanticsEnabled: true);

  testWidgets('captions offer microphone recovery and a retry', (tester) async {
    final audio = await _open(tester,
        model: const SettingsModel(
            ttsEnabled: true,
            liveCaptionsEnabled: true,
            voiceCommandsEnabled: true));
    audio.captions.stateController.add(const LiveCaptionsState(
      phase: LiveCaptionsPhase.error,
      error: 'Microphone access denied',
    ));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text(audio.l.captionRecoveryHelp));
    expect(
        find.text(audio.l.captionRecoveryHelp).hitTestable(), findsOneWidget);
    await _tap(tester, find.text(audio.l.retry));
    expect(audio.captions.prepareCount, 1);
  });

  testWidgets('Spanish Audio and its removal dialog fit 360 × 600',
      (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final audio = await _open(tester,
        model: const SettingsModel(
          appLanguageCode: 'es',
          ttsEnabled: true,
          ttsModelId: 'zipvoice-distill-int8-zh-en',
          ttsReferenceAudioPath:
              'archivo-de-referencia-con-un-nombre-largo.wav',
          liveCaptionsEnabled: true,
          voiceCommandsEnabled: true,
        ));
    expect(find.text('Probar voz').hitTestable(), findsOneWidget);
    await _tap(tester, find.text(audio.l.removeTtsModel));
    expect(find.byType(AlertDialog), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
    expect(audio.tts.removeCount, 0);
    for (final label in [
      audio.l.chooseWav,
      audio.l.referenceTranscript,
      audio.l.ttsSkipEmoteOnly,
      audio.l.voiceCommandsObs,
    ]) {
      await tester.ensureVisible(find.text(label));
      expect(find.text(label).hitTestable(), findsOneWidget);
    }
    expect(tester.takeException(), isNull);
  });
}

ElevatedButton _preview(WidgetTester tester, AppLocalizations l) =>
    tester.widget(find.widgetWithText(ElevatedButton, l.testTts));

Future<void> _tap(WidgetTester tester, Finder target) async {
  await tester.ensureVisible(target);
  await tester.tap(target);
  await tester.pumpAndSettle();
}

Future<
    ({
      _MemorySettings settings,
      _PreviewTts tts,
      FakeCaptionsClient captions,
      AppLocalizations l,
    })> _open(
  WidgetTester tester, {
  SettingsModel model = const SettingsModel(ttsEnabled: true),
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(360, 600);
  addTearDown(tester.view.reset);
  final settings = _MemorySettings(model);
  final l = lookupAppLocalizations(Locale(model.appLanguageCode));
  final tts = _PreviewTts()
    ..loadState = TtsLoadState(
      phase: TtsLoadPhase.ready,
      modelId: model.ttsModelId == 'pocket-tts-int8'
          ? const SettingsModel().ttsModelId
          : model.ttsModelId,
    );
  final captions = FakeCaptionsClient();
  final app = AppController(
      audioCoordinator: AudioCoordinator(
    tts: tts,
    captions: captions,
  ));
  addTearDown(() => unawaited(app.dispose()));
  await tester.pumpWidget(ProviderScope(
    overrides: [
      settingsProvider.overrideWith((_) => settings),
      settingsInitializationProvider.overrideWith((_) async {}),
      appControllerProvider.overrideWithValue(app),
    ],
    child: const AirstreamApp(),
  ));
  await tester.pumpAndSettle();
  await _tap(tester, find.byTooltip(l.showSidebarTooltip));
  await _tap(tester, find.byTooltip('${l.ttsAndVoice} · ${l.enabled}'));
  return (settings: settings, tts: tts, captions: captions, l: l);
}

class _MemorySettings extends SettingsNotifier {
  _MemorySettings(SettingsModel model) : super(systemLanguageCode: () => '') {
    state = model;
  }

  SettingsModel get current => state;

  @override
  Future<void> update(SettingsModel settings) async => state = settings;
}

class _PreviewTts extends FakeTtsClient {
  void emitLoad(TtsLoadState value) {
    loadState = value;
    loadController.add(value);
  }

  @override
  void speak(String text, {Object? tag, bool allowDownload = false}) {
    super.speak(text, tag: tag, allowDownload: allowDownload);
    busy = true;
    busyController.add(true);
  }

  @override
  Future<void> silence() async {
    await super.silence();
    busy = false;
    busyController.add(false);
  }
}
