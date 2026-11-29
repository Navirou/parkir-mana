import 'package:flutter/material.dart';

class BrandSign extends StatelessWidget {
  const BrandSign({
    super.key,
    this.size = 32,
  });

  final double size;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final radius = size * 0.28;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: scheme.primary,
        borderRadius: BorderRadius.circular(radius),
      ),
      alignment: Alignment.center,
      child: Text(
        'P',
        style: TextStyle(
          color: scheme.onPrimary,
          fontSize: size * 0.54,
          fontWeight: FontWeight.w800,
          height: 1,
        ),
      ),
    );
  }
}
