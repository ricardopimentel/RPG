import 'dart:async';
import 'dart:convert';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:web_socket_channel/web_socket_channel.dart';
import 'package:flutter/foundation.dart';
import '../../core/constants.dart';
import '../../data/models.dart';

// ── Events ───────────────────────────────────────────────────────────────────
abstract class GameplayEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class GameConnectRequested extends GameplayEvent {
  final String campaignId;
  final String token;
  final String? userId; // Added to identify "Me" immediately
  final String? characterId; // To link character on connection
  GameConnectRequested(this.campaignId, this.token, {this.userId, this.characterId});
}

class GameMessageSent extends GameplayEvent {
  final String message;
  final ChatChannel channel;
  final String? replyToId;
  final String? replyToUser;
  final String? replyToContent;
  final String? replyToUserId; // Essential for the lock target
  final String? targetNpcName; // To trigger NPC persona

  GameMessageSent(this.message, {
    this.channel = ChatChannel.inCharacter,
    this.replyToId,
    this.replyToUser,
    this.replyToContent,
    this.replyToUserId,
    this.targetNpcName,
  });
}

class GameMessageReceived extends GameplayEvent {
  final Map<String, dynamic> rawData;
  GameMessageReceived(this.rawData);
}

class GameChannelToggled extends GameplayEvent {
  final ChatChannel channel;
  GameChannelToggled(this.channel);
}

class GameCharacterUpdated extends GameplayEvent {
  final Character character;
  GameCharacterUpdated(this.character);
  @override
  List<Object?> get props => [character];
}

class GameReplyInitiated extends GameplayEvent {
  final GameMessage message;
  GameReplyInitiated(this.message);
  @override
  List<Object?> get props => [message];
}

class GameCancelReplyRequested extends GameplayEvent {}

class GameDiceRolled extends GameplayEvent {
  final int result;
  final int sides;
  GameDiceRolled(this.result, this.sides);
}

class GamePassTurnRequested extends GameplayEvent {}

// ── States ───────────────────────────────────────────────────────────────────
abstract class GameplayState extends Equatable {
  @override
  List<Object?> get props => [];
}

class GameplayInitial extends GameplayState {}
class GameplayConnecting extends GameplayState {}

class GameplayConnected extends GameplayState {
  final List<GameMessage> icHistory;       // In-Character messages
  final List<GameMessage> oocHistory;      // Out-of-Character / Group messages
  final bool isWaitingResponse;
  final Character? activeCharacter;
  final List<ActivePlayer> activePlayers;
  final List<NPC> npcs;
  final TurnState? turnState;
  final Map<String, dynamic>? diceRequest;
  final String gameMode;                   // EXPLORATION or COMBAT
  final int turnCount;
  final ChatChannel selectedChannel;
  
  // New Lock & Notification state
  final bool isInputLocked;
  final bool isTargetOfLock;
  final bool hasActiveLock;
  final String? waitingForName;
  final String? lockerUserId;
  final String? lockerName;
  final String? lockTargetName;
  final String? myUserId;
  final GameMessage? activeReplyMessage;
  final int unreadICCount;
  final int unreadOOCCount;

  GameplayConnected({
    this.icHistory = const [],
    this.oocHistory = const [],
    this.isWaitingResponse = false,
    this.activeCharacter,
    this.activePlayers = const [],
    this.npcs = const [],
    this.turnState,
    this.diceRequest,
    this.gameMode = 'EXPLORATION',
    this.turnCount = 0,
    this.selectedChannel = ChatChannel.inCharacter,
    this.isInputLocked = false,
    this.isTargetOfLock = false,
    this.hasActiveLock = false,
    this.waitingForName,
    this.lockerUserId,
    this.lockerName,
    this.lockTargetName,
    this.myUserId,
    this.activeReplyMessage,
    this.unreadICCount = 0,
    this.unreadOOCCount = 0,
  });

  List<GameMessage> get currentHistory =>
      selectedChannel == ChatChannel.inCharacter ? icHistory : oocHistory;

