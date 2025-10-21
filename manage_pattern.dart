import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'add_pattern_questions.dart';

class ManagePattern extends StatefulWidget {
  const ManagePattern({super.key});

  @override
  State<ManagePattern> createState() => _ManagePatternState();
}

class _ManagePatternState extends State<ManagePattern> {
  List<Map<String, dynamic>> _questions = [];

  @override
  void initState() {
    super.initState();
    _fetchQuestions();
  }

  Future<void> _fetchQuestions() async {
    final response = await http.get(Uri.parse('http://localhost/isdFlutter/fetch_pattern_questions.php'));

    if (response.statusCode == 200) {
      if (response.body.isNotEmpty) {
        try {
          setState(() {
            _questions = List<Map<String, dynamic>>.from(json.decode(response.body));
          });
        } catch (e) {
          print('JSON decode error: $e');
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Failed to decode pattern questions')),
          );
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No pattern questions found')),
        );
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('HTTP error: ${response.statusCode}')),
      );
    }
  }

  Future<void> _deleteQuestion(String id) async {
    final response = await http.delete(
      Uri.parse('http://localhost/isdFlutter/delete_pattern_questions.php?id=$id'),
    );

    if (response.statusCode == 200) {
      try {
        final data = json.decode(response.body);
        if (data['status'] == 'success') {
          _fetchQuestions();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(data['message'])),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(data['message'] ?? 'Delete failed')),
          );
        }
      } catch (e) {
        print('Delete decode error: $e');
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Delete error')),
        );
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Delete failed: ${response.statusCode}')),
      );
    }
  }

  void _showFullImage(String assetPath) {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: EdgeInsets.zero,
        child: Stack(
          children: [
            GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(
                width: double.infinity,
                height: double.infinity,
                color: Colors.black.withOpacity(0.9),
                alignment: Alignment.center,
                child: Image.asset(
                  assetPath,
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) =>
                  const Text('Image load error', style: TextStyle(color: Colors.redAccent)),
                ),
              ),
            ),
            Positioned(
              top: 30,
              right: 30,
              child: GestureDetector(
                onTap: () => Navigator.pop(context),
                child: const CircleAvatar(
                  backgroundColor: Colors.red,
                  child: Icon(Icons.close, color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Manage Pattern Questions', style: TextStyle(color: Color(0xFF58a6ff))),
        backgroundColor: const Color(0xFF161b22),
        iconTheme: const IconThemeData(color: Color(0xFF58a6ff)),
        automaticallyImplyLeading: false,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            ElevatedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const AddEditPatternQuestionScreen()),
                ).then((value) {
                  if (value == true) _fetchQuestions();
                });
              },
              icon: const Icon(Icons.add),
              label: const Text('Add New Question'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF238636),
                foregroundColor: Colors.white,
              ),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: _questions.isEmpty
                  ? const Center(child: CircularProgressIndicator(color: Colors.white))
                  : ListView.builder(
                itemCount: _questions.length,
                itemBuilder: (context, index) {
                  final q = _questions[index];
                  final assetPath = 'assets/pattern_questions/${q['question_image']}';
                  return Card(
                    color: const Color(0xFF1c1c1c),
                    margin: const EdgeInsets.symmetric(vertical: 10),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('ID: ${q['id']}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 5),
                          if (q['question_image'] != null && q['question_image'].isNotEmpty)
                            GestureDetector(
                              onTap: () => _showFullImage(assetPath),
                              child: Image.asset(
                                assetPath,
                                height: 100,
                                width: 100,
                                fit: BoxFit.contain,
                                errorBuilder: (context, error, stackTrace) =>
                                const Text('Image load error', style: TextStyle(color: Colors.redAccent)),
                              ),
                            ),
                          const SizedBox(height: 8),
                          Text('A: ${q['option_a']}', style: const TextStyle(color: Colors.white70)),
                          Text('B: ${q['option_b']}', style: const TextStyle(color: Colors.white70)),
                          Text('C: ${q['option_c']}', style: const TextStyle(color: Colors.white70)),
                          Text('D: ${q['option_d']}', style: const TextStyle(color: Colors.white70)),
                          Text('Correct Answer: ${q['correct_option']}', style: const TextStyle(color: Colors.greenAccent)),
                          Text('IQ Level: ${q['iq_level']}', style: const TextStyle(color: Colors.cyanAccent)),
                          const SizedBox(height: 10),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.delete, color: Colors.redAccent),
                                onPressed: () {
                                  showDialog(
                                    context: context,
                                    builder: (context) => AlertDialog(
                                      backgroundColor: Colors.grey[900],
                                      title: const Text('Delete Question', style: TextStyle(color: Colors.white)),
                                      content: const Text('Are you sure you want to delete this question?',
                                          style: TextStyle(color: Colors.white70)),
                                      actions: [
                                        TextButton(
                                          onPressed: () => Navigator.pop(context),
                                          child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
                                        ),
                                        TextButton(
                                          onPressed: () {
                                            Navigator.pop(context);
                                            _deleteQuestion(q['id'].toString());
                                          },
                                          child: const Text('Delete', style: TextStyle(color: Colors.redAccent)),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                            ],
                          )
                        ],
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
}
