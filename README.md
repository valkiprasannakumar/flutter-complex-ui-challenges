# flutter-complex-ui-challenges

![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?style=flat-square&logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-3.x-0175C2?style=flat-square&logo=dart&logoColor=white)
![Pure SDK](https://img.shields.io/badge/Animation%20Deps-Pure%20Flutter%20SDK-10B981?style=flat-square)
![Platforms](https://img.shields.io/badge/Platforms-Android%20%7C%20iOS%20%7C%20Web-818CF8?style=flat-square)
![CI](https://img.shields.io/badge/CI-GitHub%20Actions-2088FF?style=flat-square&logo=githubactions&logoColor=white)

A collection of **8 full-screen, interactive Flutter UI & animation challenge projects** built using **pure Flutter primitives** (`Stack`, `Transform`, `Matrix4`, `AnimationController`, `ClipPath`, `CustomPainter`, `PathMetrics`, `PageController`, `ScrollController`, `Hero`).

Heavily inspired by two legends of Flutter UI engineering:
- **Diego Velasquez (`@diegoveloper`)** — creative UI challenges, foldable/split widgets, side menu animations, vinyl/product carousels, and scroll-linked effects.
- **Marcin Szałek (Flutter Europe — *"Implementing complex UI with Flutter"*)** — mastering the "Triangle of Complex UI": `Stack` + `Transform` (3D perspective `Matrix4`) + `AnimationController`.

## Projects Included (`lib/projects/`)

| # | Folder | Inspiration | Key Primitives & Techniques |
|---:|---|---|---|
| 01 | [`01_drawer_3d_flip/`](lib/projects/01_drawer_3d_flip) | Flutter Europe | 3D perspective hinge door + Slide & Scale toggle, horizontal drag scrub, velocity fling, live `Matrix4` depth slider |
| 02 | [`02_foldable_ticket_card/`](lib/projects/02_foldable_ticket_card) | `@diegoveloper` | Multi-panel 3D `Matrix4.rotateX` accordion boarding pass, crease shadow shading, timeline scrubber |
| 03 | [`03_split_widget_reveal/`](lib/projects/03_split_widget_reveal) | `@diegoveloper` | Complementary `ClipPath` diagonal & horizontal shutter slices with `easeInOutBack` reveal |
| 04 | [`04_vinyl_carousel/`](lib/projects/04_vinyl_carousel) | `@diegoveloper` | `PageController` arc lift, spinning vinyl disc rotation, ambient `Color.lerp`, `Hero` detail player |
| 05 | [`05_fluid_side_menu/`](lib/projects/05_fluid_side_menu) | `@diegoveloper` | Collapsible rail↔menu transition, gliding active pill (`AnimatedPositioned`), staggered `Interval` labels |
| 06 | [`06_swipe_stack_deck/`](lib/projects/06_swipe_stack_deck) | Gesture Choreography | Pan-driven bottom-pivot rotation, `SAVE`/`SKIP` stamps, depth-lifting cards underneath, undo & reset |
| 07 | [`07_flight_booking_flow/`](lib/projects/07_flight_booking_flow) | Flutter Europe | `CustomPainter` curved Bézier route drawn via `PathMetrics.extractPath`, aircraft rotated to live tangent angle |
| 08 | [`08_scroll_parallax_cards/`](lib/projects/08_scroll_parallax_cards) | `@diegoveloper` | `ScrollController`-driven deck compression, scale/opacity decay, differential vertical parallax |

Every challenge screen (except the full-screen 3D drawer) also includes a **`</>` Technique Sheet** button explaining the exact formula and widgets behind the animation.

## Run Locally (Android / iOS / Web)

```bash
flutter pub get
flutter analyze --fatal-infos
flutter test
flutter run
```

## Core 3D Perspective Trick

```dart
Matrix4.identity()
  ..setEntry(3, 2, 0.0014) // Perspective foreshortening
  ..translateByDouble(maxSlide * t, 0, 0, 1)
  ..rotateY(-math.pi / 2 * 0.42 * t);
```
