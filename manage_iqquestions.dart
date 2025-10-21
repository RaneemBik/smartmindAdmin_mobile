import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import 'add_iqquestions.dart';
import 'edit_iqquestions.dart';

class ManageIQQuestionsScreen extends StatefulWidget {
  const ManageIQQuestionsScreen({super.key});

  @override
  State<ManageIQQuestionsScreen> createState() => _ManageIQIQQuestionsScreenState();
}

class _ManageIQIQQuestionsScreenState extends State<ManageIQQuestionsScreen> {
  List<dynamic> questions = [];
  List<dynamic> _filteredQuestions = [];
  bool _isLoading = true;
  String? _errorMessage;

  final TextEditingController _searchController = TextEditingController();
  String? _selectedIqLevel;

  // IMPORTANT: Replace 'localhost' with your computer's actual IP address if testing on a physical device or emulator.
  final String _fetchQuestionsUrl = 'http://localhost/isdFlutter/fetch_iqquestions.php';
  final String _deleteQuestionUrl = 'http://localhost/isdFlutter/delete_iqquestions.php';

  @override
  void initState() {
    super.initState();
    _fetchQuestions();
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _fetchQuestions() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final response = await http.get(Uri.parse(_fetchQuestionsUrl));
      if (response.statusCode == 200) {
        final dynamic responseData = jsonDecode(response.body);
        if (responseData is List<dynamic>) {
          setState(() {
            questions = responseData;
            _filterQuestions();
            _isLoading = false;
          });
        } else if (responseData is Map<String, dynamic> && responseData['error'] != null) {
          setState(() {
            _errorMessage = responseData['error'];
            _isLoading = false;
          });
        } else {
          setState(() {
            _errorMessage = 'Unexpected response format: ${response.body}';
            _isLoading = false;
          });
        }
      } else {
        setState(() {
          _errorMessage = 'Failed to load IQ questions. Status code: ${response.statusCode}';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Error: $e';
        _isLoading = false;
      });
    }
  }

  void _onSearchChanged() {
    _filterQuestions();
  }

  void _filterQuestions() {
    setState(() {
      _filteredQuestions = questions.where((question) {
        final String searchTerm = _searchController.text.toLowerCase();
        final String questionText = question['question']?.toLowerCase() ?? '';
        final String iqLevel = question['level']?.toLowerCase() ?? '';
        final String correctAnswer = question['correct_answer']?.toLowerCase() ?? '';
        final String optionA = question['option_a']?.toLowerCase() ?? '';
        final String optionB = question['option_b']?.toLowerCase() ?? '';
        final String optionC = question['option_c']?.toLowerCase() ?? '';
        final String optionD = question['option_d']?.toLowerCase() ?? '';


        bool matchesSearch = true;
        if (searchTerm.isNotEmpty) {
          matchesSearch = questionText.contains(searchTerm) ||
              iqLevel.contains(searchTerm) ||
              correctAnswer.contains(searchTerm) ||
              optionA.contains(searchTerm) ||
              optionB.contains(searchTerm) ||
              optionC.contains(searchTerm) ||
              optionD.contains(searchTerm);
        }

        bool matchesIqLevel = true;
        if (_selectedIqLevel != null && _selectedIqLevel != 'All Levels') {
          matchesIqLevel = question['level'] == _selectedIqLevel;
        }

        return matchesSearch && matchesIqLevel;
      }).toList();
    });
  }

  Future<void> _deleteQuestion(String questionText) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Confirm Delete'),
          content: const Text('Are you sure you want to delete this question?'),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Delete', style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );

