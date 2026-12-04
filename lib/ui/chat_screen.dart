import 'widgets/rule_buttons_card.dart';
import 'package:airstream/ui/widgets/rules_card.dart';
import 'package:airstream/ui/widgets/settings_controls.dart';
import 'package:airstream/ui/settings/settings_search.dart';
import 'package:airstream/ui/widgets/templates_card.dart';
import 'package:airstream/ui/widgets/subathon_card.dart';
import 'package:airstream/ui/widgets/clock_card.dart';
import 'dart:async';
import 'package:airstream/ui/widgets/media_library_card.dart';
import 'package:airstream/settings/media_library_entries.dart';
import 'package:airstream/services/overlay/alert_sounds.dart';
import 'dart:io' as io;

import 'package:airstream/services/overlay/featured_message_delivery.dart';

import 'package:file_selector/file_selector.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/foundation.dart' show mapEquals;
import 'package:flutter/services.dart';
import 'package:intl/intl.dart' show NumberFormat;
import 'package:dart_youtube_chat/dart_youtube_chat.dart' show YoutubeId;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:window_manager/window_manager.dart';

import 'package:airstream/l10n/generated/app_localizations.dart';
import 'package:airstream/application/app_providers.dart';
import 'package:airstream/application/app_controller.dart';
import 'package:airstream/application/chat_queue.dart' show QueueState;
import 'package:airstream/application/name_colors.dart';
import 'package:airstream/models/app_notice.dart';
import 'package:airstream/models/chat_session_state.dart';
import 'package:airstream/models/chat_provider_event.dart';
import 'package:airstream/models/chat_view_filter.dart';
import 'package:airstream/models/youtube_live_metadata.dart';
import 'package:airstream/pipeline/chat_highlighter.dart';
import 'package:airstream/models/chat_message.dart'
    show
        ChatAuthor,
        ChatMessage,
        MessageItem,
        Platform,
        PlatformDisplayName,
        YoutubeStreamOrientation;
import 'package:airstream/services/app_logger.dart';
import 'package:airstream/services/kick_service.dart' show ServiceStatus;
import 'package:airstream/services/obs_service.dart';
import 'package:airstream/services/speech/live_captions_service.dart';
import 'package:airstream/services/speech/speech_model_catalog.dart';
import 'package:airstream/services/templates/template_archive.dart';
import 'package:airstream/services/tts/tts_model_catalog.dart';
import 'package:airstream/services/tts_service.dart'
    show TtsLoadPhase, TtsLoadState;
import 'package:airstream/settings/settings_model.dart';
import 'package:airstream/settings/chat_reading_options.dart';
import 'package:airstream/settings/chat_fonts.dart';
import 'package:airstream/settings/name_color_mode.dart';
import 'package:airstream/settings/alert_type_options.dart';
import 'package:airstream/settings/settings_input_normalizer.dart';
import 'package:airstream/settings/settings_notifier.dart';
import 'package:airstream/preview/sample_messages.dart';
import 'package:airstream/ui/chat/paused_chat_view.dart';
import 'package:airstream/ui/widgets/about_help_card.dart';
import 'package:airstream/ui/widgets/chat_alignment.dart';
import 'package:airstream/ui/widgets/chat_bubble.dart';
import 'package:airstream/ui/widgets/chat_provider_event_banner.dart';
import 'package:airstream/ui/widgets/global_shortcuts_card.dart';
import 'package:airstream/ui/widgets/diagnostics_card.dart';
import 'package:airstream/ui/widgets/recent_alerts_card.dart';
import 'package:airstream/ui/widgets/overlay_style_presets_card.dart';
import 'package:airstream/ui/widgets/poll_card.dart';
import 'package:airstream/ui/widgets/platform_badge.dart';
import 'package:airstream/ui/widgets/giveaway_card.dart';
import 'package:airstream/ui/widgets/queue_card.dart';
import 'package:airstream/ui/widgets/goals_card.dart';
import 'package:airstream/ui/widgets/session_summary_dialog.dart';
import 'package:airstream/ui/widgets/settings_profiles_card.dart';
import 'package:airstream/ui/widgets/sidebar_tab_bar.dart';
import 'package:airstream/ui/widgets/styled_slider_row.dart';
import 'package:airstream/ui/widgets/ui_card.dart';
import 'package:airstream/ui/widgets/window_control_bar.dart';
import 'package:airstream/ui/widgets/youtube_live_stats.dart';
import 'package:airstream/window/window_state.dart';

part 'chat/connection_status.dart';
part 'chat/desktop_top_bar.dart';
part 'chat/obs_status.dart';
part 'settings/settings_sidebar.dart';
part 'settings/settings_components.dart';
part 'settings/settings_form_controllers.dart';
part 'settings/settings_dialogs.dart';
part 'settings/tabs/obs_settings_tab.dart';
part 'settings/tabs/alert_tier_settings.dart';
part 'settings/tabs/style_settings_tab.dart';
part 'settings/text_and_names_card.dart';
part 'settings/tabs/audio_settings_tab.dart';
part 'settings/tabs/channels_settings_tab.dart';
part 'settings/tabs/system_settings_tab.dart';

