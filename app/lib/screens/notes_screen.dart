import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../models/note.dart';
import '../platform_info.dart';
import '../services/connectivity_service.dart';
import '../services/export_service.dart';
import '../services/link_service.dart';
import '../services/storage_service.dart';
import '../widgets/empty_state.dart';
import '../widgets/note_tile.dart';
import 'about_screen.dart';
import 'ai_screen.dart';

class NotesScreen extends StatefulWidget {
  final StorageService storage;
  final ThemeMode themeMode;
  final ValueChanged<ThemeMode> onThemeModeChanged;

  const NotesScreen({
    super.key,
    required this.storage,
    required this.themeMode,
    required this.onThemeModeChanged,
  });

  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> {
  final TextEditingController _input = TextEditingController();
  final TextEditingController _search = TextEditingController();
  final ConnectivityService _connectivity = ConnectivityService();

  StreamSubscription<bool>? _connSub;
  List<Note> _notes = <Note>[];
  String _query = '';
  bool _isOnline = true;

  @override
  void initState() {
    super.initState();
    _notes = widget.storage.readNotes();
    _initConnectivity();
  }

  Future<void> _initConnectivity() async {
    await _connectivity.initialize();
    if (!mounted) return;
    setState(() => _isOnline = _connectivity.isOnline);
    _connSub = _connectivity.onStatusChanged.listen((online) {
      if (mounted) setState(() => _isOnline = online);
    });
  }

  @override
  void dispose() {
    _connSub?.cancel();
    _connectivity.dispose();
    _input.dispose();
    _search.dispose();
    super.dispose();
  }

  // ── derived state ──────────────────────────────────────────────────────────
  List<Note> get _visibleNotes {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return _notes;
    return _notes.where((n) {
      if (n.text.toLowerCase().contains(q)) return true;
      final s = n.source;
      if (s == null) return false;
      return s.title.toLowerCase().contains(q) ||
          s.url.toLowerCase().contains(q);
    }).toList(growable: false);
  }

  IconData get _themeIcon => switch (widget.themeMode) {
        ThemeMode.system => Icons.brightness_auto_outlined,
        ThemeMode.light => Icons.light_mode_outlined,
        ThemeMode.dark => Icons.dark_mode_outlined,
      };

  // ── mutations ──────────────────────────────────────────────────────────────
  Future<void> _persist() => widget.storage.writeNotes(_notes);

  Future<void> _addNote() async {
    final text = _input.text.trim();
    if (text.isEmpty) return;
    setState(() {
      _notes.insert(
        0,
        Note(
          id: 'n_${DateTime.now().microsecondsSinceEpoch}',
          text: text,
          done: false,
          createdAt: DateTime.now(),
        ),
      );
      _input.clear();
    });
    await _persist();
  }

  Future<void> _toggle(Note note) async {
    final index = _notes.indexWhere((n) => n.id == note.id);
    if (index == -1) return;
    setState(() => _notes[index] = _notes[index].copyWith(done: !note.done));
    await _persist();
  }

  Future<void> _delete(Note note) async {
    setState(() => _notes.removeWhere((n) => n.id == note.id));
    await _persist();
    _snack('মুছে ফেলা হয়েছে');
  }

  Future<void> _clearDone() async {
    final before = _notes.length;
    setState(() => _notes.removeWhere((n) => n.done));
    final removed = before - _notes.length;
    if (removed == 0) {
      _snack('সম্পন্ন কোনো নোট নেই');
      return;
    }
    await _persist();
    _snack('$removedটি নোট মুছেছে ✓');
  }

  void _cycleTheme() {
    final next = switch (widget.themeMode) {
      ThemeMode.system => ThemeMode.light,
      ThemeMode.light => ThemeMode.dark,
      ThemeMode.dark => ThemeMode.system,
    };
    widget.onThemeModeChanged(next);
  }

  void _snack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  // ── import / export ────────────────────────────────────────────────────────
  Future<void> _showExport() async {
    final json = ExportService.encode(_notes);
    await Clipboard.setData(ClipboardData(text: json));
    if (!mounted) return;

    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Export'),
        content: SizedBox(
          width: 520,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${_notes.length}টি নোট ক্লিপবোর্ডে কপি হয়েছে। '
                'JSON নিচে — যেকোনো ডিভাইসে import করতে পারবে।',
                style: const TextStyle(fontSize: 12.5, height: 1.5),
              ),
              const SizedBox(height: 12),
              Flexible(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 300),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: Theme.of(ctx).colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(10),
                      child: SelectableText(
                        json,
                        style: const TextStyle(
                          fontSize: 10.5,
                          fontFamily: 'monospace',
                          height: 1.4,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('বন্ধ'),
          ),
        ],
      ),
    );
  }

  Future<void> _showImport() async {
    final imported = await showDialog<List<Note>>(
      context: context,
      builder: (_) => const _ImportDialog(),
    );
    if (imported == null || imported.isEmpty) return;

    setState(() => _notes = ExportService.merge(_notes, imported));
    await _persist();
    _snack('${imported.length}টি নোট ইমপোর্ট হয়েছে ✓');
  }

  // ── build ──────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final visible = _visibleNotes;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Universal Dev'),
            Text(
              '$platformEmoji $platformLabel · ${_isOnline ? 'অনলাইন' : 'অফলাইন'}',
              style: theme.textTheme.labelSmall?.copyWith(
                color: scheme.onSurfaceVariant,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'থিম বদলাও',
            onPressed: _cycleTheme,
            icon: Icon(_themeIcon),
          ),
          PopupMenuButton<String>(
            tooltip: 'আরও',
            onSelected: (value) {
              switch (value) {
                case 'import':
                  _showImport();
                case 'export':
                  _showExport();
                case 'clearDone':
                  _clearDone();
                case 'about':
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const AboutScreen(),
                    ),
                  );
                case 'ai':
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const AiScreen(),
                    ),
                  );
                case 'support':
                  LinkService.open(LinkService.supportUrl);
              }
            },
            itemBuilder: (_) => const [
              PopupMenuItem(
                value: 'import',
                child: _MenuRow(Icons.file_download_outlined, 'Import JSON'),
              ),
              PopupMenuItem(
                value: 'export',
                child: _MenuRow(Icons.file_upload_outlined, 'Export JSON'),
              ),
              PopupMenuItem(
                value: 'clearDone',
                child: _MenuRow(Icons.cleaning_services_outlined, 'সম্পন্ন মুছো'),
              ),
              PopupMenuDivider(),
              PopupMenuItem(
                value: 'about',
                child: _MenuRow(Icons.info_outline, 'সম্পর্কে'),
              ),
              PopupMenuItem(
                value: 'ai',
                child: _MenuRow(Icons.auto_awesome, 'AI Assistant'),
              ),
              PopupMenuItem(
                value: 'support',
                child: _MenuRow(Icons.local_cafe_outlined, 'Support for Buying Coffee'),
              ),
            ],
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            if (!_isOnline) _offlineBanner(scheme),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: TextField(
                controller: _search,
                onChanged: (v) => setState(() => _query = v),
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: 'নোট খোঁজো…',
                  prefixIcon: const Icon(Icons.search, size: 20),
                  isDense: true,
                  suffixIcon: _query.isEmpty
                      ? null
                      : IconButton(
                          tooltip: 'খোঁজা মুছো',
                          icon: const Icon(Icons.close, size: 18),
                          onPressed: () {
                            _search.clear();
                            setState(() => _query = '');
                          },
                        ),
                ),
              ),
            ),
            Expanded(
              child: visible.isEmpty
                  ? EmptyState(filtered: _query.trim().isNotEmpty)
                  : Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 720),
                        child: ListView.separated(
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                          itemCount: visible.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 8),
                          itemBuilder: (context, index) {
                            final note = visible[index];
                            return NoteTile(
                              note: note,
                              onToggle: () => _toggle(note),
                              onDelete: () => _delete(note),
                              onOpenSource: (url) =>
                                  LinkService.open(url),
                            );
                          },
                        ),
                      ),
                    ),
            ),
            _inputBar(theme),
            _footer(theme),
          ],
        ),
      ),
    );
  }

  Widget _offlineBanner(ColorScheme scheme) {
    return Container(
      width: double.infinity,
      color: scheme.errorContainer,
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.cloud_off, size: 14, color: scheme.onErrorContainer),
          const SizedBox(width: 6),
          Text(
            'অফলাইন — সব নোট এই ডিভাইসেই নিরাপদে আছে',
            style: TextStyle(
              fontSize: 11.5,
              color: scheme.onErrorContainer,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _inputBar(ThemeData theme) {
    final scheme = theme.colorScheme;
    return Container(
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: scheme.outlineVariant)),
      ),
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: TextField(
                  controller: _input,
                  minLines: 1,
                  maxLines: 4,
                  maxLength: 2000,
                  textInputAction: TextInputAction.newline,
                  decoration: const InputDecoration(
                    hintText: 'নতুন নোট লেখো…',
                    counterText: '',
                    isDense: true,
                    prefixIcon: Icon(Icons.edit_note, size: 20),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              FilledButton(
                onPressed: _addNote,
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                ),
                child: const Icon(Icons.add, size: 20),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _footer(ThemeData theme) {
    final scheme = theme.colorScheme;
    final linkStyle = TextStyle(
      fontSize: 10.5,
      color: scheme.primary,
      fontWeight: FontWeight.w600,
    );

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: scheme.outlineVariant)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      child: Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            'Developed by ',
            style: TextStyle(fontSize: 10.5, color: scheme.onSurfaceVariant),
          ),
          InkWell(
            onTap: () => LinkService.open(LinkService.developerUrl),
            child: Text('Tanzir Ahmed', style: linkStyle),
          ),
          Text(
            '  ·  ',
            style: TextStyle(fontSize: 10.5, color: scheme.onSurfaceVariant),
          ),
          InkWell(
            onTap: () => LinkService.open(LinkService.supportUrl),
            child: Text('☕ Support for Buying Coffee', style: linkStyle),
          ),
        ],
      ),
    );
  }
}

