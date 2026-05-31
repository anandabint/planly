import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:keperluan/main.dart';

void main() {
  testWidgets('App boots ke placeholder startup', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: KeperluanApp()),
    );

    expect(find.text('Keperluan'), findsOneWidget);
    expect(find.text('Hive + Riverpod siap. Layar menyusul.'), findsOneWidget);
  });
}
