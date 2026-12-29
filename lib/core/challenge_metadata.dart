import 'package:material_ui/material_ui.dart';

/// Metadata describing a single complex UI challenge project.
class ChallengeSpec {
  const ChallengeSpec({
    required this.index,
    required this.title,
    required this.subtitle,
    required this.inspiration,
    required this.accent,
    required this.icon,
    required this.widgets,
    required this.summary,
    required this.keyFormula,
    required this.builder,
  });

  final String index;
  final String title;
  final String subtitle;
  final String inspiration;
  final Color accent;
  final IconData icon;
  final List<String> widgets;
  final String summary;
  final String keyFormula;
  final WidgetBuilder builder;
}
