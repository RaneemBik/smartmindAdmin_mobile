import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class ViewAdminsPage extends StatefulWidget {
  const ViewAdminsPage({Key? key}) : super(key: key);

  @override
  State<ViewAdminsPage> createState() => _ViewAdminsPageState();
}

class _ViewAdminsPageState extends State<ViewAdminsPage> {
  List<dynamic> _admins = [];
  bool _isLoading = true;
  String? _errorMessage;

  // IMPORTANT: Using 'localhost' as explicitly requested.
  // Be aware this might not work on Android Emulators/Physical Devices
  // unless you have a specific network setup or are running Flutter Web/iOS Simulator.
  final String _phpScriptUrl = 'http://localhost/isdFlutter/get_admins.php';
  final String _removeAdminPhpScriptUrl = 'http://localhost/isdFlutter/remove_admin.php';

  @override
  void initState() {
    super.initState();
    _fetchAdmins();
  }

  Future<void> _fetchAdmins() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final response = await http.get(Uri.parse(_phpScriptUrl));

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseBody = jsonDecode(response.body);
        if (responseBody['success']) {
          setState(() {
            _admins = responseBody['admins'] ?? [];
            _isLoading = false;
          });
        } else {
          setState(() {
            _errorMessage = responseBody['message'] ?? 'Failed to fetch admins.';
            _isLoading = false;
          });
        }
      } else {
        setState(() {
          _errorMessage = 'Server error: ${response.statusCode}. Please try again.';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Network error or unexpected issue: $e';
        _isLoading = false;
      });
      // Print the actual error to the console for better debugging
      print('Error fetching admins: $e');
    }
  }

  Future<void> _removeAdmin(int adminId) async {
    bool? confirmDelete = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Confirm Deletion'),
          content: const Text('Are you sure you want to remove this admin? This action cannot be undone.'),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(true),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              child: const Text('Delete', style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );

    if (confirmDelete == true) {
      // Show a loading indicator immediately after confirmation
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });

      try {
        final response = await http.post(
          Uri.parse(_removeAdminPhpScriptUrl),
          headers: <String, String>{
            'Content-Type': 'application/json; charset=UTF-8',
          },
          body: jsonEncode(<String, int>{'id': adminId}),
        );

        if (response.statusCode == 200) {
          final Map<String, dynamic> responseBody = jsonDecode(response.body);
          if (responseBody['success']) {
            setState(() {
              _admins.removeWhere((admin) => admin['id'] == adminId);
              _isLoading = false; // Hide loading indicator
            });
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Admin removed successfully!')),
            );
          } else {
            // Handle specific PHP errors returned as JSON
            setState(() {
              _errorMessage = responseBody['message'] ?? 'Failed to remove admin.';
              _isLoading = false; // Hide loading indicator
            });
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Error: ${_errorMessage}')),
            );
          }
        } else {
          // Handle non-200 HTTP status codes
          setState(() {
            _errorMessage = 'Server error: ${response.statusCode}. Please try again.';
            _isLoading = false; // Hide loading indicator
          });
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Server error: ${response.statusCode}')),
          );
          // Print response body for more details in debug console
          print('Server error response: ${response.body}');
        }
      } catch (e) {
        setState(() {
          _errorMessage = 'Network error or unexpected issue: $e';
          _isLoading = false; // Hide loading indicator
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Network error: $e')),
        );
        // Print the actual error to the console for better debugging
        print('Error removing admin: $e');
      }
    } else {
      // If delete is cancelled, ensure loading state is false if it was true.
      if (_isLoading) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('All Admins'),
        backgroundColor: Colors.blue,
        elevation: 4,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.blue))
          : _errorMessage != null
          ? Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                _errorMessage!,
                style: const TextStyle(color: Colors.red, fontSize: 16, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _fetchAdmins,
                style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
                child: const Text('Retry', style: TextStyle(color: Colors.white)),
              ),
            ],
          ),
        ),
      )
          : _admins.isEmpty
          ? const Center(
        child: Text(
          'No admins found.',
          style: TextStyle(fontSize: 18, color: Colors.grey),
        ),
      )
          : ListView.builder(
        padding: const EdgeInsets.all(16.0),
        itemCount: _admins.length,
        itemBuilder: (context, index) {
          final admin = _admins[index];
          // Ensure 'id' is treated as an int for the _removeAdmin function
          final int? adminId = int.tryParse(admin['id'].toString());

          return Card(
            margin: const EdgeInsets.symmetric(vertical: 8.0),
            elevation: 3,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'ID: ${admin['id']}',
                    style: const TextStyle(fontSize: 14, color: Colors.grey),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Name: ${admin['name']}',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.blue,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Email: ${admin['email']}',
                    style: const TextStyle(fontSize: 16, color: Colors.black87),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Password: ${admin['password']}',
                    style: const TextStyle(fontSize: 16, color: Colors.black87),
                  ),
                  const SizedBox(height: 16),
                  Align(
                    alignment: Alignment.bottomRight,
                    child: ElevatedButton.icon(
                      // Only enable the button if adminId is successfully parsed
                      onPressed: adminId != null
                          ? () => _removeAdmin(adminId)
                          : null, // Disable if ID is not valid
                      icon: const Icon(Icons.delete, color: Colors.white),
                      label: const Text('Remove Admin', style: TextStyle(color: Colors.white)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}