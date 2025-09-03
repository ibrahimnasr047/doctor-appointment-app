// lib/screens/doctor_admin_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/appointment_provider.dart';

class DoctorAdminScreen extends StatelessWidget {
  const DoctorAdminScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<AppointmentProvider>();
    final items = prov.appointments;

    return Scaffold(
      appBar: AppBar(title: const Text('Doctor Admin')),
      body: items.isEmpty
          ? const Center(child: Text('No appointments'))
          : ListView.separated(
              padding: const EdgeInsets.all(12),
              itemCount: items.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (context, i) {
                final a = items[i];
                final d = prov.doctorById(a.doctorId);

                final dateStr =
                    '${a.start.year}-${a.start.month.toString().padLeft(2, '0')}-${a.start.day.toString().padLeft(2, '0')}';
                final timeStr =
                    '${a.start.hour.toString().padLeft(2, '0')}:${a.start.minute.toString().padLeft(2, '0')}';

                final isActive = a.status == AppointmentStatus.pending ||
                    a.status == AppointmentStatus.approved;

                return ListTile(
                  leading: CircleAvatar(
                    backgroundImage: (d != null && d.imagePath.isNotEmpty)
                        ? AssetImage(d.imagePath)
                        : const AssetImage('assets/images/placeholder.png'),
                  ),
                  title: Text(d?.name.isNotEmpty == true ? d!.name : 'Doctor'),
                  subtitle:
                      Text('Patient: ${a.userId}\nDate: $dateStr  Time: $timeStr'),
                  isThreeLine: true,
                  trailing: Text(a.status.name),
                  onTap: () => _openActions(context, a, isActive),
                );
              },
            ),
    );
  }

  void _openActions(BuildContext context, AppointmentItem a, bool isActive) {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (sheetCtx) {
        final prov = sheetCtx.read<AppointmentProvider>();
        final navigator = Navigator.of(sheetCtx);
        final messenger = ScaffoldMessenger.of(sheetCtx);

        Future<void> doComplete() async {
          await prov.markCompleted(a.id);
          navigator.pop();
        }

        Future<void> doReschedule() async {
          final newDt = await _pickNewDateTime(sheetCtx, a.start);
          if (newDt == null) return;
          try {
            await prov.reschedule(id: a.id, newStart: newDt);
            navigator.pop();
          } catch (e) {
            messenger.showSnackBar(SnackBar(content: Text('$e')));
          }
        }

        Future<void> doCancel() async {
          await prov.cancel(a.id);
          navigator.pop();
        }

        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  title: Text('Status: ${a.status.name}',
                      style: const TextStyle(fontWeight: FontWeight.w600)),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: doComplete,
                        child: const Text('Mark completed'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: isActive ? doReschedule : null,
                        child: const Text('Reschedule'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: TextButton(
                    onPressed: isActive ? doCancel : null,
                    child: const Text('Cancel appointment'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<DateTime?> _pickNewDateTime(
      BuildContext context, DateTime initial) async {
    final now = DateTime.now();
    final d = await showDatePicker(
      context: context,
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
      initialDate: initial.isAfter(now) ? initial : now,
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
