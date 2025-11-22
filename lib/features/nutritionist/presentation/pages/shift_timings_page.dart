import 'package:flutter/material.dart';
import '../../../../core/services/api_service.dart';
import 'dart:convert';

class ShiftTimingsPage extends StatefulWidget {
  const ShiftTimingsPage({Key? key}) : super(key: key);

  @override
  State<ShiftTimingsPage> createState() => _ShiftTimingsPageState();
}

class _ShiftTimingsPageState extends State<ShiftTimingsPage> {
  final ApiService _apiService = ApiService();
  Map<String, dynamic>? _shiftTimings;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadShiftTimings();
  }

  Future<void> _loadShiftTimings() async {
    try {
      final response = await _apiService.get('/nutritionist/shift_timings');
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          _shiftTimings = data;
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Shift Timings')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadShiftTimings,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  if (_shiftTimings != null)
                    Card(
                      child: ListTile(
                        title: const Text('Shift Start'),
                        trailing: Text(_shiftTimings!['start_time'] ?? 'N/A'),
                      ),
                    ),
                  if (_shiftTimings != null)
                    Card(
                      child: ListTile(
                        title: const Text('Shift End'),
                        trailing: Text(_shiftTimings!['end_time'] ?? 'N/A'),
                      ),
                    ),
                ],
              ),
            ),
    );
  }
}

