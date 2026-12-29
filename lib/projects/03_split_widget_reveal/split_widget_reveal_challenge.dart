import 'package:material_ui/material_ui.dart';

import '../../core/app_theme.dart';

/// Challenge 03 — Inspired by `@diegoveloper`'s Split Widgets sample.
///
/// Uses dual `ClipPath` halves driven by one `AnimationController` so a card
/// cleanly splits diagonally or horizontally apart, revealing hidden content.
class SplitWidgetRevealChallenge extends StatefulWidget {
  const SplitWidgetRevealChallenge({super.key});

  @override
  State<SplitWidgetRevealChallenge> createState() =>
      _SplitWidgetRevealChallengeState();
}

class _SplitWidgetRevealChallengeState extends State<SplitWidgetRevealChallenge>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 680),
  );

  bool _diagonal = true;
  bool _opened = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _toggle() {
    setState(() => _opened = !_opened);
    if (_opened) {
      _controller.forward();
    } else {
      _controller.reverse();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
      child: Column(
        children: [
          SegmentedButton<bool>(
            segments: const [
              ButtonSegment(
                value: true,
                icon: Icon(Icons.call_split_rounded),
                label: Text('Diagonal Split'),
              ),
              ButtonSegment(
                value: false,
                icon: Icon(Icons.horizontal_split_rounded),
                label: Text('Shutter Split'),
              ),
            ],
            selected: {_diagonal},
            onSelectionChanged: (s) => setState(() => _diagonal = s.first),
          ),
          const SizedBox(height: 24),
          Expanded(
            child: Center(
              child: GestureDetector(
                onTap: _toggle,
                child: AspectRatio(
                  aspectRatio: 0.88,
                  child: AnimatedBuilder(
                    animation: _controller,
                    builder: (context, _) {
                      final t = Curves.easeInOutBack.transform(
                        _controller.value.clamp(0.0, 1.0),
                      );
                      final offsetMag = 155 * t;
                      final revealScale = 0.88 + 0.12 * t.clamp(0.0, 1.0);
                      return ClipRRect(
                        borderRadius: BorderRadius.circular(28),
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            // Hidden layer revealed underneath.
                            Transform.scale(
                              scale: revealScale,
                              child: const _RevealedSpecCard(),
                            ),
                            // Top / Left shutter half.
                            Transform.translate(
                              offset: _diagonal
                                  ? Offset(-offsetMag, -offsetMag * 0.55)
                                  : Offset(0, -offsetMag),
                              child: ClipPath(
                                clipper: _HalfClipper(
                                  isFirst: true,
                                  diagonal: _diagonal,
                                ),
                                child: const _CoverCard(),
                              ),
                            ),
                            // Bottom / Right shutter half.
                            Transform.translate(
                              offset: _diagonal
                                  ? Offset(offsetMag, offsetMag * 0.55)
                                  : Offset(0, offsetMag),
                              child: ClipPath(
                                clipper: _HalfClipper(
                                  isFirst: false,
                                  diagonal: _diagonal,
                                ),
                                child: const _CoverCard(),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: _toggle,
              style: FilledButton.styleFrom(
                backgroundColor: AppTheme.coral,
                foregroundColor: Colors.white,
              ),
              icon: Icon(_opened ? Icons.close_fullscreen : Icons.open_in_full),
              label: Text(_opened ? 'Close Shutter' : 'Split Card Open'),
            ),
          ),
        ],
      ),
    );
  }
}

class _HalfClipper extends CustomClipper<Path> {
  const _HalfClipper({required this.isFirst, required this.diagonal});
  final bool isFirst;
  final bool diagonal;

  @override
  Path getClip(Size size) {
    final path = Path();
    if (diagonal) {
      if (isFirst) {
        path
          ..moveTo(0, 0)
          ..lineTo(size.width, 0)
          ..lineTo(0, size.height)
          ..close();
      } else {
        path
          ..moveTo(size.width, 0)
          ..lineTo(size.width, size.height)
          ..lineTo(0, size.height)
          ..close();
      }
    } else {
      if (isFirst) {
        path.addRect(Rect.fromLTWH(0, 0, size.width, size.height / 2));
      } else {
        path.addRect(
          Rect.fromLTWH(0, size.height / 2, size.width, size.height / 2),
        );
      }
    }
    return path;
  }

  @override
  bool shouldReclip(covariant _HalfClipper oldClipper) {
    return oldClipper.isFirst != isFirst || oldClipper.diagonal != diagonal;
  }
}

class _CoverCard extends StatelessWidget {
  const _CoverCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF4C1D3D), Color(0xFF1F1635)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 68,
            height: 68,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppTheme.coral.withValues(alpha: 0.2),
              border: Border.all(color: AppTheme.coral, width: 2),
            ),
            child: const Icon(
              Icons.auto_awesome_rounded,
              size: 32,
              color: AppTheme.coral,
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'SPLIT\nREVEAL',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 30,
              fontWeight: FontWeight.w900,
              height: 1.0,
              letterSpacing: 1.6,
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'Tap to slice this widget apart',
            style: TextStyle(color: AppTheme.textSecondary, fontSize: 13),
          ),
        ],
      ),
    );
  }
}

class _RevealedSpecCard extends StatelessWidget {
  const _RevealedSpecCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: AppTheme.coral.withValues(alpha: 0.6)),
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'UNDERNEATH THE MASK',
              style: TextStyle(
                color: AppTheme.coral,
                fontSize: 10.5,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.4,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Dual ClipPath\nChoreography',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w900,
                height: 1.1,
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'Both halves render the exact same cover widget but clip complementary regions, translating outward in opposite vectors while this hidden card scales into focus.',
              style: TextStyle(
                color: AppTheme.textSecondary,
                height: 1.45,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final chip in const ['ClipPath', 'Transform', 'Stack'])
                  Chip(
                    label: Text(chip),
                    backgroundColor: AppTheme.surfaceAlt,
                    side: const BorderSide(color: AppTheme.border),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