  GameplayConnected copyWith({
    List<GameMessage>? icHistory,
    List<GameMessage>? oocHistory,
    bool? isWaitingResponse,
    Character? activeCharacter,
    List<ActivePlayer>? activePlayers,
    List<NPC>? npcs,
    TurnState? turnState,
    Map<String, dynamic>? diceRequest,
    String? gameMode,
    int? turnCount,
    ChatChannel? selectedChannel,
    bool? isInputLocked,
    bool? isTargetOfLock,
    bool? hasActiveLock,
    String? waitingForName,
    String? lockerUserId,
    String? lockerName,
    String? lockTargetName,
    String? myUserId,
    GameMessage? activeReplyMessage,
    int? unreadICCount,
    int? unreadOOCCount,
  }) {
    return GameplayConnected(
      icHistory: icHistory ?? this.icHistory,
      oocHistory: oocHistory ?? this.oocHistory,
      isWaitingResponse: isWaitingResponse ?? this.isWaitingResponse,
      activeCharacter: activeCharacter ?? this.activeCharacter,
      activePlayers: activePlayers ?? this.activePlayers,
      npcs: npcs ?? this.npcs,
      turnState: turnState ?? this.turnState,
      diceRequest: diceRequest ?? this.diceRequest,
      gameMode: gameMode ?? this.gameMode,
      turnCount: turnCount ?? this.turnCount,
      selectedChannel: selectedChannel ?? this.selectedChannel,
      isInputLocked: isInputLocked ?? this.isInputLocked,
      isTargetOfLock: isTargetOfLock ?? this.isTargetOfLock,
      hasActiveLock: hasActiveLock ?? this.hasActiveLock,
      waitingForName: waitingForName ?? this.waitingForName,
      lockerUserId: lockerUserId ?? this.lockerUserId,
      lockerName: lockerName ?? this.lockerName,
      lockTargetName: lockTargetName ?? this.lockTargetName,
      myUserId: myUserId ?? this.myUserId,
      activeReplyMessage: activeReplyMessage ?? this.activeReplyMessage,
      unreadICCount: unreadICCount ?? this.unreadICCount,
      unreadOOCCount: unreadOOCCount ?? this.unreadOOCCount,
    );
  }

  @override
  List<Object?> get props => [
    icHistory, oocHistory, isWaitingResponse, activeCharacter, 
    activePlayers, npcs, turnState, diceRequest, gameMode, turnCount, selectedChannel,
    isInputLocked, isTargetOfLock, hasActiveLock, waitingForName, lockerUserId, lockerName, lockTargetName, myUserId, activeReplyMessage, unreadICCount, unreadOOCCount,
  ];
}

class GameplayError extends GameplayState {
  final String error;
  GameplayError(this.error);
  @override
  List<Object?> get props => [error];
}

// ── Bloc ─────────────────────────────────────────────────────────────────────
class GameplayBloc extends Bloc<GameplayEvent, GameplayState> {
  WebSocketChannel? _channel;
  String? _myUserId; // Internal store for identity
  final List<GameMessage> _icHistory = [];
  final List<GameMessage> _oocHistory = [];
  StreamSubscription? _subscription;

  GameplayBloc() : super(GameplayInitial()) {
    on<GameConnectRequested>(_onConnect);
    on<GameMessageReceived>(_onMessageReceived);
    on<GameMessageSent>(_onMessageSent);
    on<GameChannelToggled>(_onChannelToggled);
    on<GameCharacterUpdated>((event, emit) {
      if (state is GameplayConnected) {
        emit((state as GameplayConnected).copyWith(activeCharacter: event.character));
      }
    });

    on<GameReplyInitiated>((event, emit) {
      if (state is GameplayConnected) {
        emit((state as GameplayConnected).copyWith(activeReplyMessage: event.message));
      }
    });

    on<GameCancelReplyRequested>((event, emit) {
      if (state is GameplayConnected) {
        final s = state as GameplayConnected;
        // Se estivermos travados no servidor, mandamos o sinal de cancelamento
        if (s.isInputLocked) {
          _channel?.sink.add(jsonEncode({"type": "CANCEL_REPLY"}));
        }
        emit(s.copyWith(activeReplyMessage: null, isInputLocked: false, waitingForName: null));
      }
    });

    on<GameDiceRolled>((event, emit) {
      if (state is GameplayConnected) {
        _channel?.sink.add(jsonEncode({
          "type": "DICE_RESULT",
          "result": event.result,
          "sides": event.sides
        }));
        // Limpa o diceRequest da UI
        emit((state as GameplayConnected).copyWith(diceRequest: null));
      }
    });

    on<GamePassTurnRequested>((event, emit) {
      if (state is GameplayConnected) {
        _channel?.sink.add(jsonEncode({"type": "PASS_TURN"}));
      }
    });
  }

