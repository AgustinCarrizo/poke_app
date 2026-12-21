import 'package:dio/dio.dart';
import 'package:poke_app/features/pokedex/data/dto/pokemon_detail_dto.dart';
import 'package:poke_app/features/pokedex/data/dto/pokemon_list_dto.dart';
import 'package:poke_app/features/pokedex/domain/entities/pokemon_detail.dart';
import 'package:poke_app/features/pokedex/domain/entities/pokemon_page.dart';
import 'package:poke_app/features/pokedex/domain/failures/pokedex_failure.dart';

abstract class PokemonRemoteDataSource {
  Future<PokemonPage> fetchPage({
    required int offset,
    required int limit,
  });

  Future<PokemonDetail> fetchDetail(int id);
}

class DioPokemonRemoteDataSource implements PokemonRemoteDataSource {
  DioPokemonRemoteDataSource(this._dio);

  final Dio _dio;

  @override
  Future<PokemonPage> fetchPage({
    required int offset,
    required int limit,
  }) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/pokemon',
        queryParameters: <String, dynamic>{
          'limit': limit,
          'offset': offset,
        },
      );
      final data = response.data;
      if (data == null) {
        throw const ParseFailure();
      }
      return PokemonListDto.fromJson(data).toPage(offset: offset);
    } on PokedexFailure {
      rethrow;
    } on DioException catch (error) {
      if (error.response?.statusCode == 404) {
        throw const NotFoundFailure(0);
      }
      throw const NetworkFailure();
    }
  }

  @override
  Future<PokemonDetail> fetchDetail(int id) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>('/pokemon/$id');
      final data = response.data;
      if (data == null) {
        throw const ParseFailure();
      }
      return PokemonDetailDto.fromJson(data).toEntity();
    } on PokedexFailure {
      rethrow;
    } on DioException catch (error) {
      if (error.response?.statusCode == 404) {
        throw NotFoundFailure(id);
      }
      throw const NetworkFailure();
    }
  }
}
