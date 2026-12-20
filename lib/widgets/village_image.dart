import 'package:flutter/material.dart';

class VillageImage extends StatelessWidget {
  const VillageImage({
    required this.asset,
    this.fit = BoxFit.cover,
    super.key,
  });

  final String asset;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      asset,
      fit: fit,
      errorBuilder: (context, error, stackTrace) {
        return Container(
          color: Theme.of(context).colorScheme.surfaceContainerHighest,
          alignment: Alignment.center,
          child: Icon(
            Icons.landscape_outlined,
            size: 48,
            color: Theme.of(context).colorScheme.primary,
          ),
        );
      },
    );
  }
}
