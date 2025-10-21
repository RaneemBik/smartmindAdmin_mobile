import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class UserReviewsScreen extends StatefulWidget {
  const UserReviewsScreen({super.key});

  @override
  State<UserReviewsScreen> createState() => _UserReviewsScreenState();
}

class _UserReviewsScreenState extends State<UserReviewsScreen> {
  List<dynamic> reviews = [];
  List<dynamic> filteredReviews = [];
  bool _isLoading = true;
  String? _errorMessage;
  String _searchQuery = '';

  final String _fetchReviewsUrl = 'http://localhost/isdFlutter/fetch_reviews.php';
  final String _deleteReviewBaseUrl = 'http://localhost/isdFlutter/manage_feedbacks.php';


  @override
  void initState() {
    super.initState();
    _fetchReviews();
  }

  Future<void> _fetchReviews() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final response = await http.get(Uri.parse(_fetchReviewsUrl));

      if (response.statusCode == 200) {
        final dynamic responseData = jsonDecode(response.body);
        if (responseData is List<dynamic>) {
          setState(() {
            reviews = responseData;
            filteredReviews = responseData;
            _isLoading = false;
          });
        } else if (responseData is Map<String, dynamic> && responseData['error'] != null) {
          setState(() {
            _errorMessage = responseData['error'];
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
          _errorMessage = 'Failed to load reviews. Status code: ${response.statusCode}';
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

  // --- NEW: Delete Review Method ---
  Future<void> _deleteReview(String reviewId) async {
    final bool? confirm = await showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Confirm Deletion'),
          content: const Text('Are you sure you want to delete this review? This action cannot be undone.'),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(true),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirm == true) {
      setState(() {
        _isLoading = true; // Show loading indicator during deletion
      });
      try {
        final response = await http.delete(
          Uri.parse('$_deleteReviewBaseUrl?id=$reviewId'),
          headers: <String, String>{
            'Content-Type': 'application/json; charset=UTF-8',
          },
        );

        if (response.statusCode == 200) {
          final Map<String, dynamic> responseData = jsonDecode(response.body);
          if (responseData['success']) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Review deleted successfully!')),
            );
            _fetchReviews(); // Refresh the list after successful deletion
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Failed to delete review: ${responseData['message']}')),
            );
          }
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Failed to delete review. Server error: ${response.statusCode}')),
          );
        }
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error deleting review: $e')),
        );
      } finally {
        setState(() {
          _isLoading = false; // Hide loading indicator
        });
      }
    }
  }


  void _filterSearch(String query) {
    final lowerQuery = query.toLowerCase();
    setState(() {
      _searchQuery = query;
      filteredReviews = reviews.where((review) {
        final name = review['name']?.toLowerCase() ?? '';
        final email = review['email']?.toLowerCase() ?? '';
        return name.contains(lowerQuery) || email.contains(lowerQuery);
      }).toList();
    });
  }

  String _formatDateTime(String dateTimeString) {
    try {
      final dateTime = DateTime.parse(dateTimeString).toLocal();
      final year = dateTime.year;
      final month = _getMonthName(dateTime.month);
      final day = dateTime.day;
      final hour = dateTime.hour % 12 == 0 ? 12 : dateTime.hour % 12;
      final minute = dateTime.minute.toString().padLeft(2, '0');
      final period = dateTime.hour < 12 ? 'AM' : 'PM';
      return '$month $day, $year, $hour:$minute $period';
    } catch (e) {
      return 'Invalid Date';
    }
  }

  String _getMonthName(int month) {
    const months = [
      '', 'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December'
    ];
    return months[month];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F2F5),
      appBar: AppBar(
        title: const Text('Users Feedbacks', style: TextStyle(color: Color(0xFF007BFF))),
        backgroundColor: const Color(0xFF1c1c1c),
        iconTheme: const IconThemeData(color: Color(0xFF007BFF)),
        automaticallyImplyLeading: false, // Removes the back arrow
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage != null
          ? Center(child: Text(_errorMessage!))
          : LayoutBuilder(
        builder: (context, constraints) {
          final maxWidth = constraints.maxWidth > 600 ? 600.0 : constraints.maxWidth * 0.95;
          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: maxWidth),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 20),
                    TextField(
                      decoration: InputDecoration(
                        hintText: 'Search by name or email...',
                        prefixIcon: const Icon(Icons.search),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        fillColor: Colors.white,
                        filled: true,
                      ),
                      onChanged: _filterSearch,
                    ),
                    const SizedBox(height: 20),
                    if (filteredReviews.isEmpty)
                      const Center(
                        child: Text('No reviews found.', style: TextStyle(color: Colors.grey)),
                      )
                    else
                      Column(
                        children: filteredReviews.map((review) {
                          final formattedDate = _formatDateTime(review['created_at']);
                          final reviewId = review['id']?.toString(); // Ensure ID is a string

                          return Container(
                            width: double.infinity,
                            margin: const EdgeInsets.symmetric(vertical: 10),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.1),
                                  blurRadius: 10,
                                  offset: const Offset(0, 5),
                                ),
                              ],
                            ),
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row( // Wrap review details in a Row to place delete icon
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        'Name: ${review['name'] ?? ''}',
                                        style: const TextStyle(
                                            color: Colors.blue, fontWeight: FontWeight.bold),
                                      ),
                                    ),
                                    if (reviewId != null) // Only show delete button if ID exists
                                      IconButton(
                                        icon: const Icon(Icons.delete, color: Colors.red),
                                        onPressed: () => _deleteReview(reviewId),
                                        tooltip: 'Delete Review',
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Email: ${review['email'] ?? ''}',
                                  style: const TextStyle(color: Colors.black87),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Message: ${review['message'] ?? ''}',
                                  style: const TextStyle(color: Colors.black87),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Submitted At: $formattedDate',
                                  style: const TextStyle(color: Colors.black54, fontSize: 12),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}