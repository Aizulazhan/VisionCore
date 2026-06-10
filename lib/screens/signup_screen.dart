import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../services/auth_service.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _matricController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  String _selectedRole =
      'student'; // 'student', 'registrar', 'pusat_adab', 'treasury'
  String? _selectedProgramme;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  // List of standard UMPSA programmes
  final List<String> _programmes = [
    'Bachelor of Computer Science (Software Engineering) with Honors',
    'Bachelor of Computer Science (Computer Systems & Networking) with Honors',
    'Bachelor of Computer Science (Multimedia & Graphic Design) with Honors',
    'Bachelor of Computer Science (Cyber Security) with Honors',
    'Bachelor of Business Technology with Honors',
  ];

  @override
  void dispose() {
    _nameController.dispose();
    _matricController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final authService = Provider.of<AuthService>(context, listen: false);

    // Default programme to N/A for staff roles
    final String programmeValue = _selectedRole == 'student'
        ? (_selectedProgramme ?? '')
        : 'N/A';

    final error = await authService.signUp(
      name: _nameController.text.trim(),
      matricId: _matricController.text.trim(),
      email: _emailController.text.trim(),
      programme: programmeValue,
      password: _passwordController.text,
      role: _selectedRole,
    );

    if (mounted) {
      if (error != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.error_outline, color: Colors.white),
                const SizedBox(width: 8),
                Expanded(child: Text(error)),
              ],
            ),
            backgroundColor: Colors.red[700],
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: const [
                Icon(Icons.check_circle, color: Colors.white),
                SizedBox(width: 8),
                Text('Account registered successfully!'),
              ],
            ),
            backgroundColor: const Color(0xFF00ACB8),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        );

        // Redirect to the correct dashboard based on role
        if (_selectedRole == 'student') {
          Navigator.pushNamedAndRemoveUntil(
            context,
            '/dashboard',
            (route) => false,
          );
        } else if (_selectedRole == 'registrar') {
          Navigator.pushNamedAndRemoveUntil(
            context,
            '/registrar-dashboard',
            (route) => false,
          );
        } else if (_selectedRole == 'pusat_adab') {
          Navigator.pushNamedAndRemoveUntil(
            context,
            '/pusat-adab-dashboard',
            (route) => false,
          );
        } else if (_selectedRole == 'treasury') {
          Navigator.pushNamedAndRemoveUntil(
            context,
            '/treasury-dashboard',
            (route) => false,
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final authService = Provider.of<AuthService>(context);

    return Scaffold(
      body: Stack(
        children: [
          // Gradient Background
          Container(
            height: size.height,
            width: size.width,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Color(0xFF003D7C), // Deep UMPSA Blue
                  Color(0xFF00838F), // Darker Pacific Teal
                  Color(0xFF00ACB8), // Pacific Teal
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24.0,
                  vertical: 16.0,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Heading
                    Text(
                      'Create Account',
                      style: GoogleFonts.outfit(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Join VisionCore Management System',
                      style: GoogleFonts.inter(
                        fontSize: 15,
                        color: Colors.white.withValues(alpha: 0.85),
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 24),

                    // Main Container Card
                    Container(
                      padding: const EdgeInsets.all(24.0),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.95),
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.2),
                            blurRadius: 15,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // Role Selection Dropdown
                            DropdownButtonFormField<String>(
                              initialValue: _selectedRole,
                              style: GoogleFonts.inter(
                                color: Colors.black,
                                fontSize: 14.5,
                              ),
                              decoration: InputDecoration(
                                prefixIcon: const Icon(
                                  Icons.supervised_user_circle_outlined,
                                  color: Color(0xFF003D7C),
                                ),
                                labelText: 'Register As (Role)',
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                contentPadding: const EdgeInsets.symmetric(
                                  vertical: 16,
                                ),
                              ),
                              items: const [
                                DropdownMenuItem(
                                  value: 'student',
                                  child: Text('Student'),
                                ),
                                DropdownMenuItem(
                                  value: 'registrar',
                                  child: Text('Registrar (Staff)'),
                                ),
                                DropdownMenuItem(
                                  value: 'pusat_adab',
                                  child: Text('Pusat Adab (Staff)'),
                                ),
                                DropdownMenuItem(
                                  value: 'treasury',
                                  child: Text('Treasury (Staff)'),
                                ),
                              ],
                              onChanged: (val) {
                                setState(() {
                                  _selectedRole = val ?? 'student';
                                });
                              },
                            ),
                            const SizedBox(height: 16),

                            // Full Name
                            TextFormField(
                              controller: _nameController,
                              style: GoogleFonts.inter(fontSize: 14.5),
                              decoration: InputDecoration(
                                prefixIcon: const Icon(
                                  Icons.person_outline,
                                  color: Color(0xFF003D7C),
                                ),
                                labelText: 'Full Name',
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                contentPadding: const EdgeInsets.symmetric(
                                  vertical: 16,
                                ),
                              ),
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return 'Please enter your full name';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 16),

                            // Matric ID / Staff ID (Conditional Label and validation)
                            TextFormField(
                              controller: _matricController,
                              style: GoogleFonts.inter(fontSize: 14.5),
                              decoration: InputDecoration(
                                prefixIcon: Icon(
                                  _selectedRole == 'student'
                                      ? Icons.badge_outlined
                                      : Icons.work_outline,
                                  color: const Color(0xFF003D7C),
                                ),
                                labelText: _selectedRole == 'student'
                                    ? 'Matric ID'
                                    : 'Staff ID',
                                hintText: _selectedRole == 'student'
                                    ? 'e.g. CB21045'
                                    : 'e.g. ST1002',
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                contentPadding: const EdgeInsets.symmetric(
                                  vertical: 16,
                                ),
                              ),
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return _selectedRole == 'student'
                                      ? 'Please enter your Matric ID'
                                      : 'Please enter your Staff ID';
                                }

                                if (_selectedRole == 'student') {
                                  final matricRegex = RegExp(
                                    r'^[A-Za-z]{2}\d{5}$',
                                  );
                                  if (!matricRegex.hasMatch(value.trim())) {
                                    return 'Matric ID format should be e.g. CB21045';
                                  }
                                } else {
                                  final staffRegex = RegExp(r'^[A-Za-z]+\d+$');
                                  if (!staffRegex.hasMatch(value.trim())) {
                                    return 'Staff ID format should be e.g. ST1002';
                                  }
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 16),

                            // Email
                            TextFormField(
                              controller: _emailController,
                              keyboardType: TextInputType.emailAddress,
                              style: GoogleFonts.inter(fontSize: 14.5),
                              decoration: InputDecoration(
                                prefixIcon: const Icon(
                                  Icons.email_outlined,
                                  color: Color(0xFF003D7C),
                                ),
                                labelText: 'Email Address',
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                contentPadding: const EdgeInsets.symmetric(
                                  vertical: 16,
                                ),
                              ),
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return 'Please enter your email';
                                }
                                final emailRegExp = RegExp(
                                  r'^[^@]+@[^@]+\.[^@]+',
                                );
                                if (!emailRegExp.hasMatch(value.trim())) {
                                  return 'Please enter a valid email';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 16),

                            // Programme Dropdown (Only visible for students)
                            if (_selectedRole == 'student') ...[
                              DropdownButtonFormField<String>(
                                initialValue: _selectedProgramme,
                                style: GoogleFonts.inter(
                                  color: Colors.black,
                                  fontSize: 13.5,
                                ),
                                isExpanded: true,
                                decoration: InputDecoration(
                                  prefixIcon: const Icon(
                                    Icons.school_outlined,
                                    color: Color(0xFF003D7C),
                                  ),
                                  labelText: 'Programme',
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  contentPadding: const EdgeInsets.symmetric(
                                    vertical: 16,
                                  ),
                                ),
                                items: _programmes.map((String prog) {
                                  return DropdownMenuItem<String>(
                                    value: prog,
                                    child: Text(
                                      prog,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  );
                                }).toList(),
                                onChanged: (newValue) {
                                  setState(() {
                                    _selectedProgramme = newValue;
                                  });
                                },
                                validator: (value) =>
                                    _selectedRole == 'student' && value == null
                                    ? 'Please select your programme'
                                    : null,
                              ),
                              const SizedBox(height: 16),
                            ],

                            // Password
                            TextFormField(
                              controller: _passwordController,
                              obscureText: _obscurePassword,
                              style: GoogleFonts.inter(fontSize: 14.5),
                              decoration: InputDecoration(
                                prefixIcon: const Icon(
                                  Icons.lock_outline,
                                  color: Color(0xFF003D7C),
                                ),
                                suffixIcon: IconButton(
                                  icon: Icon(
                                    _obscurePassword
                                        ? Icons.visibility_off
                                        : Icons.visibility,
                                    color: Colors.grey[600],
                                  ),
                                  onPressed: () {
                                    setState(() {
                                      _obscurePassword = !_obscurePassword;
                                    });
                                  },
                                ),
                                labelText: 'Password',
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                contentPadding: const EdgeInsets.symmetric(
                                  vertical: 16,
                                ),
                              ),
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Please enter a password';
                                }
                                if (value.length < 6) {
                                  return 'Password must be at least 6 characters';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 16),

                            // Confirm Password
                            TextFormField(
                              controller: _confirmPasswordController,
                              obscureText: _obscureConfirmPassword,
                              style: GoogleFonts.inter(fontSize: 14.5),
                              decoration: InputDecoration(
                                prefixIcon: const Icon(
                                  Icons.lock_clock_outlined,
                                  color: Color(0xFF003D7C),
                                ),
                                suffixIcon: IconButton(
                                  icon: Icon(
                                    _obscureConfirmPassword
                                        ? Icons.visibility_off
                                        : Icons.visibility,
                                    color: Colors.grey[600],
                                  ),
                                  onPressed: () {
                                    setState(() {
                                      _obscureConfirmPassword =
                                          !_obscureConfirmPassword;
                                    });
                                  },
                                ),
                                labelText: 'Confirm Password',
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                contentPadding: const EdgeInsets.symmetric(
                                  vertical: 16,
                                ),
                              ),
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Please confirm your password';
                                }
                                if (value != _passwordController.text) {
                                  return 'Passwords do not match';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 24),

                            // Sign Up Button
                            ElevatedButton(
                              onPressed: authService.isLoading ? null : _submit,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF003D7C),
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 16,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                elevation: 2,
                              ),
                              child: authService.isLoading
                                  ? const SizedBox(
                                      height: 20,
                                      width: 20,
                                      child: CircularProgressIndicator(
                                        color: Colors.white,
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : Text(
                                      'REGISTER',
                                      style: GoogleFonts.outfit(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Back to Login
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Already have an account? ',
                          style: GoogleFonts.inter(color: Colors.white70),
                        ),
                        GestureDetector(
                          onTap: () {
                            Navigator.pop(context);
                          },
                          child: Text(
                            'Log In',
                            style: GoogleFonts.inter(
                              color: const Color(0xFFFFA000),
                              fontWeight: FontWeight.bold,
                              decoration: TextDecoration.underline,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