  Future<void> _onConnect(GameConnectRequested event, Emitter<GameplayState> emit) async {
    emit(GameplayConnecting());
    _myUserId = event.userId; // Store the provided userId
    _icHistory.clear();
    _oocHistory.clear();
    
    // Synthetic Welcome Message for OOC
    _oocHistory.add(GameMessage(
      id: 'welcome_msg',
      type: 'ooc_message',
      content: 'Bem-vindo ao grupo de jogo! Aqui você pode conversar com outros jogadores fora do personagem, tirar dúvidas e marcar as sessões.',
      userName: 'Mestre da Mesa',
      userId: 'system',
      channel: ChatChannel.outOfCharacter,
      createdAt: DateTime.now(),
    ));
    try {
      var url = "${AppConstants.wsUrl}/play/${event.campaignId}?token=${event.token}";
      if (event.characterId != null) {
        url += "&character_id=${event.characterId}";
      }
      _channel = WebSocketChannel.connect(Uri.parse(url));

      _subscription = _channel!.stream.listen(
        (data) {
          final raw = jsonDecode(data);
          add(GameMessageReceived(raw));
        },
        onError: (e) {
          add(GameMessageReceived({'type': 'error', 'content': e.toString()}));
        },
      );

      emit(GameplayConnected(myUserId: _myUserId));
    } catch (e) {
      emit(GameplayError(e.toString()));
    }
  }

