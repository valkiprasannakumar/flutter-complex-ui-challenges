import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/app_theme.dart';

enum DrawerAnimationMode { perspective3D, slideScale }

/// Challenge 01 — Inspired by Marcin Szałek's Flutter Europe talk
/// ("Implementing complex UI with Flutter").
///
/// Combines just the "Triangle of Complex UI":
/// `Stack` + `Transform` (`Matrix4.setEntry(3, 2, perspective)`) + `AnimationController`.
class Drawer3DFlipChallenge extends StatefulWidget {
  const Drawer3DFlipChallenge({super.key});

  @override
  State<Drawer3DFlipChallenge> createState() => _Drawer3DFlipChallengeState();
}

class _Drawer3DFlipChallengeState extends State<Drawer3DFlipChallenge>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 360),
  );

  DrawerAnimationMode _mode = DrawerAnimationMode.perspective3D;
  double _perspective = 0.0014;
  int _activeNavIndex = 0;

  static const double _maxSlide = 240;
  static const List<({String title, IconData icon, String subtitle})>
      _menuItems = [
    (title: 'Studio Feed', icon: Icons.auto_awesome_rounded, subtitle: 'Live drops'),
    (title: 'Collections', icon: Icons.collections_bookmark_rounded, subtitle: '24 saves'),
    (title: 'Shaders', icon: Icons.blur_on_rounded, subtitle: '8 presets'),
    (title: 'Motion Lab', icon: Icons.animation_rounded, subtitle: '60 fps'),
    (title: 'Settings', icon: Icons.tune_rounded, subtitle: 'Workspace'),
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _toggle() {
    if (_controller.isDismissed) {
      _controller.forward();
    } else {
      _controller.reverse();
    }
  }

  void _onHorizontalDragUpdate(DragUpdateDetails details) {
    final delta = details.primaryDelta ?? 0;
    _controller.value =
        (_controller.value + delta / _maxSlide).clamp(0.0, 1.0);
  }

  void _onHorizontalDragEnd(DragEndDetails details) {
    final velocity = details.primaryVelocity ?? 0;
    if (velocity > 320) {
      _controller.forward();
    } else if (velocity < -320) {
      _controller.reverse();
    } else if (_controller.value >= 0.5) {
      _controller.forward();
    } else {
      _controller.reverse();
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onHorizontalDragUpdate: _onHorizontalDragUpdate,
      onHorizontalDragEnd: _onHorizontalDragEnd,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final t = _controller.value;
          final curved = Curves.easeOutCubic.transform(t);
          return Stack(
            children: [
              _buildBackLayer(t, curved),
              _buildFrontLayer(t, curved),
            ],
          );
        },
      ),
    );
  }

  Widget _buildBackLayer(double t, double curved) {
    if (_mode == DrawerAnimationMode.perspective3D) {
      final drawerMatrix = Matrix4.identity()
        ..setEntry(3, 2, _perspective)
        ..rotateY(math.pi / 2 * (1 - curved));
      return Container(
        color: const Color(0xFF0A0F1F),
        alignment: Alignment.centerLeft,
        child: Transform(
          alignment: Alignment.centerRight,
          transform: drawerMatrix,
          child: SizedBox(
            width: _maxSlide,
            child: _DrawerMenuContent(
              items: _menuItems,
              selectedIndex: _activeNavIndex,
              onSelect: (index) {
                setState(() => _activeNavIndex = index);
                _controller.reverse();
              },
            ),
          ),
        ),
      );
    }

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF151C36), Color(0xFF0B1020)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      alignment: Alignment.centerLeft,
      child: SizedBox(
        width: _maxSlide,
        child: Opacity(
          opacity: curved.clamp(0.15, 1.0),
          child: Transform.translate(
            offset: Offset(-28 * (1 - curved), 0),
            child: _DrawerMenuContent(
              items: _menuItems,
              selectedIndex: _activeNavIndex,
              onSelect: (index) {
                setState(() => _activeNavIndex = index);
                _controller.reverse();
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFrontLayer(double t, double curved) {
    final is3D = _mode == DrawerAnimationMode.perspective3D;
    final matrix = Matrix4.identity();
    if (is3D) {
      matrix
        ..setEntry(3, 2, _perspective)
        ..translateByDouble(_maxSlide * curved, 0, 0, 1)
        ..rotateY(-math.pi / 2 * 0.42 * curved);
    } else {
      final scale = 1 - (0.24 * curved);
      matrix
        ..translateByDouble(_maxSlide * curved, 0, 0, 1)
        ..scaleByDouble(scale, scale, 1, 1);
    }

    return Transform(
      alignment: Alignment.centerLeft,
      transform: matrix,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28 * curved),
        child: Container(
          decoration: BoxDecoration(
            color: AppTheme.bg,
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.08 * curved),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.55 * curved),
                blurRadius: 36,
                offset: const Offset(-12, 0),
              ),
            ],
          ),
          child: Stack(
            children: [
              SafeArea(
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      child: Row(
                        children: [
                          IconButton(
                            onPressed: _toggle,
                            tooltip: 'Toggle 3D drawer',
                            icon: AnimatedIcon(
                              icon: AnimatedIcons.menu_close,
                              progress: _controller,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            _menuItems[_activeNavIndex].title,
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const Spacer(),
                          IconButton(
                            onPressed: () => Navigator.of(context).pop(),
                            tooltip: 'Back to gallery',
                            icon: const Icon(Icons.close_rounded),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: ListView(
                        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                        children: [
                          _HeroMatrixCard(
                            mode: _mode,
                            progress: t,
                            perspective: _perspective,
                            onToggle: _toggle,
                          ),
                          const SizedBox(height: 20),
                          SegmentedButton<DrawerAnimationMode>(
                            segments: const [
                              ButtonSegment(
                                value: DrawerAnimationMode.perspective3D,
                                icon: Icon(Icons.view_in_ar_rounded),
                                label: Text('3D Flip'),
                              ),
                              ButtonSegment(
                                value: DrawerAnimationMode.slideScale,
                                icon: Icon(Icons.layers_rounded),
                                label: Text('Slide & Scale'),
                              ),
                            ],
                            selected: {_mode},
                            onSelectionChanged: (values) {
                              setState(() => _mode = values.first);
                            },
                          ),
                          const SizedBox(height: 20),
                          if (is3D) ...[
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'Matrix4 perspective depth',
                                  style: TextStyle(
                                    color: AppTheme.textSecondary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                Text(
                                  _perspective.toStringAsFixed(4),
                                  style: const TextStyle(
                                    fontFamily: 'monospace',
                                    color: AppTheme.cyan,
                                  ),
                                ),
                              ],
                            ),
                            Slider(
                              value: _perspective,
                              min: 0.0005,
                              max: 0.0032,
                              onChanged: (v) =>
                                  setState(() => _perspective = v),
                            ),
                          ],
                          const SizedBox(height: 8),
                          const Text(
                            'Swipe horizontally anywhere on screen or drag the button above to scrub the 3D hinge in real time.',
                            style: TextStyle(
                              color: AppTheme.textSecondary,
                              height: 1.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              if (t > 0.02)
                IgnorePointer(
                  ignoring: t < 0.25,
                  child: GestureDetector(
                    onTap: () => _controller.reverse(),
                    child: Container(
                      color: Colors.black.withValues(alpha: 0.22 * curved),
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

class _DrawerMenuContent extends StatelessWidget {
  const _DrawerMenuContent({
    required this.items,
    required this.selectedIndex,
    required this.onSelect,
  });

  final List<({String title, IconData icon, String subtitle})> items;
  final int selectedIndex;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 18, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppTheme.cyan, AppTheme.indigo],
                ),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(Icons.bolt_rounded, color: AppTheme.bg),
            ),
            const SizedBox(height: 12),
            const Text(
              'FLUTTER\nEUROPE 3D',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w900,
                height: 1.05,
                letterSpacing: 1.2,
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  for (var i = 0; i < items.length; i++)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Material(
                        color: selectedIndex == i
                            ? AppTheme.indigo.withValues(alpha: 0.18)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(14),
                        child: ListTile(
                          dense: true,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          leading: Icon(
                            items[i].icon,
                            color: selectedIndex == i
                                ? AppTheme.cyan
                                : AppTheme.textSecondary,
                          ),
                          title: Text(
                            items[i].title,
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: selectedIndex == i
                                  ? AppTheme.textPrimary
                                  : AppTheme.textSecondary,
                            ),
                          ),
                          subtitle: Text(
                            items[i].subtitle,
                            style: const TextStyle(fontSize: 11),
                          ),
                          onTap: () => onSelect(i),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Matrix4.setEntry(3, 2, p)',
              style: TextStyle(
                fontFamily: 'monospace',
                fontSize: 11,
                color: AppTheme.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeroMatrixCard extends StatelessWidget {
  const _HeroMatrixCard({
    required this.mode,
    required this.progress,
    required this.perspective,
    required this.onToggle,
  });

  final DrawerAnimationMode mode;
  final double progress;
  final double perspective;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1A254B), Color(0xFF101627)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppTheme.indigo.withValues(alpha: 0.45)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.view_in_ar_rounded, color: AppTheme.cyan),
              const SizedBox(width: 8),
              Text(
                mode == DrawerAnimationMode.perspective3D
                    ? '3D PERSPECTIVE HINGE'
                    : 'SLIDE & SCALE DEPTH',
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.1,
                  color: AppTheme.cyan,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Text(
            'Just Stack, Transform & AnimationController.',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Controller value: ${(progress * 100).toStringAsFixed(0)}%  •  '
            'Depth: ${perspective.toStringAsFixed(4)}',
            style: const TextStyle(
              fontFamily: 'monospace',
              fontSize: 12,
              color: AppTheme.textSecondary,
            ),
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: onToggle,
            icon: Icon(
              progress > 0.5 ? Icons.close_rounded : Icons.open_in_new_rounded,
            ),
            label: Text(progress > 0.5 ? 'Close Drawer' : 'Animate Drawer'),
          ),
        ],
      ),
    );
  }
}
