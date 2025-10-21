import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart'; // Import shared_preferences

// Import all your pages
import 'login_page.dart';
import 'add_admin.dart';
import 'fetch_admins.dart';

import 'manage_users_page.dart';
import 'reviews.dart';
import 'results.dart';
import 'manage_iqquestions.dart';
import 'add_iqquestions.dart';
import 'edit_iqquestions.dart';
import 'training_logic.dart';
import 'manage_math.dart';
import 'add_mathquestions.dart';
import 'manage_pattern.dart';
import 'add_pattern_questions.dart';
import 'manage_deduction.dart';
import 'add_deduction_questions.dart';

// Make main an async function
void main() async {
  WidgetsFlutterBinding.ensureInitialized(); // Required to use SharedPreferences before runApp

  final SharedPreferences prefs = await SharedPreferences.getInstance();
  final bool isLoggedIn = prefs.getBool('isLoggedIn') ?? false; // Check if user is logged in

  runApp(MyApp(isLoggedIn: isLoggedIn));
}

class MyApp extends StatelessWidget {
  final bool isLoggedIn; // Pass login status to MyApp

  const MyApp({super.key, required this.isLoggedIn});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SmartMind Admin',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primaryColor: const Color(0xFF007BFF),
        scaffoldBackgroundColor: Colors.white,
        colorScheme: ColorScheme.fromSwatch().copyWith(
          secondary: Colors.black,
        ),
        textTheme: const TextTheme(
          bodyMedium: TextStyle(color: Colors.black),
          bodyLarge: TextStyle(color: Colors.black),
          titleLarge: TextStyle(color: Color(0xFF007BFF), fontWeight: FontWeight.bold),
          titleMedium: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        cardColor: Colors.grey[200],
        iconTheme: const IconThemeData(color: Colors.black),
        appBarTheme: AppBarTheme(
          backgroundColor: Colors.grey[800],
          titleTextStyle: const TextStyle(color: Colors.white, fontSize: 20),
          iconTheme: const IconThemeData(color: Colors.white),
        ),
        drawerTheme: DrawerThemeData(
          backgroundColor: Colors.grey[800],
        ),
      ),
      // Set the initial home based on isLoggedIn status
      home: isLoggedIn ? const AdminPanel() : const LoginPage(),
      routes: {
        '/login': (context) => const LoginPage(),
        '/admin_panel': (context) => const AdminPanel(),
        '/manage_users': (context) => const ManageUsersScreen(),
        '/reviews': (context) => const UserReviewsScreen(),
        '/manage_iqquestions': (context) => const ManageIQQuestionsScreen(),
        '/add_question': (context) => const AddQuestionScreen(),
        '/resultsAdmin': (context) => const UserResultsScreen(),
        '/training_logic': (context) => const TrainingResultsScreen(),
        '/manage_math': (context) => ManageMath(),
        '/manage_pattern': (context) => const ManagePattern(),
        '/manage_deduction': (context) => const ManageDeduction(),
        '/add_logic': (context) => const AddEditMathQuestionScreen(),
        '/add_deduction': (context) => const AddEditDeductionQuestionScreen(),
        '/add_pattern': (context) => const AddEditPatternQuestionScreen(),
        '/add_admin': (context) => const AddAdminPage(),
        '/view_admins': (context) => const ViewAdminsPage(),
      },
    );
  }
}

class AdminPanel extends StatefulWidget {
  const AdminPanel({super.key});

  @override
  State<AdminPanel> createState() => _AdminPanelState();
}

