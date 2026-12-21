import 'package:flutter_test/flutter_test.dart';
import 'package:poke_app/features/pokedex/data/dto/pokemon_detail_dto.dart';
import 'package:poke_app/features/pokedex/data/dto/pokemon_list_dto.dart';
import 'package:poke_app/features/pokedex/data/pokemon_media.dart';
import 'package:poke_app/features/pokedex/domain/failures/pokedex_failure.dart';

void main() {
  test('parses pokemon id from PokéAPI resource url', () {
    expect(
      parsePokemonIdFromUrl('https://pokeapi.co/api/v2/pokemon/1/'),
      1,
    );
  });

  test('maps list payload to a page with sprite urls', () {
    final page = PokemonListDto.fromJson(<String, dynamic>{
      'count': 1351,
      'next': 'https://pokeapi.co/api/v2/pokemon?offset=20&limit=20',
      'previous': null,
      'results': <Map<String, dynamic>>[
        <String, dynamic>{
          'name': 'bulbasaur',
          'url': 'https://pokeapi.co/api/v2/pokemon/1/',
        },
      ],
    }).toPage(offset: 0);

    expect(page.items, hasLength(1));
    expect(page.items.first.id, 1);
    expect(page.items.first.name, 'bulbasaur');
    expect(
      page.items.first.imageUrl,
      'https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/1.png',
    );
    expect(page.hasMore, isTrue);
  });

  test('maps only the detail fields the UI needs', () {
    final detail = PokemonDetailDto.fromJson(<String, dynamic>{
      'id': 1,
      'name': 'bulbasaur',
      'height': 7,
      'weight': 69,
      'base_experience': 64,
      'moves': <Map<String, dynamic>>[
        <String, dynamic>{'move': 'should-be-ignored'},
      ],
      'types': <Map<String, dynamic>>[
        <String, dynamic>{
          'type': <String, dynamic>{'name': 'grass'},
        },
      ],
      'abilities': <Map<String, dynamic>>[
        <String, dynamic>{
          'ability': <String, dynamic>{'name': 'overgrow'},
          'is_hidden': false,
        },
      ],
      'stats': <Map<String, dynamic>>[
        <String, dynamic>{
          'base_stat': 45,
          'stat': <String, dynamic>{'name': 'hp'},
        },
      ],
      'sprites': <String, dynamic>{
        'front_default': 'https://example.com/sprite.png',
        'other': <String, dynamic>{
          'official-artwork': <String, dynamic>{
            'front_default': 'https://example.com/art.png',
          },
        },
      },
    }).toEntity();

    expect(detail.id, 1);
    expect(detail.types, <String>['grass']);
    expect(detail.artworkUrl, 'https://example.com/art.png');
    expect(detail.heightLabel, '0.7 m');
    expect(detail.weightLabel, '6.9 kg');
  });

  test('rejects a detail payload without id or name', () {
    expect(
      () => PokemonDetailDto.fromJson(<String, dynamic>{'height': 7}),
      throwsA(isA<ParseFailure>()),
    );
  });
}
