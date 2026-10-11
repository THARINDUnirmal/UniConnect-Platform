import 'package:flutter/material.dart';

class CustomTextField extends StatelessWidget {
  final String title;
  final String hitText;
  final IconData? icon;
  final bool obscureText;
  final TextEditingController? controller;
  final String? Function(String?)? validator;
  final void Function()? onTap;
  const CustomTextField({
    super.key,
    required this.title,
    required this.hitText,
    this.icon,
    this.controller,
    this.validator,
    this.onTap,
    required this.obscureText,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        SizedBox(height: 15),
        TextFormField(
          validator: validator,
          controller: controller,
          obscureText: obscureText,
          decoration: InputDecoration(
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(15),
              borderSide: BorderSide(color: Colors.green),
            ),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
            labelText: hitText,
            suffixIcon: InkWell(onTap: onTap, child: Icon(icon)),
          ),
        ),
        SizedBox(height: 20),
      ],
    );
  }
}