String _formatByteSize(int bytes) {
  if (bytes >= 1024 * 1024) {
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }
  if (bytes >= 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
  return '$bytes B';
}

class ChatScreen extends ConsumerStatefulWidget {
  const ChatScreen({super.key});

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  static const _sidebarWidth = 380.0;
  static const _minInlineChatWidth = 360.0;

  final _scaffoldKey = GlobalKey<ScaffoldState>();
  final _drawerScaffoldKey = GlobalKey<ScaffoldState>();
  final _sidebarKey = GlobalKey<_SettingsSidebarState>();
  final _channelSaveFailed = ValueNotifier(false);
  int _channelSaveRevision = 0;
  final _sidebarButtonFocus = FocusNode(debugLabel: 'Settings menu');
  final _configureChannelsFocus = FocusNode(debugLabel: 'Configure channels');
  final _chatMessagesFocus = FocusNode(debugLabel: 'Chat messages');
  final _chatSearchFocus = FocusNode(debugLabel: 'Chat search');
  _ChatMessageEntryState? _keyboardEntry;
  String? _keyboardMessageKey;
  FocusNode? _drawerReturnFocus;
  final _scrollController = ScrollController();
  bool _autoScroll = true;

  /// The chat as it was when the viewer scrolled up to read; null while the
  /// chat follows new messages.
  List<ChatMessage>? _pausedSnapshot;
  bool _pausedCountMayBeIncomplete = false;
  int _pausedCountFloor = 0;
  ChatViewFilter? _pausedCountFilter;

  /// Keeps the event banner (and what it queued) when resizing moves the
  /// chat between the inline and drawer layouts.
  final _providerEventBannerKey = GlobalKey();
  ChatProviderEvent? _bannerEvent;
  bool _sidebarVisible = true;
  bool _topBarVisible = true;
  VoidCallback? _restorePersistenceWriters;
  bool _silenceTtsPending = false;
  final _styleChanges = <_StyleResetChange>[];
  _StyleFeedback? _styleFeedback;
  ScaffoldMessengerState? _styleMessenger;
  int _styleFeedbackRevision = 0;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    FocusManager.instance.addEarlyKeyEventHandler(_handleGlobalKeyEvent);
    ref.listenManual(appControllerProvider, (_, controller) {
      _restorePersistenceWriters?.call();
      _restorePersistenceWriters = _reportLivePersistenceFailures(controller);
    }, fireImmediately: true);
    ref.listenManual(settingsProvider, (_, next) {
      for (final change in _styleChanges) {
        change.observe(next);
      }
    });
    unawaited(_connectOnLaunch());
  }

  VoidCallback _reportLivePersistenceFailures(AppController controller) {
    final writeQueue = controller.queueSettingsWriter;
    final writeSettings = controller.ruleSettingsWriter;
    Future<void> report(
        Future<void> write, String Function(AppLocalizations) message) async {
      try {
        await write;
      } catch (_) {
        if (mounted && _scaffoldKey.currentContext != null) {
          final target = _scaffoldKey.currentState?.isDrawerOpen == true
              ? _drawerScaffoldKey.currentContext ?? context
              : context;
          if (target.mounted) {
            showLiveMessage(target, message(AppLocalizations.of(target)!));
          }
        }
        rethrow; // The controller still logs the original failure.
      }
    }

    Future<void> queue(QueueState state) =>
        report(Future.sync(() => writeQueue!(state)), (l) => l.queueSaveFailed);
    Future<void> rules(SettingsModel settings) {
      final historyChanged = !identical(
          settings.giveawayHistory, ref.read(settingsProvider).giveawayHistory);
      final write = Future<void>.sync(() => writeSettings!(settings));
      return historyChanged
          ? report(write, (l) => l.giveawayHistorySaveFailed)
          : write;
    }

    if (writeQueue != null) controller.queueSettingsWriter = queue;
    if (writeSettings != null) controller.ruleSettingsWriter = rules;
    return () {
      if (controller.queueSettingsWriter == queue) {
        controller.queueSettingsWriter = writeQueue;
      }
      if (controller.ruleSettingsWriter == rules) {
        controller.ruleSettingsWriter = writeSettings;
      }
    };
  }

  Future<void> _connectOnLaunch() async {
    try {
      await ref.read(settingsProvider.notifier).ready;
    } catch (_) {
      await WidgetsBinding.instance.endOfFrame;
      if (mounted) {
        showLiveMessage(
            context, AppLocalizations.of(context)!.chatSettingsLoadFailed);
      }
    }
    if (!mounted) return;
    final settings = ref.read(settingsProvider);
    if (settings.connectChatOnLaunch && hasStartableChat(settings)) {
      ref.read(chatConnectionProvider.notifier).state = true;
    }
    if (settings.obsEnabled && settings.obsConnectOnLaunch) {
      unawaited(ref.read(appControllerProvider).connectObs());
    }
  }

  @override
  void dispose() {
    _restorePersistenceWriters?.call();
    FocusManager.instance.removeEarlyKeyEventHandler(_handleGlobalKeyEvent);
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _sidebarButtonFocus.dispose();
    _configureChannelsFocus.dispose();
    _chatMessagesFocus.dispose();
    _chatSearchFocus.dispose();
    _channelSaveFailed.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final atBottom = _scrollController.position.pixels <= 40;
    if (_autoScroll != atBottom) {
      setState(() {
        _autoScroll = atBottom;
        _pausedSnapshot = atBottom
            ? null
            : (ref.read(chatProvider).valueOrNull ?? const <ChatMessage>[]);
        _pausedCountMayBeIncomplete = false;
        _pausedCountFloor = 0;
        _pausedCountFilter = null;
      });
    }
  }

  void _toggleSidebarVisibility({FocusNode? opener}) {
    if (_usesSidebarDrawer(MediaQuery.sizeOf(context).width)) {
      final scaffoldState = _scaffoldKey.currentState;
      if (scaffoldState == null) return;

      if (scaffoldState.isDrawerOpen) {
        scaffoldState.closeDrawer();
      } else {
        _drawerReturnFocus = opener ?? FocusManager.instance.primaryFocus;
        scaffoldState.openDrawer();
      }
      return;
    }

    setState(() => _sidebarVisible = !_sidebarVisible);
  }

  void _onDrawerChanged(bool open) {
    if (_styleFeedback != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _styleFeedback != null) _showStyleFeedback();
      });
    }
    if (open) return;
    final opener = _drawerReturnFocus;
    _drawerReturnFocus = null;
    if (opener == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _scaffoldKey.currentState?.isDrawerOpen == true) return;
      final target = opener.context != null && opener.canRequestFocus
          ? opener
          : _sidebarButtonFocus;
      if (target.context != null) target.requestFocus();
    });
  }

  void _closeSettingsDrawer() => _scaffoldKey.currentState?.closeDrawer();

  Future<void> _showChannelSaveResult(Future<void> write) async {
    final revision = ++_channelSaveRevision;
    var failed = false;
    try {
      await write;
    } catch (_) {
      failed = true;
    }
    if (!mounted || revision != _channelSaveRevision) return;
    _channelSaveFailed.value = failed;
    if (!failed) return;

    final sidebar = _sidebarKey.currentState;
    final drawer = _usesSidebarDrawer(MediaQuery.sizeOf(context).width);
    final visible = drawer
        ? _scaffoldKey.currentState?.isDrawerOpen == true
        : _sidebarVisible;
    if (!visible ||
        sidebar == null ||
        sidebar._selectedTab != 0 ||
        sidebar._search.text.trim().isNotEmpty) {
      showLiveMessage(
        visible && sidebar != null ? sidebar.context : context,
        AppLocalizations.of(context)!.liveSaveFailed,
      );
    }
  }

  void _openConnections() {
    if (_usesSidebarDrawer(MediaQuery.sizeOf(context).width)) {
      _drawerReturnFocus = _configureChannelsFocus;
      _scaffoldKey.currentState?.openDrawer();
    } else if (!_sidebarVisible) {
      setState(() => _sidebarVisible = true);
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _sidebarKey.currentState?._openConnections();
    });
  }

  BuildContext get _feedbackContext =>
      _scaffoldKey.currentState?.isDrawerOpen == true
          ? _drawerScaffoldKey.currentContext ?? context
          : context;

  Future<void> _silenceTts() async {
    if (_silenceTtsPending) return;
    _silenceTtsPending = true;
    try {
      await ref.read(appControllerProvider).silenceTts();
    } catch (_) {
      if (mounted) {
        final target = _feedbackContext;
        if (target.mounted) {
          showLiveMessage(
              target, AppLocalizations.of(target)!.silenceTtsFailed);
        }
      }
    } finally {
      _silenceTtsPending = false;
    }
  }

  void _resumeChat() {
    setState(() {
      _autoScroll = true;
      _pausedSnapshot = null;
    });
    if (_scrollController.hasClients) _scrollController.jumpTo(0);
  }

  void _toggleTopBarVisibility() {
    setState(() => _topBarVisible = !_topBarVisible);
  }

  void _openChatSearch() {
    ref.read(chatSearchOpenProvider.notifier).state = true;
    _chatSearchFocus.requestFocus();
  }

  KeyEventResult _handleGlobalKeyEvent(KeyEvent event) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    if (GlobalShortcutsCard.hasCaptureFocus ||
        ModalRoute.of(context)?.isCurrent == false) {
      return KeyEventResult.ignored;
    }

    final keyboard = HardwareKeyboard.instance;
    final windowNotifier = ref.read(windowStateProvider.notifier);

    final isToggleSidebarShortcut =
        event.logicalKey == LogicalKeyboardKey.keyB &&
            keyboard.isControlPressed &&
            !keyboard.isShiftPressed &&
            !keyboard.isAltPressed &&
            !keyboard.isMetaPressed;

    if (isToggleSidebarShortcut) {
      _toggleSidebarVisibility();
      return KeyEventResult.handled;
    }

    final isToggleTopBarShortcut =
        event.logicalKey == LogicalKeyboardKey.keyT &&
            keyboard.isControlPressed &&
            keyboard.isShiftPressed &&
            !keyboard.isAltPressed &&
            !keyboard.isMetaPressed;

    if (isToggleTopBarShortcut) {
      _toggleTopBarVisibility();
      return KeyEventResult.handled;
    }

    final isToggleAlwaysOnTopShortcut =
        event.logicalKey == LogicalKeyboardKey.keyP &&
            keyboard.isControlPressed &&
            keyboard.isShiftPressed &&
            !keyboard.isAltPressed &&
            !keyboard.isMetaPressed;

    if (isToggleAlwaysOnTopShortcut) {
      unawaited(runWindowAction(context, windowNotifier.toggleAlwaysOnTop));
      return KeyEventResult.handled;
    }

    // While click-through is on, Windows delivers this shortcut as a global
    // hotkey instead; here it turns click-through on from the window.
    final isToggleClickThroughShortcut =
        event.logicalKey == LogicalKeyboardKey.keyC &&
            keyboard.isControlPressed &&
            keyboard.isShiftPressed &&
            !keyboard.isAltPressed &&
            !keyboard.isMetaPressed;

    final isSearchShortcut = event.logicalKey == LogicalKeyboardKey.keyF &&
        keyboard.isControlPressed &&
        !keyboard.isShiftPressed &&
        !keyboard.isAltPressed &&
        !keyboard.isMetaPressed;

    if (isSearchShortcut && _scaffoldKey.currentState?.isDrawerOpen != true) {
      _openChatSearch();
      return KeyEventResult.handled;
    }

    if (isToggleClickThroughShortcut) {
      unawaited(runWindowAction(context, windowNotifier.toggleClickThrough));
      return KeyEventResult.handled;
    }

    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    ref.listen(globalShortcutsProvider, (_, __) {});
    ref.watch(goalTrackingProvider);
    ref.watch(subathonTrackingProvider);
    ref.listen<bool>(chatPreviewProvider, (previous, enabled) {
      final app = ref.read(appControllerProvider);
      if (enabled) {
        app.showOverlayPreview(
          sampleChatMessages(ref.read(settingsProvider).appLanguageCode),
        );
      } else {
        app.hideOverlayPreview();
      }
    });
    // Samples must not stay on screen (or in OBS) once the real chat starts.
    ref.listen<bool>(chatConnectionProvider, (previous, connected) {
      if (connected) ref.read(chatPreviewProvider.notifier).state = false;
    });
    ref.listen<WindowState>(windowStateProvider, (previous, next) {
      final String message;
      if (next.clickThrough && previous?.clickThrough != true) {
        message = l.clickThroughEnabledNotice;
      } else if (next.globalClickThroughHotKeyRegistered == false &&
          previous?.globalClickThroughHotKeyRegistered != false) {
        message = l.globalClickThroughShortcutUnavailable;
      } else {
        return;
      }
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(message)));
    });
    ref.listen<AppNotice?>(
      appNoticeProvider.select((notice) => notice.valueOrNull),
      (previous, next) {
        if (next == null || previous?.id == next.id) return;
        final message = switch (next.code) {
          AppNoticeCode.ttsPlaybackFailed => l.ttsPlaybackFailed,
          AppNoticeCode.voiceCommandFailed => l.voiceCommandFailed,
        };
        ScaffoldMessenger.of(_feedbackContext)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(message),
              backgroundColor: next.severity == AppNoticeSeverity.error
                  ? const Color(0xFF8C1D18)
                  : null,
            ),
          );
      },
    );
    final bgOpacity = ref.watch(settingsProvider.select((s) => s.bgOpacity));
    final scaffoldBg = const Color(0xFF0D0D0D).withValues(alpha: bgOpacity);
    final availableWidth = MediaQuery.sizeOf(context).width;
    final usesSidebarDrawer = _usesSidebarDrawer(availableWidth);
    // Leave enough room for all platform indicators even when Retry,
    // Stop, and Silence TTS are present together.
    final separateStatuses = _topBarVisible &&
        availableWidth < _DesktopTopBar.inlineStatusMinWidth &&
        ref.watch(settingsProvider.select(hasStartableChat));
    final scaffold = Focus(
      autofocus: true,
      child: Scaffold(
        key: _scaffoldKey,
        backgroundColor: scaffoldBg,
        onDrawerChanged: _onDrawerChanged,
        drawer: usesSidebarDrawer
            ? Drawer(
                width: _drawerWidth(availableWidth),
                backgroundColor: const Color(0xFF141414),
                // A drawer covers the main scaffold's snackbars.
                child: ScaffoldMessenger(
                  child: Scaffold(
                    key: _drawerScaffoldKey,
                    primary: false,
                    backgroundColor: const Color(0xFF141414),
                    body: CallbackShortcuts(
                      bindings: {
                        const SingleActivator(LogicalKeyboardKey.escape):
                            _closeSettingsDrawer,
                      },
                      child: FocusScope(
                        child: _SettingsSidebar(
                          key: _sidebarKey,
                          onClose: _closeSettingsDrawer,
                          channelSaveFailed: _channelSaveFailed,
                          onChannelSave: _showChannelSaveResult,
                          onSilenceTts: _silenceTts,
                          onStyleReset: _resetStyle,
                        ),
                      ),
                    ),
                  ),
                ),
              )
            : null,
        drawerEnableOpenDragGesture: usesSidebarDrawer,
        appBar: _topBarVisible
            ? _DesktopTopBar(
                sidebarVisible: usesSidebarDrawer ? false : _sidebarVisible,
                sidebarButtonFocus: _sidebarButtonFocus,
                onToggleSidebar: () =>
                    _toggleSidebarVisibility(opener: _sidebarButtonFocus),
                onSilenceTts: _silenceTts,
                onSearch: _openChatSearch,
                separateStatuses: separateStatuses,
              )
            : null,
        body: LayoutBuilder(
          builder: (context, constraints) {
            if (_usesSidebarDrawer(constraints.maxWidth)) {
              return _chatList();
            }

            return Row(
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  curve: Curves.easeOutCubic,
                  width: _sidebarVisible ? _sidebarWidth : 0,
                  child: ClipRect(
                    child: OverflowBox(
                      alignment: Alignment.centerLeft,
                      minWidth: _sidebarWidth,
                      maxWidth: _sidebarWidth,
                      child: IgnorePointer(
                        ignoring: !_sidebarVisible,
                        child: ExcludeFocus(
                          excluding: !_sidebarVisible,
                          child: TickerMode(
                            enabled: _sidebarVisible,
                            child: SizedBox(
                              width: _sidebarWidth,
                              child: _SettingsSidebar(
                                key: _sidebarKey,
                                channelSaveFailed: _channelSaveFailed,
                                onChannelSave: _showChannelSaveResult,
                                onSilenceTts: _silenceTts,
                                onStyleReset: _resetStyle,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  curve: Curves.easeOutCubic,
                  width: _sidebarVisible ? 1 : 0,
                  color: const Color(0xFF242424),
                ),
                Expanded(
                  child: _chatList(),
                ),
              ],
            );
          },
        ),
      ),
    );

    if (io.Platform.isWindows || io.Platform.isMacOS || io.Platform.isLinux) {
      return _DesktopResizeFrame(child: scaffold);
    }

    return scaffold;
  }

  static bool _usesSidebarDrawer(double width) {
    return width < _sidebarWidth + 1 + _minInlineChatWidth;
  }

  static double _drawerWidth(double availableWidth) {
    return availableWidth < _sidebarWidth ? availableWidth : _sidebarWidth;
  }

  /// The chat pane rebuilds on its own, without the window around it.
  Widget _chatList() => Consumer(
        builder: (context, ref, _) => _chatListContent(context, ref),
      );

  // Entries and keys follow the lifetime of the message, including paused
  // snapshots. Chat buffer churn doesn't require a second key scan.
  final _bubbles = Expando<_ChatMessageEntry>();
  final _messageKeys = Expando<String>();

  String _messageKey(ChatMessage message) =>
      _messageKeys[message] ??= message.dedupeKey;

  Widget _bubbleFor(ChatMessage message) =>
      _bubbles[message] ??= _ChatMessageEntry(
        key: ValueKey(_messageKey(message)),
        message: message,
      );

  ChatViewFilter? _cachedFilter;
  ChatHighlighter? _cachedHighlighter;
  Expando<bool> _filterMatches = Expando<bool>();

  List<ChatMessage> _filterMessages(
    List<ChatMessage> messages,
    ChatViewFilter filter,
    ChatHighlighter highlighter,
  ) {
    if (!identical(filter, _cachedFilter) ||
        !identical(highlighter, _cachedHighlighter)) {
      _cachedFilter = filter;
      _cachedHighlighter = highlighter;
      _filterMatches = Expando<bool>();
    }
    if (!filter.isActive) return messages;
    return [
      for (final message in messages)
        if (_filterMatches[message] ??= filter.accepts(message, highlighter))
          message,
    ];
  }

  void _onChatListFocus(bool focused) {
    if (focused) {
      _handleMessageNavigation();
    } else {
      _keyboardEntry?.setKeyboardSelected(false);
      _keyboardEntry = null;
    }
  }

  KeyEventResult _onChatListKey(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent || !node.hasPrimaryFocus) {
      return KeyEventResult.ignored;
    }
    final keyboard = HardwareKeyboard.instance;
    if (keyboard.isControlPressed ||
        keyboard.isAltPressed ||
        keyboard.isMetaPressed) {
      return KeyEventResult.ignored;
    }
    final key = event.logicalKey;
    final open = key == LogicalKeyboardKey.contextMenu ||
        (keyboard.isShiftPressed
            ? key == LogicalKeyboardKey.f10
            : key == LogicalKeyboardKey.enter ||
                key == LogicalKeyboardKey.numpadEnter);
    if (open && event is KeyDownEvent) {
      _handleMessageNavigation(open: true);
    } else if (!keyboard.isShiftPressed &&
        (key == LogicalKeyboardKey.arrowUp ||
            key == LogicalKeyboardKey.arrowDown)) {
      _handleMessageNavigation(
          step: key == LogicalKeyboardKey.arrowUp ? -1 : 1);
    } else {
      return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  void _handleMessageNavigation({int step = 0, bool open = false}) {
    final listContext = _chatMessagesFocus.context;
    final viewport = listContext?.findRenderObject();
    if (listContext == null || viewport is! RenderBox || !viewport.hasSize) {
      return;
    }
    final bounds = viewport.localToGlobal(Offset.zero) & viewport.size;
    final entries = <(_ChatMessageEntryState, Rect)>[];
    // Traverse only mounted rows, and only in response to keyboard focus or
    // input. Incoming messages do not do any keyboard navigation work.
    void visit(Element element) {
      if (element is StatefulElement &&
          element.state is _ChatMessageEntryState) {
        final entry = element.state as _ChatMessageEntryState;
        final box = element.findRenderObject();
        if (box is RenderBox && box.attached && box.hasSize) {
          entries.add((entry, box.localToGlobal(Offset.zero) & box.size));
        }
      } else {
        element.visitChildElements(visit);
      }
    }

    listContext.visitChildElements(visit);
    if (entries.isEmpty) return;
    entries.sort((a, b) => a.$2.top.compareTo(b.$2.top));
    var index = entries.indexWhere((entry) =>
        entry.$1.widget.message.dedupeKey == _keyboardMessageKey &&
        entry.$2.overlaps(bounds));
    // A burst or filter can move the selection off screen. Restore the
    // highlight first so opening a menu cannot silently target another row.
    final selectionLost = index == -1 && _keyboardMessageKey != null;
    if (index != -1 &&
        step != 0 &&
        (index + step < 0 || index + step >= entries.length)) {
      final scroll = _scrollController.position;
      scroll.jumpTo((scroll.pixels - step * scroll.viewportDimension * 0.8)
          .clamp(scroll.minScrollExtent, scroll.maxScrollExtent));
      return;
    }
    index = index == -1
        ? entries.lastIndexWhere((entry) => entry.$2.overlaps(bounds))
        : index + step;
    if (index == -1) return;
    final (entry, rect) = entries[index];
    if (!identical(_keyboardEntry, entry)) {
      _keyboardEntry?.setKeyboardSelected(false);
      _keyboardEntry = entry..setKeyboardSelected(true);
      _keyboardMessageKey = entry.widget.message.dedupeKey;
    }
    if (open && !selectionLost) {
      unawaited(entry.showActions(rect.intersect(bounds).center));
    } else if (step != 0 &&
        (rect.top < bounds.top || rect.bottom > bounds.bottom)) {
      unawaited(Scrollable.ensureVisible(entry.context, alignment: 0.5));
    }
  }

  Widget _chatListContent(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    final chat = ref.watch(chatProvider);
    final settings = ref.watch(settingsProvider);
    final searchOpen = ref.watch(chatSearchOpenProvider);
    final latestProviderEvent =
        ref.watch(chatProviderEventProvider).valueOrNull;
    final providerEvent = _bannerEvent = bannerProviderEvent(
        latestProviderEvent, _bannerEvent, settings.providerEventBannerKinds);
    Widget buildPane(Widget child) {
      final pane = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (searchOpen) _ChatSearchField(focusNode: _chatSearchFocus),
          Expanded(child: child),
          const _ChatObsStatus(),
        ],
      );
      // The pane keeps the same place in the tree whether or not a banner
      // shows, so the chat keeps its scroll position when one appears.
      return Stack(
        children: [
          Positioned.fill(child: pane),
          if (providerEvent != null)
            Positioned(
              left: 16,
              right: 16,
              top: 12,
              child: Align(
                alignment: chatHorizontalAlignment(settings.chatTextAlign),
                child: TransientChatProviderEventBanner(
                  key: _providerEventBannerKey,
                  event: providerEvent,
                  settings: settings,
                  moderationEvents:
                      ref.read(appControllerProvider).chatModerationEvents,
                  visibleDuration: Duration(
                    seconds: settings.providerEventBannerSeconds,
                  ),
                ),
              ),
            ),
        ],
      );
    }

    return chat.when(
      loading: () => buildPane(
        Center(
          child: CircularProgressIndicator(
            color: settingsSuccessColor,
            semanticsLabel: l.loading,
          ),
        ),
      ),
      error: (_, __) => buildPane(
        Center(
          child: Text(
            l.chatError,
            style: const TextStyle(color: settingsErrorColor),
          ),
        ),
      ),
      data: (chatMessages) {
        final allMessages =
            chatMessages.isEmpty && ref.watch(chatPreviewProvider)
                ? sampleChatMessages(settings.appLanguageCode)
                : chatMessages;
        final viewFilter = ref.watch(chatViewFilterProvider);
        final highlighter = ref.watch(chatHighlighterProvider);
        final liveMessages =
            _filterMessages(allMessages, viewFilter, highlighter);
        final snapshot = _pausedSnapshot;
        final paused = snapshot == null
            ? null
            : pausedChatView(
                _filterMessages(snapshot, viewFilter, highlighter),
                liveMessages,
                retained: chatMessages,
                bufferFull: settings.maxMessages > 0 &&
                    chatMessages.length >= settings.maxMessages,
                snapshotTailKey:
                    snapshot.isEmpty ? null : _messageKey(snapshot.last),
              );
        if (paused != null) {
          _pausedCountMayBeIncomplete |= paused.countMayBeIncomplete;
          if (!identical(_pausedCountFilter, viewFilter)) {
            _pausedCountFilter = viewFilter;
            _pausedCountFloor = 0;
          }
          if (paused.newCount > _pausedCountFloor) {
            _pausedCountFloor = paused.newCount;
          }
        }
        final messages = paused?.messages ?? liveMessages;
        final positions = <String, int>{
          for (var i = 0; i < messages.length; i++) _messageKey(messages[i]): i,
        };
        Widget withControls(Widget content) => Column(
              children: [
                if (viewFilter.isActive) _ChatFilterBar(filter: viewFilter),
                Expanded(child: content),
                if (paused != null)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Wrap(
                      alignment: WrapAlignment.center,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 8,
                      children: [
                        settingsStatus(l.chatPaused, settingsWarningColor),
                        if (_pausedCountMayBeIncomplete || paused.newCount > 0)
                          Text(
                            _pausedCountMayBeIncomplete
                                ? _pausedCountFloor == 0
                                    ? l.pausedChatCountUnavailable
                                    : l.pausedChatAtLeast(_pausedCountFloor)
                                : l.newChatMessages(paused.newCount),
                            style: settingsBodyStyle,
                          ),
                        TextButton.icon(
                          key: const Key('chat-resume-button'),
                          onPressed: _resumeChat,
                          icon: const Icon(Icons.arrow_downward, size: 16),
                          label: Text(l.chatResumeLive),
                        ),
                      ],
                    ),
                  ),
              ],
            );
        if (messages.isEmpty &&
            liveMessages.isEmpty &&
            allMessages.isNotEmpty) {
          return buildPane(withControls(
            Center(
              child: Text(l.chatFilterNoMatches,
                  textAlign: TextAlign.center, style: settingsBodyStyle),
            ),
          ));
        }
        if (messages.isEmpty && liveMessages.isEmpty) {
          if (ref.watch(settingsInitializationProvider).isLoading) {
            return buildPane(withControls(
              Center(child: Text(l.loading, style: settingsBodyStyle)),
            ));
          }
          if (!hasStartableChat(settings)) {
            return buildPane(withControls(
              Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 280),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Semantics(
                          header: true,
                          child: Text(
                            l.noChannelsConfiguredMenuHidden,
                            textAlign: TextAlign.center,
                            style:
                                settingsItemTitleStyle.copyWith(fontSize: 16),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(l.firstRunChannelHint,
                            textAlign: TextAlign.center,
                            style: settingsBodyStyle),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          key: const Key('configure-channels-button'),
                          focusNode: _configureChannelsFocus,
                          style: primarySettingsStyle(),
                          onPressed: _openConnections,
                          child: Text(l.configureChannels,
                              textAlign: TextAlign.center),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ));
          }
          final sessionPhase = ref.watch(chatSessionPhaseProvider);
          final statuses = ref.watch(connectionStatusProvider).valueOrNull;
          // Single YouTube, or dual YouTube where the streams wait for live.
          final youtubeWaiting =
              statuses?['youtube']?.$2 == youtubeWaitingForLiveStatus ||
                  combineYoutubeChatStatuses(statuses?['youtubeHorizontal'],
                              statuses?['youtubeVertical'])
                          .$2 ==
                      youtubeWaitingForLiveStatus;
          final text = switch (sessionPhase) {
            ChatSessionPhase.connecting when youtubeWaiting =>
              l.youtubeWaitingForLive,
            ChatSessionPhase.connecting => l.connectingToChats,
            ChatSessionPhase.connected => l.listeningForMessages,
            ChatSessionPhase.partiallyConnected => l.chatPartiallyConnected,
            ChatSessionPhase.failed => l.chatConnectionsFailed,
            ChatSessionPhase.ended => l.youtubeBroadcastEnded,
            ChatSessionPhase.idle => l.channelsSavedStartPrompt,
          };
          return buildPane(withControls(
            Center(
              child: Text(
                text,
                textAlign: TextAlign.center,
                style: sessionPhase == ChatSessionPhase.failed
                    ? settingsBodyStyle.copyWith(color: settingsErrorColor)
                    : settingsBodyStyle,
              ),
            ),
          ));
        }

        return buildPane(withControls(
          Focus(
            focusNode: _chatMessagesFocus,
            onFocusChange: _onChatListFocus,
            onKeyEvent: _onChatListKey,
            child: Semantics(
              // Keep live rows out of the Windows semantics tree. The controls
              // around the list still expose their labels.
              excludeSemantics: io.Platform.isWindows,
              hint: l.chatMessageKeyboardHint,
              child: ListView.builder(
                controller: _scrollController,
                reverse: true,
                padding: EdgeInsets.fromLTRB(
                  settings.chatHorizontalPadding,
                  24,
                  settings.chatHorizontalPadding,
                  20,
                ),
                itemCount: messages.length,
                itemBuilder: (_, i) =>
                    _bubbleFor(messages[messages.length - 1 - i]),
                // New messages enter at index 0 and shift every other one.
                // Finding bubbles by key lets each keep its element (and its
                // loaded avatar) instead of being rebuilt from scratch.
                findChildIndexCallback: (key) {
                  if (key is! ValueKey<String>) return null;
                  final position = positions[key.value];
                  return position == null
                      ? null
                      : messages.length - 1 - position;
                },
              ),
            ),
          ),
        ));
      },
    );
  }
}

/// Says what the chat window is hiding, with a way back to everything.
class _ChatFilterBar extends ConsumerWidget {
  const _ChatFilterBar({required this.filter});

  final ChatViewFilter filter;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    final parts = [
      if (filter.hiddenPlatforms.isNotEmpty)
        [
          for (final platform in Platform.values)
            if (!filter.hiddenPlatforms.contains(platform))
              chatFilterPlatformName(platform),
        ].join(', '),
      if (filter.role != ChatViewRole.all) chatFilterRoleName(l, filter.role),
      if (filter.query.trim().isNotEmpty) '"${filter.query.trim()}"',
    ];
    return Container(
      key: const Key('chat-filter-bar'),
      margin: const EdgeInsets.fromLTRB(16, 10, 16, 0),
      padding: const EdgeInsets.fromLTRB(12, 4, 4, 4),
      decoration: BoxDecoration(
        color: const Color(0xFF1E2A14),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFF3B5A1F)),
      ),
      child: Row(
        children: [
          const Icon(Icons.filter_list_rounded,
              size: 16, color: settingsSuccessColor),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              l.chatFilterActive(parts.join(' · ')),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: settingsBodyStyle,
            ),
          ),
          TextButton(
            onPressed: () {
              ref.read(chatViewFilterProvider.notifier).state =
                  const ChatViewFilter();
              ref.read(chatSearchOpenProvider.notifier).state = false;
            },
            child: Text(l.chatFilterShowAll),
          ),
        ],
      ),
    );
  }
}

