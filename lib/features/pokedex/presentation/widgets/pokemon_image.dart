import 'package:flutter/material.dart';

class PokemonImage extends StatelessWidget {
  const PokemonImage({
    required this.url,
    required this.size,
    super.key,
  });

  final String? url;
  final double size;

  @override
  Widget build(BuildContext context) {
    final imageUrl = url;
    if (imageUrl == null || imageUrl.isEmpty) {
      return _Placeholder(size: size);
    }

    final cacheSize = (size * MediaQuery.devicePixelRatioOf(context)).round();
    return Image.network(
      imageUrl,
      width: size,
      height: size,
      cacheWidth: cacheSize,
      cacheHeight: cacheSize,
      fit: BoxFit.contain,
      gaplessPlayback: true,
      loadingBuilder: (context, child, progress) {
        if (progress == null) {
          return child;
        }
        return _Placeholder(size: size);
      },
      errorBuilder: (context, error, stackTrace) => _Placeholder(size: size),
    );
  }
}

class _Placeholder extends StatelessWidget {
  const _Placeholder({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Icon(
        Icons.catching_pokemon,
        size: size * 0.5,
        color: Theme.of(context).colorScheme.outline,
      ),
    );
  }
}
