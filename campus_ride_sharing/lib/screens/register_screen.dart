import 'package:flutter/material.dart';

import '../routes/app_routes.dart';
import '../services/auth_service.dart';
import '../widgets/common_widgets.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  static const Color navy = Color(0xFF142D4E);
  static const Color blue = Color(0xFF2864A5);
  static const Color background = Color(0xFFF4F6FA);
  static const Color grey = Color(0xFF78869A);

  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();

  String? _gender;
  String? _role;

  bool _hidePassword = true;
  bool _hideConfirmPassword = true;
  bool _isLoading = false;
  bool _isGoogleLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;

    final gender = _gender;
    final role = _role;

    if (gender == null || role == null) return;

    setState(() => _isLoading = true);

    final error = await AuthService.register(
      name: _nameController.text.trim(),
      email: _emailController.text.trim(),
      gender: gender,
      role: role,
      password: _passwordController.text,
    );

    if (!mounted) return;

    setState(() => _isLoading = false);

    if (error != null) {
      showMessage(context, error);
      return;
    }

    Navigator.pushNamedAndRemoveUntil(
      context,
      AppRoutes.home,
      (route) => false,
    );
  }

  Future<void> _registerWithGoogle() async {
    if (_isGoogleLoading || _isLoading) return;

    setState(() => _isGoogleLoading = true);

    final error = await AuthService.registerWithGoogle(
      gender: 'Male',
      role: 'Passenger',
    );

    if (!mounted) return;

    setState(() => _isGoogleLoading = false);

    if (error != null) {
      showMessage(context, error);
      return;
    }

    Navigator.pushNamedAndRemoveUntil(
      context,
      AppRoutes.home,
      (route) => false,
    );
  }

  Widget _buildSectionLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Text(
        label,
        style: const TextStyle(
          color: navy,
          fontSize: 13,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  InputDecoration _decoration({
    required String hint,
    required IconData icon,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(
        color: grey,
        fontSize: 13,
      ),
      prefixIcon: Icon(
        icon,
        color: blue,
        size: 21,
      ),
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: const Color(0xFFF8FAFD),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 15,
        vertical: 17,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(
          color: Color(0xFFE5EAF1),
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(
          color: Color(0xFFE5EAF1),
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(
          color: blue,
          width: 1.5,
        ),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(color: Colors.red),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(color: Colors.red),
      ),
    );
  }

  Widget _buildGoogleButton() {
    return SizedBox(
      height: 53,
      child: OutlinedButton(
        onPressed:
            (_isLoading || _isGoogleLoading) ? null : _registerWithGoogle,
        style: OutlinedButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: navy,
          side: const BorderSide(
            color: Color(0xFFDCE3EC),
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(13),
          ),
        ),
        child: _isGoogleLoading
            ? const SizedBox(
                height: 22,
                width: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: navy,
                ),
              )
            : const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'G',
                    style: TextStyle(
                      color: Color(0xFF4285F4),
                      fontSize: 23,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(width: 12),
                  Text(
                    'Continue with Google',
                    style: TextStyle(
                      color: navy,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _buildFormCard(bool isBusy) {
    return Container(
      padding: const EdgeInsets.all(19),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: const Color(0xFFE8EDF4),
        ),
        boxShadow: [
          BoxShadow(
            color: navy.withValues(alpha: 0.035),
            blurRadius: 18,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildSectionLabel('Full Name'),
          TextFormField(
            controller: _nameController,
            enabled: !isBusy,
            textCapitalization: TextCapitalization.words,
            validator: validateRequired,
            decoration: _decoration(
              hint: 'Enter your full name',
              icon: Icons.person_outline_rounded,
            ),
          ),
          const SizedBox(height: 19),
          _buildSectionLabel('University Email'),
          TextFormField(
            controller: _emailController,
            enabled: !isBusy,
            keyboardType: TextInputType.emailAddress,
            validator: validateEmail,
            decoration: _decoration(
              hint: 'Enter your university email',
              icon: Icons.email_outlined,
            ),
          ),
          const SizedBox(height: 19),
          _buildSectionLabel('Password'),
          TextFormField(
            controller: _passwordController,
            enabled: !isBusy,
            obscureText: _hidePassword,
            validator: validatePassword,
            decoration: _decoration(
              hint: 'Create your password',
              icon: Icons.lock_outline_rounded,
              suffixIcon: IconButton(
                icon: Icon(
                  _hidePassword
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  color: grey,
                ),
                onPressed: () {
                  setState(() {
                    _hidePassword = !_hidePassword;
                  });
                },
              ),
            ),
          ),
          const SizedBox(height: 19),
          _buildSectionLabel('Confirm Password'),
          TextFormField(
            controller: _confirmController,
            enabled: !isBusy,
            obscureText: _hideConfirmPassword,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please confirm your password';
              }

              if (value != _passwordController.text) {
                return 'Passwords do not match';
              }

              return null;
            },
            decoration: _decoration(
              hint: 'Confirm your password',
              icon: Icons.lock_outline_rounded,
              suffixIcon: IconButton(
                icon: Icon(
                  _hideConfirmPassword
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  color: grey,
                ),
                onPressed: () {
                  setState(() {
                    _hideConfirmPassword = !_hideConfirmPassword;
                  });
                },
              ),
            ),
          ),
          const SizedBox(height: 22),
          _buildSectionLabel('Gender'),
          DropdownButtonFormField<String>(
            initialValue: _gender,
            isExpanded: true,
            decoration: _decoration(
              hint: 'Select your gender',
              icon: Icons.people_outline_rounded,
            ),
            items: const ['Female', 'Male'].map((gender) {
              return DropdownMenuItem<String>(
                value: gender,
                child: Text(gender),
              );
            }).toList(),
            validator: (value) {
              if (value == null) {
                return 'Please select your gender';
              }
              return null;
            },
            onChanged: isBusy
                ? null
                : (value) {
                    setState(() => _gender = value);
                  },
          ),
          const SizedBox(height: 19),
          _buildSectionLabel('Select Your Role'),
          DropdownButtonFormField<String>(
            initialValue: _role,
            isExpanded: true,
            decoration: _decoration(
              hint: 'Select your role',
              icon: Icons.directions_car_outlined,
            ),
            items: const ['Passenger', 'Driver'].map((role) {
              return DropdownMenuItem<String>(
                value: role,
                child: Text(role),
              );
            }).toList(),
            validator: (value) {
              if (value == null) {
                return 'Please select your role';
              }
              return null;
            },
            onChanged: isBusy
                ? null
                : (value) {
                    setState(() => _role = value);
                  },
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 53,
            child: ElevatedButton(
              onPressed: isBusy ? null : _register,
              style: ElevatedButton.styleFrom(
                backgroundColor: navy,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(13),
                ),
              ),
              child: _isLoading
                  ? const SizedBox(
                      height: 22,
                      width: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.person_add_alt_1_rounded,
                          color: Colors.white,
                          size: 20,
                        ),
                        SizedBox(width: 10),
                        Text(
                          'Create Account',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
            ),
          ),
          const SizedBox(height: 22),
          Row(
            children: [
              const Expanded(
                child: Divider(color: Color(0xFFE5EAF1)),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 13),
                child: Text(
                  'OR CONTINUE WITH',
                  style: TextStyle(
                    color: grey.withValues(alpha: 0.9),
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.8,
                  ),
                ),
              ),
              const Expanded(
                child: Divider(color: Color(0xFFE5EAF1)),
              ),
            ],
          ),
          const SizedBox(height: 20),
          _buildGoogleButton(),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isBusy = _isLoading || _isGoogleLoading;

    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        foregroundColor: navy,
        elevation: 0,
        title: const Row(
          children: [
            Icon(
              Icons.directions_car_filled_rounded,
              color: navy,
              size: 24,
            ),
            SizedBox(width: 9),
            Text(
              'Campus Ride',
              style: TextStyle(
                color: navy,
                fontSize: 19,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(18, 23, 18, 28),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  width: double.infinity,
                  height: 76,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [navy, blue],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(22),
                    boxShadow: [
                      BoxShadow(
                        color: blue.withValues(alpha: 0.18),
                        blurRadius: 16,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.person_add_alt_1_rounded,
                        color: Colors.white,
                        size: 30,
                      ),
                      SizedBox(width: 12),
                      Text(
                        'Create Account',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                const Center(
                  child: Text(
                    'Join your campus community and share your journey.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: grey,
                      fontSize: 12,
                      height: 1.5,
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                _buildFormCard(isBusy),
                const SizedBox(height: 18),
                Center(
                  child: TextButton(
                    onPressed: isBusy ? null : () => Navigator.pop(context),
                    child: const Text(
                      'Already have an account? Login',
                      style: TextStyle(
                        color: blue,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                const Center(
                  child: Text(
                    'Campus Ride Sharing',
                    style: TextStyle(
                      color: grey,
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                    ),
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
