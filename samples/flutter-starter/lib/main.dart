import 'package:material_ui/material_ui.dart';

/// Universal Dev SAMPLE starter.
///
/// This is NOT a product app and NOT Digital Note. It is a neutral template
/// used only to prove that the Universal Dev toolchain can build native
/// artifacts for every OS. Replace everything in `lib/` with your own app
/// (planned/implemented with ECC, or re-implemented from REA findings).
void main() {
  runApp(const StarterApp());
}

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
    return Scaffold(
      appBar: AppBar(title: const Text('Universal Dev — Sample')),
      body: const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'Sample starter template.\n\n'
            'This proves the native build toolchain.\n'
            'Replace lib/ with your real app code\n'
            '(built with ECC / re-implemented from REA).\n\n'
            'No web app. Native only.',
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