class _MenuRow extends StatelessWidget {
  final IconData icon;
  final String label;
  const _MenuRow(this.icon, this.label);

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 18),
        const SizedBox(width: 10),
        Text(label),
      ],
    );
  }
}

class _ImportDialog extends StatefulWidget {
  const _ImportDialog();

  @override
  State<_ImportDialog> createState() => _ImportDialogState();
}

class _ImportDialogState extends State<_ImportDialog> {
  final TextEditingController _controller = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _pasteFromClipboard() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final text = data?.text;
    if (text == null || text.isEmpty) {
      setState(() => _error = 'ক্লিপবোর্ড খালি');
      return;
    }
    _controller.text = text;
    setState(() => _error = null);
  }

  void _submit() {
    try {
      final notes = ExportService.decode(_controller.text);
      Navigator.of(context).pop(notes);
    } on FormatException catch (e) {
      setState(() => _error = e.message);
    } catch (_) {
      setState(() => _error = 'ইমপোর্ট করা যায়নি');
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Import JSON'),
      content: SizedBox(
        width: 520,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Universal Dev বা ব্রাউজার এক্সটেনশন থেকে export করা JSON পেস্ট করো।',
              style: TextStyle(fontSize: 12.5, height: 1.5),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _controller,
              minLines: 6,
              maxLines: 10,
              style: const TextStyle(fontSize: 11, fontFamily: 'monospace'),
              decoration: InputDecoration(
                hintText: '{ "notes": [ … ] }',
                errorText: _error,
                errorMaxLines: 3,
              ),
            ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: _pasteFromClipboard,
                icon: const Icon(Icons.content_paste, size: 16),
                label: const Text('ক্লিপবোর্ড থেকে'),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('বাতিল'),
        ),
        FilledButton(onPressed: _submit, child: const Text('ইমপোর্ট')),
      ],
    );
  }
}
