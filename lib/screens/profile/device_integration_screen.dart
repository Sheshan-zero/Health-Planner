import 'package:flutter/material.dart';

import 'package:health_planner/models/connected_device.dart';
import 'package:health_planner/services/firestore_user_service.dart';

class DeviceIntegrationScreen extends StatefulWidget {
  final String uid;

  const DeviceIntegrationScreen({
    Key? key,
    required this.uid,
  }) : super(key: key);

  @override
  State<DeviceIntegrationScreen> createState() =>
      _DeviceIntegrationScreenState();
}

class _DeviceIntegrationScreenState
    extends State<DeviceIntegrationScreen> {
  final _userService = FirestoreUserService();
  late Future<List<ConnectedDevice>> _devicesFuture;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  void _reload() {
    _devicesFuture =
        _userService.fetchDevices(widget.uid);
  }

  Future<void> _showAddDeviceSheet() async {
    final nameController = TextEditingController();
    final typeController = TextEditingController();

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(24),
        ),
      ),
      builder: (context) {
        final bottom =
            MediaQuery.of(context).viewInsets.bottom;
        return Padding(
          padding: EdgeInsets.only(
            left: 16,
            right: 16,
            bottom: bottom + 16,
            top: 16,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Add Device',
                style: Theme.of(context)
                    .textTheme
                    .titleMedium,
              ),
              const SizedBox(height: 12),
              TextField(
                controller: nameController,
                decoration:
                    const InputDecoration(
                  labelText: 'Device name',
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: typeController,
                decoration:
                    const InputDecoration(
                  labelText: 'Device type (e.g. Watch)',
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () async {
                    final name =
                        nameController.text.trim();
                    final type =
                        typeController.text.trim();
                    if (name.isEmpty ||
                        type.isEmpty) {
                      ScaffoldMessenger.of(context)
                          .showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Please enter name and type',
                          ),
                        ),
                      );
                      return;
                    }

                    final device = ConnectedDevice(
                      id: '',
                      name: name,
                      type: type,
                      createdAt: null,
                    );
                    await _userService.addDevice(
                      widget.uid,
                      device,
                    );

                    if (!mounted) return;
                    Navigator.pop(context);
                  },
                  child: const Text('Connect'),
                ),
              ),
            ],
          ),
        );
      },
    );

    setState(() {
      _reload();
    });
  }

  Future<void> _removeDevice(String deviceId) async {
    await _userService.removeDevice(
      widget.uid,
      deviceId,
    );
    setState(() {
      _reload();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title:
            const Text('Connected Devices'),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddDeviceSheet,
        child: const Icon(Icons.add),
      ),
      body: FutureBuilder<List<ConnectedDevice>>(
        future: _devicesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState ==
              ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Text(
                'Error loading devices:\n${snapshot.error}',
                textAlign: TextAlign.center,
              ),
            );
          }

          final devices = snapshot.data ?? [];

          if (devices.isEmpty) {
            return const Center(
              child: Text(
                'No devices connected yet.\nTap the + button to add one.',
                textAlign: TextAlign.center,
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: devices.length,
            itemBuilder: (context, index) {
              final device = devices[index];
              return Card(
                shape: RoundedRectangleBorder(
                  borderRadius:
                      BorderRadius.circular(16),
                ),
                child: ListTile(
                  title: Text(device.name),
                  subtitle: Text(device.type),
                  trailing: IconButton(
                    icon: const Icon(
                      Icons.delete_outline,
                      color: Colors.redAccent,
                    ),
                    onPressed: () async {
                      await _removeDevice(device.id);
                    },
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
