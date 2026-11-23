import 'package:material_ui/material_ui.dart';

/// Shown when the list is empty — either no notes yet, or a search with no hits.
class EmptyState extends StatelessWidget {
  final bool filtered;

  const EmptyState({super.key, this.filtered = false});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              filtered ? Icons.search_off : Icons.sticky_note_2_outlined,
              size: 56,
              color: scheme.onSurfaceVariant.withValues(alpha: 0.55),
            ),
            const SizedBox(height: 14),
            Text(
              filtered ? 'এই খোঁজে কিছু পাওয়া যায়নি' : 'এখনো কোনো নোট নেই ✨',
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 6),
            Text(
              filtered ? 'অন্য শব্দ দিয়ে খোঁজো' : 'নিচে লিখে প্রথম নোট বানাও',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12.5,
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
