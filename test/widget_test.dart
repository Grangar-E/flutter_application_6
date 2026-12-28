import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_application_6/main.dart';

void main() {
  testWidgets('Проверка запуска приложения', (tester) async {
    await tester.pumpWidget(const ProductApp());
    expect(find.text('Справочник продуктов'), findsOneWidget);
  });
}