class _AdminPanelState extends State<AdminPanel> {
  Widget _currentContent = const AdminDashboardContent();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  void _navigateTo(String route, {Object? arguments}) {
    if (route != '/logout' && route != '/edit_question') {
      setState(() {
        switch (route) {
          case '/':
            _currentContent = const AdminDashboardContent();
            break;
          case '/manage_users':
            _currentContent = const ManageUsersScreen();
            break;
          case '/reviews':
            _currentContent = const UserReviewsScreen();
            break;
          case '/manage_iqquestions':
            _currentContent = const ManageIQQuestionsScreen();
            break;
          case '/add_question':
            _currentContent = const AddQuestionScreen();
            break;
          case '/resultsAdmin':
            _currentContent = const UserResultsScreen();
            break;
          case '/training_logic':
            _currentContent = const TrainingResultsScreen();
            break;
          case '/manage_math':
            _currentContent = ManageMath();
            break;
          case '/manage_pattern':
            _currentContent = const ManagePattern();
            break;
          case '/manage_deduction':
            _currentContent = const ManageDeduction();
            break;
          case '/add_logic':
            _currentContent = const AddEditMathQuestionScreen();
            break;
          case '/add_deduction':
            _currentContent = const AddEditDeductionQuestionScreen();
            break;
          case '/add_pattern':
            _currentContent = const AddEditPatternQuestionScreen();
            break;
          case '/add_admin':
            _currentContent = const AddAdminPage();
            break;
          case '/view_admins':
            _currentContent = const ViewAdminsPage();
            break;
          default:
            _currentContent = const AdminDashboardContent();
        }
      });
    }

    if (route == '/logout') {
      _logout(); // Call the new logout method
    } else if (route == '/edit_question' && arguments is Map<String, dynamic>) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => EditQuestionScreen(question: arguments)),
      );
    }

    if (_scaffoldKey.currentState?.isDrawerOpen ?? false) {
      Navigator.pop(context);
    }
  }

  // New logout method
  Future<void> _logout() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.clear(); // Clear all stored preferences
    print('User logged out. SharedPreferences cleared.');
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const LoginPage()),
          (Route<dynamic> route) => false, // Remove all routes from stack
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      appBar: AppBar(
        title: const Text('SmartMind Admin'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => _navigateTo('/logout'),
            tooltip: 'Logout',
          ),
        ],
      ),
      drawer: Drawer(
        child: Container(
          color: Theme.of(context).drawerTheme.backgroundColor,
          padding: const EdgeInsets.only(top: 60, left: 25, right: 25, bottom: 25),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  '🧠 SmartMind',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 22, color: Colors.white),
                ),
                const SizedBox(height: 40),
                _SidebarButton(
                  icon: FontAwesomeIcons.tachometerAlt,
                  label: 'Dashboard',
                  onTap: () {
                    _navigateTo('/');
                  },
                ),
                _SidebarButton(
                  icon: FontAwesomeIcons.usersCog,
                  label: 'Manage Users',
                  onTap: () {
                    _navigateTo('/manage_users');
                  },
                ),
                _SidebarButton(
                  icon: FontAwesomeIcons.star,
                  label: 'Users Reviews',
                  onTap: () {
                    _navigateTo('/reviews');
                  },
                ),
                const Divider(color: Colors.white54, height: 30, thickness: 1),
                _SidebarButton(
                  icon: FontAwesomeIcons.userPlus,
                  label: 'Add Admin',
                  onTap: () {
                    _navigateTo('/add_admin');
                  },
                ),
                _SidebarButton(
                  icon: FontAwesomeIcons.usersLine,
                  label: 'View Admins',
                  onTap: () {
                    _navigateTo('/view_admins');
                  },
                ),
                const Divider(color: Colors.white54, height: 30, thickness: 1),
                _SidebarButton(
                  icon: FontAwesomeIcons.brain,
                  label: 'IQ Tests',
                  onTap: () {
                    _navigateTo('/manage_iqquestions');
                  },
                ),
                _SidebarButton(
                  icon: FontAwesomeIcons.plusCircle,
                  label: 'Add Questions',
                  onTap: () {
                    _navigateTo('/add_question');
                  },
                ),
                _SidebarButton(
                  icon: FontAwesomeIcons.edit,
                  label: 'Edit IQ Questions',
                  onTap: () {
                    _navigateTo('/manage_iqquestions');
                  },
                ),
                _SidebarButton(
                  icon: FontAwesomeIcons.chartBar,
                  label: 'User Results IQ',
                  onTap: () {
                    _navigateTo('/resultsAdmin');
                  },
                ),
                _SidebarButton(
                  icon: FontAwesomeIcons.chartBar,
                  label: 'User Result for training',
                  onTap: () {
                    _navigateTo('/training_logic');
                  },
                ),
                const Divider(color: Colors.white54, height: 30, thickness: 1),
                _SidebarButton(
                  icon: FontAwesomeIcons.calculator,
                  label: 'Manage Math',
                  onTap: () {
                    _navigateTo('/manage_math');
                  },
                ),
                _SidebarButton(
                  icon: FontAwesomeIcons.shapes,
                  label: 'Manage Pattern',
                  onTap: () {
                    _navigateTo('/manage_pattern');
                  },
                ),
                _SidebarButton(
                  icon: FontAwesomeIcons.balanceScale,
                  label: 'Manage Deduction',
                  onTap: () {
                    _navigateTo('/manage_deduction');
                  },
                ),
                _SidebarButton(
                  icon: FontAwesomeIcons.plusCircle,
                  label: 'Add Math',
                  onTap: () {
                    _navigateTo('/add_logic');
                  },
                ),
                _SidebarButton(
                  icon: FontAwesomeIcons.plusCircle,
                  label: 'Add Deduction',
                  onTap: () {
                    _navigateTo('/add_deduction');
                  },
                ),
                _SidebarButton(
                  icon: FontAwesomeIcons.plusCircle,
                  label: 'Add Pattern',
                  onTap: () {
                    _navigateTo('/add_pattern');
                  },
                ),
                const SizedBox(height: 50),
                _SidebarButton(
                  icon: FontAwesomeIcons.signOutAlt,
                  label: 'Logout',
                  onTap: () {
                    _navigateTo('/logout');
                  },
                ),
              ],
            ),
          ),
        ),
      ),
      body: _currentContent,
    );
  }
}

