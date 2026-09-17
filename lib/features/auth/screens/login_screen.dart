import 'package:flutter/material.dart';

import '../../../app/routes.dart';
import '../../../core/errors/api_exception.dart';
import '../../../shared/widgets/webs_background.dart';
import '../services/auth_service.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final AuthService _authService = AuthService();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  bool _isLoading = false;
  bool _obscurePassword = true;

  static const Color _darkGreen = Color(0xFF1B5E20);
  static const Color _primaryGreen = Color(0xFF2E7D32);
  static const Color _lightGreen = Color(0xFFE8F5E9);
  static const Color _textLight = Color(0xFF666666);

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    if (email.isEmpty) { _showMessage('Please enter your email.'); return; }
    if (password.isEmpty) { _showMessage('Please enter your password.'); return; }

    setState(() => _isLoading = true);

    try {
      await _authService.login(email: email, password: password);
      if (!mounted) return;
      Navigator.pushNamedAndRemoveUntil(context, WebsRoutes.home, (r) => false);
    } on ApiException catch (e) {
      if (!mounted) return;
      _showMessage(e.message);
    } catch (e) {
      if (!mounted) return;
      _showMessage('Login failed. Please try again.');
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

  void _openRegister() => Navigator.pushNamed(context, WebsRoutes.register);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('Login',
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
                    child: const Icon(Icons.shield_outlined, size: 64, color: _primaryGreen),
                  )),
                  const SizedBox(height: 32),
                  const Text('Welcome to Webs', textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: _darkGreen)),
                  const SizedBox(height: 12),
                  const Text('Sign in to protect and find your devices.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 16, color: _textLight)),
                  const SizedBox(height: 40),
                  TextField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    autocorrect: false,
                    decoration: InputDecoration(
                      labelText: 'Email',
                      labelStyle: const TextStyle(color: _textLight),
                      prefixIcon: const Icon(Icons.email, color: _primaryGreen),
                      filled: true, fillColor: _lightGreen,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide.none),
                      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16),
                          borderSide: const BorderSide(color: _primaryGreen, width: 2)),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _passwordController,
                    obscureText: _obscurePassword,
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) { if (!_isLoading) _login(); },
                    decoration: InputDecoration(
                      labelText: 'Password',
                      labelStyle: const TextStyle(color: _textLight),
                      prefixIcon: const Icon(Icons.lock, color: _primaryGreen),
                      suffixIcon: IconButton(
                        onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                        icon: Icon(_obscurePassword ? Icons.visibility : Icons.visibility_off,
                            color: _textLight),
                      ),
                      filled: true, fillColor: _lightGreen,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide.none),
                      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16),
                          borderSide: const BorderSide(color: _primaryGreen, width: 2)),
                    ),
                  ),
                  const SizedBox(height: 32),
                  FilledButton(
                    onPressed: _isLoading ? null : _login,
                    style: FilledButton.styleFrom(
                      backgroundColor: _primaryGreen,
                      padding: const EdgeInsets.symmetric(vertical: 18),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    child: _isLoading
                        ? const SizedBox(width: 24, height: 24,
                            child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white))
                        : const Text('Login', style: TextStyle(fontSize: 16,
                            fontWeight: FontWeight.bold, color: Colors.white)),
                  ),
                  const SizedBox(height: 24),
                  Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                    const Text("Don't have an account?", style: TextStyle(color: _textLight)),
                    TextButton(
                      onPressed: _isLoading ? null : _openRegister,
                      style: TextButton.styleFrom(foregroundColor: _primaryGreen),
                      child: const Text('Register',
                          style: TextStyle(fontWeight: FontWeight.bold, color: _primaryGreen)),
                    ),
                  ]),
                ]),
              ),
            ),
          ),
        ),
      ),
    );
  }
}