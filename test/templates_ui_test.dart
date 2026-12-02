import 'dart:async';
import 'dart:io';

import 'package:airstream/application/app_providers.dart';
import 'package:airstream/l10n/app_localization_delegates.dart';
import 'package:airstream/l10n/generated/app_localizations.dart';
import 'package:airstream/services/media_library.dart';
import 'package:airstream/services/templates/template_library.dart';
import 'package:airstream/settings/settings_model.dart';
import 'package:airstream/settings/settings_notifier.dart';
import 'package:airstream/ui/widgets/media_library_card.dart';
import 'package:airstream/ui/widgets/template_fields.dart';
import 'package:airstream/ui/widgets/templates_card.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _id = '1234567890abcdef';
final _info = TemplateInfo(
  'test',
  TemplateManifest('test', {
    'name': 'Una plantilla con un nombre muy largo ' * 20,
    'fields': [
      {'key': 'count', 'type': 'number', 'min': 0, 'max': 500, 'default': 10},
      {'key': 'sound', 'type': 'media', 'kind': 'audio'},
    ],
  }),
  [],
  '.',
);

class _Settings extends SettingsNotifier {
  _Settings(SettingsModel model) : super(systemLanguageCode: () => 'es') {
    state = model;
  }

  @override
  Future<void> update(SettingsModel settings) async => state = settings;
}

class _Templates extends TemplateLibrary {
  _Templates({this.items = const []}) : super(Directory('.'));
  final List<TemplateInfo> items;
  bool failListing = false;
  bool failReadingValues = false;
  Map<String, Object?> values = {};
  String html = '<p>Saved</p>';
  final fileWrites = <String>[];
  @override
  Future<List<TemplateInfo>> list() async {
    if (failListing) throw StateError('Cannot list templates');
    return items;
  }

  @override
  Future<Map<String, Object?>> editorValues(TemplateInfo info) async {
    if (failReadingValues) throw StateError('Cannot read template fields');
    return info.manifest.values(values);
  }

  @override
  Future<Map<String, Object?>> resolvedValues(String id) => editorValues(_info);
  @override
  Future<void> writeValues(String id, Map values) async =>
      this.values = Map<String, Object?>.from(values);
  @override
  Future<String?> readTemplateFile(String id, String name) async =>
      name == 'index.html' ? html : null;
  @override
  Future<void> writeTemplateFile(
      String id, String name, String contents) async {
    fileWrites.add(name);
    if (name == 'index.html') html = contents;
  }
}

