import 'package:flutter/material.dart';

import 'package:dnpadmin/theme/app_theme.dart';

InputDecoration decoratioField({
  required BuildContext context,
  required String label,
  required IconData icon,
  Widget? suffix,
  String? hint,
}) {
  return InputDecoration(
    labelText: label,
    hintText: hint,
    prefixIcon: Icon(icon, color: Colors.grey.shade600, size: 22),
    suffixIcon: suffix,
    filled: true,
    fillColor: Colors.grey.shade50,

    // Label style
    labelStyle: TextStyle(color: Colors.grey.shade600, fontSize: 14),
    floatingLabelStyle: TextStyle(
      color: AppTheme.primaryColor,
      fontSize: 14,
      fontWeight: FontWeight.w500,
    ),

    // Hint style
    hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 14),

    // Content padding
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),

    // Border
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: Colors.grey.shade300),
    ),

    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: Colors.grey.shade300, width: 1.5),
    ),

    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: AppTheme.primaryColor, width: 2),
    ),

    errorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: Colors.red, width: 1.5),
    ),

    focusedErrorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: Colors.red, width: 2),
    ),

    // Error style
    errorStyle: const TextStyle(fontSize: 12, height: 0.8),

    errorMaxLines: 2,
  );
}

Widget buttonApp({
  required String title,
  required VoidCallback onTap,
  required Color color,
}) {
  return GestureDetector(
    onTap: onTap,
    child: Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        color: color,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
      child: Text(
        title,
        textAlign: TextAlign.center,
        style: const TextStyle(color: Colors.white, fontSize: 16),
      ),
    ),
  );
}
