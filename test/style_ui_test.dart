import 'dart:async';

import 'package:airstream/application/app_providers.dart';
import 'package:airstream/l10n/generated/app_localizations.dart';
import 'package:airstream/main.dart';
import 'package:airstream/models/chat_message.dart';
import 'package:airstream/settings/name_color_mode.dart';
import 'package:airstream/settings/settings_model.dart';
import 'package:airstream/settings/settings_notifier.dart';
import 'package:airstream/settings/settings_repository.dart';
import 'package:airstream/ui/widgets/author_avatar.dart';
import 'package:airstream/ui/widgets/settings_controls.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const _canvas = Key('style-chat-canvas');

void main() {
  testWidgets('font size leads and Tab plus arrows update the pinned preview',
      (tester) async {
    final (container, l, _) = await _openStyle(tester);
    final slider = find.byType(Slider).first;
    expect(tester.getTopLeft(slider).dy,
        lessThan(tester.getTopLeft(find.text(l.avatars)).dy));
    final name =
        find.descendant(of: find.byKey(_canvas), matching: find.text('Alex'));
    final before = tester.widget<Text>(name).style!.fontSize!;
    expect(find.bySemanticsLabel(l.fontSize), findsOneWidget);

    for (var i = 0; i < 20; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      if (FocusManager.instance.primaryFocus?.context
              ?.findAncestorWidgetOfExactType<Slider>() !=
          null) {
        break;
      }
    }
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pump();
    expect(container.read(settingsProvider).fontSize, greaterThan(14));
    expect(tester.widget<Text>(name).style!.fontSize, greaterThan(before));
  });

  testWidgets(
      'avatar switch changes the sample and bubble mode explains its limits',
      (tester) async {
    final (_, l, _) = await _openStyle(tester);
    final avatar = find.descendant(
        of: find.byKey(_canvas), matching: find.byType(AuthorAvatar));
    expect(avatar, findsOneWidget);
    expect(find.bySemanticsLabel(l.avatars), findsOneWidget);
    await _tap(tester, _switch(l.avatars));
    expect(avatar, findsNothing);
    await _tap(tester, _switch(l.bubble));
    expect(find.text(l.styleNeedsBubbles), findsOneWidget);
    expect(find.byKey(_canvas).hitTestable(), findsOneWidget);
  });

  testWidgets('section reset is undoable and keeps edits made after the reset',
      (tester) async {
    final (container, l, _) = await _openStyle(tester);
    final notifier = container.read(settingsProvider.notifier);
    await notifier
        .updateLatest((s) => s.copyWith(bgOpacity: .8, messageGap: 12));
    await tester.pump();
    final reset = tester.widget<TextButton>(
        find.widgetWithText(TextButton, l.styleResetDefault).last);
    expect(reset.style?.foregroundColor?.resolve({}), settingsErrorColor);
    await _tap(tester, find.text(l.styleResetDefault).last);
    expect(container.read(settingsProvider).bgOpacity,
        const SettingsModel().bgOpacity);
    expect(container.read(settingsProvider).messageGap,
        const SettingsModel().messageGap);
    await notifier.updateLatest((s) => s.copyWith(bgOpacity: .9, fontSize: 19));
    await tester.pump();
    await _tap(tester, find.text(l.overlayStyleUndo));
    final restored = container.read(settingsProvider);
    expect(restored.messageGap, 12);
    expect(restored.bgOpacity, .9);
    expect(restored.fontSize, 19);
  });

  testWidgets('Undo preserves an edit that deliberately returns to default',
      (tester) async {
    final (container, l, _) = await _openStyle(tester);
    final notifier = container.read(settingsProvider.notifier);
    await notifier.updateLatest((s) => s.copyWith(fontSize: 19));
    await tester.pump();
    await _tap(tester, find.text(l.styleResetDefault).first);
    await notifier.updateLatest((s) => s.copyWith(fontSize: 20));
    await notifier.updateLatest(
        (s) => s.copyWith(fontSize: const SettingsModel().fontSize));
    await tester.pump();
    await _tap(tester, find.text(l.overlayStyleUndo));
    expect(container.read(settingsProvider).fontSize,
        const SettingsModel().fontSize);
  });

  testWidgets('Undo is available in chat after closing the settings drawer',
      (tester) async {
    final (container, l, _) = await _openStyle(tester);
    await container
        .read(settingsProvider.notifier)
        .updateLatest((s) => s.copyWith(fontSize: 19));
    await tester.pump();
    await _tap(tester, find.text(l.styleResetDefault).first);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.byKey(_canvas), findsNothing);
    final undo = find.text(l.overlayStyleUndo).hitTestable();
    expect(undo, findsOneWidget);
    await _tap(tester, undo);
    expect(container.read(settingsProvider).fontSize, 19);
  });

  testWidgets('successive section resets keep the earlier values undoable',
      (tester) async {
    final (container, l, _) = await _openStyle(tester);
    await container
        .read(settingsProvider.notifier)
        .updateLatest((s) => s.copyWith(fontSize: 19, messageGap: 12));
    await tester.pump();
    final reset = find.text(l.styleResetDefault);
    final resetFont = tester
        .widget<TextButton>(
            find.widgetWithText(TextButton, l.styleResetDefault).first)
        .onPressed!;
    resetFont();
    resetFont();
    await tester.pumpAndSettle();
    await _tap(tester, reset.last);
    await _tap(tester, find.text(l.overlayStyleUndo));
    expect(container.read(settingsProvider).fontSize, 19);
    expect(container.read(settingsProvider).messageGap, 12);
  });

  testWidgets('a failed reset restores its fields and can be tried again',
      (tester) async {
    final (container, l, repository) = await _openStyle(tester);
    final notifier = container.read(settingsProvider.notifier);
    await notifier.updateLatest((s) => s.copyWith(fontSize: 19));
    await tester.pump();
    repository.failWrites = true;
    final reset = find.text(l.styleResetDefault).first;
    await _tap(tester, reset);
    expect(find.text(l.liveSaveFailed).hitTestable(), findsOneWidget);
    expect(find.text(l.overlayStyleUndo), findsNothing);
    expect(container.read(settingsProvider).fontSize, 19);
    repository.failWrites = false;
    await _tap(tester, reset);
    expect(container.read(settingsProvider).fontSize,
        const SettingsModel().fontSize);
    expect(find.text(l.overlayStyleUndo).hitTestable(), findsOneWidget);
  });

  testWidgets('the pinned sample does not rebuild on incoming chat',
      (tester) async {
    final chat = StreamController<List<ChatMessage>>.broadcast();
    addTearDown(chat.close);
    await _openStyle(tester, chat: chat.stream);
    final name =
        find.descendant(of: find.byKey(_canvas), matching: find.text('Alex'));
    final initial = tester.widget<Text>(name);
    chat.add([
      ChatMessage(
        platform: Platform.youtube,
        id: 'incoming',
        author: const ChatAuthor(name: 'Viewer', channelId: 'viewer'),
        items: const [MessageItem.text('A live message')],
        timestamp: DateTime(2026, 1, 1),
      ),
    ]);
    await tester.pumpAndSettle();
    expect(find.text('A live message'), findsOneWidget);
    expect(tester.widget<Text>(name), same(initial));
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('a failed Undo can retry writing the restored style',
      (tester) async {
    final (container, l, repository) = await _openStyle(tester);
    final notifier = container.read(settingsProvider.notifier);
    await notifier.updateLatest((s) => s.copyWith(fontSize: 19));
    await tester.pump();
    await _tap(tester, find.text(l.styleResetDefault).first);
    repository.failWrites = true;
    await _tap(tester, find.text(l.overlayStyleUndo));
    expect(find.text(l.liveSaveFailed).hitTestable(), findsOneWidget);
    expect(repository.lastWrite, contains('"fontSize":14.0'));
    repository.failWrites = false;
    await _tap(tester, find.widgetWithText(SnackBarAction, l.retry));
    expect(repository.lastWrite, contains('"fontSize":19.0'));
  });

  testWidgets('360 by 600 in Spanish: color draft, contrast, Esc and submit',
      (tester) async {
    final (container, l, _) = await _openStyle(tester, language: 'es');
    final picker = find.text(const SettingsModel().nameColorSingle);
    await _tap(tester, picker);
    final field = find.descendant(
        of: find.byType(AlertDialog), matching: find.byType(TextField));
    final apply = find.widgetWithText(ElevatedButton, l.nameColorUse);
    final original = container.read(settingsProvider).nameColorSingle;
    await tester.enterText(field, '##abc');
    await tester.pumpAndSettle();
    expect(find.text(l.nameColorHexInvalid), findsOneWidget);
    expect(tester.widget<ElevatedButton>(apply).onPressed, isNull);
    await tester.testTextInput.receiveAction(TextInputAction.done);
    expect(container.read(settingsProvider).nameColorSingle, original);
    expect(apply.hitTestable(), findsOneWidget);

    await tester.enterText(field, '111');
    await tester.pumpAndSettle();
    expect(find.text(l.styleLowContrast).hitTestable(), findsOneWidget);
    expect(find.bySemanticsLabel('${l.nameColorHex} #111111'), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
    expect(container.read(settingsProvider).nameColorSingle, original);

    for (final rgb in ['#abc', 'abc', '#aabbcc', 'aabbcc', '#80aabbcc']) {
      await _tap(
          tester, find.text(container.read(settingsProvider).nameColorSingle));
      await tester.enterText(field, rgb);
      await tester.pump();
      final preview = find.byKey(const Key('style-name-draft'));
      expect(
          tester.widget<Text>(preview).style!.color, const Color(0xFFAABBCC));
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(container.read(settingsProvider).nameColorSingle, '#AABBCC');
      expect(find.byType(AlertDialog), findsNothing);
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('a rapid double Apply only closes the color dialog',
      (tester) async {
    final (container, l, _) = await _openStyle(tester);
    await _tap(tester, find.text(const SettingsModel().nameColorSingle));
    await tester.enterText(find.byType(TextField).last, '#abcdef');
    await tester.pump();
    final apply = tester
        .widget<ElevatedButton>(
            find.widgetWithText(ElevatedButton, l.nameColorUse))
        .onPressed!;
    apply();
    apply();
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
    expect(find.byKey(_canvas), findsOneWidget);
    expect(container.read(settingsProvider).nameColorSingle, '#ABCDEF');
    expect(tester.takeException(), isNull);
  });

  testWidgets('a rapid double Cancel discards the color and keeps Style open',
      (tester) async {
    final (container, l, _) = await _openStyle(tester);
    final original = container.read(settingsProvider).nameColorSingle;
    await _tap(tester, find.text(original));
    await tester.enterText(find.byType(TextField).last, '#abcdef');
    final cancel = tester
        .widget<OutlinedButton>(find.widgetWithText(OutlinedButton, l.cancel))
        .onPressed!;
    cancel();
    cancel();
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
    expect(find.byKey(_canvas), findsOneWidget);
    expect(container.read(settingsProvider).nameColorSingle, original);
  });

  testWidgets('save failures appear in the open drawer', (tester) async {
    final (_, l, repository) = await _openStyle(tester);
    repository.failWrites = true;
    await _tap(tester, _switch(l.avatars));
    expect(find.text(l.liveSaveFailed).hitTestable(), findsOneWidget);
  });
}

Finder _switch(String label) => find.descendant(
      of: find.ancestor(of: find.text(label), matching: find.byType(Row)).first,
      matching: find.byType(Switch),
    );

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pump();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<(ProviderContainer, AppLocalizations, _StyleRepository)> _openStyle(
    WidgetTester tester,
    {String language = 'en',
    Stream<List<ChatMessage>>? chat}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(360, 600);
  addTearDown(tester.view.reset);
  final repository = _StyleRepository();
  final container = ProviderContainer(overrides: [
    if (chat != null)
      chatProvider.overrideWith((_) async* {
        yield const [];
        yield* chat;
      }),
    settingsProvider.overrideWith((_) => SettingsNotifier(
        settingsRepository: repository, systemLanguageCode: () => language)),
  ]);
  addTearDown(container.dispose);
  final notifier = container.read(settingsProvider.notifier);
  await notifier.ready;
  await notifier.updateLatest((s) =>
      s.copyWith(overlayEnabled: false, nameColorMode: NameColorMode.single));
  await tester.pumpWidget(UncontrolledProviderScope(
    container: container,
    child: const AirstreamApp(),
  ));
  await tester.pumpAndSettle();
  final l = AppLocalizations.of(tester.element(find.byType(Scaffold).first))!;
  tester.state<ScaffoldState>(find.byType(Scaffold).first).openDrawer();
  await tester.pumpAndSettle();
  await _tap(tester, find.byTooltip(l.appearance));
  return (container, l, repository);
}

class _StyleRepository implements SettingsRepository {
  bool failWrites = false;
  String? lastWrite;

  @override
  Future<String?> read() async => null;

  @override
  Future<void> write(String json) async {
    if (failWrites) throw StateError('Disk unavailable');
    lastWrite = json;
  }
}
