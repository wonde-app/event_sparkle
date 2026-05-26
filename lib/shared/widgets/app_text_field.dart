import 'package:flutter/material.dart';

class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key,
    this.controller,
    this.label,
    this.hint,
    this.validator,
    this.onChanged,
    this.keyboardType,
    this.obscureText = false,
    this.prefixIcon,
    this.suffixIcon,
    this.autofillHints,
    this.textInputAction,
  });

  const AppTextField.email({
    super.key,
    this.controller,
    this.label = 'Email',
    this.hint,
    this.validator,
    this.onChanged,
    this.prefixIcon = const Icon(Icons.email_outlined),
    this.suffixIcon,
    this.autofillHints = const [AutofillHints.email],
    this.textInputAction,
  })  : keyboardType = TextInputType.emailAddress,
        obscureText = false;

  const AppTextField.password({
    super.key,
    this.controller,
    this.label = 'Password',
    this.hint,
    this.validator,
    this.onChanged,
    this.prefixIcon = const Icon(Icons.lock_outline_rounded),
    this.suffixIcon,
    this.autofillHints = const [AutofillHints.password],
    this.textInputAction,
  })  : keyboardType = TextInputType.visiblePassword,
        obscureText = true;

  final TextEditingController? controller;
  final String? label;
  final String? hint;
  final String? Function(String?)? validator;
  final ValueChanged<String>? onChanged;
  final TextInputType? keyboardType;
  final bool obscureText;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final Iterable<String>? autofillHints;
  final TextInputAction? textInputAction;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      validator: validator,
      onChanged: onChanged,
      keyboardType: keyboardType,
      obscureText: obscureText,
      autofillHints: autofillHints,
      textInputAction: textInputAction,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: prefixIcon,
        suffixIcon: suffixIcon,
      ),
    );
  }
}
