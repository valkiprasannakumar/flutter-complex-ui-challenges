import 'package:material_ui/material_ui.dart';

import 'core/app_theme.dart';
import 'core/challenge_metadata.dart';
import 'core/technique_sheet.dart';
import 'projects/01_drawer_3d_flip/drawer_3d_flip_challenge.dart';
import 'projects/02_foldable_ticket_card/foldable_ticket_challenge.dart';
import 'projects/03_split_widget_reveal/split_widget_reveal_challenge.dart';
import 'projects/04_vinyl_carousel/vinyl_carousel_challenge.dart';
import 'projects/05_fluid_side_menu/fluid_side_menu_challenge.dart';
import 'projects/06_swipe_stack_deck/swipe_stack_deck_challenge.dart';
import 'projects/07_flight_booking_flow/flight_booking_flow_challenge.dart';
import 'projects/08_scroll_parallax_cards/scroll_parallax_cards_challenge.dart';

void main() {
  runApp(const ComplexUiChallengesApp());
}

/// Root gallery app showcasing 8 pure-Flutter complex UI & animation projects.
class ComplexUiChallengesApp extends StatelessWidget {
  const ComplexUiChallengesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Complex UI Challenges',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark(),
      home: const ChallengeGalleryPage(),
    );
  }
}

final List<ChallengeSpec> kChallenges = [
  ChallengeSpec(
    index: '01',
    title: '3D Flip & Slide Drawer',
    subtitle: 'Interactive perspective hinge + velocity fling',
    inspiration: 'Flutter Europe Style',
    accent: AppTheme.cyan,
    icon: Icons.view_in_ar_rounded,
    widgets: const ['Stack', 'Transform', 'Matrix4', 'AnimationController'],
    summary:
        'Recreates the iconic Flutter Europe talk showing how just Stack, Transform, and AnimationController can power both a slide-and-scale drawer and a full 3D perspective hinge door.',
    keyFormula:
        'Matrix4.identity()\n  ..setEntry(3, 2, perspective)\n  ..translateByDouble(maxSlide * t, 0, 0, 1)\n  ..rotateY(-pi / 2 * 0.42 * t)',
    builder: (_) => const Drawer3DFlipChallenge(),
  ),
  ChallengeSpec(
    index: '02',
    title: '3D Foldable Ticket Card',
    subtitle: 'Multi-panel hinged accordion with crease shading',
    inspiration: 'diegoveloper Style',
    accent: AppTheme.amber,
    icon: Icons.confirmation_number_rounded,
    widgets: const ['Matrix4.rotateX', 'Align(heightFactor)', 'Interval'],
    summary:
        'Three connected boarding-pass segments unfold sequentially in 3D space with dynamic crease shadows that peak as each hinge crosses 90 degrees.',
    keyFormula:
        'angle = -pi * (1 - progress)\ncreaseShadow = 1 - (progress - 0.5).abs() * 2',
    builder: (_) => const FoldableTicketChallenge(),
  ),
  ChallengeSpec(
    index: '03',
    title: 'Split Widget Shutter Reveal',
    subtitle: 'Diagonal & horizontal ClipPath slices',
    inspiration: 'diegoveloper Style',
    accent: AppTheme.coral,
    icon: Icons.call_split_rounded,
    widgets: const ['ClipPath', 'CustomClipper', 'Transform.translate'],
    summary:
        'Splits a single cover card along diagonal or horizontal vectors using complementary CustomClipper paths to reveal a hidden detail card scaling up underneath.',
    keyFormula:
        'half1: (0,0) -> (w,0) -> (0,h)\nhalf2: (w,0) -> (w,h) -> (0,h)\ntranslate(±offset * easeInOutBack)',
    builder: (_) => const SplitWidgetRevealChallenge(),
  ),
  ChallengeSpec(
    index: '04',
    title: '3D Vinyl Carousel & Hero',
    subtitle: 'Scroll-coupled disc spin & color interpolation',
    inspiration: 'diegoveloper Style',
    accent: AppTheme.violet,
    icon: Icons.album_rounded,
    widgets: const ['PageController', 'Color.lerp', 'Hero', 'SweepGradient'],
    summary:
        'Links live PageController offset directly to parabolic arc lift, vinyl slide-out rotation, dynamic ambient backdrop color lerping, and a Hero route into a spinning player.',
    keyFormula:
        'delta = index - page\narcLift = 48 * delta.abs()\ndiscSpin = delta * pi * 1.3',
    builder: (_) => const VinylCarouselChallenge(),
  ),
  ChallengeSpec(
    index: '05',
    title: 'Fluid Collapsible Side Menu',
    subtitle: 'Gliding active pill + staggered label waves',
    inspiration: 'diegoveloper Style',
    accent: AppTheme.emerald,
    icon: Icons.view_sidebar_rounded,
    widgets: const ['AnimatedPositioned', 'Interval', 'AnimatedSwitcher'],
    summary:
        'Smoothly collapses between a compact icon rail and a full navigation menu while each label animates in sequence and the active pill glides with spring overshoot.',
    keyFormula:
        'start = (index * 0.1).clamp(0, 0.5)\nlabelReveal = Interval(start, start + 0.5)',
    builder: (_) => const FluidSideMenuChallenge(),
  ),
  ChallengeSpec(
    index: '06',
    title: 'Swipe Stack Card Deck',
    subtitle: 'Pivot rotation, stamps & undo physics',
    inspiration: 'Gesture Choreography',
    accent: AppTheme.coral,
    icon: Icons.style_rounded,
    widgets: const ['GestureDetector', 'Transform.rotate', 'Stack'],
    summary:
        'Tracks free-form pan gestures with bottom-anchored pivot rotation, fading SAVE/SKIP stamps, depth-lifting cards underneath, and full undo support.',
    keyFormula:
        'angle = dragOffset.dx / 900\nscale = (1 - depth * 0.06) + revealLift * 0.05',
    builder: (_) => const SwipeStackDeckChallenge(),
  ),
  ChallengeSpec(
    index: '07',
    title: 'Animated Flight Route Flow',
    subtitle: 'PathMetrics arc drawing & tangent aircraft',
    inspiration: 'Flutter Europe Style',
    accent: AppTheme.sky,
    icon: Icons.flight_takeoff_rounded,
    widgets: const ['CustomPainter', 'PathMetrics', 'Tangent', 'AnimatedContainer'],
    summary:
        'Extracts a growing curved Bézier flight path with PathMetrics.extractPath and rotates a vector aircraft along the exact live tangent angle at every frame.',
    keyFormula:
        'metric = path.computeMetrics().first\ntangent = metric.getTangentForOffset(len * t)\ncanvas.rotate(-tangent.angle + pi / 2)',
    builder: (_) => const FlightBookingFlowChallenge(),
  ),
  ChallengeSpec(
    index: '08',
    title: 'Shrinking Stacked Card Scroll',
    subtitle: 'ScrollController depth compression & parallax',
    inspiration: 'diegoveloper Style',
    accent: AppTheme.lime,
    icon: Icons.layers_rounded,
    widgets: const ['ScrollController', 'Transform.scale', 'Opacity'],
    summary:
        'Measures each card against the live scroll offset so cards compress in scale, dim, and tuck smoothly behind the next card entering from below.',
    keyFormula:
        'collapse = ((scrollOffset - itemTop) / extent).clamp(0, 1)\nscale = 1 - collapse * 0.22',
    builder: (_) => const ScrollParallaxCardsChallenge(),
  ),
];

