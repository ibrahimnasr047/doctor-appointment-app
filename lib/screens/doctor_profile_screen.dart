import 'package:flutter/material.dart';
import '../models/doctor.dart'; // Adjust the path if needed

class DoctorProfileScreen extends StatelessWidget {
  final Doctor doctor;
  const DoctorProfileScreen({super.key, required this.doctor});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(doctor.name)),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Name: ${doctor.name}",
              style: Theme.of(context).textTheme.titleLarge, // <--- FIXED
            ),
            const SizedBox(height: 8),
            Text(
              "Specialty: ${doctor.specialty}",
              style: Theme.of(context).textTheme.titleMedium, // <--- FIXED
            ),
            // Add more fields if needed
          ],
        ),
      ),
    );
  }
}