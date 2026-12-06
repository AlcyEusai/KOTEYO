import 'package:flutter/material.dart';

import '../core/theme/koteyo_tokens.dart';

/// Champ de recherche arrondi (« Rechercher… »).
class KoteyoSearchField extends StatelessWidget {
  const KoteyoSearchField({
    super.key,
    this.controller,
    this.hint = 'Rechercher…',
    this.onChanged,
    this.onSubmitted,
    this.autofocus = false,
  });

  final TextEditingController? controller;
  final String hint;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(KoteyoRadius.pill),
      borderSide: const BorderSide(color: KoteyoColors.border),
    );

    return TextField(
      controller: controller,
      autofocus: autofocus,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
      textInputAction: TextInputAction.search,
      style: const TextStyle(color: KoteyoColors.textPrimary, fontSize: 15),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: KoteyoColors.textSecondary),
        prefixIcon: const Icon(Icons.search, color: KoteyoColors.textSecondary),
        filled: true,
        fillColor: KoteyoColors.surfaceInput,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(vertical: 12),
        border: border,
        enabledBorder: border,
        focusedBorder: border.copyWith(
          borderSide: const BorderSide(color: KoteyoColors.violet),
        ),
      ),
    );
  }
}

/// Décoration commune des champs de saisie (formulaires, légende, commentaires).
InputDecoration koteyoInputDecoration({
  String? hint,
  String? label,
  String? errorText,
  Widget? suffixIcon,
}) {
  final border = OutlineInputBorder(
    borderRadius: BorderRadius.circular(KoteyoRadius.control),
    borderSide: const BorderSide(color: KoteyoColors.border),
  );

  return InputDecoration(
    hintText: hint,
    labelText: label,
    errorText: errorText,
    suffixIcon: suffixIcon,
    hintStyle: const TextStyle(color: KoteyoColors.textSecondary),
    labelStyle: const TextStyle(color: KoteyoColors.textSecondary),
    filled: true,
    fillColor: KoteyoColors.surfaceInput,
    border: border,
    enabledBorder: border,
    focusedBorder: border.copyWith(
      borderSide: const BorderSide(color: KoteyoColors.violet),
    ),
  );
}
