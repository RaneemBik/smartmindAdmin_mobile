import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class AddEditDeductionQuestionScreen extends StatefulWidget {
  final Map<String, dynamic>? question;

  const AddEditDeductionQuestionScreen({super.key, this.question});

  @override
  State<AddEditDeductionQuestionScreen> createState() => _AddEditDeductionQuestionScreenState();
}

class _AddEditDeductionQuestionScreenState extends State<AddEditDeductionQuestionScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _questionController = TextEditingController();
  final TextEditingController _optionAController = TextEditingController();
  final TextEditingController _optionBController = TextEditingController();
  final TextEditingController _optionCController = TextEditingController();
  final TextEditingController _optionDController = TextEditingController();
  String? _correctOption;
  int? _ageLevel;
  int? _iqLevel;

  @override
  void initState() {
    super.initState();
    if (widget.question != null) {
      _questionController.text = widget.question!['question_text'] ?? '';
      _optionAController.text = widget.question!['option_a'] ?? '';
      _optionBController.text = widget.question!['option_b'] ?? '';
      _optionCController.text = widget.question!['option_c'] ?? '';
      _optionDController.text = widget.question!['option_d'] ?? '';
      _correctOption = widget.question!['correct_option'];
      // Ensure age_level and iq_level are parsed correctly, handling potential String types
      _ageLevel = widget.question!['age_level'] is String ? int.tryParse(widget.question!['age_level']) : widget.question!['age_level'];
      _iqLevel = widget.question!['iq_level'] is String ? int.tryParse(widget.question!['iq_level']) : widget.question!['iq_level'];
    }
  }

  Future<void> _saveQuestion() async {
    if (_formKey.currentState!.validate()) {
      final questionData = {
        'question_text': _questionController.text,
        'option_a': _optionAController.text,
        'option_b': _optionBController.text,
        'option_c': _optionCController.text,
        'option_d': _optionDController.text,
        'correct_option': _correctOption,
        'age_level': _ageLevel,
        'iq_level': _iqLevel,
      };

      final String apiUrl = widget.question?['id'] != null
          ? 'http://localhost/isdFlutter/edit_deduction_questions.php?id=${widget.question!['id']}'
          : 'http://localhost/isdFlutter/add_deduction_questions.php';

      final http.Response response;

      if (widget.question?['id'] != null) {
        response = await http.put(
          Uri.parse(apiUrl),
          headers: <String, String>{
            'Content-Type': 'application/json; charset=UTF-8',
          },
          body: jsonEncode(questionData),
        );
      } else {
        // For adding a new question, check for duplicates
        response = await http.post(
          Uri.parse(apiUrl),
          headers: <String, String>{
            'Content-Type': 'application/json; charset=UTF-8',
          },
          body: jsonEncode(questionData),
        );
      }

      if (response.statusCode == 200) {
        final responseBody = jsonDecode(response.body);
        if (responseBody['status'] == 'success') {
          Navigator.pop(context, true); // Indicate success
        } else if (responseBody['status'] == 'warning') {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(responseBody['message']),
              backgroundColor: Colors.red, // Warning color
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(responseBody['message'] ?? 'Failed to ${widget.question?['id'] != null ? 'update' : 'add'} deduction question'),
              backgroundColor: Colors.red, // Error color
            ),
          );
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to connect to server. Status code: ${response.statusCode}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false, // Removes the back arrow
        title: Text(
          widget.question == null ? 'Add New Deduction Question' : 'Edit Deduction Question',
          style: const TextStyle(color: Colors.blue), // Set title color to white
        ),
        backgroundColor: const Color(0xFF1c1c1c), // Dark background for AppBar
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _questionController,
                decoration: const InputDecoration(
                  labelText: 'Question',
                  labelStyle: TextStyle(color: Colors.black), // Hint text color
                  border: OutlineInputBorder(
                    borderSide: BorderSide(color: Colors.black), // Default border
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: Colors.black), // Enabled border
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: Colors.black, width: 2.0), // Focused border
                  ),
                ),
                style: const TextStyle(color: Colors.black), // Entered text color
                validator: (value) => value?.isEmpty == true ? 'Please enter the question' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _optionAController,
                decoration: const InputDecoration(
                  labelText: 'Option A',
                  labelStyle: TextStyle(color: Colors.black),
                  border: OutlineInputBorder(
                    borderSide: BorderSide(color: Colors.black),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: Colors.black),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: Colors.black, width: 2.0),
                  ),
                ),
                style: const TextStyle(color: Colors.black),
                validator: (value) => value?.isEmpty == true ? 'Please enter option A' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _optionBController,
                decoration: const InputDecoration(
                  labelText: 'Option B',
                  labelStyle: TextStyle(color: Colors.black),
                  border: OutlineInputBorder(
                    borderSide: BorderSide(color: Colors.black),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: Colors.black),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: Colors.black, width: 2.0),
                  ),
                ),
                style: const TextStyle(color: Colors.black),
                validator: (value) => value?.isEmpty == true ? 'Please enter option B' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _optionCController,
                decoration: const InputDecoration(
                  labelText: 'Option C',
                  labelStyle: TextStyle(color: Colors.black),
                  border: OutlineInputBorder(
                    borderSide: BorderSide(color: Colors.black),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: Colors.black),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: Colors.black, width: 2.0),
                  ),
                ),
                style: const TextStyle(color: Colors.black),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _optionDController,
                decoration: const InputDecoration(
                  labelText: 'Option D',
                  labelStyle: TextStyle(color: Colors.black),
                  border: OutlineInputBorder(
                    borderSide: BorderSide(color: Colors.black),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: Colors.black),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: Colors.black, width: 2.0),
                  ),
                ),
                style: const TextStyle(color: Colors.black),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                decoration: const InputDecoration(
                  labelText: 'Correct Answer',
                  labelStyle: TextStyle(color: Colors.black),
                  border: OutlineInputBorder(
                    borderSide: BorderSide(color: Colors.black),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: Colors.black),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: Colors.black, width: 2.0),
                  ),
                ),
                value: _correctOption,
                style: const TextStyle(color: Colors.black), // Selected value text color
                items: <String>['A', 'B', 'C', 'D'].map((String value) {
                  return DropdownMenuItem<String>(
                    value: value,
                    child: Text(
                      value,
                      style: const TextStyle(color: Colors.white), // Dropdown menu item color
                    ),
                  );
                }).toList(),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please select the correct answer';
                  }
                  return null;
                },
                onChanged: (String? newValue) {
                  setState(() {
                    _correctOption = newValue;
                  });
                },
                dropdownColor: const Color(0xFF212529), // Dark background for dropdown menu
              ),
              const SizedBox(height: 16),
              TextFormField(
                keyboardType: TextInputType.number,
                initialValue: _ageLevel?.toString(),
                decoration: const InputDecoration(
                  labelText: 'Age Level',
                  labelStyle: TextStyle(color: Colors.black),
                  border: OutlineInputBorder(
                    borderSide: BorderSide(color: Colors.black),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: Colors.black),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: Colors.black, width: 2.0),
                  ),
                ),
                style: const TextStyle(color: Colors.black),
                validator: (value) => value?.isEmpty == true ? 'Please enter the age level' : int.tryParse(value ?? '') == null ? 'Please enter a valid number' : null,
                onChanged: (value) => _ageLevel = int.tryParse(value),
              ),
              const SizedBox(height: 16),
              TextFormField(
                keyboardType: TextInputType.number,
                initialValue: _iqLevel?.toString(),
                decoration: const InputDecoration(
                  labelText: 'IQ Level',
                  labelStyle: TextStyle(color: Colors.black),
                  border: OutlineInputBorder(
                    borderSide: BorderSide(color: Colors.black),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: Colors.black),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: Colors.black, width: 2.0),
                  ),
                ),
                style: const TextStyle(color: Colors.black),
                validator: (value) => value?.isEmpty == true ? 'Please enter the IQ level' : int.tryParse(value ?? '') == null ? 'Please enter a valid number' : null,
                onChanged: (value) => _iqLevel = int.tryParse(value),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _saveQuestion,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue, // Green button color
                  foregroundColor: Colors.white, // Text color on button
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: Text(widget.question == null ? 'Add Question' : 'Update Question'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}