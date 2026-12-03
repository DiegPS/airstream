import 'dart:io';

import 'package:airstream/application/app_controller.dart';
import 'package:airstream/application/app_providers.dart';
import 'package:airstream/application/rules/rule_model.dart';
import 'package:airstream/l10n/generated/app_localizations.dart';
import 'package:airstream/main.dart';
import 'package:airstream/services/templates/template_library.dart';
import 'package:airstream/services/tts_service.dart';
import 'package:airstream/settings/settings_model.dart';
import 'package:airstream/settings/settings_notifier.dart';
import 'package:airstream/ui/chat_screen.dart';
import 'package:airstream/ui/widgets/chat_bubble.dart';
import 'package:airstream/ui/widgets/settings_controls.dart';
import 'package:airstream/ui/widgets/sidebar_tab_bar.dart';
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  for (final size in [const Size(360, 600), const Size(1280, 800)]) {
    for (final language in ['en', 'es']) {
      for (final scale in [1.0, 1.3]) {
        testWidgets('${size.width}x${size.height}, $language, scale $scale',
            (tester) async {
          SharedPreferences.setMockInitialValues({});
          tester.view.devicePixelRatio = 1;
          tester.view.physicalSize = size;
          addTearDown(tester.view.reset);
          final dispatcher = tester.platformDispatcher;
          dispatcher.textScaleFactorTestValue = scale;
          addTearDown(dispatcher.clearTextScaleFactorTestValue);

          await tester.pumpWidget(ProviderScope(
            overrides: [
              settingsProvider.overrideWith((_) => _LayoutSettings(language)),
              appControllerProvider.overrideWith((ref) {
                final controller = AppController();
                ref.onDispose(controller.dispose);
                return controller;
              }),
              ttsLoadStateProvider.overrideWith((_) => Stream.value(
                    const TtsLoadState(
                      modelId: 'pocket-tts-int8',
                      phase: TtsLoadPhase.error,
                    ),
                  )),
              templateLibraryProvider.overrideWith((ref) {
                final library = _EmptyTemplates();
                ref.onDispose(library.dispose);
                return library;
              }),
              chatPreviewProvider.overrideWith((_) => true),
            ],
            child: Consumer(builder: (context, ref, _) {
              ref.watch(ttsLoadStateProvider);
              ref.watch(templateLibraryProvider);
              return const AirstreamApp();
            }),
          ));
          await tester.pump(); // Load the settings fixture before opening tabs.
          final chat = find.byType(ChatScreen);
          final context = tester.element(chat);
          final l = AppLocalizations.of(context)!;
          expect(Localizations.localeOf(context).languageCode, language);
          expect(MediaQuery.textScalerOf(context).scale(10),
              closeTo(10 * scale, .01));
          if (size.width == 360) {
            final scaffold =
                find.descendant(of: chat, matching: find.byType(Scaffold));
            tester.state<ScaffoldState>(scaffold.first).openDrawer();
            await tester.pump(); // Start the drawer transition.
            await tester.pump(const Duration(milliseconds: 300));
          }

          final tabBar = find.byType(SidebarTabBar);
          expect(tabBar.hitTestable(), findsOneWidget);
          expect(find.byType(ChatBubble), findsWidgets);
          expect(tester.takeException(), isNull,
              reason: 'Chat with settings open');
          final tabs = tester.widget<SidebarTabBar>(tabBar).tabs;
          expect(tabs, hasLength(8));
          for (final (index, tab) in tabs.indexed) {
            if (index != 0) {
              final label = tab.status == null
                  ? tab.label
                  : '${tab.label} · ${tab.status!.$3}';
              final button =
                  find.descendant(of: tabBar, matching: find.byTooltip(label));
              expect(button.hitTestable(), findsOneWidget);
              await tester.tap(button);
              await tester.pump();
            }
            expect(tester.widget<SidebarTabBar>(tabBar).selectedIndex, index);
            expect(
                find
                    .byKey(PageStorageKey<String>('sidebar-tab-$index'))
                    .hitTestable(),
                findsOneWidget);
            expect(tester.takeException(), isNull, reason: tab.label);
            if (index == 1) {
              final error = find.text(l.ttsStatusErrorDescription);
              expect(error, findsOneWidget);
              expect(
                  tester.renderObject<RenderParagraph>(error).didExceedMaxLines,
                  isFalse);
              final badge = find
                  .textContaining(l.ttsModelStatusBadge('', l.error).trim());
              expect(tester.widget<Text>(badge).style?.fontWeight,
                  FontWeight.w700);
            }
            if (index == 3) {
              final connect = tester.widget<ElevatedButton>(
                  find.widgetWithText(ElevatedButton, l.connectObs));
              expect(connect.style!.backgroundColor!.resolve({}),
                  settingsObsColor);
              expect(connect.style!.foregroundColor!.resolve({}), Colors.black);
              final status = find.descendant(
                of: find.byKey(const PageStorageKey<String>('sidebar-tab-3')),
                matching: find.text(l.obsStatusDisconnected),
              );
              expect(tester.widget<Text>(status).style?.fontWeight,
                  FontWeight.w700);
            }
          }
          // The System frame also lays out the now-loaded offstage tabs.
          expect(
              find.byKey(const Key('rule-layout-sweep'), skipOffstage: false),
              findsOneWidget);
          expect(find.text(l.templatesEmptyGuide, skipOffstage: false),
              findsOneWidget);
        });
      }
    }
  }
}

class _LayoutSettings extends SettingsNotifier {
  _LayoutSettings(String language) : super(systemLanguageCode: () => language) {
    state = SettingsModel(
      appLanguageCode: language,
      obsEnabled: true,
      ttsEnabled: true,
      ttsModelId: 'pocket-tts-int8',
      liveCaptionsEnabled: true,
      twitchChannel: 'creator',
      youtubeHandle: '@creator',
      kickSlug: 'creator',
      youtubeDualStreamEnabled: true,
      youtubeHorizontalUrl: 'https://www.youtube.com/watch?v=abcdefghijk',
      youtubeVerticalUrl: 'https://www.youtube.com/watch?v=lmnopqrstuv',
      rules: [RuleSchema.newRule('manual', id: 'layout-sweep')],
    );
  }
}

class _EmptyTemplates extends TemplateLibrary {
  _EmptyTemplates() : super(Directory('.'));

  @override
  Future<List<TemplateInfo>> list() async => [];
}
