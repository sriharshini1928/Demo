import 'package:flutter_test/flutter_test.dart';
import 'package:servixa/app.dart';
import 'package:servixa/services/local_storage_service.dart';
import 'package:servixa/services/storage_backend_stub.dart';

void main() {
  testWidgets('Servixa shows onboarding on first launch', (WidgetTester tester) async {
    final storage = LocalStorageService(backend: InMemoryStorageBackend());
    await tester.pumpWidget(ServixaApp(storageService: storage));
    await tester.pumpAndSettle();

    expect(find.text('Servixa'), findsOneWidget);
    expect(find.text('Help right around the corner'), findsOneWidget);
    expect(find.text('I already have an account'), findsOneWidget);
  });
}
