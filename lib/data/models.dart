import 'dart:typed_data';
import 'package:equatable/equatable.dart';

// ── Chat Channel ────────────────────────────────────────────────────────────
enum ChatChannel { inCharacter, outOfCharacter }

// ── TurnState ───────────────────────────────────────────────────────────────
class TurnState extends Equatable {
  final List<String> queue;
  final int currentIndex;
  final int round;

  const TurnState({required this.queue, required this.currentIndex, this.round = 1});

  factory TurnState.fromJson(Map<String, dynamic> json) {
    return TurnState(
      queue: List<String>.from(json['queue'] ?? []),
      currentIndex: json['current_index'] ?? 0,
      round: json['round'] ?? 1,
    );
  }

  String? get currentTurnUserId => queue.isNotEmpty && currentIndex < queue.length ? queue[currentIndex] : null;

  @override
  List<Object?> get props => [queue, currentIndex];
}

// ── NPC ─────────────────────────────────────────────────────────────────────
class NPC extends Equatable {
  final String id;
  final String name;

  const NPC({required this.id, required this.name});

  factory NPC.fromJson(Map<String, dynamic> json) {
    return NPC(id: json['id'] ?? '', name: json['name'] ?? '');
  }

  @override
  List<Object?> get props => [id, name];
}

// ── Active Player ───────────────────────────────────────────────────────────
class ActivePlayer extends Equatable {
  final String userId;
  final String userName;
  final String? charId;
  final String charName;
  final String occupation;
  final String gender;

  const ActivePlayer({
    required this.userId,
    required this.userName,
    required this.charId,
    required this.charName,
    required this.occupation,
    required this.gender,
  });

  factory ActivePlayer.fromJson(Map<String, dynamic> json) {
    return ActivePlayer(
      userId: json['user_id'] ?? '',
      userName: json['user_name'] ?? '',
      charId: json['char_id'],
      charName: json['char_name'] ?? 'Desconhecido',
      occupation: json['occupation'] ?? 'Guerreiro',
      gender: json['gender'] ?? 'Masculino',
    );
  }

  @override
  List<Object?> get props => [userId, charId];
}

// ── User ─────────────────────────────────────────────────────────────────────
class UserData extends Equatable {
  final String id;
  final String name;
  final String email;
  final String? profileImageUrl;

  const UserData({required this.id, required this.name, required this.email, this.profileImageUrl});

  factory UserData.fromJson(Map<String, dynamic> json) {
    return UserData(
      id: json['id'],
      name: json['name'],
      email: json['email'],
      profileImageUrl: json['profile_image_url'],
    );
  }

  @override
  List<Object?> get props => [id, name, email, profileImageUrl];
}

// ── Campaign ─────────────────────────────────────────────────────────────────
class Campaign extends Equatable {
  final String id;
  final String title;
  final String settingDescription;
  final String rpgSystem;
  final String inviteCode;

  const Campaign({
    required this.id,
    required this.title,
    required this.settingDescription,
    required this.rpgSystem,
    required this.inviteCode,
  });

  factory Campaign.fromJson(Map<String, dynamic> json) {
    return Campaign(
      id: json['id'],
      title: json['title'],
      settingDescription: json['setting_description'],
      rpgSystem: json['rpg_system'],
      inviteCode: json['invite_code'],
    );
  }

  @override
  List<Object?> get props => [id, title, inviteCode];
}

// ── Character ────────────────────────────────────────────────────────────────
class Character extends Equatable {
  final String id;
  final String name;
  final String race;
  final String occupation;
  final int level;
  final String alignment;
  final String gender;
  final String? bio;
  final Map<String, dynamic> attributes;
  final String? campaignId;
  final bool isAlive;
  final String? profileImageUrl;
  final String? bodyImageUrl;
  final Uint8List? profileImageBytesPreview;
  final Uint8List? bodyImageBytesPreview;

