import 'package:material_ui/material_ui.dart';

import '../../core/app_theme.dart';

class _DeckCardData {
  const _DeckCardData({
    required this.title,
    required this.subtitle,
    required this.tag,
    required this.color,
    required this.icon,
  });

  final String title;
  final String subtitle;
  final String tag;
  final Color color;
  final IconData icon;
}

/// Challenge 06 — Physics-Driven Swipe Card Stack.
///
/// Tracks pan offset for rotation around a bottom pivot, fades SAVE/SKIP
/// stamps, smoothly scales stacked cards underneath, and supports undo.
class SwipeStackDeckChallenge extends StatefulWidget {
  const SwipeStackDeckChallenge({super.key});

  @override
  State<SwipeStackDeckChallenge> createState() =>
      _SwipeStackDeckChallengeState();
}

class _SwipeStackDeckChallengeState extends State<SwipeStackDeckChallenge>
    with SingleTickerProviderStateMixin {
  static const List<_DeckCardData> _seedCards = [
    _DeckCardData(
      title: 'Matrix4 Perspective',
      subtitle: 'Add realistic depth to any flat Flutter widget in one line.',
      tag: '3D MATH',
      color: AppTheme.cyan,
      icon: Icons.view_in_ar_rounded,
    ),
    _DeckCardData(
      title: 'PathMetrics Drawing',
      subtitle: 'Animate curved vector routes and signatures stroke by stroke.',
      tag: 'CUSTOM PAINTER',
      color: AppTheme.violet,
      icon: Icons.gesture_rounded,
    ),
    _DeckCardData(
      title: 'Spring Simulations',
      subtitle: 'Replace robotic curves with momentum-aware spring physics.',
      tag: 'PHYSICS',
      color: AppTheme.coral,
      icon: Icons.waves_rounded,
    ),
    _DeckCardData(
      title: 'ClipPath Morphing',
      subtitle: 'Slice widgets cleanly into shutters, waves, and torn passes.',
      tag: 'CLIPPING',
      color: AppTheme.emerald,
      icon: Icons.content_cut_rounded,
    ),
    _DeckCardData(
      title: 'RepaintBoundary',
      subtitle: 'Quarantine heavy 60fps canvas layers from static UI subtrees.',
      tag: 'PERF',
      color: AppTheme.amber,
      icon: Icons.speed_rounded,
    ),
  ];

  late final AnimationController _snapController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 280),
  );

  int _topIndex = 0;
  int _saved = 0;
  int _skipped = 0;
  Offset _dragOffset = Offset.zero;
  Offset _animStart = Offset.zero;
  Offset _animTarget = Offset.zero;
  bool _pendingDismiss = false;
  bool _dismissRight = false;

  @override
  void initState() {
    super.initState();
    _snapController
      ..addListener(() {
        setState(() {
          final t = Curves.easeOutCubic.transform(_snapController.value);
          _dragOffset = Offset.lerp(_animStart, _animTarget, t) ?? Offset.zero;
        });
      })
      ..addStatusListener((status) {
        if (status == AnimationStatus.completed && _pendingDismiss) {
          setState(() {
            _pendingDismiss = false;
            _dragOffset = Offset.zero;
            if (_dismissRight) {
              _saved++;
            } else {
              _skipped++;
            }
            _topIndex++;
          });
        }
      });
  }

  @override
  void dispose() {
    _snapController.dispose();
    super.dispose();
  }

  void _swipeOut({required bool right}) {
    if (_topIndex >= _seedCards.length) return;
    _pendingDismiss = true;
    _dismissRight = right;
    _animStart = _dragOffset;
    _animTarget = Offset(right ? 460 : -460, _dragOffset.dy + 40);
    _snapController.forward(from: 0);
  }

  void _snapBack() {
    _pendingDismiss = false;
    _animStart = _dragOffset;
    _animTarget = Offset.zero;
    _snapController.forward(from: 0);
  }

  void _undo() {
    if (_topIndex == 0) return;
    setState(() {
      _topIndex--;
      _dragOffset = Offset.zero;
    });
  }

  void _reset() {
    setState(() {
      _topIndex = 0;
      _saved = 0;
      _skipped = 0;
      _dragOffset = Offset.zero;
    });
  }

  @override
  Widget build(BuildContext context) {
    final remaining = _seedCards.length - _topIndex;
    final dragNorm = (_dragOffset.dx / 150).clamp(-1.0, 1.0);

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 28),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _StatChip(label: 'SAVED', value: '$_saved', color: AppTheme.emerald),
              _StatChip(label: 'LEFT', value: '$remaining', color: AppTheme.cyan),
              _StatChip(label: 'SKIP', value: '$_skipped', color: AppTheme.coral),
            ],
          ),
          const SizedBox(height: 24),
          Expanded(
            child: remaining == 0
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.verified_rounded,
                          size: 56,
                          color: AppTheme.emerald,
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'Deck Completed!',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 16),
                        FilledButton.icon(
                          onPressed: _reset,
                          icon: const Icon(Icons.replay_rounded),
                          label: const Text('Reset Stack'),
                        ),
                      ],
                    ),
                  )
                : Stack(
                    alignment: Alignment.center,
                    children: [
                      for (var offset = 2; offset >= 0; offset--)
                        if (_topIndex + offset < _seedCards.length)
                          _buildStackedCard(
                            card: _seedCards[_topIndex + offset],
                            depth: offset,
                            dragNorm: dragNorm,
                          ),
                    ],
                  ),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              FloatingActionButton(
                heroTag: 'skip_btn',
                onPressed: () => _swipeOut(right: false),
                backgroundColor: AppTheme.surface,
                foregroundColor: AppTheme.coral,
                child: const Icon(Icons.close_rounded),
              ),
              FloatingActionButton.small(
                heroTag: 'undo_btn',
                onPressed: _undo,
                backgroundColor: AppTheme.surfaceAlt,
                foregroundColor: AppTheme.amber,
                child: const Icon(Icons.undo_rounded),
              ),
              FloatingActionButton(
                heroTag: 'save_btn',
                onPressed: () => _swipeOut(right: true),
                backgroundColor: AppTheme.surface,
                foregroundColor: AppTheme.emerald,
                child: const Icon(Icons.favorite_rounded),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStackedCard({
    required _DeckCardData card,
    required int depth,
    required double dragNorm,
  }) {
    final isTop = depth == 0;
    final revealLift = dragNorm.abs();
    final scale = (1 - depth * 0.06) + (isTop ? 0 : revealLift * 0.05);
    final translateY = (depth * 18.0) - (isTop ? 0 : revealLift * 14.0);
    final angle = isTop ? _dragOffset.dx / 900 : 0.0;

    final cardBody = Transform.translate(
      offset: isTop ? _dragOffset : Offset(0, translateY),
      child: Transform.rotate(
        angle: angle,
        alignment: Alignment.bottomCenter,
        child: Transform.scale(
          scale: scale,
          child: Container(
            width: 310,
            height: 360,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(28),
              gradient: LinearGradient(
                colors: [
                  card.color.withValues(alpha: 0.24),
                  AppTheme.surface,
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              border: Border.all(
                color: card.color.withValues(alpha: isTop ? 0.7 : 0.25),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.35),
                  blurRadius: 24,
                  offset: const Offset(0, 14),
                ),
              ],
            ),
            child: Stack(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: card.color.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        card.tag,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: card.color,
                          letterSpacing: 1,
                        ),
                      ),
                    ),
                    const Spacer(),
                    Icon(card.icon, size: 54, color: card.color),
                    const SizedBox(height: 16),
                    Text(
                      card.title,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      card.subtitle,
                      style: const TextStyle(
                        color: AppTheme.textSecondary,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
                if (isTop && dragNorm > 0.1)
                  Positioned(
                    top: 0,
                    right: 0,
                    child: Opacity(
                      opacity: dragNorm,
                      child: const _StampBadge(
                        text: 'SAVE',
                        color: AppTheme.emerald,
                      ),
                    ),
                  ),
                if (isTop && dragNorm < -0.1)
                  Positioned(
                    top: 0,
                    left: 0,
                    child: Opacity(
                      opacity: -dragNorm,
                      child: const _StampBadge(
                        text: 'SKIP',
                        color: AppTheme.coral,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );

    if (!isTop) return cardBody;
    return GestureDetector(
      onPanUpdate: (details) {
        if (_snapController.isAnimating) return;
        setState(() => _dragOffset += details.delta);
      },
      onPanEnd: (_) {
        if (_dragOffset.dx > 110) {
          _swipeOut(right: true);
        } else if (_dragOffset.dx < -110) {
          _swipeOut(right: false);
        } else {
          _snapBack();
        }
      },
      child: cardBody,
    );
  }
}

class _StatChip extends StatelessWidget {
  const _StatChip({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.border),
      ),
      child: Row(
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: AppTheme.textSecondary,
              letterSpacing: 0.9,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w900,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _StampBadge extends StatelessWidget {
  const _StampBadge({required this.text, required this.color});
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color, width: 2),
        color: color.withValues(alpha: 0.14),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w900,
          letterSpacing: 1.4,
        ),
      ),
    );
  }
}
