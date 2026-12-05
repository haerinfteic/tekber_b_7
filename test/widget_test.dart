import 'package:flutter_test/flutter_test.dart';

// Placeholder agar `flutter create .` tidak membuat widget_test.dart bawaan
// (yang merujuk MyApp dan akan membuat `flutter analyze` gagal).
void main() {
<<<<<<< HEAD
  test('placeholder', () {
    expect(1 + 1, 2);
=======
  // Supabase tidak diinisialisasi di test, jadi route awal diberikan langsung.
  testWidgets('Landing page smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const FasorApp(initialRoute: landingRoute));
    await tester.pump();

    expect(find.text('FasorITS'), findsWidgets);
    expect(find.text('Cari Lapangan'), findsWidgets);
  });

  testWidgets('Sign In screen tampil', (WidgetTester tester) async {
    await tester.pumpWidget(const FasorApp());
    await tester.pump();

    expect(find.text('Email/NRP'), findsOneWidget);
    expect(find.text('Sign In with Google'), findsOneWidget);
>>>>>>> origin/develop
  });
}
