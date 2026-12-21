import 'package:poke_app/core/result.dart';
import 'package:poke_app/features/pokedex/data/datasources/pokemon_local_data_source.dart';
import 'package:poke_app/features/pokedex/data/datasources/pokemon_remote_data_source.dart';
import 'package:poke_app/features/pokedex/domain/entities/pokemon_detail.dart';
import 'package:poke_app/features/pokedex/domain/entities/pokemon_page.dart';
import 'package:poke_app/features/pokedex/domain/failures/pokedex_failure.dart';
import 'package:poke_app/features/pokedex/domain/repositories/pokemon_repository.dart';

class PokemonRepositoryImpl implements PokemonRepository {
  PokemonRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
  });

  final PokemonRemoteDataSource remoteDataSource;
  final PokemonLocalDataSource localDataSource;

  @override
  Future<Result<PokemonPage, PokedexFailure>> getPokemonPage({
    required int offset,
    int limit = 20,
  }) async {
    try {
      final page = await remoteDataSource.fetchPage(
        offset: offset,
        limit: limit,
      );
      await localDataSource.savePage(page);
      return Ok(page);
    } on PokedexFailure catch (failure) {
      return _pageFromCache(offset, failure);
    } on Object {
      return _pageFromCache(offset, const NetworkFailure());
    }
  }

  @override
  Future<Result<PokemonDetail, PokedexFailure>> getPokemonDetail(int id) async {
    try {
      final detail = await remoteDataSource.fetchDetail(id);
      await localDataSource.saveDetail(detail);
      return Ok(detail);
    } on PokedexFailure catch (failure) {
      return _detailFromCache(id, failure);
    } on Object {
      return _detailFromCache(id, const NetworkFailure());
    }
  }

  Future<Result<PokemonPage, PokedexFailure>> _pageFromCache(
    int offset,
    PokedexFailure failure,
  ) async {
    final cached = await localDataSource.readPage(offset);
    if (cached != null) {
      return Ok(cached);
    }
    if (failure is ParseFailure) {
      return Err(failure);
    }
    return const Err(CacheMissFailure());
  }

  Future<Result<PokemonDetail, PokedexFailure>> _detailFromCache(
    int id,
    PokedexFailure failure,
  ) async {
    final cached = await localDataSource.readDetail(id);
    if (cached != null) {
      return Ok(cached);
    }
    if (failure is NotFoundFailure || failure is ParseFailure) {
      return Err(failure);
    }
    return const Err(CacheMissFailure());
  }
}
