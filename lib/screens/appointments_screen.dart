// lib/screens/appointments_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/appointment_provider.dart';
import '../providers/auth_provider.dart';
import 'appointment_details_screen.dart';

class AppointmentsScreen extends StatelessWidget {
  const AppointmentsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final prov = context.watch<AppointmentProvider>();

    final upcoming = prov.getUpcoming(auth.userId);
    final missed = prov.getMissed(auth.userId);
    final completed = prov.getCompleted(auth.userId);

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Appointments'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Upcoming'),
              Tab(text: 'Missed'),
              Tab(text: 'Completed'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _ApptList(items: upcoming),
            _ApptList(items: missed, readOnly: true),
            _ApptList(items: completed, readOnly: true),
          ],
        ),
      ),
    );
  }
}

class _ApptList extends StatelessWidget {
  final List<AppointmentItem> items;
  final bool readOnly;

  const _ApptList({required this.items, this.readOnly = false});

  @override
  Widget build(BuildContext context) {
    final prov = context.read<AppointmentProvider>();

    if (items.isEmpty) return const Center(child: Text('No items'));

    return ListView.separated(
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

        return ListTile(
          leading: CircleAvatar(
            backgroundImage: (d != null && d.imagePath.isNotEmpty)
                ? AssetImage(d.imagePath)
                : const AssetImage('assets/images/placeholder.png'),
          ),
          title: Text(d?.name.isNotEmpty == true ? d!.name : 'Doctor'),
          subtitle: Text('$dateStr • $timeStr'),
          trailing: Text(a.status.name), // enum -> string
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => AppointmentDetailsScreen(appointmentId: a.id),
              ),
            );
          },
        );
      },
    );
  }
}
