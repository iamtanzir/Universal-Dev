import 'package:material_ui/material_ui.dart';

import '../models/note.dart';

/// A single note row: checkbox, text, timestamp, optional source link, delete.
class NoteTile extends StatelessWidget {
  final Note note;
  final VoidCallback onToggle;
  final VoidCallback onDelete;
  final ValueChanged<String>? onOpenSource;

  const NoteTile({
    super.key,
    required this.note,
    required this.onToggle,
    required this.onDelete,
    this.onOpenSource,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final source = note.source;
    final hasSource = source != null && !source.isEmpty;

    return Card(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 4, top: 8),
            child: Checkbox(
              value: note.done,
              onChanged: (_) => onToggle(),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(5),
              ),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    note.text,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      height: 1.45,
                      decoration:
                          note.done ? TextDecoration.lineThrough : null,
                      color: note.done ? scheme.onSurfaceVariant : null,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 10,
                    runSpacing: 3,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        _formatDate(note.createdAt),
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      if (hasSource)
                        InkWell(
                          borderRadius: BorderRadius.circular(4),
                          onTap: () => onOpenSource?.call(source.url),
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 220),
                            child: Text(
                              '🔗 ${_sourceLabel(source)}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: scheme.primary,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 2, top: 6),
            child: IconButton(
              tooltip: 'মুছো',
              onPressed: onDelete,
              iconSize: 20,
              color: scheme.error,
              icon: const Icon(Icons.delete_outline),
            ),
          ),
        ],
      ),
    );
  }

  static String _formatDate(DateTime d) {
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(d.day)}/${two(d.month)}/${d.year} · ${two(d.hour)}:${two(d.minute)}';
  }

  static String _sourceLabel(NoteSource source) {
    if (source.title.isNotEmpty) return source.title;
    if (source.url.isNotEmpty) {
      final uri = Uri.tryParse(source.url);
      final host = uri?.host ?? '';
      return host.isNotEmpty ? host : source.url;
    }
    return '';
  }
}
