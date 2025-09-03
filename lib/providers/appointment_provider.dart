// lib/providers/appointment_provider.dart
import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

import '../services/notifications.dart';

enum AppointmentStatus { pending, approved, completed, cancelled }

class Doctor {
  final String id;
  final String name;
  final String specialty;
  final String imagePath;
  /// Monday=1 ... Sunday=7 (DateTime.weekday)
  final Set<int> availableWeekdays;

  Doctor({
    required this.id,
    required this.name,
    required this.specialty,
    required this.imagePath,
    required this.availableWeekdays,
  });
}

class AppointmentItem {
  final String id;
  final String userId;
  final String doctorId;
  DateTime start;
  final DateTime createdAt;
  AppointmentStatus status;

  AppointmentItem({
    required this.id,
    required this.userId,
    required this.doctorId,
    required this.start,
    required this.createdAt,
    required this.status,
  });
}

class AppointmentProvider extends ChangeNotifier {
  final _uuid = const Uuid();

  final List<Doctor> _doctors = [];
  final List<AppointmentItem> _items = [];

  // ---- Public getters -------------------------------------------------------
  List<Doctor> get doctors => List.unmodifiable(_doctors);
  List<AppointmentItem> get appointments => List.unmodifiable(_items);

  Doctor? doctorById(String id) {
    for (final d in _doctors) {
      if (d.id == id) return d;
    }
    return null;
  }

  // ---- Doctors API ----------------------------------------------------------
  /// Add a doctor using named fields (works nicely with tests & UIs).
  void addDoctor({
    required String id,
    required String name,
    required String specialty,
    required String imagePath,
    required Set<int> availableWeekdays,
  }) {
    final d = Doctor(
      id: id,
      name: name,
      specialty: specialty,
      imagePath: imagePath,
      availableWeekdays: availableWeekdays,
    );
    _doctors.removeWhere((x) => x.id == id);
    _doctors.add(d);
    notifyListeners();
  }

  /// Optional seeding for demo.
  void bootstrapDoctors() {
    if (_doctors.isNotEmpty) return;
    addDoctor(
      id: 'd1',
      name: 'Dr. Ahmed',
      specialty: 'Cardiologist',
      imagePath: 'assets/images/doctor_ahmed.png',
      availableWeekdays: {1, 2, 3, 4, 5},
    );
    addDoctor(
      id: 'd2',
      name: 'Dr. Omar',
      specialty: 'Dermatologist',
      imagePath: 'assets/images/doctor_omar.png',
      availableWeekdays: {2, 3, 4, 5, 6},
    );
    addDoctor(
      id: 'd3',
      name: 'Dr. Sara',
      specialty: 'Pediatrician',
      imagePath: 'assets/images/doctor_sara.png',
      availableWeekdays: {1, 3, 5},
    );
  }

  /// Filter helpers for Doctors screen.
  List<Doctor> filterDoctors({
    String query = '',
    String? specialty,
    int? weekday, // 1..7
  }) {
    final q = query.trim().toLowerCase();
    return _doctors.where((d) {
      var ok = true;
      if (q.isNotEmpty) {
        ok = d.name.toLowerCase().contains(q) ||
            d.specialty.toLowerCase().contains(q);
      }
      if (ok && specialty != null && specialty.isNotEmpty) {
        ok = d.specialty.toLowerCase() == specialty.toLowerCase();
      }
      if (ok && weekday != null) {
        ok = d.availableWeekdays.contains(weekday);
      }
      return ok;
    }).toList();
  }

  // ---- Appointments API -----------------------------------------------------
  String _fmt(DateTime dt) {
    String two(int n) => n.toString().padLeft(2, '0');
    return '${dt.year}-${two(dt.month)}-${two(dt.day)} ${two(dt.hour)}:${two(dt.minute)}';
  }

