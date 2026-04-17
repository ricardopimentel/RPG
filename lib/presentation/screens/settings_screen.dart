import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:file_picker/file_picker.dart';
import '../../logic/blocs/game_config_bloc.dart';
import '../../data/repositories/game_config_repository.dart';
import '../../core/theme.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.woodDark,
      appBar: AppBar(
        title: Text("BIBLIOTECA ANTIGA", style: GoogleFonts.cinzel(color: AppTheme.primaryGold, fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: AppTheme.woodDark,
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppTheme.primaryGold,
          unselectedLabelColor: AppTheme.parchment.withOpacity(0.4),
          indicatorColor: AppTheme.primaryGold,
          labelStyle: GoogleFonts.cinzel(fontWeight: FontWeight.bold, fontSize: 12),
          tabs: const [
            Tab(text: "MUNDOS", icon: Icon(Icons.public)),
            Tab(text: "RAÇAS", icon: Icon(Icons.groups)),
            Tab(text: "CLASSES", icon: Icon(Icons.person_outline)),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.import_export, color: AppTheme.primaryGold),
            onPressed: () => _showExportImportMenu(context),
            tooltip: 'Importar/Exportar JSON',
          ),
        ],
      ),
      body: BlocBuilder<GameConfigBloc, GameConfigState>(
        builder: (context, state) {
          if (state is GameConfigLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state is GameConfigLoaded) {
            return TabBarView(
              controller: _tabController,
              children: [
                _buildList(context, state.worlds, "Mundo", (updated) => context.read<GameConfigBloc>().add(UpdateWorlds(updated))),
                _buildList(context, state.races, "Raça", (updated) => context.read<GameConfigBloc>().add(UpdateRaces(updated))),
                _buildList(context, state.classes, "Classe", (updated) => context.read<GameConfigBloc>().add(UpdateClasses(updated))),
              ],
            );
          }
          return const Center(child: Text("Erro ao carregar configurações"));
        },
      ),
    );
  }

  Widget _buildList(BuildContext context, List<Map<String, String>> items, String typeLabel, Function(List<Map<String, String>>) onUpdate) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: items.length + 1,
      itemBuilder: (context, index) {
        if (index == items.length) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Center(
              child: ElevatedButton.icon(
                onPressed: () => _showEditDialog(context, {}, (newItem) {
                  final newList = List<Map<String, String>>.from(items)..add(newItem);
                  onUpdate(newList);
                }, isNew: true),
                icon: const Icon(Icons.add),
                label: Text("ADICIONAR $typeLabel"),
              ),
            ),
          );
        }

        final item = items[index];
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: AppTheme.parchmentDecoration,
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: AppTheme.woodMedium.withOpacity(0.1),
              child: const Icon(Icons.auto_stories, color: AppTheme.inkPrimary, size: 20),
            ),
            title: Text(item['name']?.toUpperCase() ?? "SEM NOME", 
              style: GoogleFonts.cinzel(color: AppTheme.inkPrimary, fontWeight: FontWeight.bold)),
            subtitle: Text(item['desc'] ?? "", 
              maxLines: 1, overflow: TextOverflow.ellipsis,
              style: GoogleFonts.patrickHand(color: AppTheme.inkSecondary)),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: const Icon(Icons.edit, color: Colors.blueGrey, size: 20),
                  onPressed: () => _showEditDialog(context, item, (updatedItem) {
                    final newList = List<Map<String, String>>.from(items);
                    newList[index] = updatedItem;
                    onUpdate(newList);
                  }),
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline, color: Colors.redAccent, size: 20),
                  onPressed: () {
                    final newList = List<Map<String, String>>.from(items)..removeAt(index);
                    onUpdate(newList);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showEditDialog(BuildContext context, Map<String, String> item, Function(Map<String, String>) onSave, {bool isNew = false}) {
    final nameController = TextEditingController(text: item['name']);
    final idController = TextEditingController(text: item['id']);
    final descController = TextEditingController(text: item['desc']);
    final imgController = TextEditingController(text: item['img']);
    final loreController = TextEditingController(text: item['lore']);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.parchment,
        title: Text(isNew ? "NOVO ITEM" : "EDITAR ITEM", style: GoogleFonts.cinzel(color: AppTheme.inkPrimary, fontWeight: FontWeight.bold)),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildField("Nome", nameController),
              _buildField("ID (ex: warrior, lotr)", idController),
              _buildField("Descrição Curta", descController),
              _buildField("Caminho da Imagem", imgController),
              if (item.containsKey('lore') || isNew) _buildField("Lore / Texto Base", loreController, maxLines: 4),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("CANCELAR")),
          ElevatedButton(
            onPressed: () {
              final newItem = {
                'name': nameController.text,
                'id': idController.text,
                'desc': descController.text,
                'img': imgController.text,
              };
              if (loreController.text.isNotEmpty || item.containsKey('lore')) {
                newItem['lore'] = loreController.text;
              }
              onSave(newItem);
              Navigator.pop(context);
            },
            child: const Text("SALVAR"),
          ),
        ],
      ),
    );
  }

  Widget _buildField(String label, TextEditingController controller, {int maxLines = 1}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextField(
        controller: controller,
        maxLines: maxLines,
        style: const TextStyle(color: AppTheme.inkPrimary),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(color: AppTheme.inkSecondary),
          filled: true,
          fillColor: AppTheme.woodMedium.withOpacity(0.05),
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }

  void _showExportImportMenu(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.woodDark,
      builder: (context) => Container(
        padding: const EdgeInsets.symmetric(vertical: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.download, color: AppTheme.primaryGold),
              title: Text("EXPORTAR CONFIGURAÇÕES", style: GoogleFonts.cinzel(color: AppTheme.parchment)),
              subtitle: const Text("Gera um JSON para backup ou compartilhamento", style: TextStyle(color: Colors.white24, fontSize: 11)),
              onTap: () async {
                final state = context.read<GameConfigBloc>().state;
                if (state is GameConfigLoaded) {
                  final jsonStr = GameConfigRepository().exportToJson(state.worlds, state.races, state.classes);
                  // Em uma app real, salvaríamos o arquivo. Aqui, mostraremos um dialog com o texto.
                  _showJsonOutput(context, jsonStr);
                }
              },
            ),
            ListTile(
              leading: const Icon(Icons.upload, color: AppTheme.primaryGold),
              title: Text("IMPORTAR CONFIGURAÇÕES", style: GoogleFonts.cinzel(color: AppTheme.parchment)),
              subtitle: const Text("Carrega dados de um JSON externo", style: TextStyle(color: Colors.white24, fontSize: 11)),
              onTap: () async {
                Navigator.pop(context);
                final result = await FilePicker.platform.pickFiles(type: FileType.any);
                if (result != null && result.files.single.bytes != null) {
                  final content = utf8.decode(result.files.single.bytes!);
                  context.read<GameConfigBloc>().add(ImportConfigJson(content));
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showJsonOutput(BuildContext context, String jsonStr) {
    Navigator.pop(context);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.parchment,
        title: Text("JSON EXPORTADO", style: GoogleFonts.cinzel(color: AppTheme.inkPrimary, fontWeight: FontWeight.bold)),
        content: SingleChildScrollView(
          child: SelectableText(jsonStr, style: const TextStyle(fontFamily: 'monospace', fontSize: 10, color: AppTheme.inkPrimary)),
        ),
        actions: [
          ElevatedButton(onPressed: () => Navigator.pop(context), child: const Text("FECHAR")),
        ],
      ),
    );
  }
}
