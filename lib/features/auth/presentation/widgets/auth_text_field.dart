import 'package:flutter/material.dart';

class AuthTextField extends StatelessWidget {
  final TextEditingController? controller;
  final String label;
  final String hint;
  final String? Function(String?)? validator;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final bool obscureText;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final bool autofocus;
  final bool readOnly;
  final Function()? onTap;
  final Function(String)? onChanged;
  final Function(String)? onFieldSubmitted;
  final int? maxLines;
  final int? maxLength;
  final TextCapitalization textCapitalization;
  final TextAlign textAlign;
  final bool showCounter;
  final EdgeInsetsGeometry? contentPadding;
  final bool enabled;
  final String? initialValue;
  final FocusNode? focusNode;
  final bool expands;
  final TextAlignVertical? textAlignVertical;
  final bool? showCursor;
  final bool autocorrect;
  final bool enableSuggestions;
  final bool enableInteractiveSelection;
  final InputDecoration? decoration;
  final String? errorText;
  final String? helperText;
  final Widget? prefix;
  final Widget? suffix;
  final String? prefixText;
  final String? suffixText;
  final Color? fillColor;
  final bool filled;
  final double borderRadius;
  final double borderWidth;
  final Color borderColor;
  final Color focusedBorderColor;
  final Color errorBorderColor;
  final Color enabledBorderColor;
  final Color disabledBorderColor;
  final Color labelColor;
  final Color hintColor;
  final double labelFontSize;
  final double hintFontSize;
  final FontWeight labelFontWeight;
  final FontWeight hintFontWeight;
  final double contentPaddingVertical;
  final double contentPaddingHorizontal;

  const AuthTextField({
    Key? key,
    this.controller,
    required this.label,
    required this.hint,
    this.validator,
    this.keyboardType,
    this.textInputAction,
    this.obscureText = false,
    this.prefixIcon,
    this.suffixIcon,
    this.autofocus = false,
    this.readOnly = false,
    this.onTap,
    this.onChanged,
    this.onFieldSubmitted,
    this.maxLines = 1,
    this.maxLength,
    this.textCapitalization = TextCapitalization.none,
    this.textAlign = TextAlign.start,
    this.showCounter = false,
    this.contentPadding,
    this.enabled = true,
    this.initialValue,
    this.focusNode,
    this.expands = false,
    this.textAlignVertical,
    this.showCursor,
    this.autocorrect = true,
    this.enableSuggestions = true,
    this.enableInteractiveSelection = true,
    this.decoration,
    this.errorText,
    this.helperText,
    this.prefix,
    this.suffix,
    this.prefixText,
    this.suffixText,
    this.fillColor = const Color(0xFFF8F9FA),
    this.filled = true,
    this.borderRadius = 12.0,
    this.borderWidth = 1.0,
    this.borderColor = const Color(0xFFE8EAED),
    this.focusedBorderColor = const Color(0xFF0066FF),
    this.errorBorderColor = const Color(0xFFFF3B30),
    this.enabledBorderColor = const Color(0xFFE8EAED),
    this.disabledBorderColor = const Color(0xFFF1F3F4),
    this.labelColor = const Color(0xFF5F6368),
    this.hintColor = const Color(0xFF9AA0A6),
    this.labelFontSize = 14.0,
    this.hintFontSize = 16.0,
    this.labelFontWeight = FontWeight.w500,
    this.hintFontWeight = FontWeight.normal,
    this.contentPaddingVertical = 16.0,
    this.contentPaddingHorizontal = 16.0,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: labelColor,
            fontSize: labelFontSize,
            fontWeight: labelFontWeight,
          ),
        ),
        const SizedBox(height: 8.0),
        Semantics(
          identifier: label.toLowerCase().replaceAll(' ', '_').replaceAll(RegExp(r'[^a-z0-9_]'), ''),
          label: label,
          child: TextFormField(
            key: Key(label.toLowerCase().replaceAll(' ', '_').replaceAll(RegExp(r'[^a-z0-9_]'), '')),
            controller: controller,
            validator: validator,
            keyboardType: keyboardType,
            textInputAction: textInputAction,
            obscureText: obscureText,
            autofocus: autofocus,
            readOnly: readOnly,
            onTap: onTap,
            onChanged: onChanged,
            onFieldSubmitted: onFieldSubmitted,
            maxLines: maxLines,
            maxLength: maxLength,
            textCapitalization: textCapitalization,
            textAlign: textAlign,
            enabled: enabled,
            initialValue: initialValue,
            focusNode: focusNode,
            expands: expands,
            textAlignVertical: textAlignVertical,
            showCursor: showCursor,
            autocorrect: autocorrect,
            enableSuggestions: enableSuggestions,
            enableInteractiveSelection: enableInteractiveSelection,
          style: TextStyle(
            color: theme.colorScheme.onSurface,
            fontSize: hintFontSize,
            fontWeight: hintFontWeight,
          ),
          decoration: decoration ?? InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(
              color: hintColor,
              fontSize: hintFontSize,
              fontWeight: hintFontWeight,
            ),
            prefixIcon: prefixIcon,
            suffixIcon: suffixIcon,
            prefix: prefix,
            suffix: suffix,
            prefixText: prefixText,
            suffixText: suffixText,
            counterText: showCounter ? null : '',
            filled: filled,
            fillColor: fillColor,
            contentPadding: contentPadding ?? EdgeInsets.symmetric(
              vertical: contentPaddingVertical,
              horizontal: contentPaddingHorizontal,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(borderRadius),
              borderSide: BorderSide(
                color: borderColor,
                width: borderWidth,
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(borderRadius),
              borderSide: BorderSide(
                color: enabledBorderColor,
                width: borderWidth,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(borderRadius),
              borderSide: BorderSide(
                color: focusedBorderColor,
                width: borderWidth + 1.0,
              ),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(borderRadius),
              borderSide: BorderSide(
                color: errorBorderColor,
                width: borderWidth,
              ),
            ),
            disabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(borderRadius),
              borderSide: BorderSide(
                color: disabledBorderColor,
                width: borderWidth,
              ),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(borderRadius),
              borderSide: BorderSide(
                color: errorBorderColor,
                width: borderWidth + 1.0,
              ),
            ),
            errorText: errorText,
            helperText: helperText,
            errorStyle: TextStyle(
              color: errorBorderColor,
              fontSize: 12.0,
            ),
            helperStyle: TextStyle(
              color: hintColor,
              fontSize: 12.0,
            ),
          ),
          ),
        ),
      ],
    );
  }
}
