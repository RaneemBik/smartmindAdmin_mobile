import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class TrainingResultsScreen extends StatefulWidget {
  const TrainingResultsScreen({super.key});

  @override
  State<TrainingResultsScreen> createState() => _TrainingResultsScreenState();
}

class _TrainingResultsScreenState extends State<TrainingResultsScreen> {
  List<dynamic> trainingResults = [];
  List<dynamic> filteredResults = [];
  bool _isLoading = true;
  String? _errorMessage;
  String _searchQuery = '';

  final String _fetchTrainingResultsUrl = 'http://localhost/isdFlutter/fetch_training_results.php';

  @override
  void initState() {
    super.initState();
    _fetchTrainingResults();
  }

  Future<void> _fetchTrainingResults() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final response = await http.get(Uri.parse(_fetchTrainingResultsUrl));
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        setState(() {
          trainingResults = data;
          filteredResults = data;
          _isLoading = false;
        });
      } else {
        setState(() {
          _errorMessage = 'Failed to load training results. Status code: ${response.statusCode}';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Error fetching training results: $e';
        _isLoading = false;
      });
    }
  }

  void _filterResults(String query) {
    query = query.toLowerCase();
    setState(() {
      _searchQuery = query;
      filteredResults = trainingResults.where((result) {
        final email = (result['email'] ?? '').toLowerCase();
        final name = (result['name'] ?? '').toLowerCase(); // remove if not in your DB
        final int mathScore = int.tryParse(result['math_score'].toString()) ?? 0;
        final int patternScore = int.tryParse(result['pattern_score'].toString()) ?? 0;
        final int deductionScore = int.tryParse(result['deduction_score'].toString()) ?? 0;
        final bool finished = (mathScore >= 7 && patternScore >= 3 && deductionScore >= 3);
        final String status = finished ? 'finished' : 'in progress';

        return email.contains(query) ||
            name.contains(query) ||  // remove this line if name not returned from backend
            status.contains(query);
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Training Results', style: TextStyle(color: Color(0xFF007BFF))),
        backgroundColor: const Color(0xFF1c1c1c),
        iconTheme: const IconThemeData(color: Color(0xFF007BFF)),
      ),
      body: Container(
        color: Colors.white, // Changed background color to white
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              decoration: InputDecoration(
                hintText: 'Search by name, email, or status',
                hintStyle: const TextStyle(color: Colors.black54), // Adjusted hint text color
                filled: true,
                fillColor: Colors.grey[200], // Light grey fill for contrast
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Colors.grey), // Adjusted border color
                ),
                prefixIcon: const Icon(Icons.search, color: Colors.black54), // Adjusted icon color
              ),
              style: const TextStyle(color: Colors.black), // Adjusted text color
              onChanged: _filterResults,
            ),
            const SizedBox(height: 16),
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator(color: Color(0xFF007BFF)))
                  : _errorMessage != null
                  ? Center(child: Text(_errorMessage!, style: const TextStyle(color: Colors.red)))
                  : filteredResults.isEmpty
                  ? const Center(child: Text('No training results found.', style: TextStyle(color: Colors.grey)))
                  : ListView.builder(
                itemCount: filteredResults.length,
                itemBuilder: (context, index) {
                  final result = filteredResults[index];

                  final int iqLevel = result['iq_level'] is String
                      ? int.tryParse(result['iq_level'] ?? '1') ?? 1
                      : result['iq_level'] ?? 1;
                  final int mathScore = result['math_score'] is String
                      ? int.tryParse(result['math_score'] ?? '0') ?? 0
                      : result['math_score'] ?? 0;
                  final int patternScore = result['pattern_score'] is String
                      ? int.tryParse(result['pattern_score'] ?? '0') ?? 0
                      : result['pattern_score'] ?? 0;
                  final int deductionScore = result['deduction_score'] is String
                      ? int.tryParse(result['deduction_score'] ?? '0') ?? 0
                      : result['deduction_score'] ?? 0;

                  final bool finished = (mathScore >= 7 && patternScore >= 3 && deductionScore >= 3);
                  final String status = finished ? '✅ Finished' : '⏳ In Progress';
                  final Color statusColor = finished ? Colors.green : Colors.orange; // Changed progress color for better visibility

                  return Card(
                    color: Colors.grey[100], // Light grey card for better visibility on white
                    elevation: 4,
                    margin: const EdgeInsets.symmetric(vertical: 8.0),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    child: IntrinsicHeight(
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              result['email'] ?? 'No Email',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.black, // Adjusted text color
                              ),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                _buildInfoText("IQ Level", 'Level $iqLevel', textColor: Colors.black87), // Adjusted text color
                                _buildInfoText("Math", '$mathScore', textColor: Colors.black87), // Adjusted text color
                                _buildInfoText("Pattern", '$patternScore', textColor: Colors.black87), // Adjusted text color
                                _buildInfoText("Deduction", '$deductionScore', textColor: Colors.black87), // Adjusted text color
                              ],
                            ),
                            const SizedBox(height: 12),
                            Text(
                              status,
                              style: TextStyle(
                                color: statusColor,
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoText(String label, String value, {Color textColor = Colors.white60}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Colors.black54, fontSize: 12)), // Adjusted label color
        Text(value,
            style: TextStyle(
              color: textColor,
              fontWeight: FontWeight.bold,
              fontSize: 14,
            )),
      ],
    );
  }
}