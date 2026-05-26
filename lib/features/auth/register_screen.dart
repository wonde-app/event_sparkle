import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/design_system/app_spacing.dart';
import '../../shared/widgets/app_button.dart';
import '../../shared/widgets/app_text_field.dart';
import 'auth_models.dart';
import 'auth_notifier.dart';
import 'auth_validators.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  AuthRole _selectedRole = AuthRole.user;
  bool _isLoading = false;

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);
    try {
      await ref.read(authNotifierProvider.notifier).register(
            _nameController.text.trim(),
            _emailController.text.trim(),
            _passwordController.text,
            _selectedRole,
          );
    } catch (error) {
      if (!mounted) return;
      final message =
          error is String ? error : 'Registration failed. Try again.';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Create account')),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth > 600 ? 540.0 : double.infinity;
          return Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.xxl,
                vertical: AppSpacing.xxl,
              ),
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: width),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Register',
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        'Start your account and choose a role.',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      const SizedBox(height: AppSpacing.xxl),
                      AppTextField(
                        controller: _nameController,
                        label: 'Full name',
                        validator: AuthValidators.validateName,
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      AppTextField.email(
                        controller: _emailController,
                        validator: AuthValidators.validateEmail,
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      AppTextField.password(
                        controller: _passwordController,
                        validator: AuthValidators.validatePassword,
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      AppTextField.password(
                        controller: _confirmController,
                        label: 'Confirm password',
                        validator: (value) =>
                            AuthValidators.validateConfirmPassword(
                          value,
                          _passwordController.text,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      InputDecorator(
                        decoration: const InputDecoration(labelText: 'Role'),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<AuthRole>(
                            value: _selectedRole,
                            isExpanded: true,
                            items: const [AuthRole.user, AuthRole.organizer]
                                .map((role) {
                              return DropdownMenuItem(
                                value: role,
                                child: Text(role.label),
                              );
                            }).toList(),
                            onChanged: (value) {
                              if (value != null) {
                                setState(() => _selectedRole = value);
                              }
                            },
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xxl),
                      AppButton.primary(
                        label: 'Create account',
                        onPressed: _isLoading ? null : _register,
                        loading: _isLoading,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      AppButton.secondary(
                        label: 'Already have an account? Sign in',
                        onPressed:
                            _isLoading ? null : () => context.go('/login'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