String chatFilterPlatformName(Platform platform) => platform.displayName;

String chatFilterRoleName(AppLocalizations l, ChatViewRole role) =>
    switch (role) {
      ChatViewRole.all => l.chatFilterAll,
      ChatViewRole.members => l.chatFilterMembers,
      ChatViewRole.moderators => l.chatFilterModerators,
      ChatViewRole.highlighted => l.chatFilterHighlighted,
    };

/// A chat message that opens its actions on click: show it on stream or
/// copy it.
class _ChatMessageEntry extends ConsumerStatefulWidget {
  const _ChatMessageEntry({super.key, required this.message});

  final ChatMessage message;

  @override
  ConsumerState<_ChatMessageEntry> createState() => _ChatMessageEntryState();
}

class _ChatMessageEntryState extends ConsumerState<_ChatMessageEntry> {
  bool _keyboardSelected = false;

  void setKeyboardSelected(bool selected) {
    if (mounted && _keyboardSelected != selected) {
      setState(() => _keyboardSelected = selected);
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapUp: (details) => showActions(details.globalPosition),
      onSecondaryTapUp: (details) => showActions(details.globalPosition),
      child: ChatBubble(
        message: widget.message,
        keyboardSelected: _keyboardSelected,
      ),
    );
  }

  Future<void> showActions(Offset position) async {
    final message = widget.message;
    final l = AppLocalizations.of(context)!;
    // The message can leave the lazy list while its popup is open.
    final screen = Scaffold.of(context).context;
    final controller = ref.read(appControllerProvider);
    final overlayReady =
        ref.read(overlayServerStateProvider).valueOrNull?.phase ==
            OverlayServerPhase.ready;
    final overlay =
        Overlay.of(context).context.findRenderObject()! as RenderBox;
    final action = await showMenu<String>(
      context: context,
      color: const Color(0xFF1E1E1E),
      position: RelativeRect.fromRect(
        overlay.globalToLocal(position) & const Size(1, 1),
        Offset.zero & overlay.size,
      ),
      items: [
        PopupMenuItem(
          key: const Key('message-show-on-stream'),
          value: 'stream',
          enabled: overlayReady,
          child: ListTile(
            dense: true,
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.cast_rounded, size: 18),
            title: Text(l.messageShowOnStream),
            subtitle:
                overlayReady ? null : Text(l.messageShowOnStreamNeedsOverlay),
          ),
        ),
        PopupMenuItem(
          key: const Key('message-copy'),
          value: 'copy',
          child: ListTile(
            dense: true,
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.copy_rounded, size: 18),
            title: Text(l.messageCopy),
          ),
        ),
      ],
    );
    if (!screen.mounted || action == null) return;
    final messenger = ScaffoldMessenger.of(screen);
    void notify(String text, {bool canRemove = false}) => messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(text),
        action: canRemove
            ? SnackBarAction(
                label: l.featuredRemove,
                onPressed: controller.removeFeaturedMessage,
              )
            : null,
        duration: const Duration(milliseconds: 1600),
      ));
    switch (action) {
      case 'stream':
        final delivery = controller.featureMessageOnStream(message);
        if (delivery.status == FeaturedMessageStatus.noReceiver) {
          notify(l.messageNoAlertsOverlay);
          return;
        }
        notify(l.messageSentToOverlay, canRemove: true);
        final status = await delivery.completed;
        if (!screen.mounted) return;
        if (status == FeaturedMessageStatus.rendered) {
          notify(l.messageShownOnStream, canRemove: true);
        } else if (status == FeaturedMessageStatus.disconnected) {
          notify(l.messageOverlayDisconnected);
        } else if (status == FeaturedMessageStatus.sent) {
          notify(l.messageOverlayUnconfirmed);
        }
      case 'copy':
        final author = message.author.name.trim();
        final text = message.plainText.trim();
        await copyLiveText(
          screen,
          author.isEmpty ? text : '$author: $text',
          success: l.messageCopied,
        );
    }
  }
}

