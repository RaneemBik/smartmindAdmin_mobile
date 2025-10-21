import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;

class AddEditPatternQuestionScreen extends StatefulWidget {
  const AddEditPatternQuestionScreen({super.key});

  @override
  State<AddEditPatternQuestionScreen> createState() =>
      _AddEditPatternQuestionScreenState();
}

class _AddEditPatternQuestionScreenState
    extends State<AddEditPatternQuestionScreen> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController optionAController = TextEditingController();
  final TextEditingController optionBController = TextEditingController();
  final TextEditingController optionCController = TextEditingController();
  final TextEditingController optionDController = TextEditingController();
  final TextEditingController correctOptionController = TextEditingController();
  final TextEditingController iqLevelController = TextEditingController();

  File? _selectedImage;
  final ImagePicker _picker = ImagePicker();

  Future<void> _pickImage() async {
    try {
      final pickedFile =
      await _picker.pickImage(source: ImageSource.gallery);

      if (pickedFile != null) {
        setState(() {
          _selectedImage = File(pickedFile.path);
        });
      }
    } catch (e) {
      print('Image pick error: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to pick image')),
      );
    }
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate() || _selectedImage == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Fill all fields and select an image')),
      );
      return;
    }

    final uri = Uri.parse("http://localhost/isdFlutter/add_pattern_questions.php");
    final request = http.MultipartRequest("POST", uri);

    request.fields['option_a'] = optionAController.text;
    request.fields['option_b'] = optionBController.text;
    request.fields['option_c'] = optionCController.text;
    request.fields['option_d'] = optionDController.text;
    request.fields['correct_option'] = correctOptionController.text;
    request.fields['iq_level'] = iqLevelController.text;

    request.fields['question_image'] = 'pic1_l1.png';


    final response = await request.send();

    if (response.statusCode == 200) {
      final resString = await response.stream.bytesToString();
      print(resString);
      final jsonRes = json.decode(resString);
      print(jsonRes);
      if (jsonRes['status'] == 'success') {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(jsonRes['message'])),
        );
        Navigator.pop(context, true); // refresh the question list
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(jsonRes['message'] ?? 'Upload failed')),
        );
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Server error: ${response.statusCode}')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black12,
      appBar: AppBar(
        title: const Text('Add Pattern Question',
            style: TextStyle(color: Color(0xFF58a6ff))),
        backgroundColor: const Color(0xFF161b22),
        iconTheme: const IconThemeData(color: Color(0xFF58a6ff)),
        automaticallyImplyLeading: false,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              GestureDetector(
                onTap: _pickImage,
                child: Container(
                  height: 200,
                  decoration: BoxDecoration(
                    color: Colors.grey[800],
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey),
                  ),
                  child: _selectedImage == null
                      ? const Center(
                    child: Text(
                      'Tap to select image',
                      style: TextStyle(color: Colors.white54),
                    ),
                  )
                      : Stack(
                    children: [
                      Positioned.fill(
                        child: Image.asset(
                          'assets/pattern_questions/pic1_l1.png',
                          fit: BoxFit.cover,
                        ),
                      ),
                      Positioned(
                        top: 8,
                        right: 8,
                        child: GestureDetector(
                          onTap: () {
                            setState(() {
                              _selectedImage = null;
                            });
                          },
                          child: const CircleAvatar(
                            radius: 14,
                            backgroundColor: Colors.black54,
                            child: Icon(Icons.close, size: 16, color: Colors.white),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              _buildTextField(optionAController, 'Option A'),
              _buildTextField(optionBController, 'Option B'),
              _buildTextField(optionCController, 'Option C'),
              _buildTextField(optionDController, 'Option D'),
              _buildTextField(correctOptionController, 'Correct Option'),
              _buildTextField(iqLevelController, 'IQ Level'),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: _submitForm,
                icon: const Icon(Icons.upload),
                label: const Text('Submit'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF238636),
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        style: const TextStyle(color: Colors.black),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(color: Colors.white70),
          enabledBorder: const OutlineInputBorder(
            borderSide: BorderSide(color: Colors.black),
          ),
          focusedBorder: const OutlineInputBorder(
            borderSide: BorderSide(color: Color(0xFF58a6ff)),
          ),
        ),
        validator: (value) =>
        value == null || value.isEmpty ? 'Enter $label' : null,
      ),
    );
  }
}
