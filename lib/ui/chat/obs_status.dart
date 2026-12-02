part of 'package:airstream/ui/chat_screen.dart';

class _ChatObsStatus extends ConsumerWidget {
  const _ChatObsStatus();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ref.watch(settingsProvider.select((s) => s.obsEnabled))) {
      return const SizedBox.shrink();
    }
    final settings = ref.watch(settingsProvider);
    final spacing = settings.messageGap < 6 ? 6.0 : settings.messageGap;
    return Padding(
      padding: EdgeInsets.fromLTRB(24, spacing, 24, spacing),
      child: Align(
        alignment: chatHorizontalAlignment(settings.chatTextAlign),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 320),
          child: _ObsStatusCard(compact: true, displaySettings: settings),
        ),
      ),
    );
  }
}

class _ObsStatusCard extends ConsumerStatefulWidget {
  const _ObsStatusCard({
    this.compact = false,
    required this.displaySettings,
  });

  final bool compact;
  final SettingsModel displaySettings;

  @override
  ConsumerState<_ObsStatusCard> createState() => _ObsStatusCardState();
}

class _ObsStatusCardState extends ConsumerState<_ObsStatusCard> {
  Widget? _lastVisible;

  @override
  Widget build(BuildContext context) {
    // Keep the settings tab's scroll geometry while hidden, without listening
    // to stats. Resuming reads the latest data from the provider.
    final compact = widget.compact;
    if (!compact && !TickerMode.valuesOf(context).enabled) {
      return _lastVisible ?? const SizedBox.shrink();
    }
    final l = AppLocalizations.of(context)!;
    final displaySettings = widget.displaySettings;
    ref.watch(obsStateProvider.select((value) {
      final state = value.valueOrNull ?? const ObsState();
      final recording = state.recordingActive && (state.connected || !compact);
      // Compare rendered values so sub-display precision changes and hidden
      // metrics leave this subtree alone.
      return (
        _obsStatusVisuals(state, l, displaySettings),
        state.error?.isNotEmpty == true,
        compact ? '' : state.host,
        (state.connected || !compact) && _showObsScene(displaySettings, state)
            ? state.currentScene
            : '',
        !compact && state.connected && _showObsStreamState(displaySettings)
            ? (state.reconnecting, state.outputActive)
            : null,
        !compact && recording && _showObsRecordingState(displaySettings)
            ? state.recordingPaused
            : null,
        state.connected && _showObsFps(displaySettings)
            ? state.fps.toStringAsFixed(0)
            : null,
        state.connected && _showObsBitrate(displaySettings)
            ? state.bitrateKbps.toStringAsFixed(0)
            : null,
        state.connected &&
                (!compact || state.outputActive) &&
                _showObsDroppedFrames(displaySettings)
            ? (
                state.dropPercentage.toStringAsFixed(1),
                state.droppedFrames,
                state.dropTrend
              )
            : null,
        state.connected &&
                recording &&
                _showObsRecordingDuration(displaySettings)
            ? _formatObsDuration(state.recordingDurationMs)
            : null,
        state.connected && recording && _showObsRecordingSize(displaySettings)
            ? _formatObsBytes(state.recordingBytes)
            : null,
        !compact && state.connected,
      );
    }));
    final state = ref.read(obsStateProvider).valueOrNull ?? const ObsState();
    final (title, color) = _obsStatusVisuals(state, l, displaySettings);

    if (compact) {
      return _ObsCompactPill(
        state: state,
        title: title,
        color: color,
        styleSettings: displaySettings,
        displaySettings: displaySettings,
      );
    }

    return _lastVisible = Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF1B1B1B),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFF2E2E2E)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    color: color,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          if (state.host.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              state.host,
              style: const TextStyle(
                color: Colors.white38,
                fontSize: 11,
                fontFamily: 'monospace',
              ),
            ),
          ],
          if (_showObsScene(displaySettings, state)) ...[
            const SizedBox(height: 6),
            Text(
              l.obsScenePrefix(state.currentScene),
              style: const TextStyle(color: Colors.white54, fontSize: 11),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
          if (state.connected && _showObsStreamState(displaySettings)) ...[
            const SizedBox(height: 6),
            Text(
              state.reconnecting
                  ? l.obsStatusReconnecting
                  : state.outputActive
                      ? l.obsOutputLive
                      : l.obsOutputOffline,
              style: const TextStyle(color: Colors.white38, fontSize: 11),
            ),
          ],
          if (_showObsRecordingState(displaySettings) &&
              state.recordingActive) ...[
            const SizedBox(height: 6),
            Text(
              state.recordingPaused
                  ? l.obsRecordingPaused
                  : l.obsRecordingActive,
              style: const TextStyle(color: Colors.white54, fontSize: 11),
            ),
          ],
          if (state.connected) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                if (_showObsBitrate(displaySettings))
                  _ObsPillBadge(
                    label: '${state.bitrateKbps.toStringAsFixed(0)} kbps',
                    foreground: const Color(0xFFE7E7E7),
                    background: const Color(0xFF2A2A2A),
                    fontSize: 10,
                  ),
                if (_showObsFps(displaySettings))
                  _ObsPillBadge(
                    label: '${state.fps.toStringAsFixed(0)} FPS',
                    foreground: const Color(0xFFE7E7E7),
                    background: const Color(0xFF2A2A2A),
                    fontSize: 10,
                  ),
                if (_showObsDroppedFrames(displaySettings))
                  _ObsPillBadge(
                    label: l.droppedFramesBadge(
                      state.dropPercentage.toStringAsFixed(1),
                      state.droppedFrames,
                    ),
                    foreground: _obsDropBadgeForeground(state.dropTrend),
                    background: _obsDropBadgeBackground(state.dropTrend),
                    fontSize: 10,
                  ),
                if (_showObsRecordingDuration(displaySettings) &&
                    state.recordingActive)
                  _ObsPillBadge(
                    label: _formatObsDuration(state.recordingDurationMs),
                    foreground: const Color(0xFFFFB4AB),
                    background: const Color(0x33FF6B6B),
                    fontSize: 10,
                  ),
                if (_showObsRecordingSize(displaySettings) &&
                    state.recordingActive)
                  _ObsPillBadge(
                    label: _formatObsBytes(state.recordingBytes),
                    foreground: const Color(0xFFE7E7E7),
                    background: const Color(0xFF2A2A2A),
                    fontSize: 10,
                  ),
              ],
            ),
          ],
          if (state.error != null && state.error!.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              l.obsConnectionProblem,
              style: const TextStyle(
                color: Color(0xFFFF6B6B),
                fontSize: 11,
                height: 1.35,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ObsCompactPill extends StatelessWidget {
  const _ObsCompactPill({
    required this.state,
    required this.title,
    required this.color,
    required this.styleSettings,
    required this.displaySettings,
  });

  final ObsState state;
  final String title;
  final Color color;
  final SettingsModel styleSettings;
  final SettingsModel displaySettings;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final showScene = state.connected && _showObsScene(displaySettings, state);
    final showBubble = styleSettings.showBubble;
    final bubbleOpacity = styleSettings.messageOpacity.clamp(0.0, 1.0);
    final backgroundColor = _obsCompactBackground(
      showBubble: showBubble,
      bubbleOpacity: bubbleOpacity,
    );
    final border = _obsCompactBorder(
      showBubble: showBubble,
      bubbleOpacity: bubbleOpacity,
    );
    final radius = BorderRadius.circular(styleSettings.borderRadius);

    return Container(
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: radius,
        border: border,
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          child: Wrap(
            spacing: 4,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if (state.error?.isNotEmpty == true)
                Tooltip(
                  message: l.obsConnectionProblem,
                  child: settingsStatus(title, color),
                )
              else
                settingsStatus(title, color),
              if (showScene)
                Tooltip(
                  message: l.obsScenePrefix(state.currentScene),
                  child: Text(
                    state.currentScene,
                    style: settingsHintStyle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              if (state.connected && _showObsFps(displaySettings))
                _ObsPillBadge(
                  label: '${state.fps.toStringAsFixed(0)} FPS',
                  tooltip: l.fps,
                  foreground: const Color(0xFFE7E7E7),
                  background: const Color(0xFF242424),
                  fontSize: 10,
                ),
              if (state.connected && _showObsBitrate(displaySettings))
                _ObsPillBadge(
                  label: '${state.bitrateKbps.toStringAsFixed(0)} kbps',
                  tooltip: l.bitrate,
                  foreground: const Color(0xFFE7E7E7),
                  background: const Color(0xFF242424),
                  fontSize: 10,
                ),
              if (state.connected &&
                  state.outputActive &&
                  _showObsDroppedFrames(displaySettings))
                _ObsPillBadge(
                  label: l.droppedFramesBadge(
                    state.dropPercentage.toStringAsFixed(1),
                    state.droppedFrames,
                  ),
                  tooltip: l.droppedFrames,
                  foreground: _obsDropBadgeForeground(state.dropTrend),
                  background: _obsDropBadgeBackground(state.dropTrend),
                  fontSize: 10,
                ),
              if (state.connected &&
                  state.recordingActive &&
                  _showObsRecordingDuration(displaySettings))
                _ObsPillBadge(
                  label: 'REC ${_formatObsDuration(state.recordingDurationMs)}',
                  tooltip: l.recordingDuration,
                  foreground: const Color(0xFFFFB4AB),
                  background: const Color(0x33FF6B6B),
                  fontSize: 10,
                ),
              if (state.connected &&
                  state.recordingActive &&
                  _showObsRecordingSize(displaySettings))
                _ObsPillBadge(
                  label: _formatObsBytes(state.recordingBytes),
                  tooltip: l.recordingSize,
                  foreground: const Color(0xFFE7E7E7),
                  background: const Color(0xFF242424),
                  fontSize: 10,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ObsPillBadge extends StatelessWidget {
  const _ObsPillBadge({
    required this.label,
    required this.foreground,
    required this.background,
    required this.fontSize,
    this.tooltip,
  });

  final String label;
  final Color foreground;
  final Color background;
  final double fontSize;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final badge = Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: foreground,
          fontSize: fontSize,
          fontWeight: FontWeight.w600,
          fontFamily: 'monospace',
        ),
      ),
    );
    return tooltip == null ? badge : Tooltip(message: tooltip!, child: badge);
  }
}

(String, Color) _obsStatusVisuals(
  ObsState state,
  AppLocalizations l,
  SettingsModel? settings,
) {
  if (state.connecting) {
    return (l.obsStatusConnecting, const Color(0xFFFFB15C));
  }
  if (!state.connected) {
    if (state.error?.isNotEmpty == true) {
      return (l.obsStatusConnectionFailed, const Color(0xFFFF6B6B));
    }
    return (l.obsStatusDisconnected, Colors.white38);
  }
  // OBS keeps outputActive while the stream output reconnects; showing
  // the green live state then would hide a dropped stream.
  if (state.reconnecting) {
    return (l.obsStatusReconnecting, const Color(0xFFFFB15C));
  }
  final live = state.outputActive && _showObsStreamState(settings);
  final recording = state.recordingActive && _showObsRecordingState(settings);
  if (recording && state.recordingPaused) {
    return (
      live ? l.obsStatusLiveAndRecPaused : l.obsStatusRecPaused,
      const Color(0xFFFFB15C),
    );
  }
  if (live && recording) {
    return (l.obsStatusLiveAndRec, const Color(0xFF53FC18));
  }
  if (live) {
    return (l.obsStatusLive, const Color(0xFF53FC18));
  }
  if (recording) {
    return (l.obsStatusRecording, const Color(0xFFFF6B6B));
  }
  return (l.obsStatusConnected, const Color(0xFF5B9CFF));
}

bool _showObsScene(SettingsModel? settings, ObsState state) {
  if (settings == null) return state.currentScene.isNotEmpty;
  return settings.obsShowCurrentScene && state.currentScene.isNotEmpty;
}

bool _showObsStreamState(SettingsModel? settings) {
  if (settings == null) return true;
  return settings.obsShowStreamState;
}

bool _showObsFps(SettingsModel? settings) {
  if (settings == null) return true;
  return settings.obsShowFps;
}

bool _showObsBitrate(SettingsModel? settings) {
  if (settings == null) return true;
  return settings.obsShowBitrate;
}

bool _showObsDroppedFrames(SettingsModel? settings) {
  if (settings == null) return true;
  return settings.obsShowDroppedFrames;
}

bool _showObsRecordingState(SettingsModel? settings) {
  if (settings == null) return true;
  return settings.obsShowRecordingState;
}

bool _showObsRecordingDuration(SettingsModel? settings) {
  if (settings == null) return true;
  return settings.obsShowRecordingDuration;
}

bool _showObsRecordingSize(SettingsModel? settings) {
  if (settings == null) return true;
  return settings.obsShowRecordingSize;
}

Color _obsDropBadgeForeground(ObsDropTrend trend) {
  return switch (trend) {
    ObsDropTrend.rising => const Color(0xFFFF6B6B),
    ObsDropTrend.steady => const Color(0xFFFFB15C),
    ObsDropTrend.normal => Colors.white70,
  };
}

Color _obsDropBadgeBackground(ObsDropTrend trend) {
  return switch (trend) {
    ObsDropTrend.rising => const Color(0x44FF5252),
    ObsDropTrend.steady => const Color(0x33FFC107),
    ObsDropTrend.normal => const Color(0xFF2A2A2A),
  };
}

String _formatObsDuration(int ms) {
  final totalSeconds = (ms / 1000).floor();
  final hours = totalSeconds ~/ 3600;
  final minutes = (totalSeconds % 3600) ~/ 60;
  final seconds = totalSeconds % 60;

  if (hours > 0) {
    return '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }
  return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
}

String _formatObsBytes(int bytes) {
  if (bytes <= 0) return '0 MB';
  final mb = bytes / (1024 * 1024);
  if (mb >= 1024) {
    return '${(mb / 1024).toStringAsFixed(1)} GB';
  }
  return '${mb.toStringAsFixed(1)} MB';
}

Color _obsCompactBackground({
  required bool showBubble,
  required double bubbleOpacity,
}) {
  if (!showBubble || bubbleOpacity <= 0) return Colors.transparent;

  const baseColor = Color(0xFF111111);

  return baseColor.withAlpha((255 * bubbleOpacity).round().clamp(0, 255));
}

Border? _obsCompactBorder({
  required bool showBubble,
  required double bubbleOpacity,
}) {
  if (!showBubble) return null;

  final side = BorderSide(
    color: Colors.white.withValues(alpha: 0.1 * bubbleOpacity),
  );

  return Border.fromBorderSide(side);
}
