import 'package:flutter/material.dart';

class SelectDateTimeScreen extends StatefulWidget {
  final Function(DateTime) onDateTimeSelected;

  const SelectDateTimeScreen({
    super.key,
    required this.onDateTimeSelected,
  });

  @override
  State<SelectDateTimeScreen> createState() => _SelectDateTimeScreenState();
}

class _SelectDateTimeScreenState extends State<SelectDateTimeScreen> {
  DateTime? _selectedDateTime;

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (!mounted) return; // fix for use_build_context_synchronously
    if (picked != null) {
      setState(() {
        _selectedDateTime = picked;
      });
    }
  }

  Future<void> _selectTime(BuildContext context) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (!mounted) return; // fix for use_build_context_synchronously
    if (picked != null && _selectedDateTime != null) {
      final dt = DateTime(
        _selectedDateTime!.year,
        _selectedDateTime!.month,
        _selectedDateTime!.day,
        picked.hour,
        picked.minute,
      );
      widget.onDateTimeSelected(dt);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Select Date & Time')),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          ElevatedButton(
            onPressed: () => _selectDate(context),
            child: const Text('Select Date'),
          ),
          ElevatedButton(
            onPressed: () => _selectTime(context),
            child: const Text('Select Time'),
          ),
          if (_selectedDateTime != null)
            Text('Selected: $_selectedDateTime'),
        ],
      ),
    );
  }
}