import 'package:flutter_test/flutter_test.dart';
import 'package:servixa/repositories/local_auth_repository.dart';
import 'package:servixa/services/local_storage_service.dart';
import 'package:servixa/services/password_hasher.dart';
import 'package:servixa/services/seed_data_service.dart';
import 'package:servixa/services/storage_backend_stub.dart';

void main() {
  group('PasswordHasher', () {
    test('matches official SHA-256 test vector for "abc"', () {
      expect(
        PasswordHasher.sha256Hex('abc'),
        'ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad',
      );
    });

    test('verifies salted hash and rejects wrong password', () {
      final salt = PasswordHasher.generateSalt();
      final hash = PasswordHasher.hashPassword('Servixa1', salt);

      expect(PasswordHasher.verify('Servixa1', salt, hash), isTrue);
      expect(PasswordHasher.verify('Wrong123', salt, hash), isFalse);
    });
  });

  group('LocalAuthRepository', () {
    test('seeds demo account, signs in, persists session, and registers user', () async {
      final storage = LocalStorageService(backend: InMemoryStorageBackend());
      await SeedDataService(storage).ensureSeeded();
      final repo = LocalAuthRepository(storage);

      final demo = await repo.signIn(
        email: SeedDataService.demoEmail,
        password: SeedDataService.demoPassword,
      );
      expect(demo.email, SeedDataService.demoEmail);

      final restored = await repo.getCurrentUser();
      expect(restored?.id, demo.id);

      await repo.signOut();
      expect(await repo.getCurrentUser(), isNull);

      final created = await repo.register(
        name: 'Meera Nair',
        email: 'meera@servixa.app',
        password: 'Password1',
        neighbourhood: 'Jayanagar',
      );
      expect(created.name, 'Meera Nair');
      expect((await repo.getCurrentUser())?.email, 'meera@servixa.app');
    });
  });
}