class _Media extends MediaLibrary {
  _Media() : super(Directory('.'), () => {});
  int deletes = 0;
  @override
  Future<void> delete(String id, {Future<void> Function()? onDeleted}) async {
    deletes++;
    await onDeleted?.call();
  }
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<void> mount(WidgetTester tester, Widget body,
      {required _Templates templates,
      _Media? media,
      SettingsModel model = const SettingsModel()}) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(360, 600);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(ProviderScope(
      overrides: [
        settingsProvider.overrideWith((ref) => _Settings(model)),
        templateLibraryProvider.overrideWith((ref) async => templates),
        templateErrorsProvider.overrideWith((ref) => Stream.value({})),
        templateCountsProvider.overrideWith((ref) => Stream.value({})),
        overlayUrlProvider.overrideWithValue(null),
        if (media != null)
          mediaLibraryProvider.overrideWith((ref) async => media),
      ],
      child: MaterialApp(
        locale: const Locale('es'),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: SingleChildScrollView(child: body)),
      ),
    ));
    await tester.pumpAndSettle();
  }

  Future<void> openEditor(WidgetTester tester) async {
    final menu = find.byKey(const Key('template-menu-test'));
    await tester.ensureVisible(menu);
    await tester.tap(menu);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('template-edit-test')));
    await tester.pumpAndSettle();
  }

  testWidgets('Editor reports success only after writing a changed file',
      (tester) async {
    final templates = _Templates(items: [_info]);
    await mount(tester, const TemplatesCard(), templates: templates);
    await openEditor(tester);
    final l = lookupAppLocalizations(const Locale('es'));
    final save = find.byKey(const Key('template-editor-save'));

    await tester.tap(save);
    await tester.pumpAndSettle();
    expect(templates.fileWrites, isEmpty);
    expect(find.text(l.templatesSaved), findsNothing);

    await tester.enterText(
        find.byKey(const Key('template-editor-html')), '<p>Changed</p>');
    await tester.tap(save);
    await tester.pumpAndSettle();
    expect(templates.fileWrites, ['index.html']);
    expect(find.text(l.templatesSaved), findsOneWidget);

    await tester.tap(save);
    await tester.pumpAndSettle();
    expect(templates.fileWrites, ['index.html']);
    expect(find.text(l.templatesSaved), findsNothing);
  });

  testWidgets('Spanish editor handles Escape without discarding edits silently',
      (tester) async {
    final templates = _Templates(items: [_info]);
    await mount(tester, const TemplatesCard(), templates: templates);
    final l = lookupAppLocalizations(const Locale('es'));
    expect(find.text(l.obsTemplatePurpose), findsOneWidget);
    expect(
        find.text(
            l.obsBrowserSize(_info.manifest.width, _info.manifest.height)),
        findsOneWidget);
    expect(find.text(l.obsTemplateServerOff), findsOneWidget);
    final preview = find.byKey(const Key('template-preview-test'));
    expect(tester.widget<TextButton>(preview).onPressed, isNull);
    expect(find.byTooltip(l.templatePreviewServerOff), findsOneWidget);
    await openEditor(tester);
    expect(
      tester
          .widget<OutlinedButton>(
            find.widgetWithText(OutlinedButton, l.templatesPreview),
          )
          .onPressed,
      isNull,
    );
    final field = find.byKey(const Key('template-editor-html'));
    await tester.enterText(field, '<p>Draft</p>');
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(tester.widget<TextField>(field).controller!.text, '<p>Draft</p>');
    await tester.tap(find.byKey(const Key('template-editor-save')));
    await tester.pumpAndSettle();
    expect(templates.html, '<p>Draft</p>');
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(field, findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Installed template URLs are above a collapsed gallery at 360 px',
      (tester) async {
    await mount(tester, const TemplatesCard(),
        templates: _Templates(items: [_info]));
    final l = lookupAppLocalizations(const Locale('es'));
    final gallery = find.text(l.templatesGallery);
    final item = find.byKey(const Key('gallery-item-recent-support'));
    final url = find.byWidgetPredicate((widget) =>
        widget is SelectableText && widget.data!.endsWith('/custom/test/'));
    expect(
        tester.getBottomLeft(url).dy, lessThan(tester.getTopLeft(gallery).dy));
    expect(item, findsNothing);
    await tester.ensureVisible(gallery);
    await tester.tap(gallery);
    await tester.pumpAndSettle();
    expect(item, findsOneWidget);
    await tester.tap(gallery);
    await tester.pumpAndSettle();
    expect(item, findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'Retrying a failed listing opens the gallery for an empty library',
      (tester) async {
    final templates = _Templates()..failListing = true;
    await mount(tester, const TemplatesCard(), templates: templates);
    final l = lookupAppLocalizations(const Locale('es'));
    expect(find.text(l.templatesFailed), findsOneWidget);
    templates.failListing = false;
    await tester.tap(find.text(l.retry));
    await tester.pumpAndSettle();
    expect(find.text(l.templatesFailed), findsNothing);
    expect(find.text(l.templatesEmptyGuide), findsOneWidget);
    expect(
        find.byKey(const Key('gallery-item-recent-support')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Spanish numeric field rejects bounds and saves decimal input',
      (tester) async {
    final templates = _Templates();
    await mount(tester, TemplateFields(library: templates, info: _info),
        templates: templates);
    await tester.tap(find.byKey(const Key('template-fields-test')));
    await tester.pumpAndSettle();
    final field = find.byKey(const Key('template-field-test-count'));
    await tester.enterText(field, '50');
    await tester.enterText(field, '501');
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.textContaining('entre 0 y 500'), findsOneWidget);
    expect(templates.values, isEmpty);
    expect(find.textContaining('Agrega un archivo compatible'), findsOneWidget);
    await tester.enterText(field, '12,5');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(templates.values['count'], 12.5);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Template field load error clears after a successful reload',
      (tester) async {
    final templates = _Templates()..failReadingValues = true;
    await mount(tester, TemplateFields(library: templates, info: _info),
        templates: templates);
    await tester.tap(find.byKey(const Key('template-fields-test')));
    await tester.pumpAndSettle();
    final l = lookupAppLocalizations(const Locale('es'));
    final error = find.text(l.templatesFailed);
    expect(error, findsOneWidget);

    templates
      ..failReadingValues = false
      ..values = {'count': 35};
    final field = find.byKey(const Key('template-field-test-count'));
    await tester.showKeyboard(field);
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(tester.widget<TextField>(field).controller!.text, '35');
    expect(error, findsNothing);
  });

  testWidgets('Spanish media deletion supports cancel and confirms just once',
      (tester) async {
    final media = _Media();
    await mount(tester, const MediaLibraryCard(),
        templates: _Templates(),
        media: media,
        model: SettingsModel(mediaLibrary: {
          _id: {
            'name': 'Un nombre largo ' * 5,
            'kind': 'audio',
            'ext': 'wav',
            'bytes': 50,
            'addedAt': 0,
          },
        }));
    final delete = find.byKey(const Key('media-delete-$_id'));
    final confirm = find.byKey(const Key('media-delete-confirm'));
    await tester.tap(delete);
    await tester.pumpAndSettle();
    expect(confirm.hitTestable(), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(media.deletes, 0);
    await tester.tap(delete);
    await tester.pumpAndSettle();
    await tester.tap(confirm);
    await tester.pumpAndSettle();
    expect(media.deletes, 1);
    expect(delete, findsNothing);
    expect(find.textContaining('Pulsa «Agregar archivos»'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Media library builds rows as the list scrolls', (tester) async {
    String id(int index) => index.toRadixString(16).padLeft(16, '0');
    await mount(tester, const MediaLibraryCard(),
        templates: _Templates(),
        media: _Media(),
        model: SettingsModel(mediaLibrary: {
          for (var i = 0; i < 30; i++)
            id(i): {
              'name': 'Clip ${i.toString().padLeft(2, '0')}',
              'kind': 'audio',
              'ext': 'wav',
              'bytes': 50,
              'addedAt': 0,
            },
        }));
    final first = find.byKey(Key('media-item-${id(0)}'));
    final last = find.byKey(Key('media-preview-${id(29)}'));
    final list = find.byKey(const PageStorageKey('media-items'));
    expect(first, findsOneWidget);
    expect(last, findsNothing);
    await tester.dragUntilVisible(
        last.hitTestable(), list, const Offset(0, -160));
    await tester.pumpAndSettle();
    expect(last.hitTestable(), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Template import shows work and rejects a second submission',
      (tester) async {
    const channel = MethodChannel('plugins.flutter.io/file_selector');
    final messenger = tester.binding.defaultBinaryMessenger;
    final picker = Completer<List<String>>();
    var opens = 0;
    messenger.setMockMethodCallHandler(channel, (_) {
      opens++;
      return picker.future;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
    await mount(tester, const TemplatesCard(), templates: _Templates());
    final button = find.byKey(const Key('templates-import'));
    final submit = tester.widget<OutlinedButton>(button).onPressed!;
    submit();
    submit();
    await tester.pump();
    expect(tester.widget<OutlinedButton>(button).onPressed, isNull);
    expect(find.text('Importando…'), findsOneWidget);
    expect(opens, 1);
    picker.completeError(PlatformException(code: 'picker-unavailable'));
    await tester.pumpAndSettle();
    expect(find.textContaining('No se pudo importar la plantilla'),
        findsOneWidget);
    expect(tester.widget<OutlinedButton>(button).onPressed, isNotNull);
  });
}