/// Searches the chat window: only messages containing the text stay.
class _ChatSearchField extends ConsumerStatefulWidget {
  const _ChatSearchField({required this.focusNode});

  final FocusNode focusNode;

  @override
  ConsumerState<_ChatSearchField> createState() => _ChatSearchFieldState();
}

class _ChatSearchFieldState extends ConsumerState<_ChatSearchField> {
  late final _controller = TextEditingController(
    text: ref.read(chatViewFilterProvider).query,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _close() {
    final filter = ref.read(chatViewFilterProvider.notifier);
    filter.state = filter.state.withQuery('');
    ref.read(chatSearchOpenProvider.notifier).state = false;
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
      child: CallbackShortcuts(
        bindings: {const SingleActivator(LogicalKeyboardKey.escape): _close},
        child: TextField(
          key: const Key('chat-search-field'),
          controller: _controller,
          focusNode: widget.focusNode,
          autofocus: true,
          onChanged: (value) {
            final filter = ref.read(chatViewFilterProvider.notifier);
            filter.state = filter.state.withQuery(value);
          },
          textInputAction: TextInputAction.search,
          style: settingsItemTitleStyle,
          decoration: settingsInput(hint: l.chatSearchHint).copyWith(
            prefixIcon: const Icon(Icons.search_rounded, size: 18),
            suffixIcon: IconButton(
              key: const Key('chat-search-close'),
              tooltip: l.chatSearchClose,
              icon: const Icon(Icons.close_rounded, size: 16),
              onPressed: _close,
            ),
          ),
        ),
      ),
    );
  }
}
