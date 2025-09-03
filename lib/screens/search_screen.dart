import 'package:flutter/material.dart';
import '../models/doctor.dart';
import 'doctor_profile_screen.dart'; // <- Ensure this is correct

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _controller = TextEditingController();
  final List<Doctor> _searchResults = [];

  void _search(String query) {
    // search logic here
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Search Doctors')),
      body: Column(
        children: [
          TextField(
            controller: _controller,
            decoration: const InputDecoration(
              hintText: 'Search by name or specialty',
            ),
            onChanged: _search,
          ),
          Expanded(
            child: ListView.builder(
              itemCount: _searchResults.length,
              itemBuilder: (context, index) {
                final doctor = _searchResults[index];
                return ListTile(
                  title: Text(doctor.name),
                  subtitle: Text(doctor.specialty),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => DoctorProfileScreen(doctor: doctor), // <-- FIXED
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}