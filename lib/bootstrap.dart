import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:hive_ce_flutter/hive_ce_flutter.dart';
import 'package:poke_app/app.dart';
import 'package:poke_app/features/pokedex/data/datasources/pokemon_local_data_source.dart';
import 'package:poke_app/features/pokedex/data/datasources/pokemon_remote_data_source.dart';
import 'package:poke_app/features/pokedex/data/repositories/pokemon_repository_impl.dart';

Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();
  GoRouter.optionURLReflectsImperativeAPIs = true;
  await Hive.initFlutter();
  final box = await Hive.openBox<String>(pokedexCacheBoxName);
  final localDataSource = HivePokemonLocalDataSource(box);
  await localDataSource.ensureSchema();

  final dio = Dio(
    BaseOptions(
      baseUrl: 'https://pokeapi.co/api/v2',
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
    ),
  );

  final repository = PokemonRepositoryImpl(
    remoteDataSource: DioPokemonRemoteDataSource(dio),
    localDataSource: localDataSource,
  );

  runApp(PokedexApp(repository: repository));
}
