// lib/screens/otp_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';

class OtpScreen extends StatefulWidget {
  const OtpScreen({super.key});

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  final _formKey = GlobalKey<FormState>();
  final _otpCtl = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _otpCtl.dispose();
    super.dispose();
  }

  String? _validateOtp(String? v) {
    final s = v?.trim() ?? '';
    if (s.length != 6) return 'Enter 6 digits';
    if (!RegExp(r'^\d{6}$').hasMatch(s)) return 'Digits only';
    return null;
  }

  Future<void> _verify() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _busy = true);
    try {
      await context.read<AuthProvider>().confirmOtp(_otpCtl.text);
      if (!mounted) return;
      Navigator.of(context).popUntil((r) => r.isFirst);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final phone = context.watch<AuthProvider>().phone ?? '';
    return Scaffold(
      appBar: AppBar(title: const Text('Verify OTP')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              Text('Code sent to $phone'),
              const SizedBox(height: 12),
              TextFormField(
                controller: _otpCtl,
                maxLength: 6,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: '6-digit code',
                ),
                validator: _validateOtp,
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _busy ? null : _verify,
                  child: Text(_busy ? 'Verifying...' : 'Verify'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
