import 'dart:convert';
import '../../core/api_client.dart';
import '../models.dart';

class CampaignRepository {
  final ApiClient apiClient;

  CampaignRepository(this.apiClient);

  Future<List<Campaign>> getMyCampaigns() async {
    final response = await apiClient.get('/campaigns/my');
    if (response.statusCode == 200) {
      final List data = jsonDecode(response.body);
      return data.map((e) => Campaign.fromJson(e)).toList();
    }
    return [];
  }

  Future<Campaign?> createCampaign(String title, String system, String lore, String? characterId) async {
    final response = await apiClient.post('/campaigns/create', {
      'title': title,
      'rpg_system': system,
      'setting_description': lore,
      'character_id': characterId,
    });
    
    if (response.statusCode == 200) {
      return Campaign.fromJson(jsonDecode(response.body));
    }
    return null;
  }

  Future<Campaign?> joinCampaign(String code, String? characterId) async {
    final response = await apiClient.post('/campaigns/join/$code?character_id=$characterId', {});
    if (response.statusCode == 200) {
      return Campaign.fromJson(jsonDecode(response.body));
    }
    return null;
  }

  Future<Campaign?> updateCampaign(String id, Map<String, dynamic> data) async {
    final response = await apiClient.patch('/campaigns/$id', data);
    if (response.statusCode == 200) {
      return Campaign.fromJson(jsonDecode(response.body));
    }
    return null;
  }

  Future<bool> deleteCampaign(String id) async {
    final response = await apiClient.delete('/campaigns/$id');
    return response.statusCode == 200;
  }
}
