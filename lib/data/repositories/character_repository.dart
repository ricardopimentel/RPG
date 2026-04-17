import 'dart:convert';
import '../../core/api_client.dart';
import '../models.dart';

class CharacterRepository {
  final ApiClient apiClient;

  CharacterRepository(this.apiClient);

  Future<List<Character>> getMyCharacters() async {
    final response = await apiClient.get('/characters/me');
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((item) => Character.fromJson(item)).toList();
    }
    return [];
  }

  Future<Character?> createCharacter({
    required String name,
    required String race,
    required String occupation,
    required int level,
    required String alignment,
    required String gender,
    String? bio,
    required Map<String, dynamic> stats,
    required Map<String, dynamic> combat,
    required int gold,
    required List<dynamic> inventory,
  }) async {
    final response = await apiClient.post('/characters/create', {
      'name': name,
      'race': race,
      'occupation': occupation,
      'level': level,
      'alignment': alignment,
      'gender': gender,
      'bio': bio,
      'attributes': {
        'stats': stats,
        'combat': combat,
        'gold': gold,
        'inventory': inventory,
        'skills': [],
        'xp': 0,
      },
    });

    print("POST /characters/create status: ${response.statusCode}");
    if (response.statusCode == 200 || response.statusCode == 201) {
      print("Character created successfully: ${response.body}");
      return Character.fromJson(jsonDecode(response.body));
    } else {
      print("Character creation failed. Code: ${response.statusCode}, Body: ${response.body}");
    }
    return null;
  }

  Future<bool> linkToCampaign(String characterId, String campaignId) async {
    final response = await apiClient.post('/characters/link/$characterId/$campaignId', {});
    return response.statusCode == 200;
  }

  Future<Character?> uploadImage(String characterId, String imageType, List<int> bytes, String filename) async {
    final response = await apiClient.uploadFile(
      '/characters/$characterId/upload-image?image_type=$imageType',
      bytes,
      filename,
    );
    print("POST /upload-image status: ${response.statusCode}");
    if (response.statusCode == 200) {
      print("Image uploaded successfully.");
      return Character.fromJson(jsonDecode(response.body));
    } else {
      print("Image upload failed. Code: ${response.statusCode}, Body: ${response.body}");
    }
    return null;
  }

  Future<Character?> updateCharacter(String id, Map<String, dynamic> data) async {
    final response = await apiClient.patch('/characters/$id', data);
    if (response.statusCode == 200) {
      return Character.fromJson(jsonDecode(response.body));
    }
    return null;
  }

  Future<bool> deleteCharacter(String id) async {
    final response = await apiClient.delete('/characters/$id');
    return response.statusCode == 200;
  }
}
