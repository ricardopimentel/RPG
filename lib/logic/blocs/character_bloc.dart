import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../data/models.dart';
import '../../data/repositories/character_repository.dart';

// Events
abstract class CharacterEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class LoadMyCharacters extends CharacterEvent {}

class CreateCharacterRequested extends CharacterEvent {
  final String name, race, occupation, alignment, gender;
  final String? bio;
  final int level;
  final Map<String, int> stats;
  final int gold;
  final List<dynamic> inventory;
  final List<int>? profileImageBytes;
  final String? profileImageName;
  final List<int>? bodyImageBytes;
  final String? bodyImageName;

  CreateCharacterRequested({
    required this.name,
    required this.race,
    required this.occupation,
    required this.alignment,
    required this.gender,
    this.bio,
    required this.level,
    required this.stats,
    this.gold = 50,
    this.inventory = const [],
    this.profileImageBytes,
    this.profileImageName,
    this.bodyImageBytes,
    this.bodyImageName,
  });

  @override
  List<Object?> get props => [name, race, occupation, alignment, gender, bio, level, stats, gold, inventory];
}

class UpdateCharacterRequested extends CharacterEvent {
  final String id;
  final Map<String, dynamic> data;
  UpdateCharacterRequested(this.id, this.data);
  @override
  List<Object?> get props => [id, data];
}

class DeleteCharacterRequested extends CharacterEvent {
  final String id;
  DeleteCharacterRequested(this.id);
  @override
  List<Object?> get props => [id];
}

class UploadCharacterImagesRequested extends CharacterEvent {
  final String characterId;
  final List<int>? profileImageBytes;
  final String? profileImageName;
  final List<int>? bodyImageBytes;
  final String? bodyImageName;

  UploadCharacterImagesRequested({
    required this.characterId,
    this.profileImageBytes,
    this.profileImageName,
    this.bodyImageBytes,
    this.bodyImageName,
  });

  @override
  List<Object?> get props => [characterId];
}

// States
abstract class CharacterState extends Equatable {
  @override
  List<Object?> get props => [];
}

class CharacterInitial extends CharacterState {}
class CharacterLoading extends CharacterState {}
class CharacterLoaded extends CharacterState {
  final List<Character> characters;
  CharacterLoaded(this.characters);
  @override
  List<Object?> get props => [characters];
}
class CharacterError extends CharacterState {
  final String message;
  CharacterError(this.message);
  @override
  List<Object?> get props => [message];
}

// Bloc
class CharacterBloc extends Bloc<CharacterEvent, CharacterState> {
  final CharacterRepository repository;

  CharacterBloc({required this.repository}) : super(CharacterInitial()) {
    on<LoadMyCharacters>((event, emit) async {
      emit(CharacterLoading());
      try {
        final characters = await repository.getMyCharacters();
        emit(CharacterLoaded(characters));
      } catch (e) {
        emit(CharacterError(e.toString()));
      }
    });

    on<CreateCharacterRequested>((event, emit) async {
      emit(CharacterLoading());
      try {
        final character = await repository.createCharacter(
          name: event.name,
          race: event.race,
          occupation: event.occupation,
          level: event.level,
          alignment: event.alignment,
          gender: event.gender,
          bio: event.bio,
          stats: event.stats,
          combat: {"pv_max": 20, "pv_atual": 20, "ca": 10 + ((event.stats['DES'] ?? 10) - 10) ~/ 2, "iniciativa": ((event.stats['DES'] ?? 10) - 10) ~/ 2},
          gold: event.gold,
          inventory: event.inventory.isEmpty ? [{'name': 'Poção de Cura', 'quantity': 1}] : event.inventory,
        );
        if (character != null) {
          print("Character created: ${character.id}. Starting optional image uploads...");
          // Upload images if provided - wrapped in try/catch so one failure doesn't block the reload
          try {
            if (event.profileImageBytes != null && event.profileImageName != null) {
              print("Uploading profile image...");
              await repository.uploadImage(character.id, 'profile', event.profileImageBytes!, event.profileImageName!);
            }
          } catch (e) {
            print("Profile image upload failed: $e");
          }

          try {
            if (event.bodyImageBytes != null && event.bodyImageName != null) {
              print("Uploading body image...");
              await repository.uploadImage(character.id, 'body', event.bodyImageBytes!, event.bodyImageName!);
            }
          } catch (e) {
            print("Body image upload failed: $e");
          }

          add(LoadMyCharacters());
        } else {
          emit(CharacterError("Falha ao criar personagem no servidor."));
        }
      } catch (e) {
        emit(CharacterError(e.toString()));
      }
    });

    on<UpdateCharacterRequested>((event, emit) async {
      emit(CharacterLoading());
      try {
        final character = await repository.updateCharacter(event.id, event.data);
        if (character != null) {
          add(LoadMyCharacters());
        } else {
          emit(CharacterError("Falha ao atualizar personagem"));
        }
      } catch (e) {
        emit(CharacterError(e.toString()));
      }
    });

    on<DeleteCharacterRequested>((event, emit) async {
      emit(CharacterLoading());
      try {
        final success = await repository.deleteCharacter(event.id);
        if (success) {
          add(LoadMyCharacters());
        } else {
          emit(CharacterError("Falha ao excluir personagem"));
        }
      } catch (e) {
        emit(CharacterError(e.toString()));
      }
    });

    on<UploadCharacterImagesRequested>((event, emit) async {
      try {
        if (event.profileImageBytes != null && event.profileImageName != null) {
          await repository.uploadImage(event.characterId, 'profile', event.profileImageBytes!, event.profileImageName!);
        }
        if (event.bodyImageBytes != null && event.bodyImageName != null) {
          await repository.uploadImage(event.characterId, 'body', event.bodyImageBytes!, event.bodyImageName!);
        }
        add(LoadMyCharacters());
      } catch (e) {
        emit(CharacterError(e.toString()));
      }
    });
  }
}
