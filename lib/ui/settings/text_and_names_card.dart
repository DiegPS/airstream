part of 'package:airstream/ui/chat_screen.dart';

class _TextAndNamesCard extends StatefulWidget {
  const _TextAndNamesCard({required this.settings, required this.onChanged});

  final SettingsModel settings;
  final ValueChanged<SettingsModel> onChanged;

  @override
  State<_TextAndNamesCard> createState() => _TextAndNamesCardState();
}

class _TextAndNamesCardState extends State<_TextAndNamesCard> {
  static const _otherFont = '';
  static final _samples = [
    for (final (platform, name) in [
      (Platform.youtube, 'Alex'),
      (Platform.twitch, 'Sam'),
      (Platform.kick, 'Luz'),
    ])
      ChatMessage(
        platform: platform,
        id: name,
        author: ChatAuthor(name: name, channelId: ''),
        items: const [],
        timestamp: DateTime.fromMillisecondsSinceEpoch(0),
        isModerator: platform == Platform.twitch,
      ),
  ];

  late final _customFont = TextEditingController(
    text: _isCustom(widget.settings)
        ? ChatFonts.normalize(widget.settings.chatFontFamily)
        : '',
  );
  late bool _showCustomFont = _isCustom(widget.settings);
  bool _invalidFont = false;

  static bool _isCustom(SettingsModel s) =>
      s.chatFontInstalledOnly ||
      ![...ChatFonts.windows, ...ChatFonts.google]
          .contains(ChatFonts.normalize(s.chatFontFamily));

  @override
  void didUpdateWidget(covariant _TextAndNamesCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    final s = widget.settings;
    final old = oldWidget.settings;
    if (old.chatFontFamily == s.chatFontFamily &&
        old.chatFontInstalledOnly == s.chatFontInstalledOnly) {
      return;
    }
    final custom = _isCustom(s);
    if (custom && ChatFonts.validate(_customFont.text) == s.chatFontFamily) {
      return;
    }
    _showCustomFont = custom;
    _invalidFont = false;
    _customFont.text = custom ? ChatFonts.normalize(s.chatFontFamily) : '';
  }

  @override
  void dispose() {
    _customFont.dispose();
    super.dispose();
  }

  void _selectFont(String? family) {
    if (family == null) return;
    setState(() {
      _showCustomFont = family == _otherFont;
      _invalidFont = false;
      if (!_showCustomFont) _customFont.clear();
    });
    if (!_showCustomFont) {
      widget.onChanged(widget.settings.copyWith(
        chatFontFamily: family,
        chatFontInstalledOnly: false,
      ));
    }
  }

  void _editCustomFont(String value) {
    final family = ChatFonts.validate(value);
    setState(() => _invalidFont = family == null);
    if (family != null) {
      widget.onChanged(widget.settings.copyWith(
        chatFontFamily: family,
        chatFontInstalledOnly: true,
      ));
    }
  }