  /// Create appointment; returns the created item.
  Future<AppointmentItem> addAppointment({
    required String userId,
    required String doctorId,
    required DateTime start,
    int durationMinutes = 30, // kept for signature compatibility
  }) async {
    final now = DateTime.now();
    if (!start.isAfter(now)) {
      throw StateError('Cannot book past date/time.');
    }

    // No double-booking: same doctor, same start, active statuses.
    final conflict = _items.any((a) =>
        a.doctorId == doctorId &&
        (a.status == AppointmentStatus.pending ||
            a.status == AppointmentStatus.approved) &&
        a.start == start);
    if (conflict) {
      throw StateError('Doctor already has an appointment at that time.');
    }

    final item = AppointmentItem(
      id: _uuid.v4(),
      userId: userId,
      doctorId: doctorId,
      start: start,
      createdAt: DateTime.now(),
      status: AppointmentStatus.pending,
    );

    _items.add(item);
    notifyListeners();

    // Schedule local notification (safe if NotificationsService is in test mode)
    final docName = doctorById(doctorId)?.name ?? 'your doctor';
    await NotificationsService.scheduleAppointmentNotification(
      appointmentId: item.id,
      title: 'Appointment with $docName',
      body: 'Starts at ${_fmt(start)}',
      scheduledAt: start,
    );

    return item;
  }

  Future<void> reschedule({
    required String id,
    required DateTime newStart,
  }) async {
    final idx = _items.indexWhere((a) => a.id == id);
    if (idx < 0) throw StateError('Appointment not found.');

    final now = DateTime.now();
    if (!newStart.isAfter(now)) {
      throw StateError('New time must be in the future.');
    }

    final appt = _items[idx];
    if (appt.status == AppointmentStatus.completed ||
        appt.status == AppointmentStatus.cancelled) {
      throw StateError('Cannot reschedule a completed/cancelled appointment.');
    }

    final conflict = _items.any((a) =>
        a.id != id &&
        a.doctorId == appt.doctorId &&
        (a.status == AppointmentStatus.pending ||
            a.status == AppointmentStatus.approved) &&
        a.start == newStart);
    if (conflict) {
      throw StateError('Doctor already has an appointment at that time.');
    }

    appt.start = newStart;
    notifyListeners();

    // Update notification
    await NotificationsService.cancelAppointmentNotification(appt.id);
    final docName = doctorById(appt.doctorId)?.name ?? 'your doctor';
    await NotificationsService.scheduleAppointmentNotification(
      appointmentId: appt.id,
      title: 'Appointment with $docName',
      body: 'Starts at ${_fmt(newStart)}',
      scheduledAt: newStart,
    );
  }

  Future<void> cancel(String id) async {
    final idx = _items.indexWhere((a) => a.id == id);
    if (idx < 0) return;
    _items[idx].status = AppointmentStatus.cancelled;
    notifyListeners();
    await NotificationsService.cancelAppointmentNotification(id);
  }

  Future<void> markCompleted(String id) async {
    final idx = _items.indexWhere((a) => a.id == id);
    if (idx < 0) return;
    _items[idx].status = AppointmentStatus.completed;
    notifyListeners();
    await NotificationsService.cancelAppointmentNotification(id);
  }

  // ---- Tabs helpers ---------------------------------------------------------
  List<AppointmentItem> getUpcoming(String userId) {
    final now = DateTime.now();
    final list = _items.where((a) {
      final active = a.status == AppointmentStatus.pending ||
          a.status == AppointmentStatus.approved;
      return a.userId == userId && active && a.start.isAfter(now);
    }).toList();
    list.sort((a, b) => a.start.compareTo(b.start));
    return list;
  }

  List<AppointmentItem> getMissed(String userId) {
    final now = DateTime.now();
    final list = _items.where((a) {
      final active = a.status == AppointmentStatus.pending ||
          a.status == AppointmentStatus.approved;
      return a.userId == userId && active && a.start.isBefore(now);
    }).toList();
    list.sort((a, b) => a.start.compareTo(b.start));
    return list;
  }

  List<AppointmentItem> getCompleted(String userId) {
    final list = _items.where((a) {
      return a.userId == userId && a.status == AppointmentStatus.completed;
    }).toList();
    list.sort((a, b) => b.start.compareTo(a.start));
    return list;
  }
}
