import 'dart:async';

import 'package:airstream/application/app_controller.dart';
import 'package:airstream/application/app_providers.dart';
import 'package:airstream/application/overlay_coordinator.dart';
import 'package:airstream/l10n/generated/app_localizations.dart';
import 'package:airstream/main.dart';
import 'package:airstream/models/app_notice.dart';
import 'package:airstream/services/obs_service.dart';
import 'package:airstream/settings/settings_model.dart';
import 'package:airstream/settings/settings_notifier.dart';
import 'package:airstream/ui/widgets/settings_controls.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'application/coordinator_fakes.dart';

class _Settings extends SettingsNotifier {
  _Settings({bool obsEnabled = false}) : super(systemLanguageCode: () => 'es') {
    state = SettingsModel(
        appLanguageCode: 'es', overlayEnabled: true, obsEnabled: obsEnabled);
  }
}

class _PendingObsController extends AppController {
  final connection = Completer<void>();
  int calls = 0;

  @override
  Future<void> connectObs() {
    calls++;
    return connection.future;
  }
}

void main() {
  testWidgets('OBS connect submits once while its first request is pending',
      (tester) async {
    final l = lookupAppLocalizations(const Locale('es'));
    final app = _PendingObsController();
    final obs = StreamController<ObsState>();
    addTearDown(() => unawaited(app.dispose()));
    addTearDown(obs.close);
    SharedPreferences.setMockInitialValues({});
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1280, 800);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(ProviderScope(overrides: [
      settingsProvider.overrideWith((_) => _Settings(obsEnabled: true)),
      appControllerProvider.overrideWithValue(app),
      obsStateProvider.overrideWith((_) => obs.stream),
    ], child: const AirstreamApp()));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip(l.obsAndOverlay));
    await tester.pumpAndSettle();
    final connect = find.widgetWithText(ElevatedButton, l.connectObs);
    await tester.tap(connect);
    await tester.tap(connect);
    expect(app.calls, 1);
    app.connection.complete();
    obs.add(const ObsState(connected: true));
    await tester.pumpAndSettle();
    final disconnect = tester.widget<ElevatedButton>(
        find.widgetWithText(ElevatedButton, l.disconnectObs));
    expect(disconnect.style!.backgroundColor!.resolve({}), settingsErrorColor);
    expect(tester.takeException(), isNull);
  });

  testWidgets('OBS setup and recovery at 360 × 600 in Spanish', (tester) async {
    final l = lookupAppLocalizations(const Locale('es'));
    const url = 'http://localhost:8081';
    final overlay = FakeOverlayClient()..hasClients = false;
    final app =
        AppController(overlayCoordinator: OverlayCoordinator(overlay: overlay));
    final server = StreamController<OverlayServerState>();
    final views = StreamController<Map<String, int>>();
    addTearDown(server.close);
    addTearDown(views.close);
    addTearDown(() => unawaited(app.dispose()));
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(360, 600);
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    String? copied;
    var clipboardFails = false;
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.setData') {
        if (clipboardFails) throw PlatformException(code: 'unavailable');
        copied = (call.arguments as Map)['text'] as String;
      }
      return null;
    });
    addTearDown(() =>
        messenger.setMockMethodCallHandler(SystemChannels.platform, null));

    await tester.pumpWidget(ProviderScope(overrides: [
      settingsProvider.overrideWith((ref) => _Settings()),
      appControllerProvider.overrideWithValue(app),
      overlayUrlProvider.overrideWithValue(url),
      overlayServerStateProvider.overrideWith((ref) => server.stream),
      overlayViewCountsProvider.overrideWith((ref) => views.stream),
    ], child: const AirstreamApp()));
    await tester.pumpAndSettle();

    Future<void> press(Finder target) async {
      await tester.ensureVisible(target);
      await tester.tap(target);
      await tester.pumpAndSettle();
    }

    await press(find.byTooltip(l.showSidebarTooltip));
    await press(find.byTooltip(l.obsAndOverlay));
    expect(find.text(l.overlayStarting), findsOneWidget);
    server.add(const OverlayServerState(
      phase: OverlayServerPhase.ready,
      port: 8081,
      requestedPort: 8080,
    ));
    await tester.pumpAndSettle();
    expect(find.text(l.overlayPortFallback(8080, 8081)), findsOneWidget);
    expect(find.text(l.overlayClientsConnected(0)), findsOneWidget);
    expect(find.text(l.obsBrowserNoClients), findsOneWidget);
    final help = find.text(l.obsBrowserHelp);
    final step = find.textContaining(l.obsBrowserAddStep);
    expect(step, findsOneWidget);
    expect(
        tester.widgetList<PageUrlRow>(find.byType(PageUrlRow)), hasLength(7));
    expect(find.text(l.obsBrowserSize(400, 600)), findsOneWidget);
    expect(find.text(l.obsBrowserSize(1920, 1080)), findsOneWidget);

    final alerts = find.byWidgetPredicate(
        (widget) => widget is PageUrlRow && widget.url == '$url/alerts');
    final copy = find.descendant(
        of: alerts, matching: find.widgetWithText(OutlinedButton, l.copyUrl));
    await press(copy);
    expect(copied, '$url/alerts');
    expect(find.text(l.alertsOverlayUrlCopied), findsOneWidget);
    clipboardFails = true;
    await press(copy);
    expect(find.text(l.liveCopyFailed), findsOneWidget);

    final test =
        find.descendant(of: alerts, matching: find.text(l.obsTestAlert));
    await press(test);
    expect(find.text(l.openAlertsOverlayFirst), findsOneWidget);
    overlay.hasClients = true;
    overlay.clientsController.add(1);
    await tester.pumpAndSettle();
    expect(find.text(l.oneOverlayClientConnected), findsOneWidget);
    expect(step, findsNothing);
    await press(test);
    expect(find.text(l.testAlertSent), findsOneWidget);

    final messages = find
        .ancestor(of: find.text(l.obsTestMessages), matching: find.byType(Row))
        .first;
    await press(find.descendant(of: messages, matching: find.byType(Switch)));
    expect(find.text(l.obsTestChatMissing), findsOneWidget);
    views.add({'chat': 1});
    await tester.pumpAndSettle();
    expect(find.text(l.obsTestChatConnected), findsOneWidget);

    overlay.clientsController.add(0);
    await tester.pumpAndSettle();
    expect(step, findsNothing);
    await press(help);
    expect(step, findsOneWidget);

    server.add(
        const OverlayServerState(phase: OverlayServerPhase.error, port: 8080));
    await tester.pumpAndSettle();
    expect(find.text(l.overlayStartFailed(8080)), findsOneWidget);
    expect(find.byType(PageUrlRow), findsNothing);
    server.add(const OverlayServerState());
    await tester.pumpAndSettle();
    expect(find.text(l.obsOverlayStopped), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
