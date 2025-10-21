import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class ManageUsersScreen extends StatefulWidget {
  const ManageUsersScreen({super.key});

  @override
  State<ManageUsersScreen> createState() => _ManageUsersScreenState();
}

class _ManageUsersScreenState extends State<ManageUsersScreen> {
  List<dynamic> users = [];
  bool _isLoading = true;
  String? _errorMessage;

  final String _fetchUsersUrl = 'http://localhost/isdFlutter/fetchUsers.php';
  final String _deleteUserUrl = 'http://localhost/isdFlutter/deleteUser.php';

  @override
  void initState() {
    super.initState();
    _fetchUsers();
  }

  Future<void> _fetchUsers() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final response = await http.get(Uri.parse(_fetchUsersUrl));
      if (response.statusCode == 200) {
        final dynamic responseData = jsonDecode(response.body);
        if (responseData is Map<String, dynamic> && responseData['status'] == 'success') {
          setState(() {
            users = responseData['users'];
            _isLoading = false;
          });
        } else {
          setState(() {
            _errorMessage = 'Failed to load users';
            _isLoading = false;
          });
        }
      } else {
        setState(() {
          _errorMessage = 'Failed to load users. Status code: ${response.statusCode}';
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

  Future<void> _deleteUser(String userId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: const Text('Confirm Delete'),
        content: const Text('Are you sure you want to delete this user?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel')),
          TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Delete', style: TextStyle(color: Colors.red))),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        final response = await http.post(Uri.parse(_deleteUserUrl), body: {'id': userId});
        if (response.statusCode == 200) {
          _fetchUsers();
          ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('User deleted successfully')));
        }
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error deleting user: $e')));
      }
    }
  }

  String _getAgeGroup(String dob) {
    try {
      final birthDate = DateTime.parse(dob);
      final age = DateTime.now().difference(birthDate).inDays ~/ 365;
      if (age >= 19) return 'Adult (19+)';
      if (age >= 14) return 'Teen (14-18)';
      if (age >= 7) return 'Child (7-13)';
      return 'Young Child';
    } catch (e) {
      return 'Invalid DOB';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage Users'),
        backgroundColor: Colors.grey[800],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage != null
          ? Center(child: Text(_errorMessage!))
          : Padding(
        padding: const EdgeInsets.all(12.0),
        child: RefreshIndicator(
          onRefresh: _fetchUsers,
          child: ListView.separated(
            itemCount: users.length,
            separatorBuilder: (context, index) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final user = users[index];
              return _UserCard(
                user: user,
                ageGroup: _getAgeGroup(user['dob'] ?? ''),
                onDelete: () => _deleteUser(user['id'].toString()),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _UserCard extends StatelessWidget {
  final Map<String, dynamic> user;
  final String ageGroup;
  final VoidCallback onDelete;

  const _UserCard({
    required this.user,
    required this.ageGroup,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    user['name'] ?? 'No Name',
                    style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF007BFF)),
                  ),
                ),
                IconButton(
                  icon: const Icon(FontAwesomeIcons.trashAlt, size: 20),
                  color: Colors.red[700],
                  onPressed: onDelete,
                ),
              ],
            ),
            const SizedBox(height: 8),
            _UserInfoRow(
                icon: FontAwesomeIcons.envelope,
                label: 'Email:',
                value: user['email'] ?? 'No Email'),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: _UserInfoRow(
                      icon: FontAwesomeIcons.calendarDay,
                      label: 'DOB:',
                      value: user['dob'] ?? 'Unknown'),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _UserInfoRow(
                      icon: FontAwesomeIcons.userGroup,
                      label: 'Age Group:',
                      value: ageGroup),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _UserInfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _UserInfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 16, color: Colors.grey[600]),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 2),
            Text(
              value,
              style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500),
            ),
          ],
        ),
      ],
    );
  }
}