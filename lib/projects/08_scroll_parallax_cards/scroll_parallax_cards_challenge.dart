import 'package:material_ui/material_ui.dart';

import '../../core/app_theme.dart';

/// Challenge 08 — Inspired by `@diegoveloper`'s `ScrollController` stacked list.
///
/// As cards approach the top of the viewport, they compress in scale, dim, and
/// tuck smoothly behind the next incoming card for a tactile deck-scroll feel.
class ScrollParallaxCardsChallenge extends StatefulWidget {
  const ScrollParallaxCardsChallenge({super.key});

  @override
  State<ScrollParallaxCardsChallenge> createState() =>
      _ScrollParallaxCardsChallengeState();
}

class _ScrollParallaxCardsChallengeState
    extends State<ScrollParallaxCardsChallenge> {
  final ScrollController _scrollController = ScrollController();

  static const _cards = [
    (title: 'Parallax Depth', tag: 'LAYER 01', color: AppTheme.lime, metric: '60 fps'),
    (title: 'Sticky Shrink Cards', tag: 'LAYER 02', color: AppTheme.cyan, metric: '0 jank'),
    (title: 'Transform Scale', tag: 'LAYER 03', color: AppTheme.violet, metric: 'GPU'),
    (title: 'Opacity Fade Curve', tag: 'LAYER 04', color: AppTheme.coral, metric: 'Smooth'),
    (title: 'Velocity Physics', tag: 'LAYER 05', color: AppTheme.amber, metric: 'Natural'),
    (title: 'ScrollNotification', tag: 'LAYER 06', color: AppTheme.emerald, metric: 'Zero pkg'),
    (title: 'Overscroll Bounce', tag: 'LAYER 07', color: AppTheme.sky, metric: 'iOS / And'),
    (title: 'Sliver Viewport', tag: 'LAYER 08', color: AppTheme.indigo, metric: 'Lazy'),
  ];

  static const double _itemExtent = 148;

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
          child: AnimatedBuilder(
            animation: _scrollController,
            builder: (_, _) {
              final offset =
                  _scrollController.hasClients ? _scrollController.offset : 0.0;
              final progress = _scrollController.hasClients &&
                      _scrollController.position.maxScrollExtent > 0
                  ? (offset / _scrollController.position.maxScrollExtent)
                      .clamp(0.0, 1.0)
                  : 0.0;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'SCROLL TO COMPRESS DECK',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.4,
                          color: AppTheme.lime,
                        ),
                      ),
                      Text(
                        '${(progress * 100).round()}%',
                        style: const TextStyle(
                          fontFamily: 'monospace',
                          fontSize: 12,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 5,
                      backgroundColor: AppTheme.border,
                      valueColor: const AlwaysStoppedAnimation(AppTheme.lime),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
        Expanded(
          child: AnimatedBuilder(
            animation: _scrollController,
            builder: (context, _) {
              final scrollOffset =
                  _scrollController.hasClients ? _scrollController.offset : 0.0;
              return ListView.builder(
                controller: _scrollController,
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 120),
                itemCount: _cards.length,
                itemBuilder: (context, index) {
                  final card = _cards[index];
                  final itemTop = index * _itemExtent;
                  final difference = scrollOffset - itemTop;
                  final collapse = (difference / _itemExtent).clamp(0.0, 1.0);
                  final scale = 1.0 - (collapse * 0.22);
                  final opacity = 1.0 - (collapse * 0.65);
                  final parallaxY = (collapse * 26.0);

                  return Align(
                    heightFactor: 0.9,
                    child: Opacity(
                      opacity: opacity.clamp(0.25, 1.0),
                      child: Transform.translate(
                        offset: Offset(0, parallaxY),
                        child: Transform.scale(
                          scale: scale,
                          alignment: Alignment.topCenter,
                          child: Container(
                            height: _itemExtent,
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: const EdgeInsets.all(22),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(24),
                              gradient: LinearGradient(
                                colors: [
                                  card.color.withValues(alpha: 0.26),
                                  AppTheme.surface,
                                ],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              border: Border.all(
                                color: card.color.withValues(alpha: 0.55),
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.35),
                                  blurRadius: 18,
                                  offset: const Offset(0, 10),
                                ),
                              ],
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        card.tag,
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w800,
                                          letterSpacing: 1.2,
                                          color: card.color,
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        card.title,
                                        style: const TextStyle(
                                          fontSize: 22,
                                          fontWeight: FontWeight.w900,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    color: card.color.withValues(alpha: 0.16),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    card.metric,
                                    style: TextStyle(
                                      color: card.color,
                                      fontWeight: FontWeight.w800,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}
