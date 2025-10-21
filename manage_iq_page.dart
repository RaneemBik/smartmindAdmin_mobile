import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class ManageIQTestsPage extends StatefulWidget {
  @override
  _ManageIQTestsPageState createState() => _ManageIQTestsPageState();
}

class _ManageIQTestsPageState extends State<ManageIQTestsPage> {
  List<dynamic> _iqTests = [];
  List<dynamic> _filteredIqTests = [];
  bool _isLoading = true;
  TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    fetchIQTests();
    _searchController.addListener(_filterTests);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _filterTests() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      _filteredIqTests = _iqTests.where((test) {
        final question = test['question']?.toString().toLowerCase() ?? '';
        final iqLevel = test['iq_level']?.toString().toLowerCase() ?? '';
        return question.contains(query) || iqLevel.contains(query);
      }).toList();
    });
  }

  Future<void> fetchIQTests() async {
    final url = Uri.parse('http://localhost/isdFlutter/manage_iq_tests.php');
    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['status'] == 'success') {
          setState(() {
            _iqTests = (data['questions'] ?? []) as List<dynamic>;
            _filteredIqTests = List.from(_iqTests);
            _isLoading = false;
          });
        } else {
          setState(() {
            _iqTests = [];
            _filteredIqTests = [];
            _isLoading = false;
          });
        }
      } else {
        setState(() {
          _iqTests = [];
          _filteredIqTests = [];
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _iqTests = [];
        _filteredIqTests = [];
        _isLoading = false;
      });
    }
  }

  Future<void> deleteIQTest(String id) async {
    final url = Uri.parse('http://localhost/isdFlutter/deleteIQTest.php');
    try {
      final response = await http.post(url, body: {'id': id});
      final data = json.decode(response.body);
      if (data['status'] == 'success') {
        fetchIQTests();
      } else {
        _showSnackbar('Failed to delete question.');
      }
    } catch (e) {
      _showSnackbar('Error deleting question.');
    }
  }

  void _showSnackbar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  void showEditDialog(Map<String, dynamic> iqTest) {
    final questionController = TextEditingController(text: iqTest['question']);
    final optionAController = TextEditingController(text: iqTest['option_a']);
    final optionBController = TextEditingController(text: iqTest['option_b']);
    final optionCController = TextEditingController(text: iqTest['option_c']);
    final optionDController = TextEditingController(text: iqTest['option_d']);
    final correctAnswerController = TextEditingController(text: iqTest['correct_answer']);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Edit IQ Question', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black)),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildInputField(questionController, 'Question'),
              _buildInputField(optionAController, 'Option A'),
              _buildInputField(optionBController, 'Option B'),
              _buildInputField(optionCController, 'Option C'),
              _buildInputField(optionDController, 'Option D'),
              _buildInputField(correctAnswerController, 'Correct Answer'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () async {
              final url = Uri.parse('http://localhost/isdFlutter/editIQTest.php');
              try {
                final response = await http.post(url, body: {
                  'id': iqTest['id'].toString(),
                  'question': questionController.text,
                  'option_a': optionAController.text,
                  'option_b': optionBController.text,
                  'option_c': optionCController.text,
                  'option_d': optionDController.text,
                  'correct_answer': correctAnswerController.text,
                });

                final data = json.decode(response.body);
                if (data['status'] == 'success') {
                  fetchIQTests();
                  Navigator.of(context).pop();
                  _showSnackbar('Question updated successfully.');
                } else {
                  _showSnackbar('Failed to update question.');
                }
              } catch (e) {
                _showSnackbar('Error updating question.');
              }
            },
            child: Text('Save'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text('Cancel'),
          ),
        ],
      ),
    );
  }

  Widget _buildInputField(TextEditingController controller, String label) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: TextField(
        controller: controller,
        style: TextStyle(color: Colors.black),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: TextStyle(color: Colors.black),
          focusedBorder: OutlineInputBorder(
            borderSide: BorderSide(color: Colors.blue),
            borderRadius: BorderRadius.circular(10),
          ),
          enabledBorder: OutlineInputBorder(
            borderSide: BorderSide(color: Colors.blue),
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: Text('Manage IQ Tests'),
        centerTitle: true,
        backgroundColor: Colors.deepPurple,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: TextField(
              controller: _searchController,
              style: TextStyle(color: Colors.black),
              cursorColor: Colors.black,
              decoration: InputDecoration(
                labelText: 'Search by question or IQ level',
                labelStyle: TextStyle(color: Colors.black),
                hintText: 'Enter keyword...',
                hintStyle: TextStyle(color: Colors.black),
                prefixIcon: Icon(Icons.search, color: Colors.black),
                focusedBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: Colors.blue),
                  borderRadius: BorderRadius.circular(10),
                ),
                enabledBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: Colors.blue),
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ),
          Expanded(
            child: _isLoading
                ? Center(child: CircularProgressIndicator())
                : _filteredIqTests.isEmpty
                ? Center(child: Text('No IQ Test questions found.', style: TextStyle(color: Colors.black)))
                : Padding(
              padding: const EdgeInsets.all(12),
              child: Card(
                color: Colors.white,
                elevation: 6,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                child: Padding(
                  padding: const EdgeInsets.all(10),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: DataTable(
                      columnSpacing: 20,
                      headingRowColor: MaterialStateColor.resolveWith((states) => Colors.deepPurple.shade100),
                      headingTextStyle: TextStyle(fontWeight: FontWeight.bold, color: Colors.black),
                      dataTextStyle: TextStyle(color: Colors.black),
                      columns: [
                        DataColumn(label: Text('Question')),
                        DataColumn(label: Text('A')),
                        DataColumn(label: Text('B')),
                        DataColumn(label: Text('C')),
                        DataColumn(label: Text('D')),
                        DataColumn(label: Text('Answer')),
                        DataColumn(label: Text('Actions')),
                      ],
                      rows: _filteredIqTests.map((test) {
                        return DataRow(cells: [
                          DataCell(Text(test['question'] ?? '')),
                          DataCell(Text(test['option_a'] ?? '')),
                          DataCell(Text(test['option_b'] ?? '')),
                          DataCell(Text(test['option_c'] ?? '')),
                          DataCell(Text(test['option_d'] ?? '')),
                          DataCell(Text(test['correct_answer'] ?? '')),
                          DataCell(Row(
                            children: [
                              IconButton(
                                icon: Icon(Icons.edit, color: Colors.blue),
                                onPressed: () => showEditDialog(test),
                              ),
                              IconButton(
                                icon: Icon(Icons.delete, color: Colors.red),
                                onPressed: () => deleteIQTest(test['id']),
                              ),
                            ],
                          )),
                        ]);
                      }).toList(),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