  void _onMessageReceived(GameMessageReceived event, Emitter<GameplayState> emit) {
    final type = event.rawData['type'];
    debugPrint('--- [WS DATA RECEIVED] ---');
    debugPrint('Type: $type');
    debugPrint('Raw Map: ${event.rawData}');

    if (type == 'character_info') {
      debugPrint('Tentando processar character_info...');
      if (state is GameplayConnected) {
        try {
          final charMap = event.rawData['character'];
          debugPrint('JSON do Personagem: $charMap');
          final char = Character.fromJson(charMap);
          debugPrint('Personagem desserializado: ${char.name}');
          emit((state as GameplayConnected).copyWith(activeCharacter: char));
        } catch (e) {
          debugPrint('ERRO CRÍTICO AO PROCESSAR PERSONAGEM: $e');
        }
      } else {
        debugPrint('AVISO: Recebido character_info em estado inválido: ${state.runtimeType}');
      }
      return;
    }

    // ── Sync State (initial connection) ─────────────────────────────────────
    if (type == 'SYNC_STATE') {
      if (state is GameplayConnected) {
        final s = state as GameplayConnected;
        final players = (event.rawData['active_players'] as List? ?? [])
            .map((p) => ActivePlayer.fromJson(p))
            .toList();
            
        final npcsData = (event.rawData['npcs'] as List? ?? [])
            .map((n) => NPC.fromJson(n))
            .toList();
            
        final turnStateMap = event.rawData['turn_state'];
        final currentTurnState = turnStateMap != null ? TurnState.fromJson(turnStateMap) : null;

        final lockData = event.rawData['lock'];
        final isLocked = lockData != null && lockData['locked_user_id'] == _myUserId;
        final isTarget = lockData != null && lockData['target_user_id'] == _myUserId;

        emit(s.copyWith(
          gameMode: event.rawData['mode'] ?? 'EXPLORATION',
          activePlayers: players,
          npcs: npcsData,
          turnState: currentTurnState,
          isInputLocked: isLocked,
          isTargetOfLock: isTarget,
          hasActiveLock: lockData != null,
          waitingForName: isLocked ? lockData['target_user_name'] : (isTarget ? lockData['locked_user_name'] : null),
          lockerUserId: isTarget ? lockData['locked_user_id'] : null,
          lockerName: lockData != null ? lockData['locked_user_name'] : null,
          lockTargetName: lockData != null ? lockData['target_user_name'] : null,
          myUserId: _myUserId,
          turnCount: currentTurnState?.round ?? 1,
        ));
      }
      return;
    }

    // ── Lock Update ─────────────────────────────────────────────────────────
    if (type == 'lock_update') {
      if (state is GameplayConnected) {
        final s = state as GameplayConnected;
        final lockData = event.rawData['lock'];
        final isLocked = lockData != null && lockData['locked_user_id'] == _myUserId;
        final isTarget = lockData != null && lockData['target_user_id'] == _myUserId;
        emit(s.copyWith(
          isInputLocked: isLocked,
          isTargetOfLock: isTarget,
          hasActiveLock: lockData != null,
          waitingForName: isLocked ? lockData['target_user_name'] : (isTarget ? lockData['locked_user_name'] : null),
          lockerUserId: isTarget ? lockData['locked_user_id'] : null,
          lockerName: lockData != null ? lockData['locked_user_name'] : null,
          lockTargetName: lockData != null ? lockData['target_user_name'] : null,
          // Se destravou, limpamos a mensagem de reply ativa
          activeReplyMessage: isLocked ? s.activeReplyMessage : null,
        ));
      }
      return;
    }

    // ── NPC Sync ────────────────────────────────────────────────────────────
    if (type == 'NPC_SYNC') {
      if (state is GameplayConnected) {
        final npcsData = (event.rawData['npcs'] as List? ?? [])
            .map((n) => NPC.fromJson(n))
            .toList();
        emit((state as GameplayConnected).copyWith(npcs: npcsData));
      }
      return;
    }

    // ── Turn Management ──────────────────────────────────────────────────────
    if (type == 'TURN_CHANGED') {
      if (state is GameplayConnected) {
        final turnStateMap = event.rawData['turn_state'];
        if (turnStateMap != null) {
          final newState = TurnState.fromJson(turnStateMap);
          emit((state as GameplayConnected).copyWith(
            turnState: newState,
            turnCount: newState.round,
          ));
        }
      }
      return;
    }

    // ── Dice Roll Request ────────────────────────────────────────────────────
    if (type == 'SHOW_DICE_BUTTON') {
      if (state is GameplayConnected) {
        final userId = event.rawData['user_id'];
        if (userId == _myUserId) {
          emit((state as GameplayConnected).copyWith(
            diceRequest: {
              "sides": event.rawData['sides'] ?? 20,
              "reason": event.rawData['reason'] ?? "Ação"
            }
          ));
        }
      }
      return;
    }

    // ── Player joined ───────────────────────────────────────────────────────
    if (type == 'PLAYER_JOINED') {
      if (state is GameplayConnected) {
        final s = state as GameplayConnected;
        final newPlayer = ActivePlayer.fromJson(event.rawData);
        final updated = [...s.activePlayers];
        if (!updated.any((p) => p.userId == newPlayer.userId)) {
          updated.add(newPlayer);
        }
        emit(s.copyWith(activePlayers: updated));
      }
      return; // Skip adding to chat history
    }

    // ── Player left ─────────────────────────────────────────────────────────
    if (type == 'PLAYER_LEFT') {
      if (state is GameplayConnected) {
        final s = state as GameplayConnected;
        final userId = event.rawData['user_id'];
        final updated = s.activePlayers.where((p) => p.userId != userId).toList();
        emit(s.copyWith(activePlayers: updated));
      }
      return; // Skip adding to chat history
    }

    // ── Chat History ────────────────────────────────────────────────────────
    if (type == 'history') {
      _icHistory.clear();
      _oocHistory.clear();
      final messages = event.rawData['messages'] as List? ?? [];
      for (var m in messages) {
        final msg = GameMessage.fromJson(m);
        if (msg.channel == ChatChannel.outOfCharacter) {
          _oocHistory.add(msg);
        } else {
          _icHistory.add(msg);
        }
      }
      if (state is GameplayConnected) {
        emit((state as GameplayConnected).copyWith(
          icHistory: List.from(_icHistory),
          oocHistory: List.from(_oocHistory),
        ));
      }
      return;
    }

    // ── Regular messages (system, player_message, dm_message, error) ────────
    final newMsg = GameMessage.fromJson(event.rawData);
    final isOoc = newMsg.channel == ChatChannel.outOfCharacter;

    // Deduplication & Optimistic Replacement
    final targetList = isOoc ? _oocHistory : _icHistory;
    
    // 1. Check if we already have this specific ID (prevents duplicates from multi-broadcast)
    if (newMsg.id != null && targetList.any((m) => m.id == newMsg.id)) {
      debugPrint('Message already exists with ID: ${newMsg.id}');
      return;
    }

    // 2. Try to find a matching optimistic message to replace
    // We match by content and userId/userName for player/ooc messages
    final isPlayerMsg = newMsg.type == 'player_message' || newMsg.type == 'ooc_message';
    final optimisticIndex = isPlayerMsg 
        ? targetList.indexWhere((m) => 
            m.id == null && 
            m.content == newMsg.content && 
            (m.userId == newMsg.userId || m.userName == newMsg.userName))
        : -1;

    if (optimisticIndex != -1) {
      debugPrint('Replacing optimistic message at index $optimisticIndex with server message (ID: ${newMsg.id})');
      targetList[optimisticIndex] = newMsg;
    } else {
      // If it's a DM message and it exactly matches an existing DM message content, 
      // maybe check if we should add it. For now, assume IDs handle it.
      targetList.add(newMsg);
    }
    
    // Sort by createdAt if available (though history usually comes ordered)
    // targetList.sort((a, b) => (a.createdAt ?? DateTime.now()).compareTo(b.createdAt ?? DateTime.now()));

    if (state is GameplayConnected) {
      final s = state as GameplayConnected;
      final stopWaiting = type == 'dm_message' || type == 'error';
      // Local turnCount increment removed - we now rely on server-authoritative turnState.round
      final newTurnCount = s.turnCount;
      
      // Incrementar notificações se não estiver no canal
      int newUnreadIC = s.unreadICCount;
      int newUnreadOOC = s.unreadOOCCount;
      
      if (newMsg.channel != s.selectedChannel) {
        if (newMsg.channel == ChatChannel.inCharacter) {
          newUnreadIC++;
        } else {
          newUnreadOOC++;
        }
      }

      emit(s.copyWith(
        icHistory: List.from(_icHistory),
        oocHistory: List.from(_oocHistory),
        isWaitingResponse: stopWaiting ? false : s.isWaitingResponse,
        turnCount: newTurnCount,
        unreadICCount: newUnreadIC,
        unreadOOCCount: newUnreadOOC,
      ));
    }
  }