class ChallengeGalleryPage extends StatelessWidget {
  const ChallengeGalleryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 164,
            pinned: true,
            backgroundColor: AppTheme.bg,
            flexibleSpace: FlexibleSpaceBar(
              titlePadding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
              title: const Text(
                'Complex UI Challenges',
                style: TextStyle(fontWeight: FontWeight.w900, fontSize: 20),
              ),
              background: Container(
                padding: const EdgeInsets.fromLTRB(20, 56, 20, 0),
                decoration: const BoxDecoration(
                  gradient: RadialGradient(
                    center: Alignment(-0.7, -0.9),
                    radius: 1.4,
                    colors: [Color(0xFF1F2A56), AppTheme.bg],
                  ),
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'PURE FLUTTER  •  ZERO ANIMATION PACKAGES',
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.4,
                        color: AppTheme.cyan,
                      ),
                    ),
                    SizedBox(height: 6),
                    Text(
                      'Inspired by @diegoveloper & Flutter Europe',
                      style: TextStyle(
                        fontSize: 13,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            sliver: SliverList.separated(
              itemCount: kChallenges.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final spec = kChallenges[index];
                return _ChallengeCard(
                  spec: spec,
                  onTap: () {
                    final fullScreen = spec.index == '01';
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => fullScreen
                            ? Scaffold(body: spec.builder(context))
                            : Scaffold(
                                appBar: AppBar(
                                  title: Text(
                                    spec.title,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                      fontSize: 17,
                                    ),
                                  ),
                                  actions: [
                                    IconButton(
                                      tooltip: 'Show technique math',
                                      onPressed: () =>
                                          showTechniqueSheet(context, spec),
                                      icon: const Icon(
                                        Icons.code_rounded,
                                        color: AppTheme.cyan,
                                      ),
                                    ),
                                  ],
                                ),
                                body: spec.builder(context),
                              ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _ChallengeCard extends StatelessWidget {
  const _ChallengeCard({required this.spec, required this.onTap});

  final ChallengeSpec spec;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppTheme.surface,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: AppTheme.border),
          ),
          child: Row(
            children: [
              Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  color: spec.accent.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: spec.accent.withValues(alpha: 0.4)),
                ),
                child: Icon(spec.icon, color: spec.accent, size: 26),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          '#${spec.index}',
                          style: TextStyle(
                            color: spec.accent,
                            fontWeight: FontWeight.w800,
                            fontSize: 11,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppTheme.surfaceAlt,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            spec.inspiration,
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      spec.title,
                      style: const TextStyle(
                        fontSize: 16.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      spec.subtitle,
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.arrow_forward_ios_rounded,
                size: 16,
                color: AppTheme.textSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
