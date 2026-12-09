import 'package:flutter_test/flutter_test.dart';
import 'package:universal_starter/main.dart';

void main() {
  testWidgets('sample starter builds', (tester) async {
    await tester.pumpWidget(const StarterApp());
    expect(find.textContaining('Sample starter template'), findsOneWidget);
  });

  testWidgets('mandatory developer credit is visible', (tester) async {
    await tester.pumpWidget(const StarterApp());
    expect(find.textContaining('Tanzir Ahmed'), findsOneWidget);
    expect(find.textContaining('supportkori.com/tanzirahmed'), findsOneWidget);
  });
}
