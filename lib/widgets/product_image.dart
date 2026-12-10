import 'package:flutter/material.dart';

class ProductImage extends StatelessWidget {
  const ProductImage({
    super.key,
    required this.url,
    this.height,
    this.cacheWidth,
  });

  final String url;
  final double? height;
  final int? cacheWidth;

  @override
  Widget build(BuildContext context) {
    return Image.network(
      url,
      height: height,
      fit: BoxFit.cover,
      cacheWidth: cacheWidth,
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) return child;
        return const ColoredBox(
          color: Color(0xFFF9C5D5),
          child: Center(
            child: CircularProgressIndicator(color: Color(0xFFF7A8C4)),
          ),
        );
      },
      errorBuilder: (context, error, stackTrace) => const ColoredBox(
        color: Color(0xFFF9C5D5),
        child: Center(
          child: Icon(Icons.image, color: Color(0xFFE87AA8), size: 32),
        ),
      ),
    );
  }
}