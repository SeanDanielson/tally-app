import 'package:flutter/material.dart';

/// Animates a numeric display so it counts up (or down) whenever [value]
/// changes, instead of jumping straight to the new figure. This is where the
/// app's playfulness shows up in otherwise-plain ledger and standings rows:
/// the layout stays flat text, the delight is in the motion between values.
///
/// [format] turns the interpolated integer into the string actually shown
/// (e.g. formatting cents as a dollar string, or building a "3–1" record).
/// When the platform requests reduced motion
/// ([MediaQuery.disableAnimationsOf]), the count-up is skipped and the target
/// value is shown immediately — the celebration is in the number appearing
/// correctly, not in forcing motion on someone who's asked to avoid it.
class CountUpText extends StatelessWidget {
  const CountUpText({
    super.key,
    required this.value,
    required this.format,
    this.style,
    this.duration = const Duration(milliseconds: 600),
    this.curve = Curves.easeOutCubic,
  });

  /// The target integer value to display (e.g. whole cents, or a win count).
  final int value;

  /// Renders an interpolated integer as the display string.
  final String Function(int) format;

  final TextStyle? style;
  final Duration duration;
  final Curve curve;

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    if (reduceMotion) {
      return Text(format(value), style: style);
    }
    return TweenAnimationBuilder<int>(
      tween: IntTween(begin: value, end: value),
      duration: duration,
      curve: curve,
      builder: (context, animatedValue, child) {
        return Text(format(animatedValue), style: style);
      },
    );
  }
}
