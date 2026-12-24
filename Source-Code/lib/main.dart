import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'services/local_storage_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(ServixaApp(storageService: LocalStorageService()));
}
