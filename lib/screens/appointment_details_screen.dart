import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/appointment_provider.dart';

class AppointmentDetailsScreen extends StatelessWidget {
  final String appointmentId;
  const AppointmentDetailsScreen({super.key, required this.appointmentId});

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<AppointmentProvider>();
    final a = prov.appointments.firstWhere((x) => x.id == appointmentId);
    final d = prov.doctorById(a.doctorId);

    return Scaffold(
      appBar: AppBar(title: const Text('Appointment Details')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: CircleAvatar(
                backgroundImage: d != null && d.imagePath.isNotEmpty
                    ? AssetImage(d.imagePath)
                    : const AssetImage('assets/images/placeholder.png'),
              ),
              title: Text(d?.name.isNotEmpty == true ? d!.name : 'Doctor'),
              subtitle: Text(
                '${a.start.year}-${a.start.month.toString().padLeft(2, '0')}-${a.start.day.toString().padLeft(2, '0')} '
                '${a.start.hour.toString().padLeft(2, '0')}:${a.start.minute.toString().padLeft(2, '0')} • ${a.status.name}',
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () async {
                      await context.read<AppointmentProvider>().markCompleted(a.id);
                      if (context.mounted) Navigator.of(context).pop();
                    },
                    child: const Text('Mark completed'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton(
                    onPressed: () async {
                      final newDt = await _pickNewDateTime(context, a.start);
                      if (newDt == null) return;
                      try {
                        await context.read<AppointmentProvider>().reschedule(id: a.id, newStart: newDt);
                        if (context.mounted) Navigator.of(context).pop();
                      } catch (e) {
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
                      }
                    },
                    child: const Text('Reschedule'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: TextButton(
                onPressed: () async {
                  await context.read<AppointmentProvider>().cancel(a.id);
                  if (context.mounted) Navigator.of(context).pop();
                },
                child: const Text('Cancel appointment'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<DateTime?> _pickNewDateTime(BuildContext context, DateTime initial) async {
    final d = await showDatePicker(
      context: context,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      initialDate: initial.isAfter(DateTime.now()) ? initial : DateTime.now(),
    );
    if (d == null) return null;
    final t = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: initial.hour, minute: initial.minute),
    );
    if (t == null) return null;
    return DateTime(d.year, d.month, d.day, t.hour, t.minute);
  }
}