class PlaceholderScreen extends StatelessWidget {
  final String title;
  const PlaceholderScreen({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        'This is the $title screen.',
        style: const TextStyle(fontSize: 24, color: Colors.black),
      ),
    );
  }
}

class _SidebarButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _SidebarButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 18),
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(6),
        ),
        child: Row(
          children: [
            Icon(icon, color: Colors.white70),
            const SizedBox(width: 12),
            Text(
              label,
              style: const TextStyle(color: Colors.white70, fontSize: 15),
            ),
          ],
        ),
      ),
    );
  }
}

class AdminDashboardContent extends StatefulWidget {
  const AdminDashboardContent({super.key});

  @override
  State<AdminDashboardContent> createState() => _AdminDashboardContentState();
}

class _AdminDashboardContentState extends State<AdminDashboardContent> {
  int _totalUsers = 0;
  int _totalIQQuestions = 0;
  int _totalMathQuestions = 0;
  int _totalPatternQuestions = 0;
  int _totalDeductionQuestions = 0;
  bool _isLoading = true;
  String _errorMessage = ''; // This will capture the first error encountered for simplicity

  @override
  void initState() {
    super.initState();
    _fetchDashboardData();
  }

  Future<void> _fetchDashboardData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = ''; // Clear error message before new fetches
    });

    try {
      await Future.wait([
        _fetchTotalUsers(),
        _fetchTotalIQQuestions(),
        _fetchTotalMathQuestions(),
        _fetchTotalPatternQuestions(),
        _fetchTotalDeductionQuestions(),
      ]);
    } catch (e) {
      // Catch any unhandled errors from Future.wait
      setState(() {
        _errorMessage = 'An error occurred during data fetching: $e';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _fetchTotalUsers() async {
    final Uri apiUrl = Uri.parse('http://localhost/isdFlutter/total_users.php');
    try {
      final response = await http.get(apiUrl);
      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        if (data.containsKey('total_users')) {
          setState(() {
            _totalUsers = int.tryParse(data['total_users'].toString()) ?? 0;
          });
        } else {
          print('JSON missing "total_users" field (Users): $data');
        }
      } else {
        print('Failed to fetch users: ${response.statusCode}');
      }
    } catch (error) {
      print('Network error (Users): $error');
    }
  }

  Future<void> _fetchTotalIQQuestions() async {
    // Correct URL as per your browser test
    final Uri apiUrl = Uri.parse('http://localhost/isdFlutter/fetch_total_iqtests.php');
    try {
      final response = await http.get(apiUrl);
      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        // Changed to 'total_questions' to match your PHP response
        if (data.containsKey('total_questions')) {
          setState(() {
            _totalIQQuestions = int.tryParse(data['total_questions'].toString()) ?? 0;
          });
        } else {
          // Updated print message for clarity
          print('JSON missing "total_questions" field (IQ Questions): $data');
        }
      } else {
        print('Failed to fetch IQ questions: ${response.statusCode}');
      }
    } catch (error) {
      print('Network error (IQ Questions): $error');
    }
  }

  Future<void> _fetchTotalMathQuestions() async {
    final Uri apiUrl = Uri.parse('http://localhost/isdFlutter/total_math_questions.php');
    try {
      final response = await http.get(apiUrl);
      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        if (data.containsKey('total_math_questions')) {
          setState(() {
            _totalMathQuestions = int.tryParse(data['total_math_questions'].toString()) ?? 0;
          });
        } else {
          print('JSON missing "total_math_questions" field (Math Questions): $data');
        }
      } else {
        print('Failed to fetch math questions: ${response.statusCode}');
      }
    } catch (error) {
      print('Network error (Math Questions): $error');
    }
  }

  Future<void> _fetchTotalPatternQuestions() async {
    final Uri apiUrl = Uri.parse('http://localhost/isdFlutter/total_pattern_questions.php');
    try {
      final response = await http.get(apiUrl);
      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        if (data.containsKey('total_pattern_questions')) {
          setState(() {
            _totalPatternQuestions = int.tryParse(data['total_pattern_questions'].toString()) ?? 0;
          });
        } else {
          print('JSON missing "total_pattern_questions" field (Pattern Questions): $data');
        }
      } else {
        print('Failed to fetch pattern questions: ${response.statusCode}');
      }
    } catch (error) {
      print('Network error (Pattern Questions): $error');
    }
  }

  Future<void> _fetchTotalDeductionQuestions() async {
    final Uri apiUrl = Uri.parse('http://localhost/isdFlutter/total_deduction_questions.php');
    try {
      final response = await http.get(apiUrl);
      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        if (data.containsKey('total_deduction_questions')) {
          setState(() {
            _totalDeductionQuestions = int.tryParse(data['total_deduction_questions'].toString()) ?? 0;
          });
        } else {
          print('JSON missing "total_deduction_questions" field (Deduction Questions): $data');
        }
      } else {
        print('Failed to fetch deduction questions: ${response.statusCode}');
      }
    } catch (error) {
      print('Network error (Deduction Questions): $error');
    }
  }


  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(30),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
              decoration: BoxDecoration(
                color: Colors.grey[200],
                borderRadius: BorderRadius.circular(10),
                boxShadow: [
                  BoxShadow(
                    color: Theme.of(context).primaryColor.withOpacity(0.1),
                    spreadRadius: 2,
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Text(
                'Welcome to SmartMind Admin 👩‍💼',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 24, color: Colors.black),
              ),
            ),
            const SizedBox(height: 13),
            LayoutBuilder(
              builder: (context, constraints) {
                // Determine card width for responsive layout
                double cardWidth = constraints.maxWidth > 900
                    ? (constraints.maxWidth - 60) / 4 // 4 cards in a row
                    : constraints.maxWidth > 600
                    ? (constraints.maxWidth - 40) / 2 // 2 cards in a row
                    : double.infinity; // 1 card in a row

                return Wrap(
                  spacing: 20.0,
                  runSpacing: 20.0,
                  children: [
                    SizedBox(
                      width: cardWidth,
                      child: _DashboardCard(
                        icon: FontAwesomeIcons.users,
                        title: 'Total Users',
                        value: _isLoading
                            ? 'Loading...'
                            : (_errorMessage.isNotEmpty ? 'Error' : '$_totalUsers'),
                      ),
                    ),
                    SizedBox(
                      width: cardWidth,
                      child: const _DashboardCard(
                        icon: FontAwesomeIcons.brain,
                        title: 'IQ Tests Status',
                        value: 'Level 1–3', // This is static, keep as is
                      ),
                    ),
                    SizedBox(
                      width: cardWidth,
                      child: _DashboardCard(
                        icon: FontAwesomeIcons.questionCircle,
                        title: 'Total IQ Questions',
                        value: _isLoading
                            ? 'Loading...'
                            : (_errorMessage.isNotEmpty ? 'Error' : '$_totalIQQuestions Questions'),
                      ),
                    ),
                    SizedBox(
                      width: cardWidth,
                      child: _DashboardCard(
                        icon: FontAwesomeIcons.calculator,
                        title: 'Total Math Questions',
                        value: _isLoading
                            ? 'Loading...'
                            : (_errorMessage.isNotEmpty ? 'Error' : '$_totalMathQuestions Questions'),
                      ),
                    ),
                    SizedBox(
                      width: cardWidth,
                      child: _DashboardCard(
                        icon: FontAwesomeIcons.shapes,
                        title: 'Total Pattern Questions',
                        value: _isLoading
                            ? 'Loading...'
                            : (_errorMessage.isNotEmpty ? 'Error' : '$_totalPatternQuestions Questions'),
                      ),
                    ),
                    SizedBox(
                      width: cardWidth,
                      child: _DashboardCard(
                        icon: FontAwesomeIcons.balanceScale,
                        title: 'Total Deduction Questions',
                        value: _isLoading
                            ? 'Loading...'
                            : (_errorMessage.isNotEmpty ? 'Error' : '$_totalDeductionQuestions Questions'),
                      ),
                    ),
                  ],
                );
              },
            ),
            if (_errorMessage.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 20.0),
                child: Text(
                  'Dashboard Error: $_errorMessage',
                  style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
                ),
              ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}

class _DashboardCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;

  const _DashboardCard({
    required this.icon,
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(10),
        boxShadow: const [
          BoxShadow(
            // Changed color to a more intense blue shade
            color: Color.fromARGB(100, 0, 0, 255), // More intense blue with higher opacity
            spreadRadius: 2,
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            size: 28,
            color: Colors.black,
          ),
          const SizedBox(height: 10),
          Text(
            title,
            style: Theme.of(context).textTheme.titleMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontSize: 16),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}