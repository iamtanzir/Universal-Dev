import 'package:material_ui/material_ui.dart';

import '../platform_info.dart';
import '../services/link_service.dart';

/// Credits, support link and licence — required on every platform build.
class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  static const String version = '1.0.0';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('সম্পর্কে')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
        children: [
          Center(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(22),
              child: Image.asset(
                'assets/icon/app_icon.png',
                width: 88,
                height: 88,
                errorBuilder: (_, __, ___) => Icon(
                  Icons.sticky_note_2,
                  size: 72,
                  color: scheme.primary,
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Center(
            child: Text(
              'Universal Dev',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
                letterSpacing: -0.3,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Center(
            child: Text(
              'সংস্করণ $version · $platformEmoji $platformLabel',
              style: TextStyle(color: scheme.onSurfaceVariant, fontSize: 12.5),
            ),
          ),
          const SizedBox(height: 14),
          Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
              decoration: BoxDecoration(
                color: scheme.primaryContainer,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                'সম্পূর্ণ ফ্রি · কোনো লিমিট নেই',
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: scheme.onPrimaryContainer,
                ),
              ),
            ),
          ),
          const SizedBox(height: 28),

          // ── Developer ────────────────────────────────────────────────────
          const _SectionLabel('ডেভেলপার'),
          Card(
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: scheme.primaryContainer,
                child: Icon(Icons.person, color: scheme.onPrimaryContainer),
              ),
              title: const Text(
                'Tanzir Ahmed',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: const Text('github.com/iamtanzir'),
              trailing: const Icon(Icons.open_in_new, size: 18),
              onTap: () => _open(context, LinkService.developerUrl),
            ),
          ),
          const SizedBox(height: 18),

          // ── Support ──────────────────────────────────────────────────────
          const _SectionLabel('সাপোর্ট'),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'অ্যাপটা কাজে লাগলে এক কাপ কফি দিয়ে উৎসাহ দিতে পারো ☕',
                    style: TextStyle(height: 1.5),
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: () => _open(context, LinkService.supportUrl),
                      icon: const Icon(Icons.local_cafe_outlined, size: 18),
                      label: const Text('Support for Buying Coffee'),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),

          // ── Platforms ────────────────────────────────────────────────────
          const _SectionLabel('যেসব প্ল্যাটফর্মে চলে'),
          const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _PlatformChip('🤖 Android'),
                  _PlatformChip(' iOS'),
                  _PlatformChip('🪟 Windows'),
                  _PlatformChip('🖥️ macOS'),
                  _PlatformChip('🐧 Linux'),
                  _PlatformChip('🌐 Web'),
                  _PlatformChip('🧩 Chrome / Edge'),
                  _PlatformChip('🦊 Firefox'),
                  _PlatformChip('🧭 Safari'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),

          // ── Source + licence ─────────────────────────────────────────────
          const _SectionLabel('সোর্স কোড'),
          Card(
            child: ListTile(
              leading: const Icon(Icons.code),
              title: const Text('github.com/iamtanzir/Universal-Dev'),
              subtitle: const Text('MIT লাইসেন্স · fork, বদলাও, ব্যবহার করো'),
              trailing: const Icon(Icons.open_in_new, size: 18),
              onTap: () => _open(context, LinkService.repoUrl),
            ),
          ),
          const SizedBox(height: 24),
          Center(
            child: Text(
              'MIT © 2026 Tanzir Ahmed',
              style: TextStyle(
                fontSize: 11.5,
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }

  static Future<void> _open(BuildContext context, String url) async {
    final ok = await LinkService.open(url);
    if (!ok && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('লিংক খোলা যায়নি: $url')),
      );
    }
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.6,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

class _PlatformChip extends StatelessWidget {
  final String label;
  const _PlatformChip(this.label);

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(9),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Text(label, style: const TextStyle(fontSize: 12)),
    );
  }
}
