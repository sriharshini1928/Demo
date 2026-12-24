import 'package:material_ui/material_ui.dart';

import '../../services/backend_config.dart';

/// Help & FAQ screen.
class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final faqs = [
      (
        'How do I volunteer for a request?',
        'Open any Active request from Home or Explore and tap "Join as volunteer". Creators cannot volunteer for their own requests.'
      ),
      (
        'Who can change a request status?',
        'Only the request creator can transition Open → In Progress → Resolved or Cancelled. Resolved and Cancelled requests are permanently locked.'
      ),
      (
        'Does Servixa work offline?',
        'Yes. Servixa stores all data locally with serialized transactions on Android SharedPreferences and browser localStorage.'
      ),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Help & FAQ')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: faqs
                .map(
                  (f) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              f.$1,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 15,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(f.$2),
                          ],
                        ),
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
        ),
      ),
    );
  }
}

/// Privacy Policy screen.
class PrivacyScreen extends StatelessWidget {
  const PrivacyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Privacy Policy')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: const [
              Text(
                'Local-first privacy',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
              ),
              SizedBox(height: 8),
              Text(
                'Servixa stores your account, service requests, comments, and notifications directly on this device. Passwords are protected with salted SHA-256 hashing and are never stored in plain text.',
              ),
              SizedBox(height: 16),
              Text(
                'Contact visibility',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
              ),
              SizedBox(height: 8),
              Text(
                'You decide in Edit Profile whether neighbours can view your direct contact method. When disabled, coordination happens strictly in the comments thread.',
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// About Servixa screen.
class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('About Servixa')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.volunteer_activism, size: 48),
                    const SizedBox(height: 12),
                    const Text(
                      'Servixa',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text('Version 1.0.0 • com.servixa.servixa'),
                    const SizedBox(height: 12),
                    const Text(
                      'Neighbourhood service request & community volunteering platform.',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Active mode: ${BackendConfig.activeModeLabel}',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
