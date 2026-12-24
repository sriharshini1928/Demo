import 'package:flutter_test/flutter_test.dart';
import 'package:servixa/app.dart';

void main() {
  testWidgets('Servixa scaffold smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const ServixaApp());

    expect(find.text('Servixa'), findsOneWidget);
    expect(find.text('Servixa project scaffold ready.'), findsOneWidget);
  });
}
