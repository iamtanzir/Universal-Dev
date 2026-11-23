import 'package:material_ui/material_ui.dart';

import 'screens/notes_screen.dart';
import 'services/storage_service.dart';
import 'theme.dart';

/// Root widget: owns the theme mode so every screen reacts to it.
class UniversalDevApp extends StatefulWidget {
  final StorageService storage;

  const UniversalDevApp({super.key, required this.storage});

  @override
  State<UniversalDevApp> createState() => _UniversalDevAppState();
}

class _UniversalDevAppState extends State<UniversalDevApp> {
  late ThemeMode _mode;

  @override
  void initState() {
    super.initState();
    _mode = _parse(widget.storage.readTheme());
  }

  static ThemeMode _parse(String raw) => switch (raw) {
        'light' => ThemeMode.light,
        'dark' => ThemeMode.dark,
        _ => ThemeMode.system,
      };

  static String _name(ThemeMode mode) => switch (mode) {
        ThemeMode.light => 'light',
        ThemeMode.dark => 'dark',
        ThemeMode.system => 'system',
      };

  Future<void> _setMode(ThemeMode mode) async {
    setState(() => _mode = mode);
    await widget.storage.writeTheme(_name(mode));
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Universal Dev',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: _mode,
      home: NotesScreen(
        storage: widget.storage,
        themeMode: _mode,
        onThemeModeChanged: _setMode,
      ),
    );
  }
}
