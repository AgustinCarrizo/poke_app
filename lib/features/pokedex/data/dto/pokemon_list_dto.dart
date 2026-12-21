import 'package:poke_app/features/pokedex/data/pokemon_media.dart';
import 'package:poke_app/features/pokedex/domain/entities/pokemon_page.dart';
import 'package:poke_app/features/pokedex/domain/entities/pokemon_summary.dart';
import 'package:poke_app/features/pokedex/domain/failures/pokedex_failure.dart';

class PokemonListDto {
  const PokemonListDto({
    required this.next,
    required this.results,
  });

  final String? next;
  final List<PokemonListItemDto> results;

  factory PokemonListDto.fromJson(Map<String, dynamic> json) {
    final rawResults = json['results'];
    if (rawResults is! List<dynamic>) {
      throw const ParseFailure();
    }
    return PokemonListDto(
      next: json['next'] as String?,
      results: rawResults
          .map((item) => PokemonListItemDto.fromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }

  PokemonPage toPage({required int offset}) {
    final items = <PokemonSummary>[];
    for (final result in results) {
      final id = parsePokemonIdFromUrl(result.url);
      if (id == null || result.name.isEmpty) {
        throw const ParseFailure();
      }
      items.add(
        PokemonSummary(
          id: id,
          name: result.name,
          imageUrl: spriteUrlFor(id),
        ),
      );
    }
    return PokemonPage(
      items: items,
      offset: offset,
      hasMore: next != null,
    );
  }
}

class PokemonListItemDto {
  const PokemonListItemDto({
    required this.name,
    required this.url,
  });

  final String name;
  final String url;

  factory PokemonListItemDto.fromJson(Map<String, dynamic> json) {
    final name = json['name'];
    final url = json['url'];
    if (name is! String || url is! String) {
      throw const ParseFailure();
    }
    return PokemonListItemDto(name: name, url: url);
  }
}