    if (confirmed == true) {
      print('Attempting to delete question with text: $questionText');
      try {
        final response = await http.post(
          Uri.parse(_deleteQuestionUrl),
          body: {'question': questionText},
        );
        print('Delete Response Status Code: ${response.statusCode}');
        print('Delete Response Body: ${response.body}');

        if (response.statusCode == 200) {
          final dynamic responseData = jsonDecode(response.body);
          if (responseData['status'] == 'success') {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Question deleted successfully')),
            );
            _fetchQuestions();
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Failed to delete: ${responseData['message'] ?? 'Unknown error'}')),
            );
          }
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Failed to delete. Status code: ${response.statusCode}')),
          );
        }
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error deleting: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text('Manage IQ Questions', style: TextStyle(color: Color(0xFF007BFF))),
        backgroundColor: const Color(0xFF1c1c1c),
        iconTheme: const IconThemeData(color: Color(0xFF007BFF)),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage != null
          ? Center(child: Text(_errorMessage!))
          : SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const AddQuestionScreen()),
                ).then((value) {
                  if (value == true) {
                    _fetchQuestions();
                  }
                });
              },
              icon: const Icon(Icons.add),
              label: const Text('Add New Question'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF28a745),
                foregroundColor: Colors.white,
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _searchController,
              decoration: InputDecoration(
                labelText: 'Search by question or IQ level',
                labelStyle: const TextStyle(color: Colors.black),
                hintStyle: const TextStyle(color: Colors.black),
                prefixIcon: const Icon(Icons.search, color: Colors.black),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8.0),
                  borderSide: const BorderSide(color: Color(0xFF007BFF)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8.0),
                  borderSide: const BorderSide(color: Color(0xFF007BFF)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8.0),
                  borderSide: const BorderSide(color: Color(0xFF007BFF), width: 2.0),
                ),
              ),
              style: const TextStyle(color: Colors.black),
            ),
            const SizedBox(height: 10),
            // --- DROPDOWN BUTTON MODIFICATION START ---
            DropdownButtonFormField<String>(
              value: _selectedIqLevel,
              decoration: InputDecoration(
                labelText: 'Filter by IQ Level',
                labelStyle: const TextStyle(color: Colors.black),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8.0),
                  borderSide: const BorderSide(color: Color(0xFF007BFF)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8.0),
                  borderSide: const BorderSide(color: Color(0xFF007BFF)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8.0),
                  borderSide: const BorderSide(color: Color(0xFF007BFF), width: 2.0),
                ),
              ),
              dropdownColor: const Color(0xFF212529),
              // The 'style' property here affects the default text style for the selected item,
              // but selectedItemBuilder provides more direct control.
              // style: const TextStyle(color: Colors.black), // This might be overridden

              // Use selectedItemBuilder to explicitly control the rendering of the selected item.
              selectedItemBuilder: (BuildContext context) {
                return <String>['All Levels', '1', '2', '3'].map<Widget>((String item) {
                  return Text(
                    item,
                    style: const TextStyle(color: Colors.black), // Force black color for selected item
                  );
                }).toList();
              },
              items: <String>['All Levels', '1', '2', '3']
                  .map((String level) => DropdownMenuItem<String>(
                value: level,
                child: Text(
                  level,
                  style: const TextStyle(color: Colors.white), // Items in the open dropdown menu
                ),
              ))
                  .toList(),
              onChanged: (value) {
                setState(() {
                  _selectedIqLevel = value;
                  _filterQuestions();
                });
              },
            ),
            // --- DROPDOWN BUTTON MODIFICATION END ---
            const SizedBox(height: 20),
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _filteredQuestions.length,
              itemBuilder: (context, index) {
                final question = _filteredQuestions[index];
                return Card(
                  color: const Color(0xFF2c2c2c),
                  margin: const EdgeInsets.symmetric(vertical: 8.0),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          question['question'] ?? 'No Question Text',
                          style: const TextStyle(color: Colors.white, fontSize: 16.0, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 8.0),
                        Text(
                          'Level: ${question['level'] ?? 'N/A'}',
                          style: const TextStyle(color: Colors.white70),
                        ),
                        const SizedBox(height: 4.0),
                        // --- Display all Options ---
                        Text(
                          'A: ${question['option_a'] ?? 'N/A'}',
                          style: const TextStyle(color: Colors.white),
                        ),
                        Text(
                          'B: ${question['option_b'] ?? 'N/A'}',
                          style: const TextStyle(color: Colors.white),
                        ),
                        Text(
                          'C: ${question['option_c'] ?? 'N/A'}',
                          style: const TextStyle(color: Colors.white),
                        ),
                        Text(
                          'D: ${question['option_d'] ?? 'N/A'}',
                          style: const TextStyle(color: Colors.white),
                        ),
                        const SizedBox(height: 4.0),
                        // --- Display the Correct Answer ---
                        Text(
                          'Correct Answer: ${question['correct_answer'] ?? 'N/A'}',
                          style: const TextStyle(color: Colors.lightGreenAccent, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 8.0),
                        Align(
                          alignment: Alignment.bottomRight,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.edit, color: Colors.amber),
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => EditQuestionScreen(question: question),
                                    ),
                                  ).then((value) {
                                    if (value == true) {
                                      _fetchQuestions();
                                    }
                                  });
                                },
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete, color: Colors.red),
                                onPressed: () => _deleteQuestion(question['question']),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}