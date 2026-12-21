import 'package:poke_app/features/pokedex/domain/entities/pokemon_summary.dart';

class PokemonPage {
  const PokemonPage({
    required this.items,
    required this.offset,
    required this.hasMore,
  });

  final List<PokemonSummary> items;
  final int offset;
  final bool hasMore;

  int get nextOffset => offset + items.length;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'offset': offset,
      'hasMore': hasMore,
      'items': items.map((item) => item.toJson()).toList(),
    };
  }

  factory PokemonPage.fromJson(Map<String, dynamic> json) {
    return PokemonPage(
      offset: json['offset'] as int,
      hasMore: json['hasMore'] as bool,
      items: (json['items'] as List<dynamic>)
          .map((item) => PokemonSummary.fromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }
}
