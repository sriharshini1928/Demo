import 'package:material_ui/material_ui.dart';

import '../../models/models.dart';
import '../../providers/app_scope.dart';
import '../../utils/date_formatter.dart';
import '../../utils/validators.dart';

/// Create or edit an eligible (Open / In Progress) service request.
class RequestFormScreen extends StatefulWidget {
  const RequestFormScreen({
    super.key,
    this.existingRequest,
    this.onSaved,
  });

  final ServiceRequest? existingRequest;
  final VoidCallback? onSaved;

  @override
  State<RequestFormScreen> createState() => _RequestFormScreenState();
}

class _RequestFormScreenState extends State<RequestFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  final _locationController = TextEditingController();
  final _tagsController = TextEditingController();
  final _imageLabelController = TextEditingController();

  ServiceCategory _category = ServiceCategory.homeRepair;
  String _neighbourhood = kNeighbourhoods.first;
  RequestPriority _priority = RequestPriority.medium;
  ContactPreference _contactPreference = ContactPreference.inAppMessage;
  bool _isUrgent = false;
  DateTime? _targetDate;
  List<String> _imageLabels = [];
  bool _isSubmitting = false;

  bool get _isEditing => widget.existingRequest != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existingRequest;
    if (existing != null) {
      _titleController.text = existing.title;
      _descController.text = existing.description;
      _locationController.text = existing.locationDetail;
      _tagsController.text = existing.tags.join(', ');
      _category = existing.category;
      _neighbourhood = existing.neighbourhood;
      _priority = existing.priority;
      _contactPreference = existing.contactPreference;
      _isUrgent = existing.isUrgent;
      _targetDate = existing.targetDate;
      _imageLabels = List<String>.from(existing.imageLabels);
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    _locationController.dispose();
    _tagsController.dispose();
    _imageLabelController.dispose();
    super.dispose();
  }

  Future<void> _pickTargetDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _targetDate ?? now.add(const Duration(days: 2)),
      firstDate: now,
      lastDate: now.add(const Duration(days: 180)),
    );
    if (picked != null && mounted) {
      setState(() => _targetDate = picked);
    }
  }

  void _addImageLabel() {
    final text = _imageLabelController.text.trim();
    if (text.isEmpty || _imageLabels.length >= 4) return;
    setState(() {
      _imageLabels.add(text);
      _imageLabelController.clear();
    });
  }

  Future<void> _submit() async {
    if (_isSubmitting) return;
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    final scope = AppScope.of(context);
    final user = scope.authProvider.currentUser;
    if (user == null) return;

    setState(() => _isSubmitting = true);
    final tags = _tagsController.text
        .split(',')
        .map((t) => t.trim())
        .where((t) => t.isNotEmpty)
        .toList();

    ServiceRequest? result;
    if (_isEditing) {
      result = await scope.requestProvider.updateRequest(
        actor: user,
        updated: widget.existingRequest!.copyWith(
          title: _titleController.text,
          description: _descController.text,
          category: _category,
          neighbourhood: _neighbourhood,
          locationDetail: _locationController.text,
          priority: _priority,
          isUrgent: _isUrgent,
          contactPreference: _contactPreference,
          targetDate: _targetDate,
          clearTargetDate: _targetDate == null,
          tags: tags,
          imageLabels: _imageLabels,
        ),
      );
    } else {
      result = await scope.requestProvider.createRequest(
        creator: user,
        title: _titleController.text,
        description: _descController.text,
        category: _category,
        neighbourhood: _neighbourhood,
        locationDetail: _locationController.text,
        priority: _priority,
        isUrgent: _isUrgent,
        contactPreference: _contactPreference,
        targetDate: _targetDate,
        tags: tags,
        imageLabels: _imageLabels,
      );
    }

    if (!mounted) return;
    setState(() => _isSubmitting = false);

    if (result != null) {
      if (!_isEditing) {
        _formKey.currentState!.reset();
        _titleController.clear();
        _descController.clear();
        _locationController.clear();
        _tagsController.clear();
        setState(() {
          _isUrgent = false;
          _targetDate = null;
          _imageLabels = [];
          _priority = RequestPriority.medium;
        });
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isEditing
                ? 'Request updated successfully.'
                : 'Request published to your neighbourhood.',
          ),
        ),
      );
      if (_isEditing) {
        Navigator.of(context).pop(result);
      } else {
        widget.onSaved?.call();
      }
    } else {
      final err = scope.requestProvider.errorMessage ?? 'Could not save request.';
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit request' : 'Create request'),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 680),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      _isEditing
                          ? 'Update details for this active request.'
                          : 'Share what you need help with so local volunteers can step in.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _titleController,
                      validator: Validators.requestTitle,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: 'Request title',
                        hintText: 'e.g., Help assemble wooden shelf',
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _descController,
                      validator: Validators.requestDescription,
                      minLines: 3,
                      maxLines: 5,
                      decoration: const InputDecoration(
                        labelText: 'Description',
                        hintText: 'Describe the task, tools available, or timing.',
                        alignLabelWithHint: true,
                      ),
                    ),
                    const SizedBox(height: 14),
                    DropdownButtonFormField<ServiceCategory>(
                      initialValue: _category,
                      decoration: const InputDecoration(labelText: 'Category'),
                      items: ServiceCategory.values
                          .map(
                            (c) => DropdownMenuItem(
                              value: c,
                              child: Row(
                                children: [
                                  Icon(c.icon, size: 18),
                                  const SizedBox(width: 8),
                                  Text(c.label),
                                ],
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setState(() => _category = v);
                      },
                    ),
                    const SizedBox(height: 14),
                    DropdownButtonFormField<String>(
                      initialValue: _neighbourhood,
                      decoration:
                          const InputDecoration(labelText: 'Neighbourhood'),
                      items: kNeighbourhoods
                          .map(
                            (n) => DropdownMenuItem(value: n, child: Text(n)),
                          )
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setState(() => _neighbourhood = v);
                      },
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _locationController,
                      validator: Validators.locationDetail,
                      decoration: const InputDecoration(
                        labelText: 'Street / landmark',
                        hintText: 'e.g., 12th Main, near CMH Park',
                        prefixIcon: Icon(Icons.location_on_outlined),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Priority',
                      style: theme.textTheme.labelLarge,
                    ),
                    const SizedBox(height: 8),
                    SegmentedButton<RequestPriority>(
                      segments: RequestPriority.values
                          .map(
                            (p) => ButtonSegment(
                              value: p,
                              label: Text(p.label),
                            ),
                          )
                          .toList(),
                      selected: {_priority},
                      onSelectionChanged: (values) =>
                          setState(() => _priority = values.first),
                    ),
                    const SizedBox(height: 10),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Mark as urgent'),
                      subtitle: const Text(
                        'Highlights this request in the dashboard urgent section.',
                      ),
                      value: _isUrgent,
                      onChanged: (v) => setState(() => _isUrgent = v),
                    ),
                    const SizedBox(height: 10),
                    DropdownButtonFormField<ContactPreference>(
                      initialValue: _contactPreference,
                      decoration: const InputDecoration(
                        labelText: 'Preferred contact method',
                      ),
                      items: ContactPreference.values
                          .map(
                            (p) => DropdownMenuItem(
                              value: p,
                              child: Text(p.label),
                            ),
                          )
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setState(() => _contactPreference = v);
                      },
                    ),
                    const SizedBox(height: 14),
                    ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 4,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(
                          color: theme.colorScheme.outlineVariant,
                        ),
                      ),
                      leading: const Icon(Icons.calendar_today_outlined),
                      title: Text(
                        _targetDate == null
                            ? 'Target completion date (optional)'
                            : 'Target: ${DateFormatter.shortDate(_targetDate!)}',
                      ),
                      trailing: _targetDate == null
                          ? TextButton(
                              onPressed: _pickTargetDate,
                              child: const Text('Pick'),
                            )
                          : IconButton(
                              tooltip: 'Clear date',
                              icon: const Icon(Icons.clear),
                              onPressed: () =>
                                  setState(() => _targetDate = null),
                            ),
                      onTap: _pickTargetDate,
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _tagsController,
                      decoration: const InputDecoration(
                        labelText: 'Tags (comma separated)',
                        hintText: 'e.g., plumbing, tools, weekend',
                        prefixIcon: Icon(Icons.tag),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _imageLabelController,
                            onSubmitted: (_) => _addImageLabel(),
                            decoration: const InputDecoration(
                              labelText: 'Photo / attachment note (optional)',
                              hintText: 'e.g., Gate entrance photo',
                              prefixIcon: Icon(Icons.image_outlined),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        IconButton.filledTonal(
                          tooltip: 'Add attachment label',
                          onPressed: _addImageLabel,
                          icon: const Icon(Icons.add),
                        ),
                      ],
                    ),
                    if (_imageLabels.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: _imageLabels.map((label) {
                          return Chip(
                            avatar: const Icon(Icons.photo_outlined, size: 16),
                            label: Text(label),
                            onDeleted: () =>
                                setState(() => _imageLabels.remove(label)),
                          );
                        }).toList(),
                      ),
                    ],
                    const SizedBox(height: 24),
                    FilledButton.icon(
                      onPressed: _isSubmitting ? null : _submit,
                      icon: _isSubmitting
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : Icon(_isEditing ? Icons.save_outlined : Icons.send),
                      label: Text(
                        _isEditing ? 'Save changes' : 'Publish request',
                      ),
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
