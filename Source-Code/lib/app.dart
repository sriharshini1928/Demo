import 'package:material_ui/material_ui.dart';

import 'screens/main_shell_screen.dart';
import 'theme/app_theme.dart';

class ServixaApp extends StatelessWidget {
  const ServixaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Servixa',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      home: const MainShellScreen(),
    );
  }
}
