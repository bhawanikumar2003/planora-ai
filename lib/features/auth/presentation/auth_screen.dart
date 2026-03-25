import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/app_config.dart';
import '../../../core/providers/app_providers.dart';
import '../../../models/app_user.dart';
import '../../../widgets/planora_ai_logo.dart';
import '../../../widgets/surface_card.dart';

enum _AuthFlow { login, signup }

class AuthScreen extends ConsumerStatefulWidget {
  const AuthScreen({super.key});

  @override
  ConsumerState<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends ConsumerState<AuthScreen> {
  final _nameController = TextEditingController(text: 'Riya Sharma');
  final _emailController = TextEditingController(text: 'riya@planora.app');
  final _phoneController = TextEditingController(text: '9876543210');
  final _passwordController = TextEditingController(text: 'password123');
  final _cityController = TextEditingController(text: 'Lucknow');
  final _ownerCodeController = TextEditingController();
  AppRole _role = AppRole.user;
  AuthMethod _method = AuthMethod.email;
  _AuthFlow _flow = _AuthFlow.login;
  String _state = 'Uttar Pradesh';
  bool _submitting = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _cityController.dispose();
    _ownerCodeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final locations = ref.watch(locationsProvider).keys.toList()
      ..remove('All States');

    return Scaffold(
      body: Stack(
        children: [
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFF070B14),
                  Color(0xFF10203F),
                  Color(0xFF24123A),
                ],
              ),
            ),
          ),
          Positioned(
            top: -70,
            left: -20,
            child: _orb(const Color(0x4438BDF8), 180),
          ),
          Positioned(
            bottom: -70,
            right: -20,
            child: _orb(const Color(0x44C084FC), 220),
          ),
          SafeArea(
            child: Stack(
              children: [
                Positioned(
                  top: 8,
                  right: 8,
                  child: IconButton(
                    onPressed: _openOwnerLogin,
                    icon: const Icon(Icons.lock_outline, color: Colors.white70),
                  ),
                ),
                Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(24),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 560),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(24),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(32),
                              color: Colors.white.withValues(alpha: 0.08),
                              border: Border.all(color: Colors.white24),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const PlanoraAiLogo(size: 90),
                                const SizedBox(height: 16),
                                Text(
                                  'Server: ${AppConfig.defaultApiBaseUrl}',
                                  style: const TextStyle(color: Colors.white54),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 24),
                          SurfaceCard(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                SegmentedButton<_AuthFlow>(
                                  segments: const [
                                    ButtonSegment(
                                      value: _AuthFlow.login,
                                      label: Text('Login'),
                                    ),
                                    ButtonSegment(
                                      value: _AuthFlow.signup,
                                      label: Text('Signup'),
                                    ),
                                  ],
                                  selected: {_flow},
                                  onSelectionChanged: (value) =>
                                      setState(() => _flow = value.first),
                                ),
                                const SizedBox(height: 18),
                                SegmentedButton<AppRole>(
                                  segments: const [
                                    ButtonSegment(
                                      value: AppRole.user,
                                      label: Text('User'),
                                    ),
                                    ButtonSegment(
                                      value: AppRole.organizer,
                                      label: Text('Organizer'),
                                    ),
                                  ],
                                  selected: {_role},
                                  onSelectionChanged: (value) =>
                                      setState(() => _role = value.first),
                                ),
                                const SizedBox(height: 18),
                                SegmentedButton<AuthMethod>(
                                  segments: const [
                                    ButtonSegment(
                                      value: AuthMethod.email,
                                      label: Text('Email'),
                                    ),
                                    ButtonSegment(
                                      value: AuthMethod.google,
                                      label: Text('Google'),
                                    ),
                                    ButtonSegment(
                                      value: AuthMethod.otp,
                                      label: Text('OTP'),
                                    ),
                                  ],
                                  selected: {_method},
                                  onSelectionChanged: (value) =>
                                      setState(() => _method = value.first),
                                ),
                                const SizedBox(height: 20),
                                if (_flow == _AuthFlow.signup) ...[
                                  TextField(
                                    controller: _nameController,
                                    decoration: InputDecoration(
                                      labelText: _role == AppRole.organizer
                                          ? 'Organizer / business owner name'
                                          : 'User full name',
                                    ),
                                  ),
                                  const SizedBox(height: 14),
                                ],
                                TextField(
                                  controller: _emailController,
                                  decoration: const InputDecoration(
                                    labelText: 'Email / Gmail',
                                  ),
                                ),
                                const SizedBox(height: 14),
                                if (_flow == _AuthFlow.signup) ...[
                                  TextField(
                                    controller: _phoneController,
                                    keyboardType: TextInputType.phone,
                                    decoration: const InputDecoration(
                                      labelText: 'Contact number (required)',
                                    ),
                                  ),
                                  const SizedBox(height: 14),
                                ],
                                TextField(
                                  controller: _passwordController,
                                  obscureText: true,
                                  decoration: const InputDecoration(
                                    labelText: 'Password',
                                  ),
                                ),
                                if (_flow == _AuthFlow.signup) ...[
                                  const SizedBox(height: 14),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: DropdownButtonFormField<String>(
                                          isExpanded: true,
                                          initialValue: _state,
                                          items: locations
                                              .map(
                                                (item) => DropdownMenuItem(
                                                  value: item,
                                                  child: Text(
                                                    item,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                  ),
                                                ),
                                              )
                                              .toList(),
                                          onChanged: (value) => setState(
                                            () => _state = value ?? _state,
                                          ),
                                          decoration: const InputDecoration(
                                            labelText: 'State',
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: TextField(
                                          controller: _cityController,
                                          decoration: const InputDecoration(
                                            labelText: 'District / City',
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                                const SizedBox(height: 18),
                                SizedBox(
                                  width: double.infinity,
                                  child: FilledButton.icon(
                                    onPressed: _submitting ? null : _submit,
                                    icon: _submitting
                                        ? const SizedBox(
                                            width: 18,
                                            height: 18,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                            ),
                                          )
                                        : const Icon(
                                            Icons.auto_awesome_rounded,
                                          ),
                                    label: Text(
                                      _flow == _AuthFlow.login
                                          ? (_role == AppRole.organizer
                                                ? 'Organizer login'
                                                : 'User login')
                                          : (_role == AppRole.organizer
                                                ? 'Organizer signup'
                                                : 'User signup'),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _orb(Color color, double size) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
        boxShadow: [BoxShadow(color: color, blurRadius: 80, spreadRadius: 12)],
      ),
    );
  }

  Future<void> _submit() async {
    setState(() => _submitting = true);
    try {
      final auth = ref.read(authControllerProvider.notifier);
      if (_flow == _AuthFlow.login) {
        await auth.signIn(
          role: _role,
          email: _emailController.text.trim(),
          password: _passwordController.text,
        );
      } else {
        await auth.signUp(
          role: _role,
          name: _nameController.text.trim(),
          email: _emailController.text.trim(),
          phone: _phoneController.text.trim(),
          password: _passwordController.text,
          stateName: _state,
          city: _cityController.text.trim(),
        );
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(error.toString())));
      }
    } finally {
      if (mounted) {
        setState(() => _submitting = false);
      }
    }
  }

  Future<void> _openOwnerLogin() async {
    final success = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Owner Access'),
        content: TextField(
          controller: _ownerCodeController,
          decoration: const InputDecoration(labelText: 'Enter owner passcode'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Continue'),
          ),
        ],
      ),
    );

    if (success != true) return;
    try {
      await ref
          .read(authControllerProvider.notifier)
          .ownerLogin(_ownerCodeController.text.trim());
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error.toString())));
    }
  }
}