  void _onMessageSent(GameMessageSent event, Emitter<GameplayState> emit) {
    if (_channel != null && state is GameplayConnected) {
      final s = state as GameplayConnected;
      final isOoc = event.channel == ChatChannel.outOfCharacter;

      // Optimistic UI
      final optimistic = GameMessage(
        type: isOoc ? 'ooc_message' : 'player_message',
        content: event.message,
        userName: s.activeCharacter?.name ?? 'Você',
        userId: _myUserId,
        channel: event.channel,
        createdAt: DateTime.now(),
        replyToId: event.replyToId,
        replyToUser: event.replyToUser,
        replyToContent: event.replyToContent,
      );

      final newIc = List<GameMessage>.from(_icHistory);
      final newOoc = List<GameMessage>.from(_oocHistory);
      if (isOoc) {
        _oocHistory.add(optimistic);
        newOoc.add(optimistic);
      } else {
        _icHistory.add(optimistic);
        newIc.add(optimistic);
      }

      emit(s.copyWith(
        icHistory: newIc,
        oocHistory: newOoc,
        isWaitingResponse: (isOoc || event.replyToUserId != null || s.isTargetOfLock) ? false : true,
        activeReplyMessage: null, // Limpa o reply ao enviar
      ));

      _channel!.sink.add(jsonEncode({
        "type": isOoc ? "ooc_message" : "action",
        "content": event.message,
        "channel": isOoc ? "ooc" : "ic",
        "reply_to_id": event.replyToId,
        "reply_to_user": event.replyToUser,
        "reply_to_content": event.replyToContent,
        "reply_to_user_id": event.replyToUserId,
        "target_npc_name": event.targetNpcName,
      }));
    }
  }

  void _onChannelToggled(GameChannelToggled event, Emitter<GameplayState> emit) {
    if (state is GameplayConnected) {
      final s = state as GameplayConnected;
      emit(s.copyWith(
        selectedChannel: event.channel,
        // Limpa notificações do canal selecionado
        unreadICCount: event.channel == ChatChannel.inCharacter ? 0 : s.unreadICCount,
        unreadOOCCount: event.channel == ChatChannel.outOfCharacter ? 0 : s.unreadOOCCount,
      ));
    }
  }

  @override
  Future<void> close() {
    _subscription?.cancel();
    _channel?.sink.close();
    return super.close();
  }
}
