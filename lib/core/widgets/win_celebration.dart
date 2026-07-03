import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Plays the win-moment celebration: a confetti burst behind a springy scale
/// reveal of the winner's name, inserted directly into [overlayState] so it
/// floats above whatever screen triggered it. It removes itself once the
/// motion finishes — callers never need to manage its lifetime.
///
/// This is the one place the app concentrates its playfulness in motion; the
/// static layout everywhere else stays clean and airy. When [reduceMotion] is
/// true (the platform's reduce-motion accessibility setting), the confetti is
/// skipped entirely and only a brief, simple fade/scale plays instead — the
/// celebration degrades gracefully rather than forcing motion on someone who
/// has asked to avoid it.
void showWinCelebration(
  OverlayState overlayState, {
  required String winnerName,
  bool reduceMotion = false,
}) {
  late OverlayEntry entry;
  entry = OverlayEntry(
    builder: (context) => _WinCelebration(
      winnerName: winnerName,
      reduceMotion: reduceMotion,
      onFinished: () => entry.remove(),
    ),
  );
  overlayState.insert(entry);
}

class _WinCelebration extends StatefulWidget {
  const _WinCelebration({
    required this.winnerName,
    required this.reduceMotion,
    required this.onFinished,
  });

  final String winnerName;
  final bool reduceMotion;
  final VoidCallback onFinished;

  @override
  State<_WinCelebration> createState() => _WinCelebrationState();
}

class _WinCelebrationState extends State<_WinCelebration>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scale;
  late final Animation<double> _opacity;
  late final List<_ConfettiParticle> _particles;

  @override
  void initState() {
    super.initState();
    // Reduced motion gets a much shorter, purely fade/scale moment; the full
    // celebration (confetti + spring reveal) takes a bit under two seconds.
    _controller = AnimationController(
      vsync: this,
      duration: widget.reduceMotion
          ? const Duration(milliseconds: 220)
          : const Duration(milliseconds: 1800),
    );
    _scale = CurvedAnimation(
      parent: _controller,
      curve: widget.reduceMotion
          ? const Interval(0, 1, curve: Curves.easeOut)
          : const Interval(0, 0.45, curve: Curves.elasticOut),
    ).drive(Tween(begin: 0.5, end: 1.0));
    _opacity = CurvedAnimation(
      parent: _controller,
      curve: Interval(
        widget.reduceMotion ? 0.55 : 0.8,
        1,
        curve: Curves.easeIn,
      ),
    ).drive(Tween(begin: 1.0, end: 0.0));
    _particles = widget.reduceMotion
        ? const []
        : List.generate(26, _ConfettiParticle.random);
    _controller.forward().whenCompleteOrCancel(widget.onFinished);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Positioned.fill(
      child: IgnorePointer(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            return Opacity(
              opacity: _opacity.value,
              child: Stack(
                children: [
                  if (_particles.isNotEmpty)
                    Positioned.fill(
                      child: CustomPaint(
                        painter: _ConfettiPainter(
                          particles: _particles,
                          progress: _controller.value,
                        ),
                      ),
                    ),
                  Center(
                    child: Transform.scale(
                      scale: _scale.value,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: theme.colorScheme.primaryContainer,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.25),
                              blurRadius: 24,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 28,
                            vertical: 18,
                          ),
                          child: Text(
                            '${widget.winnerName} wins!',
                            style: theme.textTheme.headlineSmall?.copyWith(
                              color: theme.colorScheme.onPrimaryContainer,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

/// One piece of falling confetti: where it starts, how far it falls, how it
/// sways, and its colour/size/spin — all fixed at creation so the painter
/// stays a pure function of animation progress.
class _ConfettiParticle {
  const _ConfettiParticle({
    required this.horizontalStart,
    required this.fallFraction,
    required this.drift,
    required this.color,
    required this.size,
    required this.spinSpeed,
    required this.delay,
  });

  /// Starting horizontal position as a fraction (0..1) of the canvas width.
  final double horizontalStart;

  /// How far down the canvas the particle falls, as a fraction of height.
  final double fallFraction;

  /// Horizontal sway amplitude, as a fraction of canvas width.
  final double drift;
  final Color color;
  final double size;
  final double spinSpeed;

  /// Fraction (0..1) of the overall animation the particle waits before it
  /// starts falling, so the burst doesn't move as one rigid block.
  final double delay;

  factory _ConfettiParticle.random(int seed) {
    final random = math.Random(seed * 7919 + 13);
    return _ConfettiParticle(
      horizontalStart: random.nextDouble(),
      fallFraction: 0.55 + random.nextDouble() * 0.45,
      drift: (random.nextDouble() - 0.5) * 0.25,
      color: AppColors.confetti[seed % AppColors.confetti.length],
      size: 6 + random.nextDouble() * 6,
      spinSpeed: 4 + random.nextDouble() * 6,
      delay: random.nextDouble() * 0.2,
    );
  }
}

/// Paints every [_ConfettiParticle] at its position for the current animation
/// [progress] (0..1) — a small hand-rolled burst rather than a pub dependency.
class _ConfettiPainter extends CustomPainter {
  const _ConfettiPainter({required this.particles, required this.progress});

  final List<_ConfettiParticle> particles;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    for (final particle in particles) {
      final local = ((progress - particle.delay) / (1 - particle.delay)).clamp(
        0.0,
        1.0,
      );
      if (local <= 0) continue;
      final dx =
          (particle.horizontalStart +
              particle.drift * math.sin(local * math.pi * 2)) *
          size.width;
      final dy = local * particle.fallFraction * size.height;
      final opacity = (1 - local).clamp(0.0, 1.0);
      final paint = Paint()..color = particle.color.withValues(alpha: opacity);
      canvas.save();
      canvas.translate(dx, dy);
      canvas.rotate(local * particle.spinSpeed);
      canvas.drawRect(
        Rect.fromCenter(
          center: Offset.zero,
          width: particle.size,
          height: particle.size * 0.6,
        ),
        paint,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _ConfettiPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
