import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:news_app/main.dart';

void main() {
  testWidgets('Halaman menu tampil', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: MyApp()));
    expect(find.text('Praktikum BAB 7'), findsOneWidget);
    expect(find.text('Latihan 7.1 http'), findsOneWidget);
  });
}
