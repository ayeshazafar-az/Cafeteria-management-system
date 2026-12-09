import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/providers/cafeteria_data_provider.dart';
import '../../../core/providers/theme_provider.dart';
import '../../admin/screens/admin_dashboard_screen.dart';
import '../../student/screens/student_main_screen.dart';
import '../../vendor/screens/vendor_main_screen.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _stallNameController = TextEditingController();
  final _stallDescriptionController = TextEditingController();
  final _cnicController = TextEditingController();

  bool _isLoginMode = true;
  bool _obscurePassword = true;
  bool _isSubmitting = false;
  String _selectedRole = 'student';
  String _selectedCategory = 'Fast Food';

  final List<String> _categories = const [
    'Fast Food',
    'Desi & Rice',
    'Snacks & Sides',
    'Tea & Coffee',
    'Fresh Juices & Drinks',
  ];

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _stallNameController.dispose();
    _stallDescriptionController.dispose();
    _cnicController.dispose();
    super.dispose();
  }

  void _navigateByRole(String role) {
    Widget destination;
    switch (role) {
      case 'vendor':
        destination = const VendorMainScreen();
        break;
      case 'admin':
        destination = const AdminDashboardScreen();
        break;
      default:
        destination = const StudentMainScreen();
    }

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => destination),
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);
    final dataProvider = context.read<CafeteriaDataProvider>();

    if (_isLoginMode) {
      final user = await dataProvider.login(
        email: _emailController.text,
        password: _passwordController.text,
      );

      if (!mounted) return;
      setState(() => _isSubmitting = false);

      if (user == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Invalid email or password. Register an account first if you are new.',
            ),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      _navigateByRole(user.role);
    } else {
      final error = await dataProvider.registerUser(
        fullName: _nameController.text,
        email: _emailController.text,
        password: _passwordController.text,
        role: _selectedRole,
        stallName:
            _selectedRole == 'vendor' ? _stallNameController.text : null,
        stallCategory: _selectedRole == 'vendor' ? _selectedCategory : null,
        stallDescription:
            _selectedRole == 'vendor' ? _stallDescriptionController.text : null,
        cnic: _selectedRole == 'vendor' ? _cnicController.text : null,
      );

      if (!mounted) return;
      setState(() => _isSubmitting = false);

      if (error != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error), backgroundColor: Colors.red),
        );
        return;
      }

      if (_selectedRole == 'vendor') {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Vendor account created! Your stall application is pending Super Admin approval.',
            ),
          ),
        );
      }

      _navigateByRole(_selectedRole);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primaryColor = theme.colorScheme.primary;
    final registeredCount = context.watch<CafeteriaDataProvider>().users.length;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          Consumer<ThemeProvider>(
            builder: (context, themeProvider, _) {
              final isDark = themeProvider.themeMode == ThemeMode.dark;
              return IconButton(
                tooltip: isDark ? 'Switch to Light Mode' : 'Switch to Dark Mode',
                icon: Icon(
                  isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
                ),
                onPressed: () => themeProvider.toggleTheme(!isDark),
              );
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Icon(
                          Icons.restaurant_rounded,
                          size: 46,
                          color: primaryColor,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Campus Cafeteria',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _isLoginMode
                              ? 'Sign in with your registered account'
                              : 'Create a real Student, Vendor, or Admin account',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 20),
                        SegmentedButton<bool>(
                          segments: const [
                            ButtonSegment<bool>(
                              value: true,
                              label: Text('Sign In'),
                              icon: Icon(Icons.login_rounded),
                            ),
                            ButtonSegment<bool>(
                              value: false,
                              label: Text('Register'),
                              icon: Icon(Icons.person_add_alt_1_rounded),
                            ),
                          ],
                          selected: {_isLoginMode},
                          onSelectionChanged: (selection) {
                            setState(() {
                              _isLoginMode = selection.first;
                            });
                          },
                        ),
                        const SizedBox(height: 20),
                        if (!_isLoginMode) ...[
                          Text(
                            'Select Account Role',
                            style: theme.textTheme.labelLarge?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 8),
                          SegmentedButton<String>(
                            segments: const [
                              ButtonSegment<String>(
                                value: 'student',
                                label: Text('Student'),
                              ),
                              ButtonSegment<String>(
                                value: 'vendor',
                                label: Text('Vendor'),
                              ),
                              ButtonSegment<String>(
                                value: 'admin',
                                label: Text('Admin'),
                              ),
                            ],
                            selected: {_selectedRole},
                            onSelectionChanged: (selection) {
                              setState(() {
                                _selectedRole = selection.first;
                              });
                            },
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _nameController,
                            textInputAction: TextInputAction.next,
                            decoration: const InputDecoration(
                              labelText: 'Full Name',
                              prefixIcon: Icon(Icons.person_outline_rounded),
                            ),
                            validator: (val) {
                              if (!_isLoginMode &&
                                  (val == null || val.trim().isEmpty)) {
                                return 'Enter your full name';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 14),
                        ],
                        TextFormField(
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                          decoration: const InputDecoration(
                            labelText: 'Email Address',
                            prefixIcon: Icon(Icons.email_outlined),
                          ),
                          validator: (val) {
                            if (val == null ||
                                val.trim().isEmpty ||
                                !val.contains('@')) {
                              return 'Enter a valid email address';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 14),
                        TextFormField(
                          controller: _passwordController,
                          obscureText: _obscurePassword,
                          textInputAction: _selectedRole == 'vendor' &&
                                  !_isLoginMode
                              ? TextInputAction.next
                              : TextInputAction.done,
                          decoration: InputDecoration(
                            labelText: 'Password',
                            prefixIcon: const Icon(Icons.lock_outline_rounded),
                            suffixIcon: IconButton(
                              icon: Icon(
                                _obscurePassword
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined,
                              ),
                              onPressed: () {
                                setState(
                                  () => _obscurePassword = !_obscurePassword,
                                );
                              },
                            ),
                          ),
                          validator: (val) {
                            if (val == null || val.length < 6) {
                              return 'Password must be at least 6 characters';
                            }
                            return null;
                          },
                        ),
                        if (!_isLoginMode && _selectedRole == 'vendor') ...[
                          const SizedBox(height: 18),
                          const Divider(),
                          const SizedBox(height: 8),
                          Text(
                            'Stall Application Details',
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: _stallNameController,
                            decoration: const InputDecoration(
                              labelText: 'Stall / Shop Name',
                              prefixIcon: Icon(Icons.storefront_outlined),
                            ),
                            validator: (val) {
                              if (_selectedRole == 'vendor' &&
                                  (val == null || val.trim().isEmpty)) {
                                return 'Enter your cafeteria stall name';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 12),
                          DropdownButtonFormField<String>(
                            initialValue: _selectedCategory,
                            decoration: const InputDecoration(
                              labelText: 'Primary Cuisine Category',
                              prefixIcon: Icon(Icons.category_outlined),
                            ),
                            items: _categories
                                .map(
                                  (cat) => DropdownMenuItem(
                                    value: cat,
                                    child: Text(cat),
                                  ),
                                )
                                .toList(),
                            onChanged: (val) {
                              if (val != null) {
                                setState(() => _selectedCategory = val);
                              }
                            },
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: _cnicController,
                            decoration: const InputDecoration(
                              labelText: 'Owner CNIC (e.g. 61101-1234567-1)',
                              prefixIcon: Icon(Icons.badge_outlined),
                            ),
                            validator: (val) {
                              if (_selectedRole == 'vendor' &&
                                  (val == null || val.trim().isEmpty)) {
                                return 'CNIC is required for stall verification';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: _stallDescriptionController,
                            maxLines: 2,
                            decoration: const InputDecoration(
                              labelText: 'Short Stall Description',
                              prefixIcon: Icon(Icons.description_outlined),
                            ),
                          ),
                        ],
                        const SizedBox(height: 22),
                        ElevatedButton(
                          onPressed: _isSubmitting ? null : _submit,
                          child: _isSubmitting
                              ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : Text(
                                  _isLoginMode
                                      ? 'Sign In to Portal'
                                      : 'Create Account & Enter',
                                ),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          registeredCount == 0
                              ? 'No accounts registered yet — switch to Register to create your first Admin, Vendor, or Student account.'
                              : '$registeredCount registered ${registeredCount == 1 ? 'user' : 'users'} saved locally.',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
