// lib/providers/auth_provider.dart
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

enum UserRole { patient, doctor }

class AuthProvider with ChangeNotifier {
  String? _phone;
  String? _userId;
  UserRole _role = UserRole.patient;

  // simple local OTP mock
  String? _pendingOtp;
  DateTime? _otpExpiresAt;

  // getters expected by your screens
  String get userId => _userId ??= const Uuid().v4();
  String get role => _role.name;
  String? get phone => _phone;
  bool get isAuthenticated => _phone != null;

  // called by SignIn screen
  void setPhone(String v) {
    _phone = v.trim();
    notifyListeners();
  }

  // called by SignIn screen
  Future<void> sendOtp(BuildContext context) async {
    if (_phone == null || _phone!.isEmpty) {
      throw Exception('Enter phone');
    }
    // generate 6-digit OTP and keep for 5 minutes
    final rnd = Random();
    _pendingOtp = List.generate(6, (_) => rnd.nextInt(10)).join();
    _otpExpiresAt = DateTime.now().add(const Duration(minutes: 5));

    // show code in a snackbar for testing
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Test OTP: $_pendingOtp')),
    );
  }

  // called by OTP screen
  Future<void> confirmOtp(String code) async {
    if (_pendingOtp == null) throw Exception('Request OTP first');
    if (_otpExpiresAt != null && DateTime.now().isAfter(_otpExpiresAt!)) {
      throw Exception('OTP expired');
    }
    if (code.trim() != _pendingOtp) {
      throw Exception('Invalid OTP');
    }
    // mark as logged in
    _pendingOtp = null;
    _otpExpiresAt = null;
    _userId ??= const Uuid().v4();
    notifyListeners();
  }

  void signOut() {
    _phone = null;
    _pendingOtp = null;
    _otpExpiresAt = null;
    notifyListeners();
  }

  bootstrapDemoUser() {}

  Future<void> logout() async {}

  debugForceSignInForTests(String s) {}
}
