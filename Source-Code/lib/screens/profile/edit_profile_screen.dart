import 'package:material_ui/material_ui.dart';

import '../../models/enums.dart';
import '../../providers/app_scope.dart';
import '../../theme/app_colors.dart';
import '../../utils/validators.dart';

/// Edit resident name, neighbourhood, avatar colour, bio, phone, and contact visibility.
class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _bioController = TextEditingController();
  late String _neighbourhood;
  late int _avatarIndex;
  late bool _contactVisible;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    final user = AppScope.of(context).authProvider.currentUser;
    if (user != null) {
      _nameController.text = user.name;
      _phoneController.text = user.phone;
      _bioController.text = user.bio;
      _neighbourhood = user.neighbourhood;
      _avatarIndex = user.avatarIndex;
      _contactVisible = user.contactVisible;
    } else {
      _neighbourhood = kNeighbourhoods.first;
      _avatarIndex = 0;
      _contactVisible = true;
    }
    _initialized = true;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final auth = AppScope.of(context).authProvider;
    final current = auth.currentUser;
    if (current == null) return;

    final ok = await auth.updateProfile(
      current.copyWith(
        name: _nameController.text.trim(),
        phone: _phoneController.text.trim(),
        bio: _bioController.text.trim(),
        neighbourhood: _neighbourhood,
        avatarIndex: _avatarIndex,
        contactVisible: _contactVisible,
      ),
    );
    if (!mounted) return;
    if (ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile updated.')),
      );
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = AppScope.of(context).authProvider;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Edit profile')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 540),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('Avatar colour', style: theme.textTheme.labelLarge),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: List.generate(AppColors.avatarSwatches.length, (i) {
                      final color = AppColors.avatarSwatches[i];
                      final selected = i == _avatarIndex;
                      return Semantics(
                        button: true,
                        selected: selected,
                        label: 'Avatar colour option ${i + 1}',
                        child: GestureDetector(
                          onTap: () => setState(() => _avatarIndex = i),
                          child: Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: color,
                              shape: BoxShape.circle,
                              border: selected
                                  ? Border.all(
                                      color: theme.colorScheme.onSurface,
                                      width: 3,
                                    )
                                  : null,
                            ),
                            child: selected
                                ? const Icon(
                                    Icons.check,
                                    color: Colors.white,
                                    size: 18,
                                  )
                                : null,
                          ),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 18),
                  TextFormField(
                    controller: _nameController,
                    validator: Validators.name,
                    decoration: const InputDecoration(labelText: 'Full name'),
                  ),
                  const SizedBox(height: 14),
                  DropdownButtonFormField<String>(
                    initialValue: _neighbourhood,
                    decoration:
                        const InputDecoration(labelText: 'Neighbourhood'),
                    items: kNeighbourhoods
                        .map((n) => DropdownMenuItem(value: n, child: Text(n)))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setState(() => _neighbourhood = v);
                    },
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                    validator: (v) => Validators.phone(v),
                    decoration:
                        const InputDecoration(labelText: 'Phone (optional)'),
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _bioController,
                    minLines: 2,
                    maxLines: 4,
                    decoration: const InputDecoration(
                      labelText: 'Short bio',
                      alignLabelWithHint: true,
                    ),
                  ),
                  const SizedBox(height: 10),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Allow contact details visibility'),
                    subtitle: const Text(
                      'When off, neighbours coordinate only through comments.',
                    ),
                    value: _contactVisible,
                    onChanged: (v) => setState(() => _contactVisible = v),
                  ),
                  const SizedBox(height: 22),
                  FilledButton(
                    onPressed: auth.isBusy ? null : _save,
                    child: const Text('Save profile'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