  const Character({
    required this.id,
    required this.name,
    required this.race,
    required this.occupation,
    required this.level,
    required this.alignment,
    required this.gender,
    this.bio,
    this.campaignId,
    required this.attributes,
    required this.isAlive,
    this.profileImageUrl,
    this.bodyImageUrl,
    this.profileImageBytesPreview,
    this.bodyImageBytesPreview,
  });

  factory Character.fromJson(Map<String, dynamic> json) {
    return Character(
      id: json['id'] ?? '',
      name: json['name'] ?? 'Desconhecido',
      race: json['race'] ?? 'Humano',
      occupation: json['occupation'] ?? 'Guerreiro',
      level: json['level'] ?? 1,
      alignment: json['alignment'] ?? 'Neutro',
      gender: json['gender'] ?? 'Masculino',
      bio: json['bio'],
      campaignId: json['campaign_id'],
      attributes: json['attributes'] ?? {},
      isAlive: json['is_alive'] ?? true,
      profileImageUrl: json['profile_image_url'],
      bodyImageUrl: json['body_image_url'],
    );
  }

  factory Character.empty() {
    return const Character(
      id: '',
      name: '',
      race: '',
      occupation: '',
      level: 1,
      alignment: '',
      gender: '',
      attributes: {},
      isAlive: true,
    );
  }

  @override
  List<Object?> get props => [id, name, race, occupation, level, gender, bio, campaignId, attributes, isAlive, profileImageUrl, bodyImageUrl, profileImageBytesPreview, bodyImageBytesPreview];

  int get hp {
    final combat = attributes['combat'];
    return int.tryParse(combat?['pv_atual']?.toString() ?? '20') ?? 20;
  }

  int get maxHp {
    final combat = attributes['combat'];
    return int.tryParse(combat?['pv_max']?.toString() ?? '20') ?? 20;
  }

  int get gold => int.tryParse(attributes['gold']?.toString() ?? '50') ?? 50;
  int get xp => int.tryParse(attributes['xp']?.toString() ?? '0') ?? 0;
  int get nextLevelXp => 100 * level;

  List<dynamic> get inventory => attributes['inventory'] is List ? attributes['inventory'] : [];

  Map<String, int> get stats {
    final s = attributes['stats'];
    if (s is Map) {
      return s.map((k, v) => MapEntry(k.toString(), int.tryParse(v.toString()) ?? 10));
    }
    return {"FOR": 10, "DES": 10, "CON": 10, "INT": 10, "SAB": 10, "CAR": 10};
  }

  Map<String, int> get mods {
    final m = attributes['mods'];
    if (m is Map) {
      return m.map((k, v) => MapEntry(k.toString(), int.tryParse(v.toString()) ?? 0));
    }
    return {};
  }
}

// ── Game Message ─────────────────────────────────────────────────────────────
class GameMessage extends Equatable {
  final String? id;
  final String type;
  final String? content;
  final String? userName;
  final String? userId;
  final ChatChannel channel;
  final String? userProfileUrl;
  final DateTime? createdAt;
  final String? replyToId;
  final String? replyToUser;
  final String? replyToContent;

  const GameMessage({
    this.id,
    required this.type,
    this.content,
    this.userName,
    this.userId,
    this.channel = ChatChannel.inCharacter,
    this.userProfileUrl,
    this.createdAt,
    this.replyToId,
    this.replyToUser,
    this.replyToContent,
  });

  factory GameMessage.fromJson(Map<String, dynamic> json) {
    final channelStr = json['channel']?.toString() ?? 'ic';
    return GameMessage(
      id: json['id'],
      type: json['type'],
      content: json['content'],
      userName: json['user'],
      userId: json['user_id'],
      channel: channelStr == 'ooc' ? ChatChannel.outOfCharacter : ChatChannel.inCharacter,
      userProfileUrl: json['user_profile_url'],
      createdAt: json['created_at'] != null ? DateTime.tryParse(json['created_at']) : null,
      replyToId: json['reply_to_id'],
      replyToUser: json['reply_to_user'],
      replyToContent: json['reply_to_content'],
    );
  }

  @override
  List<Object?> get props => [id, type, content, userName, userId, channel, replyToId];
}

