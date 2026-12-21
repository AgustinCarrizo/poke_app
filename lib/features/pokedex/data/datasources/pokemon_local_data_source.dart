import 'dart:convert';

import 'package:hive_ce/hive_ce.dart';
import 'package:poke_app/features/pokedex/domain/entities/pokemon_detail.dart';
import 'package:poke_app/features/pokedex/domain/entities/pokemon_page.dart';

const int pokedexCacheSchemaVersion = 1;
const String pokedexCacheBoxName = 'pokedex_cache';

abstract class PokemonLocalDataSource {
  Future<void> ensureSchema();

  Future<void> savePage(PokemonPage page);

  Future<PokemonPage?> readPage(int offset);

  Future<void> saveDetail(PokemonDetail detail);

  Future<PokemonDetail?> readDetail(int id);
}

class HivePokemonLocalDataSource implements PokemonLocalDataSource {
  HivePokemonLocalDataSource(this._box);

  final Box<String> _box;

  static const String _schemaKey = 'schema_version';

  @override
  Future<void> ensureSchema() async {
    final rawVersion = _box.get(_schemaKey);
    final version = rawVersion == null ? null : int.tryParse(rawVersion);
    if (version != pokedexCacheSchemaVersion) {
      await _box.clear();
      await _box.put(_schemaKey, '$pokedexCacheSchemaVersion');
    }
  }

  @override
  Future<void> savePage(PokemonPage page) {
    return _box.put(_pageKey(page.offset), jsonEncode(page.toJson()));
  }

  @override
  Future<PokemonPage?> readPage(int offset) async {
    final raw = _box.get(_pageKey(offset));
    if (raw == null) {
      return null;
    }
    return PokemonPage.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  @override
  Future<void> saveDetail(PokemonDetail detail) {
    return _box.put(_detailKey(detail.id), jsonEncode(detail.toJson()));
  }

  @override
  Future<PokemonDetail?> readDetail(int id) async {
    final raw = _box.get(_detailKey(id));
    if (raw == null) {
      return null;
    }
    return PokemonDetail.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  String _pageKey(int offset) => 'list_page_$offset';

  String _detailKey(int id) => 'detail_$id';
}
