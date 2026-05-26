import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../auth/auth_notifier.dart';
import '../notifications/notification_providers.dart';
import '../notifications/notification_types.dart';
import 'events_repository.dart';

class EventFormScreen extends ConsumerStatefulWidget {
  const EventFormScreen({super.key, this.eventId});

  final String? eventId;

  @override
  ConsumerState<EventFormScreen> createState() => _EventFormScreenState();
}

class _EventFormScreenState extends ConsumerState<EventFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _description = TextEditingController();
  final _category = TextEditingController();
  final _location = TextEditingController();
  final _price = TextEditingController();
  final _capacity = TextEditingController();
  DateTime _date = DateTime.now().add(const Duration(days: 1));
  bool _saving = false;
  bool _initialized = false;

  bool get _isEdit => (widget.eventId ?? '').isNotEmpty;

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _category.dispose();
    _location.dispose();
    _price.dispose();
    _capacity.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _saving = true);
    try {
      final repo = ref.read(eventsRepoProvider);
      final price = double.tryParse(_price.text.trim()) ?? 0;
      final capacity = int.tryParse(_capacity.text.trim()) ?? 0;

      if (_isEdit) {
        await repo.updateEvent(
          eventId: widget.eventId!,
          title: _title.text.trim(),
          description: _description.text.trim(),
          category: _category.text.trim(),
          location: _location.text.trim(),
          eventDate: _date,
          ticketPrice: price,
          capacity: capacity,
        );
      } else {
        await repo.createEvent(
          title: _title.text.trim(),
          description: _description.text.trim(),
          category: _category.text.trim(),
          location: _location.text.trim(),
          eventDate: _date,
          ticketPrice: price,
          capacity: capacity,
        );
      }

      final user = ref.read(authNotifierProvider).asData?.value;
      if (user != null) {
        await ref.read(notificationRepositoryProvider).addNotification(
          userId: user.uid,
          type: NotificationType.eventUpdate,
          title: _isEdit ? 'Event updated' : 'Event created',
          message: _title.text.trim(),
        );
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_isEdit ? 'Event updated.' : 'Event created.')),
      );
      Navigator.of(context).pop();
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.toString().replaceFirst('Exception: ', ''))),
      );
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final eventAsync = _isEdit
        ? ref.watch(eventByIdProvider(widget.eventId!))
        : const AsyncValue.data(null);

    return Scaffold(
      appBar: AppBar(title: Text(_isEdit ? 'Edit event' : 'Create event')),
      body: eventAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('Failed to load event: $error')),
        data: (event) {
          if (_isEdit && event == null) {
            return const Center(child: Text('Event not found.'));
          }

          if (!_initialized) {
            _title.text = event?.title ?? '';
            _description.text = event?.description ?? '';
            _category.text = event?.category ?? '';
            _location.text = event?.location ?? '';
            _price.text = (event?.ticketPrice ?? 0).toString();
            _capacity.text = (event?.capacity ?? 100).toString();
            _date = event?.eventDate ?? _date;
            _initialized = true;
          }

          return Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                TextFormField(
                  controller: _title,
                  decoration: const InputDecoration(labelText: 'Title'),
                  validator: (value) =>
                      (value == null || value.trim().isEmpty) ? 'Required' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _description,
                  minLines: 3,
                  maxLines: 5,
                  decoration: const InputDecoration(labelText: 'Description'),
                  validator: (value) =>
                      (value == null || value.trim().isEmpty) ? 'Required' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _category,
                  decoration: const InputDecoration(labelText: 'Category'),
                  validator: (value) =>
                      (value == null || value.trim().isEmpty) ? 'Required' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _location,
                  decoration: const InputDecoration(labelText: 'Location'),
                  validator: (value) =>
                      (value == null || value.trim().isEmpty) ? 'Required' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _price,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(labelText: 'Ticket price'),
                  validator: (value) {
                    final parsed = double.tryParse(value ?? '');
                    if (parsed == null || parsed < 0) return 'Invalid price';
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _capacity,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Capacity'),
                  validator: (value) {
                    final parsed = int.tryParse(value ?? '');
                    if (parsed == null || parsed <= 0) return 'Invalid capacity';
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                OutlinedButton.icon(
                  onPressed: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: _date,
                      firstDate: DateTime.now().subtract(const Duration(days: 365)),
                      lastDate: DateTime.now().add(const Duration(days: 3650)),
                    );
                    if (picked != null) {
                      setState(() {
                        _date = DateTime(
                          picked.year,
                          picked.month,
                          picked.day,
                          _date.hour,
                          _date.minute,
                        );
                      });
                    }
                  },
                  icon: const Icon(Icons.event_rounded),
                  label: Text('Date: ${_date.day}/${_date.month}/${_date.year}'),
                ),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: _saving ? null : _save,
                  child: Text(_saving ? 'Saving...' : (_isEdit ? 'Update event' : 'Create event')),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
