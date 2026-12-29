import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/app_theme.dart';

class _VinylAlbum {
  const _VinylAlbum({
    required this.title,
    required this.artist,
    required this.year,
    required this.color,
    required this.bpm,
    required this.duration,
  });

  final String title;
  final String artist;
  final String year;
  final Color color;
  final int bpm;
  final String duration;
}

/// Challenge 04 — Inspired by `@diegoveloper`'s product & vinyl concept apps.
///
/// Couples `PageController.page` directly to vertical arc lift, disc rotation,
/// background `Color.lerp`, and `Hero` detail expansion.
class VinylCarouselChallenge extends StatefulWidget {
  const VinylCarouselChallenge({super.key});

  @override
  State<VinylCarouselChallenge> createState() => _VinylCarouselChallengeState();
}

class _VinylCarouselChallengeState extends State<VinylCarouselChallenge> {
  static const List<_VinylAlbum> _albums = [
    _VinylAlbum(
      title: 'Midnight Frames',
      artist: 'Neon Pulse',
      year: '2026',
      color: AppTheme.cyan,
      bpm: 118,
      duration: '38:14',
    ),
    _VinylAlbum(
      title: 'Velvet Shader',
      artist: 'Orbital Synth',
      year: '2025',
      color: AppTheme.violet,
      bpm: 124,
      duration: '42:05',
    ),
    _VinylAlbum(
      title: 'Cubic Ease',
      artist: 'Vector Theory',
      year: '2026',
      color: AppTheme.coral,
      bpm: 110,
      duration: '34:49',
    ),
    _VinylAlbum(
      title: 'Zero Jank',
      artist: 'Raster Choir',
      year: '2024',
      color: AppTheme.emerald,
      bpm: 128,
      duration: '45:22',
    ),
  ];

  late final PageController _pageController = PageController(
    viewportFraction: 0.72,
  );
  double _page = 0;

