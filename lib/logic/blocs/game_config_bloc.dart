import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../data/repositories/game_config_repository.dart';

// ── Events ───────────────────────────────────────────────────────────────────
abstract class GameConfigEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class LoadGameConfig extends GameConfigEvent {}

class UpdateWorlds extends GameConfigEvent {
  final List<Map<String, String>> worlds;
  UpdateWorlds(this.worlds);
  @override
  List<Object?> get props => [worlds];
}

class UpdateRaces extends GameConfigEvent {
  final List<Map<String, String>> races;
  UpdateRaces(this.races);
  @override
  List<Object?> get props => [races];
}

class UpdateClasses extends GameConfigEvent {
  final List<Map<String, String>> classes;
  UpdateClasses(this.classes);
  @override
  List<Object?> get props => [classes];
}

class ImportConfigJson extends GameConfigEvent {
  final String jsonStr;
  ImportConfigJson(this.jsonStr);
  @override
  List<Object?> get props => [jsonStr];
}

// ── States ───────────────────────────────────────────────────────────────────
abstract class GameConfigState extends Equatable {
  @override
  List<Object?> get props => [];
}

class GameConfigInitial extends GameConfigState {}
class GameConfigLoading extends GameConfigState {}
class GameConfigLoaded extends GameConfigState {
  final List<Map<String, String>> worlds;
  final List<Map<String, String>> races;
  final List<Map<String, String>> classes;

  GameConfigLoaded({required this.worlds, required this.races, required this.classes});

  @override
  List<Object?> get props => [worlds, races, classes];
}
class GameConfigError extends GameConfigState {
  final String message;
  GameConfigError(this.message);
  @override
  List<Object?> get props => [message];
}

// ── Bloc ─────────────────────────────────────────────────────────────────────
class GameConfigBloc extends Bloc<GameConfigEvent, GameConfigState> {
  final GameConfigRepository repository;

  GameConfigBloc({required this.repository}) : super(GameConfigInitial()) {
    on<LoadGameConfig>((event, emit) async {
      emit(GameConfigLoading());
      try {
        final worlds = await repository.getWorlds();
        final races = await repository.getRaces();
        final classes = await repository.getClasses();
        emit(GameConfigLoaded(worlds: worlds, races: races, classes: classes));
      } catch (e) {
        emit(GameConfigError(e.toString()));
      }
    });

    on<UpdateWorlds>((event, emit) async {
      try {
        await repository.saveWorlds(event.worlds);
        add(LoadGameConfig());
      } catch (e) {
        emit(GameConfigError(e.toString()));
      }
    });

    on<UpdateRaces>((event, emit) async {
      try {
        await repository.saveRaces(event.races);
        add(LoadGameConfig());
      } catch (e) {
        emit(GameConfigError(e.toString()));
      }
    });

    on<UpdateClasses>((event, emit) async {
      try {
        await repository.saveClasses(event.classes);
        add(LoadGameConfig());
      } catch (e) {
        emit(GameConfigError(e.toString()));
      }
    });

    on<ImportConfigJson>((event, emit) async {
      emit(GameConfigLoading());
      try {
        await repository.importFromJson(event.jsonStr);
        add(LoadGameConfig());
      } catch (e) {
        emit(GameConfigError(e.toString()));
      }
    });
  }
}
