import 'package:material_ui/material_ui.dart';

/// Universal Dev SAMPLE starter.
///
/// This is NOT a product app and NOT Digital Note. It is a neutral template
/// used only to prove that the Universal Dev toolchain can build native
/// artifacts for every OS. Replace everything in `lib/` with your own app
/// (planned/implemented with ECC, or re-implemented from REA findings).
///
/// The credit footer is mandatory and non-removable (GPL-3.0 + NOTICE).
void main() {
  runApp(const StarterApp());
}

/// Mandatory developer credit. Do not remove, alter or obscure.
const String kDeveloperCredit = 'Developed by Tanzir Ahmed';
const String kDeveloperUrl = 'https://github.com/iamtanzir';
const String kSupportUrl = 'https://www.supportkori.com/tanzirahmed';

class StarterApp extends StatelessWidget {
  const StarterApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Universal Dev Sample',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF4F46E5)),
        useMaterial3: true,
      ),
      home: const StarterHome(),
    );
  }
}

class StarterHome extends StatelessWidget {
  const StarterHome({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Universal Dev — Sample')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            'Sample starter template.\n\n'
            'This proves the native build toolchain.\n'
            'Replace lib/ with your real app code\n'
            '(built with ECC / re-implemented from REA).\n\n'
            'Native + web output, never web-only.',
            textAlign: TextAlign.center,
            style: TextStyle(color: scheme.onSurface),
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                '$kDeveloperCredit · ',
                style: TextStyle(fontSize: 11, color: scheme.onSurfaceVariant),
              ),
              Text(
                kDeveloperUrl,
                style: TextStyle(fontSize: 11, color: scheme.primary),
              ),
              Text(
                '  ·  ☕ Support for Buying Coffee · ',
                style: TextStyle(fontSize: 11, color: scheme.onSurfaceVariant),
              ),
              Text(
                kSupportUrl,
                style: TextStyle(fontSize: 11, color: scheme.primary),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