  @override
  void initState() {
    super.initState();
    _pageController.addListener(() {
      setState(() => _page = _pageController.page ?? 0);
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Color _interpolatedBackground() {
    final lower = _page.floor().clamp(0, _albums.length - 1);
    final upper = _page.ceil().clamp(0, _albums.length - 1);
    final frac = _page - lower;
    return Color.lerp(_albums[lower].color, _albums[upper].color, frac) ??
        _albums.first.color;
  }

  @override
  Widget build(BuildContext context) {
    final tint = _interpolatedBackground();
    final active = _albums[_page.round().clamp(0, _albums.length - 1)];

    return AnimatedContainer(
      duration: const Duration(milliseconds: 120),
      decoration: BoxDecoration(
        gradient: RadialGradient(
          center: const Alignment(0, -0.35),
          radius: 1.15,
          colors: [tint.withValues(alpha: 0.28), AppTheme.bg],
        ),
      ),
      child: Column(
        children: [
          const SizedBox(height: 12),
          Text(
            'SWIPE TO SPIN  •  ${_page.round() + 1} / ${_albums.length}',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.5,
              color: tint,
            ),
          ),
          Expanded(
            child: PageView.builder(
              controller: _pageController,
              itemCount: _albums.length,
              itemBuilder: (context, index) {
                final album = _albums[index];
                final delta = index - _page;
                final absDelta = delta.abs().clamp(0.0, 1.0);
                final scale = 1 - (0.16 * absDelta);
                final arcLift = 48 * absDelta;
                final discSpin = delta * math.pi * 1.3;

                return Transform.translate(
                  offset: Offset(0, arcLift),
                  child: Transform.scale(
                    scale: scale,
                    child: Center(
                      child: GestureDetector(
                        onTap: () {
                          Navigator.of(context).push(
                            PageRouteBuilder<void>(
                              transitionDuration:
                                  const Duration(milliseconds: 420),
                              pageBuilder: (_, _, _) => _VinylDetailPage(
                                album: album,
                                heroTag: 'vinyl_$index',
                              ),
                              transitionsBuilder: (_, anim, _, child) =>
                                  FadeTransition(opacity: anim, child: child),
                            ),
                          );
                        },
                        child: _VinylCard(
                          album: album,
                          heroTag: 'vinyl_$index',
                          discRotation: discSpin,
                          slideOut: (1 - absDelta) * 44,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 28),
            child: Column(
              children: [
                Text(
                  active.title,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${active.artist}  •  ${active.year}  •  ${active.bpm} BPM',
                  style: const TextStyle(color: AppTheme.textSecondary),
                ),
                const SizedBox(height: 14),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(_albums.length, (i) {
                    final selected = _page.round() == i;
                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 260),
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      width: selected ? 26 : 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: selected ? tint : AppTheme.border,
                        borderRadius: BorderRadius.circular(999),
                      ),
                    );
                  }),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _VinylCard extends StatelessWidget {
  const _VinylCard({
    required this.album,
    required this.heroTag,
    required this.discRotation,
    required this.slideOut,
  });

  final _VinylAlbum album;
  final String heroTag;
  final double discRotation;
  final double slideOut;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 270,
      width: 240,
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          Positioned(
            top: -slideOut,
            child: Transform.rotate(
              angle: discRotation,
              child: Container(
                width: 196,
                height: 196,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: SweepGradient(
                    colors: [
                      const Color(0xFF141820),
                      album.color.withValues(alpha: 0.35),
                      const Color(0xFF0A0D14),
                      Colors.white.withValues(alpha: 0.16),
                      const Color(0xFF141820),
                    ],
                  ),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.14),
                  ),
                ),
                alignment: Alignment.center,
                child: Container(
                  width: 62,
                  height: 62,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: album.color,
                  ),
                  alignment: Alignment.center,
                  child: Container(
                    width: 14,
                    height: 14,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppTheme.bg,
                    ),
                  ),
                ),
              ),
            ),
          ),
          Hero(
            tag: heroTag,
            child: Material(
              color: Colors.transparent,
              child: Container(
                width: 214,
                height: 214,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  gradient: LinearGradient(
                    colors: [
                      album.color.withValues(alpha: 0.85),
                      const Color(0xFF111521),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: album.color.withValues(alpha: 0.32),
                      blurRadius: 30,
                      offset: const Offset(0, 14),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(
                      album.year,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 12,
                        letterSpacing: 1.5,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      album.title,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        height: 1.05,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _VinylDetailPage extends StatefulWidget {
  const _VinylDetailPage({required this.album, required this.heroTag});
  final _VinylAlbum album;
  final String heroTag;

  @override
  State<_VinylDetailPage> createState() => _VinylDetailPageState();
}

class _VinylDetailPageState extends State<_VinylDetailPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _spin = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 6),
  )..repeat();
  bool _playing = true;

  @override
  void dispose() {
    _spin.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.album.artist)),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const Spacer(),
            RotationTransition(
              turns: _spin,
              child: Container(
                width: 156,
                height: 156,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: SweepGradient(
                    colors: [
                      const Color(0xFF121622),
                      widget.album.color.withValues(alpha: 0.45),
                      const Color(0xFF0A0D14),
                    ],
                  ),
                ),
                alignment: Alignment.center,
                child: CircleAvatar(
                  radius: 26,
                  backgroundColor: widget.album.color,
                  child: const CircleAvatar(
                    radius: 6,
                    backgroundColor: AppTheme.bg,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Hero(
              tag: widget.heroTag,
              child: Material(
                color: Colors.transparent,
                child: Container(
                  width: 240,
                  height: 110,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(24),
                    gradient: LinearGradient(
                      colors: [
                        widget.album.color.withValues(alpha: 0.9),
                        AppTheme.surface,
                      ],
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.album.title,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      Text(
                        '${widget.album.bpm} BPM  •  ${widget.album.duration}',
                        style: const TextStyle(color: AppTheme.textPrimary),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const Spacer(),
            FilledButton.icon(
              onPressed: () {
                setState(() => _playing = !_playing);
                if (_playing) {
                  _spin.repeat();
                } else {
                  _spin.stop();
                }
              },
              style: FilledButton.styleFrom(
                backgroundColor: widget.album.color,
                foregroundColor: AppTheme.bg,
              ),
              icon: Icon(
                _playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
              ),
              label: Text(_playing ? 'Pause Vinyl' : 'Spin Vinyl'),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
