import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/app_theme.dart';

/// Challenge 02 — Inspired by `@diegoveloper`'s Foldable Page sample.
///
/// Hinges three ticket segments around their top edge using `Matrix4.rotateX`,
/// adding crease shadows that intensify as each panel swings past 90 degrees.
class FoldableTicketChallenge extends StatefulWidget {
  const FoldableTicketChallenge({super.key});

  @override
  State<FoldableTicketChallenge> createState() =>
      _FoldableTicketChallengeState();
}

class _FoldableTicketChallengeState extends State<FoldableTicketChallenge>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 950),
  );

  bool _isExpanded = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _toggleFold() {
    setState(() => _isExpanded = !_isExpanded);
    if (_isExpanded) {
      _controller.forward();
    } else {
      _controller.reverse();
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
      child: Column(
        children: [
          AnimatedBuilder(
            animation: _controller,
            builder: (context, _) {
              final fold1 = Curves.easeInOutCubic.transform(
                (_controller.value / 0.55).clamp(0.0, 1.0),
              );
              final fold2 = Curves.easeInOutCubic.transform(
                ((_controller.value - 0.35) / 0.65).clamp(0.0, 1.0),
              );

              return GestureDetector(
                onTap: _toggleFold,
                child: Column(
                  children: [
                    _TopHeaderPanel(isExpanded: _isExpanded),
                    _HingedPanel(
                      progress: fold1,
                      height: 128,
                      frontFace: _FoldedStubFace(onTap: _toggleFold),
                      backFace: const _FlightDetailsFace(),
                    ),
                    if (fold1 > 0.45)
                      _HingedPanel(
                        progress: fold2,
                        height: 126,
                        frontFace: const _BoardingStripPreview(),
                        backFace: const _BarcodePassFace(),
                      ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 28),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppTheme.border),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.unfold_more_rounded,
                      color: AppTheme.amber,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      'Scrub Fold Timeline',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const Spacer(),
                    AnimatedBuilder(
                      animation: _controller,
                      builder: (_, _) => Text(
                        '${(_controller.value * 100).round()}%',
                        style: const TextStyle(
                          fontFamily: 'monospace',
                          color: AppTheme.amber,
                        ),
                      ),
                    ),
                  ],
                ),
                AnimatedBuilder(
                  animation: _controller,
                  builder: (_, _) => Slider(
                    value: _controller.value,
                    activeColor: AppTheme.amber,
                    onChanged: (v) {
                      _controller.value = v;
                      final nowExpanded = v > 0.5;
                      if (nowExpanded != _isExpanded) {
                        setState(() => _isExpanded = nowExpanded);
                      }
                    },
                  ),
                ),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _toggleFold,
                    style: FilledButton.styleFrom(
                      backgroundColor: AppTheme.amber,
                      foregroundColor: AppTheme.bg,
                    ),
                    icon: Icon(
                      _isExpanded
                          ? Icons.unfold_less_rounded
                          : Icons.unfold_more_rounded,
                    ),
                    label: Text(_isExpanded ? 'Fold Ticket' : 'Unfold Ticket'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HingedPanel extends StatelessWidget {
  const _HingedPanel({
    required this.progress,
    required this.height,
    required this.frontFace,
    required this.backFace,
  });

  final double progress;
  final double height;
  final Widget frontFace;
  final Widget backFace;

  @override
  Widget build(BuildContext context) {
    final angle = -math.pi * (1 - progress);
    final showBack = progress >= 0.5;
    final creaseShadow = (1 - (progress - 0.5).abs() * 2).clamp(0.0, 1.0);

    return Align(
      alignment: Alignment.topCenter,
      heightFactor: math.max(0.01, progress == 0 ? 0.36 : (0.36 + 0.64 * progress)),
      child: Transform(
        alignment: Alignment.topCenter,
        transform: Matrix4.identity()
          ..setEntry(3, 2, 0.0018)
          ..rotateX(showBack ? angle : 0),
        child: SizedBox(
          height: height,
          width: double.infinity,
          child: Stack(
            fit: StackFit.expand,
            children: [
              showBack ? backFace : frontFace,
              IgnorePointer(
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.black.withValues(alpha: 0.42 * creaseShadow),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TopHeaderPanel extends StatelessWidget {
  const _TopHeaderPanel({required this.isExpanded});
  final bool isExpanded;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF332613), Color(0xFF1A1E2B)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        border: Border.fromBorderSide(
          BorderSide(color: AppTheme.amber, width: 1.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text(
                'BOARDING PASS',
                style: TextStyle(
                  letterSpacing: 1.6,
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.amber,
                ),
              ),
              const Spacer(),
              Text(
                isExpanded ? 'TAP TO FOLD' : 'TAP TO UNFOLD',
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Row(
            children: [
              _AirportCode(code: 'BLR', city: 'Bengaluru'),
              Expanded(
                child: Column(
                  children: [
                    Icon(Icons.flight_takeoff_rounded, color: AppTheme.amber),
                    SizedBox(height: 4),
                    Text(
                      '11h 40m',
                      style: TextStyle(
                        fontSize: 11,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              _AirportCode(code: 'WAW', city: 'Warsaw', alignRight: true),
            ],
          ),
        ],
      ),
    );
  }
}

class _AirportCode extends StatelessWidget {
  const _AirportCode({
    required this.code,
    required this.city,
    this.alignRight = false,
  });

  final String code;
  final String city;
  final bool alignRight;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment:
          alignRight ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        Text(
          code,
          style: const TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.w900,
            letterSpacing: 1,
          ),
        ),
        Text(
          city,
          style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
        ),
      ],
    );
  }
}

class _FoldedStubFace extends StatelessWidget {
  const _FoldedStubFace({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
      decoration: const BoxDecoration(
        color: AppTheme.surfaceAlt,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
        border: Border.fromBorderSide(
          BorderSide(color: AppTheme.border),
        ),
      ),
      child: Row(
        children: [
          const Text(
            'FLIGHT FE-2026  •  GATE B14',
            style: TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 12,
              letterSpacing: 0.7,
            ),
          ),
          const Spacer(),
          IconButton.filledTonal(
            onPressed: onTap,
            icon: const Icon(Icons.keyboard_arrow_down_rounded),
          ),
        ],
      ),
    );
  }
}

class _FlightDetailsFace extends StatelessWidget {
  const _FlightDetailsFace();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        color: AppTheme.surface,
        border: Border(
          top: BorderSide(color: AppTheme.border, style: BorderStyle.solid),
          left: BorderSide(color: AppTheme.border),
          right: BorderSide(color: AppTheme.border),
        ),
      ),
      child: const Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _TicketField(label: 'DATE', value: '29 DEC'),
          _TicketField(label: 'BOARDING', value: '08:15'),
          _TicketField(label: 'GATE', value: 'B14'),
          _TicketField(label: 'SEAT', value: '12A'),
        ],
      ),
    );
  }
}

class _BoardingStripPreview extends StatelessWidget {
  const _BoardingStripPreview();

  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: Alignment.center,
      color: AppTheme.surfaceAlt,
      child: const Text(
        'UNFOLDING QR PASS...',
        style: TextStyle(
          letterSpacing: 1.4,
          fontSize: 11,
          color: AppTheme.textSecondary,
        ),
      ),
    );
  }
}

class _BarcodePassFace extends StatelessWidget {
  const _BarcodePassFace();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: const BoxDecoration(
        color: Color(0xFF141A28),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
        border: Border.fromBorderSide(
          BorderSide(color: AppTheme.amber, width: 0.7),
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(34, (i) {
              final width = (i * 7 + 3) % 4 == 0 ? 4.0 : 2.0;
              return Container(
                margin: const EdgeInsets.symmetric(horizontal: 1.4),
                width: width,
                height: 44,
                color: i % 5 == 0
                    ? AppTheme.amber.withValues(alpha: 0.9)
                    : Colors.white.withValues(alpha: 0.85),
              );
            }),
          ),
          const SizedBox(height: 10),
          const Text(
            'FLUTTER-EU-2026-12A',
            style: TextStyle(
              fontFamily: 'monospace',
              letterSpacing: 2.2,
              fontSize: 11,
              color: AppTheme.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _TicketField extends StatelessWidget {
  const _TicketField({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 10,
            letterSpacing: 1,
            color: AppTheme.textSecondary,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          value,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}
