import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:health_planner/models/medication_entry.dart';
import 'package:health_planner/services/firestore_planner_service.dart';

class MedicationPlannerScreen extends StatefulWidget {
  const MedicationPlannerScreen({super.key});

  @override
  State<MedicationPlannerScreen> createState() =>
      _MedicationPlannerScreenState();
}

class _MedicationPlannerScreenState
    extends State<MedicationPlannerScreen> {
  late DateTime _selectedDate;
  late String _dateId;
  late FirestorePlannerService _plannerService;
  Future<List<MedicationEntry>>? _medsFuture;

  @override
  void initState() {
    super.initState();
    _plannerService = FirestorePlannerService();
    _selectedDate = DateTime.now();
    _dateId = _plannerService.dateIdFromDate(_selectedDate);
    _refreshMeds();
  }

  void _refreshMeds() {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    setState(() {
      _medsFuture =
          _plannerService.getMedication(user.uid, _dateId);
    });
  }

  String _formatDate(DateTime date) {
    final formatter = DateFormat('EEE, d MMM');
    return formatter.format(date);
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() {
        _selectedDate = picked;
        _dateId = _plannerService.dateIdFromDate(picked);
      });
      _refreshMeds();
    }
  }

  Future<void> _openAddMedicationSheet() async {
    final result =
        await showModalBottomSheet<MedicationEntry>(
      context: context,
      isScrollControlled: true,
      builder: (context) => const _AddMedicationSheet(),
    );

    if (result != null) {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return;

      try {
        await _plannerService.addMedication(
          user.uid,
          _dateId,
          result,
        );
        _refreshMeds();
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to add medication: $e')),
        );
      }
    }
  }

  Future<void> _deleteMedication(String id) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    try {
      await _plannerService.deleteMedication(
          user.uid, _dateId, id);
      _refreshMeds();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to delete medication: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Date selector
        Padding(
          padding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            children: [
              Text(
                _formatDate(_selectedDate),
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              const Spacer(),
              TextButton.icon(
                onPressed: _pickDate,
                icon: const Icon(Icons.calendar_today),
                label: const Text('Change'),
              ),
            ],
          ),
        ),
        const Divider(height: 1),
        Expanded(
          child: FutureBuilder<List<MedicationEntry>>(
            future: _medsFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState ==
                  ConnectionState.waiting) {
                return const Center(
                    child: CircularProgressIndicator());
              }
              if (snapshot.hasError) {
                return Center(
                  child: Text(
                      'Error loading medication: ${snapshot.error}'),
                );
              }
              final meds = snapshot.data ?? [];

              if (meds.isEmpty) {
                return const Center(
                  child: Text(
                    'No medications for this day.\nTap "+" to add one.',
                    textAlign: TextAlign.center,
                  ),
                );
              }

              return ListView.builder(
                itemCount: meds.length,
                itemBuilder: (context, index) {
                  final med = meds[index];
                  return Dismissible(
                    key: ValueKey(med.id ?? index),
                    background: Container(
                      color: Colors.red,
                      alignment: Alignment.centerRight,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16),
                      child: const Icon(Icons.delete,
                          color: Colors.white),
                    ),
                    direction: DismissDirection.endToStart,
                    confirmDismiss: (direction) async {
                      return await showDialog<bool>(
                            context: context,
                            builder: (context) => AlertDialog(
                              title:
                                  const Text('Delete medication'),
                              content: const Text(
                                  'Delete this medication entry?'),
                              actions: [
                                TextButton(
                                  onPressed: () =>
                                      Navigator.of(context)
                                          .pop(false),
                                  child: const Text('Cancel'),
                                ),
                                TextButton(
                                  onPressed: () =>
                                      Navigator.of(context)
                                          .pop(true),
                                  child: const Text('Delete'),
                                ),
                              ],
                            ),
                          ) ??
                          false;
                    },
                    onDismissed: (_) {
                      if (med.id != null) {
                        _deleteMedication(med.id!);
                      }
                    },
                    child: ListTile(
                      leading: const Icon(Icons.medication),
                      title: Text(med.name),
                      subtitle: Text(
                        '${med.dosage} • ${med.timeString}',
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: FloatingActionButton.extended(
            onPressed: _openAddMedicationSheet,
            icon: const Icon(Icons.add),
            label: const Text('Add Medication'),
          ),
        ),
      ],
    );
  }
}

class _AddMedicationSheet extends StatefulWidget {
  const _AddMedicationSheet();

  @override
  State<_AddMedicationSheet> createState() =>
      _AddMedicationSheetState();
}

class _AddMedicationSheetState extends State<_AddMedicationSheet> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _dosageController = TextEditingController();
  TimeOfDay _selectedTime = const TimeOfDay(hour: 8, minute: 0);

  @override
  void dispose() {
    _nameController.dispose();
    _dosageController.dispose();
    super.dispose();
  }

  String _formatTime(TimeOfDay time) {
    final now = DateTime.now();
    final dt = DateTime(
        now.year, now.month, now.day, time.hour, time.minute);
    return DateFormat.jm().format(dt); // e.g. 8:00 AM
  }

  Future<void> _pickTime() async {
    final result = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
    );
    if (result != null) {
      setState(() => _selectedTime = result);
    }
  }

  String? _validateRequired(String? value, String label) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter $label.';
    }
    return null;
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    final entry = MedicationEntry(
      name: _nameController.text.trim(),
      dosage: _dosageController.text.trim(),
      timeString: _formatTime(_selectedTime),
    );

    Navigator.of(context).pop(entry);
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.only(
        bottom: bottomInset,
        left: 16,
        right: 16,
        top: 16,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Add Medication',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 12),
            Form(
              key: _formKey,
              child: Column(
                children: [
                  TextFormField(
                    controller: _nameController,
                    decoration: const InputDecoration(
                      labelText: 'Name',
                    ),
                    validator: (value) =>
                        _validateRequired(value, 'name'),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _dosageController,
                    decoration: const InputDecoration(
                      labelText: 'Dosage',
                    ),
                    validator: (value) =>
                        _validateRequired(value, 'dosage'),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Time: ${_formatTime(_selectedTime)}',
                        ),
                      ),
                      TextButton(
                        onPressed: _pickTime,
                        child: const Text('Change'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _submit,
                      child: const Text('Save medication'),
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
