import 'package:airstream/models/chat_message.dart';
import 'package:airstream/ui/widgets/platform_badge.dart';
import 'package:airstream/ui/widgets/chat_network_image.dart';
import 'package:material_ui/material_ui.dart';

class AuthorAvatar extends StatelessWidget {
  const AuthorAvatar({
    super.key,
    required this.name,
    required this.platform,
    this.url,
    this.channelId = '',
    this.color,
    this.showPlatformBadge = false,
  });

  final String name;
  final Platform platform;
  final String? url;
  final String channelId;
  final String? color;
  final bool showPlatformBadge;

  @override
  Widget build(BuildContext context) {
    final backgroundColor = _nameToColor(name, color);

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: const Color(0x33FFFFFF), width: 2),
          ),
          child: Semantics(
            image: true,
            label: name,
            excludeSemantics: true,
            child: ClipOval(
              child: url != null && url!.isNotEmpty
                  ? ChatNetworkImage(
                      imageUrl: url!,
                      cacheKey: ChatImageCache.key(
                        kind: 'avatar',
                        identity: '${platform.name}:$channelId',
                        url: url!,
                      ),
                      width: 44,
                      height: 44,
                      fit: BoxFit.cover,
                      placeholder: _initials(backgroundColor),
                    )
                  : _initials(backgroundColor),
            ),
          ),
        ),
        if (showPlatformBadge)
          Positioned(
            right: -2,
            bottom: -2,
            child: PlatformBadge(
              platform: platform,
              mode: PlatformBadgeMode.overlay,
            ),
          ),
      ],
    );
  }

  Widget _initials(Color backgroundColor) {
    final nameParts = name
        .trim()
        .split(RegExp(r'\s+'))
        .map((part) => part.replaceFirst(RegExp(r'^@+'), ''))
        .where((part) => part.isNotEmpty);
    final initials = nameParts.isEmpty
        ? '?'
        // First visible character, not the first UTF-16 unit: `part[0]`
        // split emoji and other surrogate pairs into a broken glyph.
        : nameParts
            .take(2)
            .map((part) => part.characters.first.toUpperCase())
            .join();

    return ColoredBox(
      color: backgroundColor,
      child: Center(
        child: Text(
          initials,
          maxLines: 1,
          overflow: TextOverflow.clip,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 12,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.2,
          ),
        ),
      ),
    );
  }

  static Color _nameToColor(String name, String? hex) {
    if (hex != null && hex.startsWith('#') && hex.length == 7) {
      try {
        return Color(int.parse('FF${hex.substring(1)}', radix: 16));
      } catch (_) {
        // Invalid optional profile colors safely fall back to the platform color.
      }
    }

    var hash = 0;
    for (var i = 0; i < name.length; i++) {
      hash = name.codeUnitAt(i) + ((hash << 5) - hash);
    }

    final hue = hash.abs() % 360;
    return HSLColor.fromAHSL(1.0, hue.toDouble(), 0.6, 0.4).toColor();
  }
}
