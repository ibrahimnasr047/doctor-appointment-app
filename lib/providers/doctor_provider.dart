import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:hive/hive.dart';
import 'package:flutter/services.dart' show rootBundle;

import '../models/doctor.dart';

class DoctorProvider extends ChangeNotifier {
  List<Doctor> _doctors = [];

  List<Doctor> get doctors => _doctors;

  DoctorProvider() {
    _loadDoctors();
  }

  Future<void> _loadDoctors() async {
    var box = await Hive.openBox<Doctor>('doctors');
    if (box.isEmpty) {
      // Load seed data
      String data = await rootBundle.loadString('assets/seed/seed_doctors.json');
      Map<String, dynamic> jsonData = json.decode(data);
      List<Doctor> docs = (jsonData['doctors'] as List)
          .map((e) => Doctor.fromJson(e))
          .toList();
      for (var doc in docs) {
        await box.add(doc);
      }
    }
    _doctors = box.values.toList();
    notifyListeners();
  }

  List<Doctor> searchDoctors(String query, {String? specialty}) {
    var lower = query.toLowerCase();
    return _doctors.where((doc) {
      bool matches = doc.name.toLowerCase().contains(lower) ||
          doc.specialty.toLowerCase().contains(lower);
      if (specialty != null && specialty.isNotEmpty) {
        matches &= doc.specialty.toLowerCase() == specialty.toLowerCase();
      }
      return matches;
    }).toList();
  }
}