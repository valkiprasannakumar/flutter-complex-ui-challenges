import 'package:material_ui/material_ui.dart';

import '../../core/app_theme.dart';

/// Challenge 05 — Inspired by `@diegoveloper`'s `side_menu_animation`.
///
/// Features a collapsible rail/menu with a smoothly gliding active indicator,
/// staggered `Interval` entrance choreography, and live page content tilt.
class FluidSideMenuChallenge extends StatefulWidget {
  const FluidSideMenuChallenge({super.key});

  @override
  State<FluidSideMenuChallenge> createState() => _FluidSideMenuChallengeState();
}

class _FluidSideMenuChallengeState extends State<FluidSideMenuChallenge>
    with SingleTickerProviderStateMixin {
  late final AnimationController _menuController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 520),
    value: 1,
  );

  int _selected = 0;

  static const _items = [
    (label: 'Overview', icon: Icons.dashboard_rounded, color: AppTheme.emerald),
    (label: 'Analytics', icon: Icons.insights_rounded, color: AppTheme.cyan),
    (label: 'Projects', icon: Icons.workspaces_rounded, color: AppTheme.violet),
    (label: 'Timeline', icon: Icons.timeline_rounded, color: AppTheme.amber),
    (label: 'Team', icon: Icons.groups_rounded, color: AppTheme.coral),
  ];

  @override
  void dispose() {
    _menuController.dispose();
    super.dispose();
  }

  void _toggleMenu() {
    if (_menuController.isCompleted) {
      _menuController.reverse();
    } else {
      _menuController.forward();
    }
  }

  @override
  Widget build(BuildContext context) {
    final active = _items[_selected];
    return Padding(
      padding: const EdgeInsets.all(16),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: Container(
          decoration: BoxDecoration(
            color: AppTheme.surface,
            border: Border.all(color: AppTheme.border),
          ),
          child: Row(
            children: [
              AnimatedBuilder(
                animation: _menuController,
                builder: (context, _) {
                  final t = Curves.easeInOutCubic.transform(
                    _menuController.value,
                  );
                  final width = 68 + (108 * t);
                  return Container(
                    width: width,
                    color: const Color(0xFF0D111C),
                    padding: const EdgeInsets.symmetric(
                      vertical: 18,
                      horizontal: 10,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        IconButton(
                          onPressed: _toggleMenu,
                          icon: Icon(
                            t > 0.5
                                ? Icons.menu_open_rounded
                                : Icons.menu_rounded,
                            color: active.color,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Expanded(
                          child: Stack(
                            children: [
                              // Sliding active pill indicator.
                              AnimatedPositioned(
                                duration: const Duration(milliseconds: 300),
                                curve: Curves.easeOutBack,
                                top: _selected * 58.0,
                                left: 0,
                                right: 0,
                                height: 46,
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: active.color.withValues(alpha: 0.16),
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(
                                      color:
                                          active.color.withValues(alpha: 0.45),
                                    ),
                                  ),
                                ),
                              ),
                              Column(
                                children: List.generate(_items.length, (i) {
                                  final item = _items[i];
                                  final start = (i * 0.1).clamp(0.0, 0.5);
                                  final labelReveal = Interval(
                                    start,
                                    (start + 0.5).clamp(0.0, 1.0),
                                    curve: Curves.easeOutCubic,
                                  ).transform(_menuController.value);
                                  return SizedBox(
                                    height: 58,
                                    child: InkWell(
                                      borderRadius: BorderRadius.circular(14),
                                      onTap: () =>
                                          setState(() => _selected = i),
                                      child: Row(
                                        children: [
                                          SizedBox(
                                            width: 46,
                                            child: Icon(
                                              item.icon,
                                              color: _selected == i
                                                  ? item.color
                                                  : AppTheme.textSecondary,
                                              size: 21,
                                            ),
                                          ),
                                          if (t > 0.25)
                                            Expanded(
                                              child: Opacity(
                                                opacity: labelReveal,
                                                child: Transform.translate(
                                                  offset: Offset(
                                                    10 * (1 - labelReveal),
                                                    0,
                                                  ),
                                                  child: Text(
                                                    item.label,
                                                    maxLines: 1,
                                                    overflow: TextOverflow.clip,
                                                    style: TextStyle(
                                                      fontWeight: _selected == i
                                                          ? FontWeight.w800
                                                          : FontWeight.w500,
                                                      color: _selected == i
                                                          ? AppTheme.textPrimary
                                                          : AppTheme
                                                              .textSecondary,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ),
                                        ],
                                      ),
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
                },
              ),
              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 340),
                  transitionBuilder: (child, anim) => FadeTransition(
                    opacity: anim,
                    child: SlideTransition(
                      position: Tween<Offset>(
                        begin: const Offset(0.08, 0),
                        end: Offset.zero,
                      ).animate(anim),
                      child: child,
                    ),
                  ),
                  child: Container(
                    key: ValueKey(_selected),
                    padding: const EdgeInsets.all(24),
                    alignment: Alignment.centerLeft,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 58,
                          height: 58,
                          decoration: BoxDecoration(
                            color: active.color.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: Icon(active.icon, color: active.color, size: 30),
                        ),
                        const SizedBox(height: 18),
                        Text(
                          active.label,
                          style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          'Each menu label animates along its own staggered Interval while the glowing selection pill glides smoothly using AnimatedPositioned.',
                          style: TextStyle(
                            color: AppTheme.textSecondary,
                            height: 1.5,
                          ),
                        ),
                        const SizedBox(height: 22),
                        OutlinedButton.icon(
                          onPressed: _toggleMenu,
                          icon: const Icon(Icons.swap_horiz_rounded),
                          label: const Text('Collapse / Expand Menu'),
                        ),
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
