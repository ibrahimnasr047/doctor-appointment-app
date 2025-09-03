// lib/screens/home_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/appointment_provider.dart';
import '../providers/auth_provider.dart';
import 'doctors_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final apptProv = context.watch<AppointmentProvider>();
    final auth = context.watch<AuthProvider>();

    final authed = auth.isAuthenticated;
    if (!authed) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!context.mounted) return;
        Navigator.of(context).pushNamedAndRemoveUntil('/signin', (route) => false);
      });
      return const Scaffold(body: SizedBox.shrink());
    }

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
          actions: [
            IconButton(
              icon: const Icon(Icons.local_hospital),
              tooltip: 'Doctors',
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const DoctorsScreen()),
                );
              },
            ),
            IconButton(
              onPressed: () => Navigator.of(context).pushNamed('/add'),
              icon: const Icon(Icons.add),
              tooltip: 'New',
            ),
          ],
        ),
        body: TabBarView(
          children: [
            _AppointmentsList(
              items: apptProv.getUpcoming(auth.userId),
              doctorLookup: apptProv.doctorById,
            ),
            _AppointmentsList(
              items: apptProv.getMissed(auth.userId),
              doctorLookup: apptProv.doctorById,
              readOnly: true,
            ),
            _AppointmentsList(
              items: apptProv.getCompleted(auth.userId),
              doctorLookup: apptProv.doctorById,
              readOnly: true,
            ),
          ],
        ),
      ),
    );
  }
}

class _AppointmentsList extends StatelessWidget {
  final List<AppointmentItem> items;
  final Doctor? Function(String) doctorLookup;
  final bool readOnly;

  const _AppointmentsList({
    required this.items,
    required this.doctorLookup,
    this.readOnly = false,
  });

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const Center(child: Text('No items'));
    return ListView.separated(
      padding: const EdgeInsets.all(12),
      itemCount: items.length,
      separatorBuilder: (_, __) => const Divider(height: 1),
      itemBuilder: (context, i) {
        final a = items[i];
        final d = doctorLookup(a.doctorId);
        return ListTile(
          leading: CircleAvatar(
            backgroundImage: d != null && d.imagePath.isNotEmpty
                ? AssetImage(d.imagePath) as ImageProvider
                : const AssetImage('assets/images/placeholder.png'),
          ),
          title: Text(d?.name.isNotEmpty == true ? d!.name : 'Doctor'),
          subtitle: Text(
            '${a.start.year}-${a.start.month.toString().padLeft(2, '0')}-${a.start.day.toString().padLeft(2, '0')} '
            '${a.start.hour.toString().padLeft(2, '0')}:${a.start.minute.toString().padLeft(2, '0')} • ${a.status.name}',
          ),
          trailing: readOnly
              ? null
              : PopupMenuButton<String>(
                  onSelected: (v) async {
                    if (v == 'complete') {
                      await context.read<AppointmentProvider>().markCompleted(a.id);
                    } else if (v == 'reschedule') {
                      if (context.mounted) {
                        Navigator.of(context).pushNamed('/details', arguments: a.id);
                      }
                    } else if (v == 'cancel') {
                      await context.read<AppointmentProvider>().cancel(a.id);
                    }
                  },
                  itemBuilder: (context) => const [
                    PopupMenuItem(value: 'complete', child: Text('Mark completed')),
                    PopupMenuItem(value: 'reschedule', child: Text('Reschedule')),
                    PopupMenuItem(value: 'cancel', child: Text('Cancel')),
                  ],
                ),
          onTap: () {
            Navigator.of(context).pushNamed('/details', arguments: a.id);
          },
        );
      },
    );
  }
}
