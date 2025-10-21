import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class UserResultsScreen extends StatefulWidget {
  const UserResultsScreen({super.key});

  @override
  State<UserResultsScreen> createState() => _UserResultsScreenState();
}

class _UserResultsScreenState extends State<UserResultsScreen> {
  List<dynamic> userResults = [];
  bool _isLoading = true;
  String? _errorMessage;
  String _searchQuery = '';
  int _currentPage = 1;
  int _totalUsers = 0;
  int _usersPerPage = 10;

  final String _fetchResultsUrl =
      'http://localhost/isdFlutter/fetch_user_results.php';
  final String _deleteResultUrl =
      'http://localhost/isdFlutter/delete_user_result.php';

  @override
  void initState() {
    super.initState();
    _fetchUserResults();
  }

  Future<void> _fetchUserResults() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final Uri uri = Uri.parse(_fetchResultsUrl).replace(queryParameters: {
      'page': _currentPage.toString(),
      'user': _searchQuery,
      'per_page': _usersPerPage.toString(),
    });

    try {
      final response = await http.get(uri);
      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        setState(() {
          userResults = data['results'];
          _totalUsers = data['total_users'];
          _isLoading = false;
        });
      } else {
        setState(() {
          _errorMessage =
          'Failed to load results. Status code: ${response.statusCode}';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Error fetching results: $e';
        _isLoading = false;
      });
    }
  }

  Future<void> _deleteUserResult(String userId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Confirm Delete'),
          content:
          const Text('Are you sure you want to delete this user\'s results?'),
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
      try {
        final response = await http.post(
          Uri.parse(_deleteResultUrl),
          body: {'user_id': userId},
        );
        final Map<String, dynamic> data = jsonDecode(response.body);
        if (response.statusCode == 200 && data['status'] == 'success') {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('User results deleted successfully')),
          );
          _fetchUserResults();
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                  'Failed to delete: ${data["message"] ?? 'Unknown error'}'),
            ),
          );
        }
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error deleting: $e')),
        );
      }
    }
  }

  void _onSearchChanged(String value) {
    setState(() {
      _searchQuery = value;
      _currentPage = 1;
    });
    _fetchUserResults();
  }

  void _goToPage(int page) {
    if (page >= 1 && page <= (_totalUsers / _usersPerPage).ceil()) {
      setState(() {
        _currentPage = page;
      });
      _fetchUserResults();
    }
  }

  String _getLevel(double percentage) {
    if (percentage >= 85) return '3';
    if (percentage >= 65) return '2';
    if (percentage >= 50) return '1';
    return '1';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        // --- THIS LINE REMOVES THE BACK ARROW ---
        automaticallyImplyLeading: false,
        // --- END CHANGE ---
        title: const Text('IQ Test Results',
            style: TextStyle(color: Color(0xFF007BFF))),
        backgroundColor: const Color(0xFF1c1c1c),
        iconTheme: const IconThemeData(color: Color(0xFF007BFF)),
      ),
      body: Container(
        color: Colors.white, // Changed background color to white
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              style: const TextStyle(color: Colors.black), // Ensure text is visible on background
              decoration: InputDecoration(
                hintText: 'Search by name or email',
                hintStyle: const TextStyle(color: Colors.grey),
                prefixIcon: const Icon(Icons.search, color: Colors.grey),
                filled: true,
                fillColor: Colors.grey[200], // Light grey for contrast
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8.0),
                  borderSide: BorderSide.none,
                ),
              ),
              onChanged: _onSearchChanged,
            ),
            const SizedBox(height: 16.0),
            if (_isLoading)
              const Expanded(
                child: Center(
                    child: CircularProgressIndicator(color: Color(0xFF007BFF))),
              )
            else if (_errorMessage != null)
              Expanded(
                child: Center(
                  child: Text(_errorMessage!,
                      style: const TextStyle(color: Colors.red)),
                ),
              )
            else if (userResults.isEmpty)
                const Expanded(
                  child: Center(
                    child: Text('No results found.',
                        style: TextStyle(color: Colors.grey)),
                  ),
                )
              else
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final isWide = constraints.maxWidth > 600;
                      return GridView.builder(
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: isWide ? 2 : 1,
                          crossAxisSpacing: 10,
                          mainAxisSpacing: 10,
                          childAspectRatio: isWide ? 2.2 : 2.5,
                        ),
                        itemCount: userResults.length,
                        itemBuilder: (context, index) {
                          final result = userResults[index];
                          final score = result['score'] is String
                              ? int.tryParse(result['score'] ?? '0') ?? 0
                              : result['score'] ?? 0;
                          final totalQuestions =
                          result['total_questions'] is String
                              ? int.tryParse(result['total_questions'] ?? '0') ??
                              0
                              : result['total_questions'] ?? 0;
                          final percentage =
                          (totalQuestions > 0 && score != null)
                              ? (score / totalQuestions) * 100
                              : 0;
                          final level = _getLevel(percentage.toDouble());
                          final String userName = result['user_name'] ?? '';
                          final String email = result['email'] ?? '';
                          final String userId =
                              result['user_id']?.toString() ?? '';

                          return Card(
                            color: Colors.grey[100],
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            margin: EdgeInsets.zero,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 8),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    userName,
                                    style: const TextStyle(
                                      color: Colors.black, // Ensure text is visible on black
                                      fontSize: 13,
                                      fontWeight: FontWeight.bold,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    email,
                                    style: const TextStyle(
                                      color: Colors.black, // Grey for readability
                                      fontSize: 11,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 6),
                                  Row(
                                    mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                    children: [
                                      Flexible(
                                        child: Text(
                                          'Score: $score/$totalQuestions',
                                          style: TextStyle(
                                            color: (score == totalQuestions)
                                                ? Colors.green
                                                : Colors.red,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 12,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      Text(
                                        '${percentage.toStringAsFixed(2)}%',
                                        style: const TextStyle(
                                          color: Colors.black, // Ensure text is visible on black
                                          fontSize: 12,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'Level: $level',
                                    style: const TextStyle(
                                      color: Colors.black, // Ensure text is visible on black
                                      fontSize: 12,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  Align(
                                    alignment: Alignment.bottomRight,
                                    child: IconButton(
                                      icon: const Icon(Icons.delete,
                                          color: Colors.red, size: 20),
                                      onPressed: () => _deleteUserResult(userId),
                                      padding: EdgeInsets.zero,
                                      constraints: const BoxConstraints(),
                                      iconSize: 20,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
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