  DropdownMenuItem<String> _fontOption(String family) => DropdownMenuItem(
        value: family,
        child: Text(
          family,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontFamily: family,
            fontFamilyFallback: const [ChatFonts.defaultFamily],
          ),
        ),
      );

  DropdownMenuItem<String> _fontGroup(String label) => DropdownMenuItem(
        enabled: false,
        child: Text(label,
            style: const TextStyle(
                color: Colors.white38,
                fontSize: 11,
                fontWeight: FontWeight.w700)),
      );

  Future<void> _pickColor(AppLocalizations l) async {
    final color = await showDialog<String>(
      context: context,
      builder: (context) => _NameColorDialog(
        settings: widget.settings,
        samples: _samples,
        l: l,
      ),
    );
    if (color != null && mounted) {
      widget.onChanged(widget.settings.copyWith(nameColorSingle: color));
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.settings;
    final l = AppLocalizations.of(context)!;
    final font = ChatFonts.normalize(s.chatFontFamily);
    final modeLabels = {
      NameColorMode.platform: l.nameColorPlatform,
      NameColorMode.platformThenGenerated: l.nameColorPlatformThenGenerated,
      NameColorMode.generated: l.nameColorGenerated,
      NameColorMode.single: l.nameColorSingle,
      NameColorMode.brand: l.nameColorBrand,
    };
    return UiCard(
      title: l.textAndNames,
      icon: Icons.text_fields_rounded,
      children: [
        settingsLabel(l.chatFontFamily),
        settingsDropdown<String>(
          key: const Key('font-family'),
          value: _showCustomFont ? _otherFont : font,
          menuMaxHeight: 360,
          items: [
            _fontGroup(l.chatFontWindows),
            ...ChatFonts.windows.map(_fontOption),
            _fontGroup(l.chatFontGoogle),
            ...ChatFonts.google.map(_fontOption),
            DropdownMenuItem(value: _otherFont, child: Text(l.chatFontOther)),
          ],
          onChanged: _selectFont,
        ),
        if (_showCustomFont) ...[
          const SizedBox(height: 6),
          TextField(
            key: const Key('font-family-custom'),
            controller: _customFont,
            onChanged: _editCustomFont,
            textInputAction: TextInputAction.done,
            decoration: settingsInput(
              hint: l.chatFontOther,
              error: _invalidFont ? l.chatFontInvalid : null,
            ).copyWith(errorMaxLines: 3),
            style: settingsFieldStyle,
          ),
        ],
        if (!_showCustomFont && ChatFonts.google.contains(font)) ...[
          const SizedBox(height: 6),
          Text(l.chatFontGoogleNote, style: settingsHintStyle),
        ],
        const SizedBox(height: 12),
        settingsLabel(l.nameColorMode),
        settingsDropdown<NameColorMode>(
          key: const Key('name-color-mode'),
          value: s.nameColorMode,
          items: [
            for (final entry in modeLabels.entries)
              DropdownMenuItem(
                value: entry.key,
                child: Text(entry.value, overflow: TextOverflow.ellipsis),
              ),
          ],
          onChanged: (mode) {
            if (mode != null) widget.onChanged(s.copyWith(nameColorMode: mode));
          },
        ),
        if (s.nameColorMode == NameColorMode.single) ...[
          const SizedBox(height: 8),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: Semantics(
              label: l.nameColorHex,
              child: OutlinedButton.icon(
                style: secondarySettingsStyle(),
                onPressed: () => _pickColor(l),
                icon: _nameColorSwatch(s.nameColorSingle),
                label: Text(s.nameColorSingle),
              ),
            ),
          ),
          if (_lowNameContrast(_nameColor(s.nameColorSingle), s, _samples))
            settingsStatus(l.styleLowContrast, settingsWarningColor),
        ],
        const SizedBox(height: 8),
        _switchRow(l.nameRoleColors, s.nameRoleColors,
            (value) => widget.onChanged(s.copyWith(nameRoleColors: value))),
        _switchRow(
          l.nameReadability,
          s.nameReadability,
          (value) => widget.onChanged(s.copyWith(nameReadability: value)),
          help: l.styleReadabilityHelp,
        ),
        const SizedBox(height: 8),
        Wrap(
          key: const Key('name-color-preview'),
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final sample in _samples)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Color.alphaBlend(
                    chatBubbleBackground(sample, s),
                    _namePreviewCanvas(s),
                  ),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    PlatformBadge(
                      platform: sample.platform,
                      mode: PlatformBadgeMode.inline,
                    ),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        sample.author.name,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: resolveNameColor(sample, s),
                          fontSize: 13,
                          fontFamily: font,
                          fontFamilyFallback: const [ChatFonts.defaultFamily],
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ],
    );
  }
}

Color _nameColor(String hex) => Color(0xFF000000 |
    (int.tryParse(hex.replaceFirst('#', ''), radix: 16) ?? 0xFFFFFF));

Widget _nameColorSwatch(String hex) =>
    Icon(Icons.circle, color: _nameColor(hex));

Color _namePreviewCanvas(SettingsModel s) => Color.alphaBlend(
      const Color(0xFF0D0D0D).withValues(alpha: s.bgOpacity),
      const Color(0xFF393939),
    );

