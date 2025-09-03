// lib/screens/doctors_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/appointment_provider.dart';

class DoctorsScreen extends StatefulWidget {
  const DoctorsScreen({super.key});

  @override
  State<DoctorsScreen> createState() => _DoctorsScreenState();
}

class _DoctorsScreenState extends State<DoctorsScreen> {
  String _query = '';
  String? _specialty;
  int? _weekday; // 1..7

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<AppointmentProvider>();
    final list = prov.filterDoctors(
      query: _query,
      specialty: _specialty,
      weekday: _weekday,
    );

    final specialties = {
      for (final d in prov.doctors) d.specialty,
    }.toList()
      ..sort();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Doctors'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
            child: TextField(
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Search doctor or specialty',
                border: OutlineInputBorder(),
              ),
              onChanged: (v) => setState(() => _query = v),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
            child: Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    isExpanded: true,
                    value: _specialty,
                    items: [
                      const DropdownMenuItem(value: null, child: Text('All specialties')),
                      ...specialties.map(
                        (s) => DropdownMenuItem(value: s, child: Text(s)),
                      ),
                    ],
                    onChanged: (v) => setState(() => _specialty = v),
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                      labelText: 'Specialty',
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: DropdownButtonFormField<int>(
                    value: _weekday,
                    items: const [
                      DropdownMenuItem(value: null, child: Text('Any day')),
                      DropdownMenuItem(value: 1, child: Text('Mon')),
                      DropdownMenuItem(value: 2, child: Text('Tue')),
                      DropdownMenuItem(value: 3, child: Text('Wed')),
                      DropdownMenuItem(value: 4, child: Text('Thu')),
                      DropdownMenuItem(value: 5, child: Text('Fri')),
                      DropdownMenuItem(value: 6, child: Text('Sat')),
                      DropdownMenuItem(value: 7, child: Text('Sun')),
                    ],
                    onChanged: (v) => setState(() => _weekday = v),
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                      labelText: 'Availability',
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: list.isEmpty
                ? const Center(child: Text('No doctors match your filters'))
                : ListView.separated(
                    itemCount: list.length,
                    separatorBuilder: (_, __) => const Divider(height: 1),
                    itemBuilder: (context, i) {
                      final d = list[i];
                      return ListTile(
                        leading: CircleAvatar(
                          backgroundImage: (d.imagePath.isNotEmpty)
                              ? AssetImage(d.imagePath)
                              : const AssetImage('assets/images/placeholder.png'),
                        ),
                        title: Text(d.name),
                        subtitle: Text(d.specialty),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
