import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:servixa/app.dart';
import 'package:servixa/services/local_storage_service.dart';
import 'package:servixa/services/storage_backend_stub.dart';

void main() {
  testWidgets(
    'onboarding -> login -> dashboard -> explore empty search -> create validation -> profile/theme toggle',
    (WidgetTester tester) async {
      final backend = InMemoryStorageBackend();
      final storage = LocalStorageService(backend: backend);

      await tester.pumpWidget(ServixaApp(storageService: storage));
      await tester.pumpAndSettle();

      // 1. Onboarding screen
      expect(find.text('Servixa'), findsOneWidget);
      expect(find.text('Help right around the corner'), findsOneWidget);
      await tester.tap(find.text('I already have an account'));
      await tester.pumpAndSettle();

      // 2. Login screen with demo account shortcut
      expect(find.text('Welcome back'), findsOneWidget);
      final demoBtn = find.text('Use demo account (demo@servixa.app)');
      await tester.ensureVisible(demoBtn);
      await tester.tap(demoBtn);
      await tester.pump();
      final signInBtn = find.widgetWithText(FilledButton, 'Sign in');
      await tester.ensureVisible(signInBtn);
      await tester.tap(signInBtn);
      await tester.pumpAndSettle();

      // 3. Home dashboard summary cards
      expect(find.text('Hello, Sri'), findsOneWidget);
      expect(find.text('Open'), findsOneWidget);
      expect(find.text('In Progress'), findsOneWidget);
      expect(find.text('Resolved'), findsOneWidget);

      // 4. Explore tab -> empty state search
      await tester.tap(find.text('Explore'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byType(TextField).last,
        'zzznonexistentkeyword999',
      );
      await tester.pumpAndSettle();
      expect(find.text('No matching requests'), findsOneWidget);

      // 5. Create tab -> validation blocks empty submit
      await tester.tap(find.text('Create'));
      await tester.pumpAndSettle();
      final publishBtn = find.widgetWithText(FilledButton, 'Publish request');
      await tester.ensureVisible(publishBtn);
      await tester.tap(publishBtn);
      await tester.pumpAndSettle();
      expect(find.text('Request title is required.'), findsOneWidget);

      // 6. Profile -> Settings -> Dark theme toggle
      await tester.tap(find.text('Profile'));
      await tester.pumpAndSettle();
      expect(find.text('Sri Harshini'), findsOneWidget);
      await tester.tap(find.byTooltip('Settings'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Dark'));
      await tester.pumpAndSettle();

      final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
      expect(app.themeMode, ThemeMode.dark);
    },
  );

  testWidgets('session and new requests persist across app restart', (
    WidgetTester tester,
  ) async {
    final sharedBackend = InMemoryStorageBackend();

    // First run: sign in and create a request
    await tester.pumpWidget(
      ServixaApp(storageService: LocalStorageService(backend: sharedBackend)),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();
    final demoBtn = find.text('Use demo account (demo@servixa.app)');
    await tester.ensureVisible(demoBtn);
    await tester.tap(demoBtn);
    await tester.pump();
    final signInBtn = find.widgetWithText(FilledButton, 'Sign in');
    await tester.ensureVisible(signInBtn);
    await tester.tap(signInBtn);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Create'));
    await tester.pumpAndSettle();
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Test persistence request');
    await tester.enterText(
      fields.at(1),
      'Checking that newly created requests survive restart.',
    );
    await tester.enterText(fields.at(2), '4th Cross, Indiranagar');
    final publishBtn = find.widgetWithText(FilledButton, 'Publish request');
    await tester.ensureVisible(publishBtn);
    await tester.tap(publishBtn);
    await tester.pumpAndSettle();

    // Simulate reload with a fresh ServixaApp backed by the same storage backend
    await tester.pumpWidget(
      ServixaApp(
        key: const ValueKey('reloaded'),
        storageService: LocalStorageService(backend: sharedBackend),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Hello, Sri'), findsOneWidget);
    await tester.tap(find.text('Explore'));
    await tester.pumpAndSettle();
    expect(find.text('Test persistence request'), findsOneWidget);
  });
}
