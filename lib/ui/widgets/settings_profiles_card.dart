import 'dart:convert';
import 'dart:io';

import 'package:airstream/application/app_providers.dart';
import 'package:airstream/l10n/generated/app_localizations.dart';
import 'package:airstream/services/app_logger.dart';
import 'package:airstream/services/media_library.dart';
import 'package:airstream/services/system_backup.dart';
import 'package:airstream/settings/settings_document.dart';
import 'package:airstream/settings/settings_notifier.dart';
import 'package:airstream/settings/settings_profiles.dart';
import 'package:airstream/ui/widgets/settings_controls.dart';
import 'package:airstream/ui/widgets/ui_card.dart';
import 'package:file_selector/file_selector.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';

/// Saves the current setup under a name and switches between setups.
class SettingsProfilesCard extends ConsumerStatefulWidget {
  const SettingsProfilesCard({super.key});

  @override
  ConsumerState<SettingsProfilesCard> createState() =>
      _SettingsProfilesCardState();
}

class _SettingsProfilesCardState extends ConsumerState<SettingsProfilesCard> {
  final _name = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _write(Future<void> Function() action, {String? success}) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await action();
      if (mounted && success != null) showLiveMessage(context, success);
    } catch (_) {
      if (mounted) {
        showLiveMessage(context, AppLocalizations.of(context)!.liveSaveFailed);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final loading = ref.watch(settingsInitializationProvider).isLoading;
    final profiles = ref.watch(settingsProvider.select((s) => s.profiles));
    final notifier = ref.read(settingsProvider.notifier);
    final names = profiles.keys.toList()..sort();
    final name = _name.text.trim();
    final exists = profiles.containsKey(name);
    final atLimit = !exists && profiles.length >= SettingsProfiles.maxProfiles;
    final unavailable = loading || _busy;

    Future<void> save() async {
      final name = _name.text.trim();
      final saved = ref.read(settingsProvider).profiles;
      final exists = saved.containsKey(name);
      if (_busy ||
          loading ||
          name.isEmpty ||
          (!exists && saved.length >= SettingsProfiles.maxProfiles)) {
        return;
      }
      if (exists &&
          !await confirmLiveAction(context,
              title: l.profileOverwriteTitle,
              content: name,
              action: l.profileSave)) {
        return;
      }
      if (!mounted) return;
      await _write(() async {
        await notifier.updateLatest((s) => SettingsProfiles.save(s, name));
        if (mounted && _name.text.trim() == name) _name.clear();
      }, success: l.profileSaved(name));
    }

    return UiCard(
      key: const Key('profiles-card'),
      title: l.profilesTitle,
      icon: Icons.bookmarks_outlined,
      description: l.profilesDescription,
      children: [
        if (unavailable) const LinearProgressIndicator(),
        for (final name in names)
          Row(
            children: [
              Expanded(
                child: Tooltip(
                  message: name,
                  child: Text(name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: settingsItemTitleStyle),
                ),
              ),
              TextButton(
                key: Key('profile-apply-$name'),
                onPressed: unavailable
                    ? null
                    : () async {
                        final confirmed = await confirmLiveAction(
                          context,
                          title: l.profileApplyTitle,
                          content: name,
                          action: l.profileApply,
                          actionKey: const Key('profile-apply-confirm'),
                        );
                        if (!confirmed || !mounted) return;
                        await _write(
                          () => notifier.updateLatest((s) {
                            final profile = s.profiles[name];
                            if (profile == null) {
                              throw StateError('Profile missing');
                            }
                            return SettingsProfiles.apply(s, profile);
                          }),
                          success: l.profileApplied(name),
                        );
                      },
                child: Text(l.profileApply),
              ),
              IconButton(
                key: Key('profile-delete-$name'),
                tooltip: l.profileDelete,
                icon: const Icon(Icons.delete_outline_rounded, size: 16),
                color: const Color(0xFFFF6B6B),
                onPressed: unavailable
                    ? null
                    : () async {
                        final confirmed = await confirmLiveAction(
                          context,
                          title: l.profileDelete,
                          content: name,
                          action: l.profileDelete,
                        );
                        if (!confirmed || !mounted) return;
                        await _write(() => notifier.updateLatest(
                              (s) => SettingsProfiles.delete(s, name),
                            ));
                      },
              ),
            ],
          ),
        if (!loading && names.isEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(l.profilesEmpty, style: settingsHintStyle),
          ),
        settingsLabel(l.profileNameLabel),
        Row(
          children: [
            Expanded(
              child: TextField(
                key: const Key('profile-name'),
                controller: _name,
                enabled: !unavailable,
                onChanged: (_) => setState(() {}),
                onSubmitted: (_) => save(),
                decoration: settingsInput(hint: l.profileNameHint),
              ),
            ),
            const SizedBox(width: 8),
            Tooltip(
              message: atLimit
                  ? l.profileLimit(SettingsProfiles.maxProfiles)
                  : name.isEmpty
                      ? l.profileNameRequired
                      : '',
              child: ElevatedButton(
                key: const Key('profile-save'),
                onPressed: unavailable || atLimit || name.isEmpty ? null : save,
                style: dialogPrimaryStyle(),
                child: Text(l.profileSave),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Exports, imports and resets the settings.
class SettingsBackupCard extends ConsumerStatefulWidget {
  const SettingsBackupCard({super.key});

  @override
  ConsumerState<SettingsBackupCard> createState() => _SettingsBackupCardState();
}

class _SettingsBackupCardState extends ConsumerState<SettingsBackupCard> {
  bool _busy = false;

  static const _jsonType = XTypeGroup(label: 'JSON', extensions: ['json']);

  XTypeGroup _backupType(AppLocalizations l, {bool import = false}) =>
      XTypeGroup(label: l.backupFileType, extensions: [
        'airstream-backup',
        if (import) 'zip',
      ]);

  Future<SystemBackup> _service() async {
    final (support, templates, media) = await (
      getApplicationSupportDirectory(),
      ref.read(templateLibraryProvider.future),
      ref.read(mediaLibraryProvider.future),
    ).wait;
    return SystemBackup(
      support: support,
      templates: templates,
      media: media,
    );
  }

  String _errorMessage(AppLocalizations l, Object error, String fallback) =>
      switch (error) {
        FormatException(message: 'version') => l.backupUnsupportedVersion,
        FormatException(message: 'path') => l.backupUnsafePath,
        FormatException(message: 'size') => l.backupSizeLimit,
        FormatException(message: 'media') => l.backupMediaInvalid,
        FormatException(message: 'rollback') => l.backupRollbackError,
        FormatException() => l.backupInvalid,
        _ => fallback,
      };

  Future<void> _runBackup(Future<void> Function() action) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await action();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<bool?> _reviewSettingsImport({
    required String summary,
    required String? profileName,
  }) {
    final l = AppLocalizations.of(context)!;
    var saveProfile = false;
    return showDialog<bool>(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (dialog, refresh) => AlertDialog(
          key: const Key('settings-import-review'),
          insetPadding:
              const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          scrollable: true,
          title: Text(l.settingsImportReviewTitle),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(summary, style: settingsBodyStyle),
              const SizedBox(height: 12),
              Text(l.settingsImportReviewWarning, style: settingsBodyStyle),
              if (profileName != null)
                CheckboxListTile(
                  key: const Key('settings-import-save-profile'),
                  contentPadding: EdgeInsets.zero,
                  title: Text(l.settingsImportSaveProfile(profileName),
                      style: settingsBodyStyle),
                  value: saveProfile,
                  onChanged: (value) =>
                      refresh(() => saveProfile = value == true),
                )
              else
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(l.settingsImportProfileFull,
                      style: settingsHintStyle),
                ),
            ],
          ),
          actions: [
            OutlinedButton(
              autofocus: true,
              style: dialogSecondaryStyle(),
              onPressed: () => Navigator.pop(dialog),
              child: Text(l.cancel),
            ),
            OutlinedButton(
              key: const Key('settings-import-confirm'),
              style: dialogSecondaryStyle(destructive: true),
              onPressed: () => Navigator.pop(dialog, saveProfile),
              child: Text(l.settingsImportReplace),
            ),
          ],
        ),
      ),
    );
  }

  Future<bool?> _review(
    AppLocalizations l,
    ValidatedSystemBackup backup,
    Future<void> Function() restore,
  ) {
    var applying = false;
    final missingUrls = backup.rulesMissingHttpUrls(ref.read(settingsProvider));
    final created = backup.createdAt.toLocal();
    final dates = MaterialLocalizations.of(context);
    final date = dates.formatMediumDate(created);
    final time = dates.formatTimeOfDay(TimeOfDay.fromDateTime(created));
    return showDialog<bool>(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (dialogContext, refresh) => PopScope(
          canPop: !applying,
          child: AlertDialog(
            scrollable: true,
            title: Text(l.backupRestoreEverything),
            content: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(l.backupRestoreContents(backup.rules, backup.templates,
                    backup.media, '$date $time')),
                const SizedBox(height: 12),
                Text(l.backupRestoreReview),
                if (backup.networkTemplateNames.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  for (final name in backup.networkTemplateNames)
                    Text('$name (${l.templatesInternet})',
                        style: const TextStyle(color: Color(0xFFFFB15C))),
                  Text(l.backupTemplateTrust),
                ],
                if (missingUrls.isNotEmpty)
                  Text(
                      '${l.ruleLabel('kresetHttpUrl')} ${missingUrls.join(', ')}'),
                if (backup.missingExternalAudio.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Text(l.backupMissingExternalAudio),
                  for (final path in backup.missingExternalAudio) Text(path),
                ],
                if (applying) const LinearProgressIndicator(),
              ],
            ),
            actions: [
              OutlinedButton(
                autofocus: true,
                style: dialogSecondaryStyle(),
                onPressed:
                    applying ? null : () => Navigator.pop(dialogContext, false),
                child: Text(l.cancel),
              ),
              // Replaces settings, templates and media: a destructive action.
              OutlinedButton(
                style: dialogSecondaryStyle(destructive: true),
                key: const Key('backup-restore-confirm'),
                onPressed: applying
                    ? null
                    : () async {
                        refresh(() => applying = true);
                        try {
                          await restore();
                        } finally {
                          if (dialogContext.mounted) {
                            Navigator.pop(dialogContext, true);
                          }
                        }
                      },
                child: Text(l.backupRestoreConfirm),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final notifier = ref.read(settingsProvider.notifier);
    final unavailable =
        _busy || ref.watch(settingsInitializationProvider).isLoading;
    // Failures read in red so they never look like the success notice.
    void notify(String text, {bool error = false}) =>
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(
            content: Text(text,
                style: error
                    ? const TextStyle(color: Color(0xFFFF6B6B), fontSize: 13)
                    : null),
            duration: Duration(milliseconds: error ? 4000 : 1800),
          ));

    Future<void> export() async {
      try {
        final location = await getSaveLocation(
          suggestedName: 'airstream-settings.json',
          acceptedTypeGroups: const [_jsonType],
        );
        if (location == null || !context.mounted) return;
        await File(location.path).writeAsString(
          SettingsProfiles.export(ref.read(settingsProvider)),
        );
        if (context.mounted) notify(l.settingsExported);
      } catch (_, stack) {
        AppLogger.warning('Settings export failed', stackTrace: stack);
        if (context.mounted) notify(l.settingsExportFailed, error: true);
      }
    }

    Future<void> import() async {
      try {
        final file = await openFile(acceptedTypeGroups: const [_jsonType]);
        if (file == null || !context.mounted) return;
        final source = await file.readAsString();
        if (!mounted) return;
        final incoming = SettingsDocumentCodec.decode(source).settings;
        final document = jsonDecode(source) as Map<String, dynamic>;
        final fields = document.containsKey('schemaVersion')
            ? document['settings'] as Map<String, dynamic>
            : document;
        final current = ref.read(settingsProvider);
        String? profileName;
        if (current.profiles.length < SettingsProfiles.maxProfiles &&
            incoming.profiles.length < SettingsProfiles.maxProfiles) {
          final name = l.settingsImportProfileName;
          profileName = name;
          for (var index = 2;
              current.profiles.containsKey(profileName) ||
                  incoming.profiles.containsKey(profileName);
              index++) {
            profileName = '$name ($index)';
          }
        }
        final saveProfile = await _reviewSettingsImport(
          summary: l.settingsImportSummary(
            fields.length - (fields.containsKey('profiles') ? 1 : 0),
            incoming.profiles.length,
            fields.keys.any((key) =>
                    key.startsWith('youtube') ||
                    key.startsWith('twitch') ||
                    key.startsWith('kick'))
                ? 'included'
                : 'missing',
            fields.keys
                    .any((key) => key.startsWith('obs') && key != 'obsPassword')
                ? 'included'
                : 'missing',
          ),
          profileName: profileName,
        );
        if (saveProfile == null || !mounted) return;
        // Import replaces the profile list. Capture now, then save the snapshot
        // alongside the imported profiles once the replacement succeeds.
        final snapshot = saveProfile
            ? SettingsProfiles.capture(ref.read(settingsProvider))
            : null;
        final media = await ref.read(mediaLibraryProvider.future);
        if (!mounted) return;
        await media.withStableFiles(() => notifier.importSettings(
              source,
              mediaDirectory: media.directory,
            ));
        if (snapshot != null && profileName != null) {
          final name = profileName;
          try {
            await notifier.updateLatest((s) {
              if (s.profiles.length >= SettingsProfiles.maxProfiles ||
                  s.profiles.containsKey(name)) {
                throw StateError('No slot for the pre-import profile');
              }
              return s.copyWith(profiles: {...s.profiles, name: snapshot});
            });
          } catch (_, stack) {
            AppLogger.warning('Pre-import profile save failed',
                stackTrace: stack);
            if (mounted) notify(l.settingsImportProfileFailed, error: true);
            return;
          }
        }
        if (context.mounted) notify(l.settingsImported);
      } on FormatException {
        if (context.mounted) notify(l.settingsImportFailed, error: true);
      } on TypeError {
        if (context.mounted) notify(l.settingsImportFailed, error: true);
      } catch (_, stack) {
        AppLogger.warning('Settings import failed', stackTrace: stack);
        if (context.mounted) {
          notify(l.settingsImportCouldNotApply, error: true);
        }
      }
    }

    Future<void> exportEverything() => _runBackup(() async {
          try {
            final location = await getSaveLocation(
              suggestedName: 'airstream.airstream-backup',
              acceptedTypeGroups: [_backupType(l)],
            );
            if (location == null || !mounted) return;
            final service = await _service();
            await notifier.ready;
            if (!mounted) return;
            final path = location.path;
            final omittedAudio = await service.exportCurrent(
              path.toLowerCase().endsWith('.airstream-backup')
                  ? path
                  : '$path.airstream-backup',
              () => ref.read(settingsProvider),
            );
            if (!context.mounted) return;
            if (omittedAudio.isEmpty) {
              notify(l.backupExportDone);
            } else {
              await showDialog<void>(
                context: context,
                builder: (dialogContext) => AlertDialog(
                  scrollable: true,
                  title: Text(l.backupExportDone),
                  content: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l.backupExportAudioSizeLimit),
                      const SizedBox(height: 12),
                      for (final path in omittedAudio) Text(path),
                    ],
                  ),
                  actions: [
                    OutlinedButton(
                      style: dialogSecondaryStyle(),
                      onPressed: () => Navigator.pop(dialogContext),
                      child: Text(l.close),
                    ),
                  ],
                ),
              );
            }
          } catch (error, stack) {
            AppLogger.warning('Full backup export failed', stackTrace: stack);
            if (context.mounted) {
              notify(_errorMessage(l, error, l.backupExportError), error: true);
            }
          }
        });

    Future<void> restoreEverything() => _runBackup(() async {
          ValidatedSystemBackup? backup;
          try {
            final file = await openFile(
                acceptedTypeGroups: [_backupType(l, import: true)]);
            if (file == null || !mounted) return;
            final service = await _service();
            final validated = backup = await service.validate(file.path);
            if (!mounted) return;
            Object? failure;
            final applied = await _review(l, validated, () async {
              try {
                await service.restore(validated, notifier);
              } catch (error, stack) {
                AppLogger.warning('Full backup restore failed',
                    stackTrace: stack);
                failure = error;
              }
            });
            if (!context.mounted || applied != true) return;
            final error = failure;
            notify(
                error == null
                    ? l.backupRestoreDone
                    : _errorMessage(l, error, l.backupRestoreError),
                error: error != null);
          } catch (error, stack) {
            AppLogger.warning('Full backup validation failed',
                stackTrace: stack);
            if (context.mounted) {
              notify(_errorMessage(l, error, l.backupRestoreError),
                  error: true);
            }
          } finally {
            await backup?.dispose();
          }
        });

    Future<void> reset() async {
      final confirmed = await confirmLiveAction(
        context,
        title: l.settingsResetTitle,
        content: l.settingsResetConfirmation,
        action: l.settingsReset,
        actionKey: const Key('settings-reset-confirm'),
      );
      if (!confirmed || !context.mounted) return;
      try {
        await notifier.updateLatest(SettingsProfiles.resetToDefaults);
      } catch (_) {
        if (context.mounted) notify(l.liveSaveFailed, error: true);
        return;
      }
      if (context.mounted) notify(l.settingsResetDone);
    }

    return UiCard(
      key: const Key('backup-card'),
      title: l.settingsBackupTitle,
      icon: Icons.save_alt_rounded,
      description: l.settingsBackupDescription,
      children: [
        if (unavailable) const LinearProgressIndicator(),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 8,
          children: [
            OutlinedButton.icon(
              key: const Key('settings-export'),
              style: secondarySettingsStyle(),
              onPressed: unavailable ? null : () => _runBackup(export),
              icon: const Icon(Icons.upload_file_rounded, size: 16),
              label: Text(l.settingsExport),
            ),
            OutlinedButton.icon(
              key: const Key('settings-import'),
              style: secondarySettingsStyle(),
              onPressed: unavailable ? null : () => _runBackup(import),
              icon: const Icon(Icons.download_rounded, size: 16),
              label: Text(l.settingsImport),
            ),
            OutlinedButton.icon(
              key: const Key('backup-export-everything'),
              style: secondarySettingsStyle(),
              onPressed: unavailable ? null : exportEverything,
              icon: const Icon(Icons.archive_outlined, size: 16),
              label: Text(l.backupExportEverything),
            ),
            OutlinedButton.icon(
              key: const Key('backup-restore-everything'),
              style: secondarySettingsStyle(),
              onPressed: unavailable ? null : restoreEverything,
              icon: const Icon(Icons.restore_rounded, size: 16),
              label: Text(l.backupRestoreEverything),
            ),
            Align(
                alignment: AlignmentDirectional.centerStart,
                child: OutlinedButton.icon(
                  key: const Key('settings-reset'),
                  onPressed: unavailable ? null : () => _runBackup(reset),
                  icon: const Icon(Icons.restart_alt_rounded, size: 16),
                  label: Text(l.settingsReset),
                  style: secondarySettingsStyle(destructive: true),
                )),
          ],
        ),
      ],
    );
  }
}
