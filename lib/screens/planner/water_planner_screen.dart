import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:health_planner/models/water_entry.dart';
import 'package:health_planner/services/firestore_planner_service.dart';

class WaterPlannerScreen extends StatefulWidget {
  const WaterPlannerScreen({super.key});

  @override
  State<WaterPlannerScreen> createState() =>
      _WaterPlannerScreenState();
}

class _WaterPlannerScreenState extends State<WaterPlannerScreen> {
  late DateTime _selectedDate;
  late String _dateId;
  late FirestorePlannerService _plannerService;
  Future<List<WaterEntry>>? _waterFuture;

  @override
  void initState() {
    super.initState();
    _plannerService = FirestorePlannerService();
    _selectedDate = DateTime.now();
    _dateId = _plannerService.dateIdFromDate(_selectedDate);
    _refreshWater();
  }

  void _refreshWater() {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    setState(() {
      _waterFuture =
          _plannerService.getWater(user.uid, _dateId);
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
      _refreshWater();
    }
  }

  Future<void> _addQuickWater(int amountMl) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final entry = WaterEntry(amountMl: amountMl);

    try {
      await _plannerService.addWater(user.uid, _dateId, entry);
      _refreshWater();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to add water: $e')),
      );
    }
  }

  Future<void> _addCustomWater() async {
    final controller = TextEditingController();

    final amount = await showDialog<int>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add custom water amount'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: 'Amount in ml',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(null),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              final text = controller.text.trim();
              final value = int.tryParse(text);
              Navigator.of(context).pop(value);
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );

    if (amount != null && amount > 0) {
      await _addQuickWater(amount);
    }
  }

  Future<void> _deleteWater(String id) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    try {
      await _plannerService.deleteWater(user.uid, _dateId, id);
      _refreshWater();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to delete entry: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Date + quick buttons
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
        Padding(
          padding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: Row(
            children: [
              ElevatedButton(
                onPressed: () => _addQuickWater(250),
                child: const Text('+250 ml'),
              ),
              const SizedBox(width: 8),
              ElevatedButton(
                onPressed: () => _addQuickWater(500),
                child: const Text('+500 ml'),
              ),
              const SizedBox(width: 8),
              OutlinedButton(
                onPressed: _addCustomWater,
                child: const Text('+Custom'),
              ),
            ],
          ),
        ),
        const Divider(height: 1),
        Expanded(
          child: FutureBuilder<List<WaterEntry>>(
            future: _waterFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState ==
                  ConnectionState.waiting) {
                return const Center(
                    child: CircularProgressIndicator());
              }
              if (snapshot.hasError) {
                return Center(
                  child: Text(
                      'Error loading water entries: ${snapshot.error}'),
                );
              }
              final entries = snapshot.data ?? [];

              if (entries.isEmpty) {
                return const Center(
                  child: Text(
                    'No water logged for this day.\nUse the quick buttons to add some.',
                    textAlign: TextAlign.center,
                  ),
                );
              }

              final totalMl = entries.fold<int>(
                  0, (sum, e) => sum + e.amountMl);

              return Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: Text(
                      'Total: ${(totalMl / 1000).toStringAsFixed(1)} L',
                      style: Theme.of(context)
                          .textTheme
                          .titleMedium
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                  ),
                  const Divider(height: 1),
                  Expanded(
                    child: ListView.builder(
                      itemCount: entries.length,
                      itemBuilder: (context, index) {
                        final entry = entries[index];
                        return Dismissible(
                          key: ValueKey(entry.id ?? index),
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
                                  builder: (context) =>
                                      AlertDialog(
                                    title:
                                        const Text('Delete entry'),
                                    content: const Text(
                                        'Delete this water entry?'),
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
                            if (entry.id != null) {
                              _deleteWater(entry.id!);
                            }
                          },
                          child: ListTile(
                            leading: const Icon(Icons.water_drop),
                            title: Text('${entry.amountMl} ml'),
                            subtitle: entry.createdAt != null
                                ? Text(DateFormat.Hm()
                                    .format(entry.createdAt!))
                                : null,
                          ),
                        );
                      },
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}
