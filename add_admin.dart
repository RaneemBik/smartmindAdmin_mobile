import 'package:flutter/material.dart';
import 'package:http/http.dart' as http; // Required for making HTTP requests
import 'dart:convert'; // Required for encoding/decoding JSON

class AddAdminPage extends StatefulWidget {
  const AddAdminPage({Key? key}) : super(key: key);

  @override
  State<AddAdminPage> createState() => _AddAdminPageState();
}

class _AddAdminPageState extends State<AddAdminPage> {
  final _formKey = GlobalKey<FormState>(); // Key for form validation
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  bool _isLoading = false; // To show/hide loading indicator
  String? _errorMessage; // To store and display error messages from the server

  // IMPORTANT: Replace this with the actual URL of your PHP script.
  // - For Android Emulator, use 'http://10.0.2.2/your_project_folder/add_admin.php'
  // - For physical Android devices, use your computer's local IP (e.g., 'http://192.168.1.5/your_project_folder/add_admin.php')
  // - For iOS Simulator/Device, 'localhost' might work, or use your computer's IP.
  final String _phpScriptUrl = 'http://localhost/isdFlutter/add_admin.php'; // Example URL

  Future<void> _addAdmin() async {
    // Validate all fields in the form
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true; // Start loading
        _errorMessage = null; // Clear any previous error messages
      });

      try {
        // Send a POST request with JSON body
        final response = await http.post(
          Uri.parse(_phpScriptUrl),
          headers: <String, String>{
            'Content-Type': 'application/json; charset=UTF-8',
          },
          body: jsonEncode(<String, String>{
            'name': _nameController.text.trim(), // Trim whitespace
            'email': _emailController.text.trim(),
            'password': _passwordController.text.trim(),
          }),
        );

        // For debugging: Print raw response from PHP
        print('HTTP Status Code: ${response.statusCode}');
        print('Raw Response Body: ${response.body}');

        // Check if the HTTP request was successful (status code 200)
        if (response.statusCode == 200) {
          // Decode the JSON response from the PHP script
          final Map<String, dynamic> responseBody = jsonDecode(response.body);

          // Check the 'success' flag in the decoded JSON
          if (responseBody['success']) {
            // If PHP returned success: true
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Admin added successfully!')),
            );
            // Clear the form fields upon successful addition
            _nameController.clear();
            _emailController.clear();
            _passwordController.clear();
          } else {
            // If PHP returned success: false (e.g., email already exists)
            setState(() {
              // Set the error message from the PHP response to display on screen
              _errorMessage = responseBody['message'] ?? 'Failed to add admin: Unknown reason.';
            });
          }
        } else {
          // Handle non-200 HTTP status codes (server errors, not found, etc.)
          setState(() {
            _errorMessage = 'Server error: ${response.statusCode}. Please try again.';
          });
        }
      } catch (e) {
        // Handle network errors (e.g., no internet, server unreachable)
        setState(() {
          _errorMessage = 'Network error or unexpected issue: $e';
        });
      } finally {
        setState(() {
          _isLoading = false; // Hide loading indicator
        });
      }
    }
  }

  @override
  void dispose() {
    // Clean up controllers to prevent memory leaks
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add New Admin'),
        backgroundColor: Colors.blue,
        elevation: 4,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                const Text(
                  'Enter Admin Details',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 30),
                TextFormField(
                  controller: _nameController,
                  decoration: InputDecoration(
                    labelText: 'Admin Name',
                    hintText: 'e.g., John Doe',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12.0),
                      borderSide: const BorderSide(color: Colors.blue),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12.0),
                      borderSide: const BorderSide(color: Colors.blueAccent, width: 2),
                    ),
                    prefixIcon: const Icon(Icons.person, color: Colors.blue),
                    filled: true,
                    fillColor: Colors.blue.withOpacity(0.05),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter the admin\'s name';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 20),
                TextFormField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: InputDecoration(
                    labelText: 'Email',
                    hintText: 'e.g., admin@example.com',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12.0),
                      borderSide: const BorderSide(color: Colors.blue),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12.0),
                      borderSide: const BorderSide(color: Colors.blueAccent, width: 2),
                    ),
                    prefixIcon: const Icon(Icons.email, color: Colors.blue),
                    filled: true,
                    fillColor: Colors.blue.withOpacity(0.05),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter an email address';
                    }
                    // Basic email format validation
                    if (!RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(value)) {
                      return 'Please enter a valid email address';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 20),
                TextFormField(
                  controller: _passwordController,
                  obscureText: true, // Hide password input for security
                  decoration: InputDecoration(
                    labelText: 'Password',
                    hintText: 'Enter a strong password',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12.0),
                      borderSide: const BorderSide(color: Colors.blue),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12.0),
                      borderSide: const BorderSide(color: Colors.blueAccent, width: 2),
                    ),
                    prefixIcon: const Icon(Icons.lock, color: Colors.blue),
                    filled: true,
                    fillColor: Colors.blue.withOpacity(0.05),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter a password';
                    }
                    if (value.length < 6) {
                      return 'Password must be at least 6 characters long';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 30),
                // Conditional rendering for loading indicator or button
                _isLoading
                    ? const Center(child: CircularProgressIndicator(color: Colors.blue))
                    : ElevatedButton(
                  onPressed: _addAdmin, // Call the function to add admin
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.0),
                    ),
                    elevation: 5,
                  ),
                  child: const Text(
                    'Add Admin',
                    style: TextStyle(fontSize: 18, color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                ),
                // Display the error message if _errorMessage is not null
                if (_errorMessage != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 20.0),
                    child: Text(
                      _errorMessage!, // The warning message from PHP
                      style: const TextStyle(color: Colors.red, fontSize: 16, fontWeight: FontWeight.bold),
                      textAlign: TextAlign.center,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}