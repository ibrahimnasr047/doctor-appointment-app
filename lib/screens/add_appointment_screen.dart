// lib/screens/add_appointment_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/appointment_provider.dart';
import '../providers/auth_provider.dart';

class AddAppointmentScreen extends StatefulWidget {
  const AddAppointmentScreen({super.key});

  @override
  State<AddAppointmentScreen> createState() => _AddAppointmentScreenState();
}

class _AddAppointmentScreenState extends State<AddAppointmentScreen> {
  String? _doctorId;
  DateTime? _date;
  TimeOfDay? _time;

  bool _submitting = false;

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<AppointmentProvider>();
    final doctors = prov.doctors;

    return Scaffold(
      appBar: AppBar(title: const Text('New Appointment')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            const Text('Doctor'),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              value: _doctorId,
              items: doctors
                  .map((d) => DropdownMenuItem(
                        value: d.id,
                        child: Text('${d.name} • ${d.specialty}'),
                      ))
                  .toList(),
              onChanged: (v) => setState(() => _doctorId = v),
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                hintText: 'Select doctor',
              ),
            ),
            const SizedBox(height: 16),
            ListTile(
              title: Text(
                _date == null
                    ? 'Select date'
                    : '${_date!.year}-${_date!.month.toString().padLeft(2, '0')}-${_date!.day.toString().padLeft(2, '0')}',
              ),
              leading: const Icon(Icons.calendar_today),
              onTap: _pickDate,
            ),
            const SizedBox(height: 8),
            ListTile(
              title: Text(
                _time == null
                    ? 'Select time'
                    : '${_time!.hour.toString().padLeft(2, '0')}:${_time!.minute.toString().padLeft(2, '0')}',
              ),
              leading: const Icon(Icons.schedule),
              onTap: _pickTime,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _submitting ? null : _submit,
              icon: const Icon(Icons.check),
              label: _submitting
                  ? const Text('Saving...')
                  : const Text('Create appointment'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
      initialDate: _date ?? now,
    );
    if (picked != null) {
      setState(() => _date = picked);
    }
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _time ?? TimeOfDay.now(),
    );
    if (picked != null) {
      setState(() => _time = picked);
    }
  }

  Future<void> _submit() async {
    if (_doctorId == null || _date == null || _time == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Fill all fields')));
      return;
    }

    final dt = DateTime(
      _date!.year,
      _date!.month,
      _date!.day,
      _time!.hour,
      _time!.minute,
    );

    setState(() => _submitting = true);

    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final prov = context.read<AppointmentProvider>();
    final auth = context.read<AuthProvider>();

    try {
      await prov.addAppointment(
        userId: auth.userId,
        doctorId: _doctorId!,
        start: dt,
      );
      if (!mounted) return;
      messenger.showSnackBar(const SnackBar(content: Text('Appointment created')));
      navigator.pop();
    } catch (e) {
      if (!mounted) return;
      messenger.showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }
}
