import 'package:flutter/material.dart';

class ProductHero extends StatelessWidget {
  const ProductHero({
    super.key,
    required this.productId,
    required this.child,
  });

  final int productId;
  final Widget child;

  static String tagFor(int productId) => 'product-image-$productId';

  @override
  Widget build(BuildContext context) {
    return Hero(
      tag: tagFor(productId),
      flightShuttleBuilder:
          (flightContext, animation, direction, fromHeroContext, toHeroContext) =>
              (fromHeroContext.widget as Hero).child,
      child: child,
    );
  }
}