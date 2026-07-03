import 'package:flutter/material.dart';

/// A member's distinguishing mark. Stored as a single text token on the member
/// row: either a `#RRGGBB` colour hex or an emoji. This helper is the one place
/// that interprets that token, so the storage convention lives in a single
/// spot.
abstract final class MemberIdentifier {
  /// Preset colours offered when creating/editing a member. Chosen to be
  /// distinct and friendly rather than exhaustive.
  static const List<String> colorSwatches = [
    '#EF5350', // red
    '#EC407A', // pink
    '#AB47BC', // purple
    '#5B4BF0', // indigo (the app accent)
    '#42A5F5', // blue
    '#26A69A', // teal
    '#66BB6A', // green
    '#FFA726', // orange
    '#8D6E63', // brown
    '#78909C', // blue grey
  ];

  /// Preset emoji offered as an alternative to a colour.
  static const List<String> emojiOptions = [
    '🎲', '🏆', '🔥', '⭐', '🐱', '🐶', '🦊', '🐻', '🦖', '👾',
    '🍕', '🌮', '🚀', '⚡', '🎧', '⚽',
  ];

  /// A sensible default when nothing has been chosen yet.
  static String get defaultIdentifier => colorSwatches[3];

  /// True if [identifier] encodes a colour hex rather than an emoji.
  static bool isColor(String identifier) => identifier.startsWith('#');

  /// Parses a `#RRGGBB` token into a [Color]. Returns null for emoji tokens.
  static Color? colorOf(String identifier) {
    if (!isColor(identifier)) return null;
    final hex = identifier.substring(1);
    if (hex.length != 6) return null;
    final value = int.tryParse(hex, radix: 16);
    if (value == null) return null;
    return Color(0xFF000000 | value);
  }
}

/// A small circular avatar for a member: a filled colour disc, or an emoji on a
/// tinted disc. Reused wherever a member needs to be shown at a glance.
class MemberAvatar extends StatelessWidget {
  const MemberAvatar({
    super.key,
    required this.identifier,
    required this.name,
    this.radius = 20,
  });

  final String identifier;
  final String name;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = MemberIdentifier.colorOf(identifier);
    if (color != null) {
      // Colour identifier: filled disc with the member's initial.
      final initial = name.trim().isEmpty ? '?' : name.trim()[0].toUpperCase();
      return CircleAvatar(
        radius: radius,
        backgroundColor: color,
        child: Text(
          initial,
          style: TextStyle(
            color: _onColor(color),
            fontWeight: FontWeight.bold,
            fontSize: radius * 0.8,
          ),
        ),
      );
    }
    // Emoji identifier: emoji on a neutral tinted disc.
    return CircleAvatar(
      radius: radius,
      backgroundColor: theme.colorScheme.surfaceContainerHighest,
      child: Text(identifier, style: TextStyle(fontSize: radius * 0.9)),
    );
  }

  /// Picks black or white for legible text on [background].
  Color _onColor(Color background) {
    return background.computeLuminance() > 0.5 ? Colors.black : Colors.white;
  }
}
