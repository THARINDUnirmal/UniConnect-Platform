import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';

class SvgIconWidget extends StatelessWidget {
  final bool isLoading;
  final String imageUrl;
  const SvgIconWidget({
    super.key,
    required this.imageUrl,
    required this.isLoading,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(10),
      width: 50,
      height: 50,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        color: Colors.white,
        boxShadow: [BoxShadow(color: Colors.black45, blurRadius: 6)],
      ),
      child: isLoading
          ? CircularProgressIndicator(color: Colors.black)
          : Center(child: SvgPicture.asset(imageUrl)),
    );
  }
}
