import 'package:flutter/material.dart';

import '../../../app/routes.dart';
import '../../../core/errors/api_exception.dart';
import '../../../shared/widgets/webs_background.dart';
import '../services/auth_service.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final AuthService _authService = AuthService();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _passwordConfirmationController = TextEditingController();

  bool _isLoading = false;
  bool _obscurePassword = true;
  bool _obscureConfirmation = true;

  static const Color _darkGreen = Color(0xFF1B5E20);
  static const Color _primaryGreen = Color(0xFF2E7D32);
  static const Color _lightGreen = Color(0xFFE8F5E9);
  static const Color _textLight = Color(0xFF666666);

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _passwordConfirmationController.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    final confirmation = _passwordConfirmationController.text;

    if (name.isEmpty) { _showMessage('Please enter your name.'); return; }
    if (email.isEmpty) { _showMessage('Please enter your email.'); return; }
    if (password.isEmpty) { _showMessage('Please enter a password.'); return; }
    if (password != confirmation) { _showMessage('Passwords do not match.'); return; }

    setState(() => _isLoading = true);

    try {
      await _authService.register(
        name: name, email: email, password: password, passwordConfirmation: confirmation);
      if (!mounted) return;
      Navigator.pushNamedAndRemoveUntil(context, WebsRoutes.login, (r) => false);
    } on ApiException catch (e) {
      if (!mounted) return;
      _showMessage(e.message);
    } catch (_) {
      if (!mounted) return;
      _showMessage('Registration failed. Please try again.');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(message), backgroundColor: Colors.redAccent,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ));
  }

  InputDecoration _inputDecoration(String label, IconData icon, {Widget? suffix}) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: _textLight),
      prefixIcon: Icon(icon, color: _primaryGreen),
      suffixIcon: suffix,
      filled: true, fillColor: _lightGreen,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: _primaryGreen, width: 2)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('Create Account',
            style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        backgroundColor: _darkGreen.withOpacity(0.95),
        elevation: 0,
        centerTitle: false,
      ),
      body: WebsBackground(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 500),
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  Center(child: Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: _lightGreen, shape: BoxShape.circle,
                      boxShadow: [BoxShadow(color: _darkGreen.withOpacity(0.1),
                          blurRadius: 20, offset: const Offset(0, 10))],
                    ),
                    child: const Icon(Icons.person_add_outlined, size: 56, color: _primaryGreen),
                  )),
                  const SizedBox(height: 32),
                  const Text('Create your Webs account', textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: _darkGreen)),
                  const SizedBox(height: 12),
                  const Text('Register your account to protect your devices.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 16, color: _textLight)),
                  const SizedBox(height: 40),
                  TextField(controller: _nameController,
                      textInputAction: TextInputAction.next,
                      decoration: _inputDecoration('Name', Icons.person)),
                  const SizedBox(height: 16),
                  TextField(controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      autocorrect: false,
                      decoration: _inputDecoration('Email', Icons.email)),
                  const SizedBox(height: 16),
                  TextField(controller: _passwordController,
                      obscureText: _obscurePassword,
                      textInputAction: TextInputAction.next,
                      decoration: _inputDecoration('Password', Icons.lock,
                        suffix: IconButton(
                          onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                          icon: Icon(_obscurePassword ? Icons.visibility : Icons.visibility_off,
                              color: _textLight),
                        ),
                      )),
                  const SizedBox(height: 16),
                  TextField(controller: _passwordConfirmationController,
                      obscureText: _obscureConfirmation,
                      textInputAction: TextInputAction.done,
                      onSubmitted: (_) { if (!_isLoading) _register(); },
                      decoration: _inputDecoration('Confirm Password', Icons.lock_outline,
                        suffix: IconButton(
                          onPressed: () => setState(() => _obscureConfirmation = !_obscureConfirmation),
                          icon: Icon(_obscureConfirmation ? Icons.visibility : Icons.visibility_off,
                              color: _textLight),
                        ),
                      )),
                  const SizedBox(height: 32),
                  FilledButton(
                    onPressed: _isLoading ? null : _register,
                    style: FilledButton.styleFrom(
                      backgroundColor: _primaryGreen,
                      padding: const EdgeInsets.symmetric(vertical: 18),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    child: _isLoading
                        ? const SizedBox(width: 24, height: 24,
                            child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white))
                        : const Text('Create Account', style: TextStyle(fontSize: 16,
                            fontWeight: FontWeight.bold, color: Colors.white)),
                  ),
                  const SizedBox(height: 24),
                  TextButton(
                    onPressed: _isLoading ? null : () => Navigator.pushNamedAndRemoveUntil(
                        context, WebsRoutes.login, (r) => false),
                    style: TextButton.styleFrom(foregroundColor: _primaryGreen),
                    child: const Text('Already have an account? Login',
                        style: TextStyle(fontWeight: FontWeight.bold, color: _primaryGreen)),
                  ),
                ]),
              ),
            ),
          ),
        ),
      ),
    );
  }
}