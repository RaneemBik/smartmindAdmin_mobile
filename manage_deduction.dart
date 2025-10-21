import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'add_deduction_questions.dart'; // Import the add/edit screen

class ManageDeduction extends StatefulWidget {
  const ManageDeduction({super.key});

  @override
  State<ManageDeduction> createState() => _ManageDeductionState();
}

class _ManageDeductionState extends State<ManageDeduction> {
  List<Map<String, dynamic>> _questions = [];
  List<Map<String, dynamic>> _filteredQuestions = []; // New list for filtered questions
  bool _isLoading = true; // Added loading indicator
  String? _errorMessage; // Added error message handling

  final TextEditingController _searchController = TextEditingController();
  String? _selectedIqLevel = 'All Levels'; // Default for IQ level filter

  @override
  void initState() {
    super.initState();
    _fetchQuestions();
    _searchController.addListener(_onSearchChanged); // Listen for search bar changes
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
      final response = await http.get(Uri.parse('http://localhost/isdFlutter/fetch_deduction_questions.php'));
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
          const SnackBar(content: Text('Failed to load deduction questions')),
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
      Uri.parse('http://localhost/isdFlutter/delete_deduction_questions.php?id=$id'),
    );
    if (response.statusCode == 200) {
      try {
        final responseData = json.decode(response.body);
        if (responseData['status'] == 'success') {
          _fetchQuestions(); // Re-fetch questions after deletion
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(responseData['message'] ?? 'Deduction question deleted')),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(responseData['message'] ?? 'Failed to delete deduction question')),
          );
        }
      } catch (e) {
        print('Error decoding delete response: $e');
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to process delete response')),
        );
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to delete deduction question: ${response.statusCode}')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100], // Consistent background color
      appBar: AppBar(
        automaticallyImplyLeading: false, // Allows you to control the leading widget
        title: const Text('Manage Deduction Questions', style: TextStyle(color: Color(0xFF007BFF))),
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
                  MaterialPageRoute(builder: (context) => const AddEditDeductionQuestionScreen()),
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
            // Search Bar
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

            // IQ Level Dropdown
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
              dropdownColor: Colors.white, // Ensures dropdown menu background is white
              selectedItemBuilder: (BuildContext context) {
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
                  _filterQuestions(); // Re-filter when IQ level changes
                });
              },
            ),
            const SizedBox(height: 20),

            _isLoading
                ? const Expanded(child: Center(child: CircularProgressIndicator()))
                : _errorMessage != null
                ? Expanded(child: Center(child: Text(_errorMessage!, style: const TextStyle(color: Colors.red))))
                : _filteredQuestions.isEmpty // Use _filteredQuestions here
                ? const Expanded(child: Center(child: Text('No questions found.', style: TextStyle(color: Colors.grey))))
                : Expanded(
              child: ListView.builder(
                itemCount: _filteredQuestions.length, // Use _filteredQuestions here
                itemBuilder: (context, index) {
                  final question = _filteredQuestions[index]; // Use _filteredQuestions here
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
                                      builder: (context) => AddEditDeductionQuestionScreen(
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
                                        content: const Text('Are you sure you want to delete this deduction question?', style: TextStyle(color: Colors.white70)),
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