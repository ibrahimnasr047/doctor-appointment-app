import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/appointment_provider.dart';

class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final appts = context.watch<AppointmentProvider>();

    final total = appts.appointments.where((a) => a.userId == auth.userId).length;
    final upcoming = appts.getUpcoming(auth.userId).length;
    final missed = appts.getMissed(auth.userId).length;
    final completed = appts.getCompleted(auth.userId).length;

    return Scaffold(
      appBar: AppBar(title: const Text('Account')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('User ID: ${auth.userId.isEmpty ? "guest" : auth.userId}'),
            Text('Role: ${auth.role}'),
            const SizedBox(height: 16),
            Text('Total appointments: $total'),
            Text('Upcoming: $upcoming'),
            Text('Missed: $missed'),
            Text('Completed: $completed'),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.logout),
                label: const Text('Logout'),
                onPressed: () async {
                  await context.read<AuthProvider>().logout();
                  if (context.mounted) {
                    Navigator.of(context).pushNamedAndRemoveUntil('/signin', (_) => false);
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
