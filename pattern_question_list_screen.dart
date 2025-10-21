import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class PatternQuestionListScreen extends StatefulWidget {
  const PatternQuestionListScreen({super.key});

  @override
  State<PatternQuestionListScreen> createState() => _PatternQuestionListScreenState();
}

class _PatternQuestionListScreenState extends State<PatternQuestionListScreen> {
  List<Map<String, dynamic>> _patternQuestions = [];
  bool _isLoading = true;
  String _errorMessage = '';

  @override
  void initState() {
    super.initState();
    _fetchPatternQuestions();
  }

  Future<void> _fetchPatternQuestions() async {
    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    try {
      final response = await http.get(Uri.parse('http://localhost/isdFlutter/get_pattern_questions.php'));

      if (response.statusCode == 200) {
        final jsonResponse = json.decode(response.body);
        if (jsonResponse['status'] == 'success') {
          setState(() {
            _patternQuestions = List<Map<String, dynamic>>.from(jsonResponse['data']);
            _isLoading = false;
          });
        } else {
          setState(() {
            _errorMessage = jsonResponse['message'] ?? 'Failed to load questions';
            _isLoading = false;
          });
        }
      } else {
        setState(() {
          _errorMessage = 'Server error: ${response.statusCode}';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Failed to connect to server: $e';
        _isLoading = false;
      });
    }
  }

  // Define the base URL for your images on the server
  // This should match the path where you save your images in PHP (e.g., "http://localhost/isdFlutter/uploads/")
  final String _imageServerBaseUrl = 'http://localhost/isdFlutter/uploads/'; // <--- IMPORTANT: CONFIGURE THIS URL

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pattern Questions', style: TextStyle(color: Colors.blue)),
        backgroundColor: const Color(0xFF161b22),
        iconTheme: const IconThemeData(color: Color(0xFF58a6ff)),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage.isNotEmpty
          ? Center(child: Text(_errorMessage, style: const TextStyle(color: Colors.red)))
          : _patternQuestions.isEmpty
          ? const Center(child: Text('No pattern questions found.', style: TextStyle(color: Colors.white54)))
          : ListView.builder(
        padding: const EdgeInsets.all(16.0),
        itemCount: _patternQuestions.length,
        itemBuilder: (context, index) {
          final question = _patternQuestions[index];
          // Construct the full URL to the image using the base URL and the filename from DB
          final imageUrl = question['question_image'] != null && question['question_image'].isNotEmpty
              ? '$_imageServerBaseUrl${question['question_image']}'
              : null;

          return Card(
            color: const Color(0xFF1e2a3a),
            margin: const EdgeInsets.symmetric(vertical: 8.0),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (imageUrl != null)
                    Image.network(
                      imageUrl,
                      fit: BoxFit.contain,
                      height: 200,
                      width: double.infinity,
                      errorBuilder: (context, error, stackTrace) =>
                      const Center(child: Text('Error loading image', style: TextStyle(color: Colors.red))),
                      loadingBuilder: (context, child, loadingProgress) {
                        if (loadingProgress == null) return child;
                        return Center(
                          child: CircularProgressIndicator(
                            value: loadingProgress.expectedTotalBytes != null
                                ? loadingProgress.cumulativeBytesLoaded / loadingProgress.expectedTotalBytes!
                                : null,
                          ),
                        );
                      },
                    )
                  else
                    const Text('No image available', style: TextStyle(color: Colors.white54)),
                  const SizedBox(height: 10),
                  Text('Option A: ${question['option_a']}', style: const TextStyle(color: Colors.white)),
                  Text('Option B: ${question['option_b']}', style: const TextStyle(color: Colors.white)),
                  Text('Option C: ${question['option_c']}', style: const TextStyle(color: Colors.white)),
                  Text('Option D: ${question['option_d']}', style: const TextStyle(color: Colors.white)),
                  Text('Correct: ${question['correct_option']}', style: const TextStyle(color: Colors.greenAccent)),
                  Text('IQ Level: ${question['iq_level']}', style: const TextStyle(color: Colors.amber)),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}