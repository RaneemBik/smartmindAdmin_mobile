import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'add_mathquestions.dart'; // Import the add/edit screen

class ManageMath extends StatefulWidget {
  const ManageMath({super.key});

  @override
  State<ManageMath> createState() => _ManageMathState();
}

class _ManageMathState extends State<ManageMath> {
  List<Map<String, dynamic>> _questions = [];
  List<Map<String, dynamic>> _filteredQuestions = [];
  bool _isLoading = true;
  String? _errorMessage;

  final TextEditingController _searchController = TextEditingController();
  // Initialize with 'All Levels' to ensure a default selection
  String? _selectedIqLevel = 'All Levels';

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
      final response = await http.get(Uri.parse('http://localhost/isdFlutter/fetch_math_questions.php'));
      if (response.statusCode == 200) {
        final dynamic decodedBody = json.decode(response.body);
        if (decodedBody is List) {
          setState(() {
            _questions = List<Map<String, dynamic>>.from(decodedBody);
            _filterQuestions(); // Filter questions after fetching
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
          _errorMessage = 'Failed to load questions. Status code: ${response.statusCode}';
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to load questions')),
        );
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Error fetching questions: $e';
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }

  void _onSearchChanged() {
    _filterQuestions(); // Re-filter whenever search text changes
  }

  void _filterQuestions() {
    setState(() {
      _filteredQuestions = _questions.where((question) {
        final String searchTerm = _searchController.text.toLowerCase();
        final String questionText = question['question_text']?.toLowerCase() ?? '';
        final String iqLevel = question['iq_level']?.toString().toLowerCase() ?? '';

        bool matchesSearch = true;
        if (searchTerm.isNotEmpty) {
          matchesSearch = questionText.contains(searchTerm) || iqLevel.contains(searchTerm);
        }

        bool matchesIqLevelFilter = true;
        if (_selectedIqLevel != null && _selectedIqLevel != 'All Levels') {
          matchesIqLevelFilter = iqLevel == _selectedIqLevel?.toLowerCase();
        }

        return matchesSearch && matchesIqLevelFilter;
      }).toList();
    });
  }

  Future<void> _deleteQuestion(String id) async {
    final response = await http.delete(
      Uri.parse('http://localhost/isdFlutter/delete_math_questions.php?id=$id'),
    );
    if (response.statusCode == 200) {
      _fetchQuestions(); // Re-fetch questions after deletion
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Question deleted')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to delete question')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100], // Changed background color here
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text('Manage Math Questions', style: TextStyle(color: Color(0xFF007BFF))),
        backgroundColor: const Color(0xFF1c1c1c),
        iconTheme: const IconThemeData(color: Color(0xFF007BFF)),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const AddEditMathQuestionScreen()),
                ).then((value) {
                  if (value == true) {
                    _fetchQuestions();
                  }
                });
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF28a745),
                foregroundColor: Colors.white,
              ),
              child: const Text('➕ Add New Question'),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _searchController,
              decoration: InputDecoration(
                labelText: 'Search by question or IQ level',
                labelStyle: const TextStyle(color: Colors.black),
                hintStyle: const TextStyle(color: Colors.grey),
                prefixIcon: const Icon(Icons.search, color: Colors.grey),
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

            // --- IQ Level Dropdown: ALL TEXT IN BLACK ---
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
              // Set the dropdown menu's background to a slightly darker shade if needed,
              // but keep item text black for contrast.
              dropdownColor: Colors.white, // Keep this white for black text contrast inside the dropdown menu
              selectedItemBuilder: (BuildContext context) {
                // This builds the text displayed for the *selected* item in the closed dropdown
                return <String>['All Levels', '1', '2', '3'].map<Widget>((String item) {
                  return Text(
                    item,
                    style: const TextStyle(color: Colors.black), // Ensures selected item text is BLACK
                  );
                }).toList();
              },
              items: <String>['All Levels', '1', '2', '3']
                  .map((String level) => DropdownMenuItem<String>(
                value: level,
                child: Text(
                  level,
                  style: const TextStyle(color: Colors.black), // Ensures text for items in the OPEN dropdown menu is BLACK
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
            const SizedBox(height: 20),
            // --- END IQ Level Dropdown ---

            _isLoading
                ? const Expanded(child: Center(child: CircularProgressIndicator()))
                : _errorMessage != null
                ? Expanded(child: Center(child: Text(_errorMessage!, style: const TextStyle(color: Colors.red))))
                : _filteredQuestions.isEmpty
                ? const Expanded(child: Center(child: Text('No questions found.', style: TextStyle(color: Colors.grey))))
                : Expanded(
              child: ListView.builder(
                itemCount: _filteredQuestions.length,
                itemBuilder: (context, index) {
                  final question = _filteredQuestions[index];
                  return Card(
                    color: const Color(0xFF161b22),
                    margin: const EdgeInsets.symmetric(vertical: 8),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('ID: ${question['id']}', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
                          Text('Question: ${question['question_text']}', style: const TextStyle(color: Colors.white70)),
                          Text('A: ${question['option_a']}', style: const TextStyle(color: Colors.white70)),
                          Text('B: ${question['option_b']}', style: const TextStyle(color: Colors.white70)),
                          Text('C: ${question['option_c']}', style: const TextStyle(color: Colors.white70)),
                          Text('D: ${question['option_d']}', style: const TextStyle(color: Colors.white70)),
                          Text('Correct Answer: ${question['correct_option']}', style: const TextStyle(color: Colors.greenAccent)),
                          Text(
                            'Age Level: ${question['age_level'] is String ? question['age_level'] : question['age_level']?.toString() ?? 'N/A'}',
                            style: const TextStyle(color: Colors.yellowAccent),
                          ),
                          Text(
                            'IQ Level: ${question['iq_level'] is String ? question['iq_level'] : question['iq_level']?.toString() ?? 'N/A'}',
                            style: const TextStyle(color: Colors.cyanAccent),
                          ),
                          const SizedBox(height: 10),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              ElevatedButton(
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => AddEditMathQuestionScreen(
                                        question: {
                                          ...question,
                                          'age_level': question['age_level'] is String ? int.tryParse(question['age_level']) : question['age_level'],
                                          'iq_level': question['iq_level'] is String ? int.tryParse(question['iq_level']) : question['iq_level'],
                                        },
                                      ),
                                    ),
                                  ).then((value) {
                                    if (value == true) {
                                      _fetchQuestions();
                                    }
                                  });
                                },
                                style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                                child: const Text('Edit', style: TextStyle(color: Colors.white)),
                              ),
                              const SizedBox(width: 10),
                              ElevatedButton(
                                onPressed: () {
                                  showDialog(
                                    context: context,
                                    builder: (BuildContext context) {
                                      return AlertDialog(
                                        backgroundColor: const Color(0xFF1c1c1c),
                                        title: const Text('Confirm Delete', style: TextStyle(color: Colors.redAccent)),
                                        content: const Text('Are you sure you want to delete this question?', style: TextStyle(color: Colors.white70)),
                                        actions: <Widget>[
                                          TextButton(
                                            onPressed: () => Navigator.of(context).pop(false),
                                            child: const Text('Cancel', style: TextStyle(color: Colors.white)),
                                          ),
                                          TextButton(
                                            onPressed: () {
                                              _deleteQuestion(question['id'].toString());
                                              Navigator.of(context).pop(true);
                                            },
                                            style: TextButton.styleFrom(foregroundColor: Colors.red),
                                            child: const Text('Delete'),
                                          ),
                                        ],
                                      );
                                    },
                                  );
                                },
                                style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                                child: const Text('Delete', style: TextStyle(color: Colors.white)),
                              ),
                            ],
                          ),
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