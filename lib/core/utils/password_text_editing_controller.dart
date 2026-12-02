import 'package:flutter/material.dart';

class PasswordTextEditingController extends TextEditingController {
  PasswordTextEditingController({super.text, this.obscureText = true});

  bool obscureText;

  @override
  TextSpan buildTextSpan({
    required BuildContext context,
    TextStyle? style,
    required bool withComposing,
  }) {
    if (obscureText) {
      return TextSpan(style: style, text: '•' * text.length);
    }
    return super.buildTextSpan(
      context: context,
      style: style,
      withComposing: withComposing,
    );
  }
}
