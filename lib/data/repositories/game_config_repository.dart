import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class GameConfigRepository {
  static const String _keyWorlds = 'game_config_worlds';
  static const String _keyRaces = 'game_config_races';
  static const String _keyClasses = 'game_config_classes';

  // Default data (initially from the flows)
  final List<Map<String, String>> _defaultWorlds = [
    {
      'name': 'Senhor dos Anéis',
      'id': 'lotr',
      'desc': 'FANTASIA ÉPICA',
      'img': 'assets/images/worlds/lotr.png',
      'lore': 'A Terceira Era está chegando ao fim. O Um Anel foi encontrado, e o destino da Terra Média repousa sobre os ombros de heróis improváveis. Em meio a reinos antigos, magos e exércitos imensos, a jornada para a Montanha da Perdição começa.'
    },
    {
      'name': 'Game of Thrones',
      'id': 'got',
      'desc': 'INTRIGA E GELO',
      'img': 'assets/images/worlds/got.png',
      'lore': 'Sete reinos em guerra. Casas nobres disputam o Trono de Ferro com intriga e aço. Enquanto reis caem e dragões retornam, uma ameaça ancestral surge além da Muralha. No jogo dos tronos, ou você vence, ou você morre.'
    },
    {
      'name': 'Roda do Tempo',
      'id': 'wot',
      'desc': 'DESTINO TECIDO',
      'img': 'assets/images/worlds/wot.png',
      'lore': 'O Tempo é uma roda que gira. O Tenebroso ameaça se libertar de sua prisão, e o Dragão Renascido deve enfrentar seu destino para salvar o mundo ou destruí-lo. Homens e mulheres que manipulam a Trama se preparam para a Última Batalha.'
    },
    {
      'name': 'Customizado',
      'id': 'custom',
      'desc': 'SUA PRÓPRIA LENDA',
      'img': 'assets/images/worlds/custom.png',
      'lore': ''
    },
  ];

  final List<Map<String, String>> _defaultRaces = [
    {'name': 'Humano', 'id': 'human', 'desc': 'Versáteis e ambiciosos, adaptam-se a qualquer situação.'},
    {'name': 'Elfo', 'id': 'elf', 'desc': 'Graciosos e antigos, mestres da magia e do arco.'},
    {'name': 'Anão', 'id': 'dwarf', 'desc': 'Resistentes e leais, forjados nas profundezas das montanhas.'},
    {'name': 'Orc', 'id': 'orc', 'desc': 'Poderosos e ferozes, sua força é lendária em batalha.'},
    {'name': 'Halfling', 'id': 'halfling', 'desc': 'Pequenos e ágeis, possuem uma sorte e furtividade incomuns.'},
  ];

  final List<Map<String, String>> _defaultClasses = [
    {'name': 'Guerreiro', 'id': 'warrior', 'desc': 'Mestre das armas e táticas de combate pesado.'},
    {'name': 'Mago', 'id': 'mage', 'desc': 'Estudioso das artes arcanas, manipula a realidade com feitiços.'},
    {'name': 'Clérigo', 'id': 'cleric', 'desc': 'Servo dos deuses, traz cura aos aliados e punição aos ímpios.'},
    {'name': 'Ladrão', 'id': 'rogue', 'desc': 'Especialista em infiltração, venenos e ataques furtivos.'},
    {'name': 'Paladino', 'id': 'paladin', 'desc': 'Guerreiro sagrado juramentado a uma causa superior.'},
  ];

  Future<List<Map<String, String>>> getWorlds() async {
    final prefs = await SharedPreferences.getInstance();
    final String? jsonStr = prefs.getString(_keyWorlds);
    if (jsonStr == null) return _defaultWorlds;
    return (json.decode(jsonStr) as List).map((e) => Map<String, String>.from(e)).toList();
  }

  Future<void> saveWorlds(List<Map<String, String>> worlds) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyWorlds, json.encode(worlds));
  }

  Future<List<Map<String, String>>> getRaces() async {
    final prefs = await SharedPreferences.getInstance();
    final String? jsonStr = prefs.getString(_keyRaces);
    if (jsonStr == null) return _defaultRaces;
    return (json.decode(jsonStr) as List).map((e) => Map<String, String>.from(e)).toList();
  }

  Future<void> saveRaces(List<Map<String, String>> races) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyRaces, json.encode(races));
  }

  Future<List<Map<String, String>>> getClasses() async {
    final prefs = await SharedPreferences.getInstance();
    final String? jsonStr = prefs.getString(_keyClasses);
    if (jsonStr == null) return _defaultClasses;
    return (json.decode(jsonStr) as List).map((e) => Map<String, String>.from(e)).toList();
  }

  Future<void> saveClasses(List<Map<String, String>> classes) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyClasses, json.encode(classes));
  }

  String exportToJson(List<Map<String, String>> worlds, List<Map<String, String>> races, List<Map<String, String>> classes) {
    return json.encode({
      'worlds': worlds,
      'races': races,
      'classes': classes,
    });
  }

  Future<void> importFromJson(String jsonStr) async {
    final Map<String, dynamic> data = json.decode(jsonStr);
    if (data.containsKey('worlds')) await saveWorlds((data['worlds'] as List).map((e) => Map<String, String>.from(e)).toList());
    if (data.containsKey('races')) await saveRaces((data['races'] as List).map((e) => Map<String, String>.from(e)).toList());
    if (data.containsKey('classes')) await saveClasses((data['classes'] as List).map((e) => Map<String, String>.from(e)).toList());
  }
}
