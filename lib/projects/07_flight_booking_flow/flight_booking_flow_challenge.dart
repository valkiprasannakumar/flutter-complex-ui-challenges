import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/app_theme.dart';

/// Challenge 07 — Inspired by Marcin Szałek's complex flight choreography.
///
/// Animates a curved route with `PathMetrics.extractPath`, computes the live
/// tangent angle to orient the aircraft icon along the arc, and choreographs
/// step transitions between route selection and seat confirmation.
class FlightBookingFlowChallenge extends StatefulWidget {
  const FlightBookingFlowChallenge({super.key});

  @override
  State<FlightBookingFlowChallenge> createState() =>
      _FlightBookingFlowChallengeState();
}

class _FlightBookingFlowChallengeState extends State<FlightBookingFlowChallenge>
    with SingleTickerProviderStateMixin {
  late final AnimationController _flight = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2200),
  )..forward();

  static const _routes = [
    (from: 'BLR', to: 'WAW', duration: '11h 40m', price: r'$640', cabin: 'Business'),
    (from: 'DEL', to: 'LHR', duration: '09h 20m', price: r'$580', cabin: 'Premium'),
    (from: 'BOM', to: 'SFO', duration: '16h 10m', price: r'$910', cabin: 'First'),
  ];

  int _routeIndex = 0;
  String _selectedSeat = '12A';
  bool _confirmed = false;

  @override
  void dispose() {
    _flight.dispose();
    super.dispose();
  }

  void _pickRoute(int index) {
    setState(() {
      _routeIndex = index;
      _confirmed = false;
    });
    _flight.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    final route = _routes[_routeIndex];
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 220,
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF0E1D34), Color(0xFF0B101D)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(26),
              border: Border.all(color: AppTheme.sky.withValues(alpha: 0.45)),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Text(
                      route.from,
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.sky.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        route.duration,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.sky,
                        ),
                      ),
                    ),
                    const Spacer(),
                    Text(
                      route.to,
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
                Expanded(
                  child: AnimatedBuilder(
                    animation: _flight,
                    builder: (_, _) => CustomPaint(
                      size: Size.infinite,
                      painter: _FlightArcPainter(
                        progress: Curves.easeInOutCubic.transform(_flight.value),
                      ),
                    ),
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${route.cabin}  •  Seat $_selectedSeat',
                      style: const TextStyle(
                        color: AppTheme.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                    Text(
                      route.price,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                        color: AppTheme.sky,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            'Select Route',
            style: TextStyle(
              fontWeight: FontWeight.w800,
              color: AppTheme.textSecondary,
              fontSize: 12,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: List.generate(_routes.length, (i) {
              final r = _routes[i];
              final selected = i == _routeIndex;
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(right: i == _routes.length - 1 ? 0 : 8),
                  child: GestureDetector(
                    onTap: () => _pickRoute(i),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 260),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        color: selected
                            ? AppTheme.sky.withValues(alpha: 0.16)
                            : AppTheme.surface,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: selected ? AppTheme.sky : AppTheme.border,
                        ),
                      ),
                      child: Column(
                        children: [
                          Text(
                            '${r.from} → ${r.to}',
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            r.price,
                            style: const TextStyle(
                              fontSize: 11,
                              color: AppTheme.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 20),
          const Text(
            'Pick Seat',
            style: TextStyle(
              fontWeight: FontWeight.w800,
              color: AppTheme.textSecondary,
              fontSize: 12,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final seat in const ['10A', '10C', '12A', '12F', '14B', '14D'])
                ChoiceChip(
                  label: Text(seat),
                  selected: _selectedSeat == seat,
                  onSelected: (_) => setState(() {
                    _selectedSeat = seat;
                    _confirmed = false;
                  }),
                ),
            ],
          ),
          const SizedBox(height: 22),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: () {
                setState(() => _confirmed = true);
                _flight.forward(from: 0);
              },
              style: FilledButton.styleFrom(
                backgroundColor: _confirmed ? AppTheme.emerald : AppTheme.sky,
                foregroundColor: AppTheme.bg,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              icon: Icon(
                _confirmed
                    ? Icons.check_circle_rounded
                    : Icons.flight_takeoff_rounded,
              ),
              label: Text(
                _confirmed
                    ? 'Booked ${route.from}→${route.to} ($_selectedSeat)'
                    : 'Confirm & Fly Path',
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FlightArcPainter extends CustomPainter {
  const _FlightArcPainter({required this.progress});
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final start = Offset(14, size.height * 0.72);
    final control = Offset(size.width * 0.5, -size.height * 0.12);
    final end = Offset(size.width - 14, size.height * 0.72);

    final path = Path()
      ..moveTo(start.dx, start.dy)
      ..quadraticBezierTo(control.dx, control.dy, end.dx, end.dy);

    final basePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.14)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawPath(path, basePaint);

    final metric = path.computeMetrics().first;
    final currentLen = metric.length * progress;
    final drawn = metric.extractPath(0, currentLen);

    final activePaint = Paint()
      ..color = AppTheme.sky
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(drawn, activePaint);

    // Endpoint nodes.
    canvas
      ..drawCircle(start, 5, Paint()..color = AppTheme.sky)
      ..drawCircle(end, 5, Paint()..color = AppTheme.emerald);

    // Oriented plane glyph at live tangent.
    final tangent = metric.getTangentForOffset(currentLen);
    if (tangent != null) {
      canvas
        ..save()
        ..translate(tangent.position.dx, tangent.position.dy)
        ..rotate(-tangent.angle + math.pi / 2);
      final plane = Path()
        ..moveTo(0, -10)
        ..lineTo(8, 8)
        ..lineTo(0, 4)
        ..lineTo(-8, 8)
        ..close();
      canvas
        ..drawPath(plane, Paint()..color = Colors.white)
        ..restore();
    }
  }

  @override
  bool shouldRepaint(covariant _FlightArcPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