bool _lowNameContrast(Color color, SettingsModel s, List<ChatMessage> samples) {
  final foreground = color.computeLuminance() + 0.05;
  return samples.any((sample) {
    final background =
        Color.alphaBlend(chatBubbleBackground(sample, s), _namePreviewCanvas(s))
                .computeLuminance() +
            0.05;
    return foreground / background < 4.5 && background / foreground < 4.5;
  });
}

class _NameColorDialog extends StatefulWidget {
  const _NameColorDialog(
      {required this.settings, required this.samples, required this.l});

  final SettingsModel settings;
  final List<ChatMessage> samples;
  final AppLocalizations l;

  @override
  State<_NameColorDialog> createState() => _NameColorDialogState();
}

class _NameColorDialogState extends State<_NameColorDialog> {
  static final _shortRgb = RegExp(r'^[0-9A-Fa-f]{3}$');
  static final _argb = RegExp(r'^[0-9A-Fa-f]{8}$');
  late final _hex =
      TextEditingController(text: widget.settings.nameColorSingle);
  bool _submitted = false;

  @override
  void dispose() {
    _hex.dispose();
    super.dispose();
  }

  String get _color {
    var input = _hex.text.trim().replaceFirst(RegExp(r'^#'), '');
    if (_shortRgb.hasMatch(input)) {
      input = input.split('').map((digit) => digit + digit).join();
    } else if (_argb.hasMatch(input)) {
      input = input.substring(2);
    }
    return SettingsInputNormalizer.hexColor('#$input', fallback: '');
  }

  void _apply() {
    final color = _color;
    if (color.isNotEmpty) _close(color);
  }

  void _close([String? color]) {
    if (_submitted || ModalRoute.of(context)?.isCurrent != true) return;
    _submitted = true;
    Navigator.pop(context, color);
  }

  @override
  Widget build(BuildContext context) {
    final l = widget.l;
    final color = _color;
    final s = widget.settings.copyWith(nameColorSingle: color);
    final sample = widget.samples.first;
    return AlertDialog(
      scrollable: true,
      title: Text(l.nameColorSingle),
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            autofocus: true,
            controller: _hex,
            style: settingsFieldStyle,
            decoration: settingsInput(
              error: color.isEmpty ? l.nameColorHexInvalid : null,
            ).copyWith(
              labelText: l.nameColorHex,
              helperText: l.nameColorHexFormat,
              helperMaxLines: 4,
              errorMaxLines: 3,
              suffixIcon: color.isEmpty
                  ? null
                  : Semantics(
                      image: true,
                      label: '${l.nameColorHex} $color',
                      child: _nameColorSwatch(color),
                    ),
            ),
            textInputAction: TextInputAction.done,
            onEditingComplete: _apply,
            onChanged: (_) => setState(() {}),
          ),
          if (color.isNotEmpty) ...[
            const SizedBox(height: 8),
            ColoredBox(
              color: Color.alphaBlend(
                  chatBubbleBackground(sample, s), _namePreviewCanvas(s)),
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Text(sample.author.name,
                    key: const Key('style-name-draft'),
                    style: settingsItemTitleStyle.copyWith(
                        color: resolveNameColor(sample, s))),
              ),
            ),
            if (_lowNameContrast(_nameColor(color), s, widget.samples))
              settingsStatus(l.styleLowContrast, settingsWarningColor),
          ],
          const SizedBox(height: 8),
          Wrap(
            children: [
              for (final swatch in nameColorPalette)
                IconButton(
                  tooltip: nameColorHex(swatch),
                  isSelected: color == nameColorHex(swatch),
                  icon: _nameColorSwatch(nameColorHex(swatch)),
                  selectedIcon: Icon(Icons.check_circle, color: swatch),
                  onPressed: () =>
                      setState(() => _hex.text = nameColorHex(swatch)),
                ),
            ],
          ),
        ],
      ),
      actions: [
        OutlinedButton(
          style: dialogSecondaryStyle(),
          onPressed: _close,
          child: Text(l.cancel),
        ),
        ElevatedButton(
          style: dialogPrimaryStyle(),
          onPressed: color.isEmpty ? null : _apply,
          child: Text(l.nameColorUse),
        ),
      ],
    );
  }
}
