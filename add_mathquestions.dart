import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class AddEditMathQuestionScreen extends StatefulWidget {
  final Map<String, dynamic>? question;

  const AddEditMathQuestionScreen({super.key, this.question});

  @override
  State<AddEditMathQuestionScreen> createState() => _AddEditMathQuestionScreenState();
}

class _AddEditMathQuestionScreenState extends State<AddEditMathQuestionScreen> {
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
      _ageLevel = widget.question!['age_level'] is String ? int.tryParse(widget.question!['age_level']) : widget.question!['age_level'];
      _iqLevel = widget.question!['iq_level'] is String ? int.tryParse(widget.question!['iq_level']) : widget.question!['iq_level'];

      print('Editing question: ${widget.question}');
      print('Initial ageLevel: $_ageLevel, type: ${_ageLevel?.runtimeType}');
      print('Initial iqLevel: $_iqLevel, type: ${_iqLevel?.runtimeType}');
    } else {
      print('Adding new question');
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
          ? 'http://localhost/isdFlutter/edit_math_questions.php?id=${widget.question!['id']}'
          : 'http://localhost/isdFlutter/add_math_questions.php';
      final http.Response response = widget.question?['id'] != null
          ? await http.put(
        Uri.parse(apiUrl),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
        },
        body: jsonEncode(questionData),
      )
          : await http.post(
        Uri.parse(apiUrl),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
        },
        body: jsonEncode(questionData),
      );

      if (response.statusCode == 200) {
        Navigator.pop(context, true);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to ${widget.question?['id'] != null ? 'update' : 'add'} question')),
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
          widget.question == null ? 'Add New Question' : 'Edit Question',
          style: const TextStyle(color: Color(0xFF007BFF)), // Title text color
        ),
        backgroundColor: const Color(0xFF1c1c1c), // AppBar background color
        iconTheme: const IconThemeData(color: Color(0xFF007BFF)), // Icon theme for AppBar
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
                style: const TextStyle(color: Colors.black), // Selected value text color in the field
                items: <String>['A', 'B', 'C', 'D'].map((String value) {
                  return DropdownMenuItem<String>(
                    value: value,
                    child: Text(
                      value,
                      style: const TextStyle(color: Colors.white), // Text color for items in the dropdown menu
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
                dropdownColor: const Color(0xFF212529), // Background color of the dropdown menu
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
                  backgroundColor: Colors.blue, // Button color set to blue
                  foregroundColor: Colors.white, // Text color on the button
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: Text(widget.question == null ? 'Add New Question' : 'Update Question'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}