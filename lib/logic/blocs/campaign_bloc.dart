import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../data/models.dart';
import '../../data/repositories/campaign_repository.dart';

// Events
abstract class CampaignEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class LoadMyCampaigns extends CampaignEvent {}

class CreateCampaignRequested extends CampaignEvent {
  final String title, system, lore;
  final String? characterId;
  CreateCampaignRequested(this.title, this.system, this.lore, {this.characterId});
  @override
  List<Object?> get props => [title, system, lore, characterId];
}

class UpdateCampaignRequested extends CampaignEvent {
  final String id;
  final Map<String, dynamic> data;
  UpdateCampaignRequested(this.id, this.data);
  @override
  List<Object?> get props => [id, data];
}

class DeleteCampaignRequested extends CampaignEvent {
  final String id;
  DeleteCampaignRequested(this.id);
  @override
  List<Object?> get props => [id];
}

class JoinCampaignRequested extends CampaignEvent {
  final String code;
  final String? characterId;
  JoinCampaignRequested(this.code, {this.characterId});
  @override
  List<Object?> get props => [code, characterId];
}

// States
abstract class CampaignState extends Equatable {
  @override
  List<Object?> get props => [];
}

class CampaignInitial extends CampaignState {}
class CampaignLoading extends CampaignState {}
class CampaignLoaded extends CampaignState {
  final List<Campaign> campaigns;
  CampaignLoaded(this.campaigns);
  @override
  List<Object?> get props => [campaigns];
}
class CampaignOperationSuccess extends CampaignState {
  final Campaign campaign;
  CampaignOperationSuccess(this.campaign);
  @override
  List<Object?> get props => [campaign];
}
class CampaignFailure extends CampaignState {
  final String message;
  CampaignFailure(this.message);
  @override
  List<Object?> get props => [message];
}

// Bloc
class CampaignBloc extends Bloc<CampaignEvent, CampaignState> {
  final CampaignRepository repository;

  CampaignBloc({required this.repository}) : super(CampaignInitial()) {
    on<LoadMyCampaigns>((event, emit) async {
      emit(CampaignLoading());
      try {
        final campaigns = await repository.getMyCampaigns();
        emit(CampaignLoaded(campaigns));
      } catch (e) {
        emit(CampaignFailure(e.toString()));
      }
    });

    on<CreateCampaignRequested>((event, emit) async {
      emit(CampaignLoading());
      try {
        final campaign = await repository.createCampaign(event.title, event.system, event.lore, event.characterId);
        if (campaign != null) {
          emit(CampaignOperationSuccess(campaign));
          add(LoadMyCampaigns());
        } else {
          emit(CampaignFailure("Falha ao criar campanha"));
        }
      } catch (e) {
        emit(CampaignFailure(e.toString()));
      }
    });

    on<UpdateCampaignRequested>((event, emit) async {
      emit(CampaignLoading());
      try {
        final campaign = await repository.updateCampaign(event.id, event.data);
        if (campaign != null) {
          add(LoadMyCampaigns());
        } else {
          emit(CampaignFailure("Falha ao atualizar campanha"));
        }
      } catch (e) {
        emit(CampaignFailure(e.toString()));
      }
    });

    on<DeleteCampaignRequested>((event, emit) async {
      emit(CampaignLoading());
      try {
        final success = await repository.deleteCampaign(event.id);
        if (success) {
          add(LoadMyCampaigns());
        } else {
          emit(CampaignFailure("Falha ao excluir campanha"));
        }
      } catch (e) {
        emit(CampaignFailure(e.toString()));
      }
    });

    on<JoinCampaignRequested>((event, emit) async {
      emit(CampaignLoading());
      try {
        final campaign = await repository.joinCampaign(event.code, event.characterId);
        if (campaign != null) {
          emit(CampaignOperationSuccess(campaign));
          add(LoadMyCampaigns());
        } else {
          emit(CampaignFailure("Código inválido ou campanha não encontrada"));
        }
      } catch (e) {
        emit(CampaignFailure(e.toString()));
      }
    });
  }
}
