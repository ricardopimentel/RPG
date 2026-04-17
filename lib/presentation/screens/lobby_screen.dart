import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../logic/blocs/campaign_bloc.dart';
import '../../logic/blocs/character_bloc.dart';
import '../../logic/blocs/auth_bloc.dart';
import '../../data/models.dart';
import '../../core/theme.dart';
import 'tabletop_screen.dart';
import 'login_screen.dart';
import 'campaign_creation_flow.dart';
import 'profile_screen.dart';
import 'settings_screen.dart';
import 'package:flutter/services.dart';

class LobbyScreen extends StatefulWidget {
  const LobbyScreen({super.key});

  @override
  State<LobbyScreen> createState() => _LobbyScreenState();
}

class _LobbyScreenState extends State<LobbyScreen> {
  Character? _selectedCharacter;

  @override
  void initState() {
    super.initState();
    context.read<CampaignBloc>().add(LoadMyCampaigns());
    context.read<CharacterBloc>().add(LoadMyCharacters());
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<CampaignBloc, CampaignState>(
      listener: (context, state) {
        if (state is CampaignOperationSuccess) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Operação realizada com sucesso!")),
          );
          _selectedCharacter = null; // Reset
        } else if (state is CampaignFailure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message), backgroundColor: Colors.red),
          );
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text("CAMPANHAS ONLINE", style: GoogleFonts.cinzel(color: AppTheme.primaryGold, fontWeight: FontWeight.bold, letterSpacing: 2)),
          centerTitle: true,
          backgroundColor: AppTheme.woodDark.withOpacity(0.8),
          elevation: 4,
          shadowColor: Colors.black54,
          actions: [
            IconButton(
              icon: const Icon(Icons.settings, color: AppTheme.primaryGold),
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const SettingsScreen())),
              tooltip: 'Configurações',
            ),
            IconButton(
              icon: const Icon(Icons.person, color: AppTheme.primaryGold),
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const ProfileScreen())),
              tooltip: 'Perfil',
            ),
            const SizedBox(width: 8),
          ],
        ),
        body: BlocBuilder<CampaignBloc, CampaignState>(
          builder: (context, state) {
            if (state is CampaignLoading) {
              return const Center(child: CircularProgressIndicator());
            } else if (state is CampaignLoaded) {
              if (state.campaigns.isEmpty) {
                return _buildEmptyState();
              }
              return RefreshIndicator(
                onRefresh: () async => context.read<CampaignBloc>().add(LoadMyCampaigns()),
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: state.campaigns.length,
                  itemBuilder: (context, index) {
                    final campaign = state.campaigns[index];
                    return _buildCampaignCard(campaign);
                  },
                ),
              );
            } else if (state is CampaignFailure) {
              return Center(child: Text("Erro: ${state.message}"));
            }
            return const Center(child: Text("Nenhuma campanha disponível."));
          },
        ),
        floatingActionButton: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            FloatingActionButton(
              heroTag: 'join',
              onPressed: () => _showJoinCampaignDialog(context),
              backgroundColor: AppTheme.woodMedium,
              shape: CircleBorder(side: BorderSide(color: AppTheme.primaryGold.withOpacity(0.5), width: 1)),
              child: const Icon(Icons.group_add, color: AppTheme.primaryGold),
            ),
            const SizedBox(height: 12),
            FloatingActionButton(
              heroTag: 'create',
              onPressed: () => _handleNewCampaign(context),
              backgroundColor: AppTheme.primaryGold,
              child: const Icon(Icons.add, color: Colors.black),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.fort_outlined, size: 80, color: Colors.white.withOpacity(0.3)),
          const SizedBox(height: 16),
          const Text('Nenhuma campanha encontrada.', style: TextStyle(color: Colors.white70)),
          const SizedBox(height: 8),
          const Text('Crie uma mesa ou entre com um código.', style: TextStyle(color: Colors.white54)),
        ],
      ),
    );
  }

  Widget _buildCampaignCard(Campaign campaign) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: AppTheme.parchmentDecoration,
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            leading: Container(
              width: 48, height: 48,
              decoration: BoxDecoration(
                color: AppTheme.woodMedium.withOpacity(0.1),
                shape: BoxShape.circle,
                border: Border.all(color: AppTheme.woodMedium.withOpacity(0.3)),
              ),
              child: const Icon(Icons.fort, color: AppTheme.inkPrimary),
            ),
            title: Text(campaign.title.toUpperCase(), 
              style: GoogleFonts.cinzel(color: AppTheme.inkPrimary, fontWeight: FontWeight.bold, fontSize: 16)),
            subtitle: Text(campaign.rpgSystem, 
              style: GoogleFonts.patrickHand(color: AppTheme.inkSecondary, fontWeight: FontWeight.bold)),
            trailing: PopupMenuButton<String>(
              icon: const Icon(Icons.more_vert, color: AppTheme.inkPrimary),
              color: AppTheme.parchment,
              elevation: 8,
              onSelected: (value) {
                if (value == 'edit') {
                  _showEditCampaignDialog(context, campaign);
                } else if (value == 'delete') {
                  _showDeleteConfirmation(context, campaign);
                }
              },
              itemBuilder: (context) => [
                const PopupMenuItem(
                  value: 'edit',
                  child: ListTile(
                    leading: Icon(Icons.edit, color: Colors.blueAccent, size: 20),
                    title: Text('Editar', style: TextStyle(color: AppTheme.inkPrimary)),
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                  ),
                ),
                const PopupMenuItem(
                  value: 'delete',
                  child: ListTile(
                    leading: Icon(Icons.delete_forever, color: Colors.redAccent, size: 20),
                    title: Text('Excluir', style: TextStyle(color: AppTheme.inkPrimary)),
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                  ),
                ),
              ],
            ),
            onTap: () async {
              final charState = context.read<CharacterBloc>().state;
              if (charState is CharacterLoaded) {
                final linkedChar = charState.characters.where((c) => c.campaignId == campaign.id).toList();
                if (linkedChar.isNotEmpty) {
                  await Navigator.push(
                    context, 
                    MaterialPageRoute(builder: (context) => TabletopScreen(campaign: campaign, characterId: linkedChar.first.id))
                  );
                  context.read<CharacterBloc>().add(LoadMyCharacters());
                  context.read<CampaignBloc>().add(LoadMyCampaigns());
                } else {
                  if (charState.characters.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Crie um personagem primeiro!")));
                  } else {
                    _showSelectCharacterForCampaignDialog(context, campaign, charState.characters);
                  }
                }
              }
            },
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            decoration: BoxDecoration(
              color: AppTheme.woodMedium.withOpacity(0.05),
              border: const Border(top: BorderSide(color: Colors.black12)),
            ),
            child: Row(
              children: [
                const Icon(Icons.share, size: 14, color: AppTheme.inkSecondary),
                const SizedBox(width: 8),
                Text('CÓDIGO DE CONVITE:', 
                  style: GoogleFonts.cinzel(fontSize: 10, letterSpacing: 1, color: AppTheme.inkSecondary, fontWeight: FontWeight.bold)),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppTheme.woodDark.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(campaign.inviteCode, 
                    style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.inkPrimary, letterSpacing: 1.5, fontSize: 13)),
                ),
                const Spacer(),
                TextButton.icon(
                  onPressed: () {
                    Clipboard.setData(ClipboardData(text: campaign.inviteCode));
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Código copiado!")),
                    );
                  },
                  icon: const Icon(Icons.copy, size: 14),
                  label: const Text('COPIAR', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showSelectCharacterForCampaignDialog(BuildContext context, Campaign camp, List<Character> myChars) {
    Character? selected;
    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: AppTheme.parchment,
          title: Text('ESCOLHER PERSONAGEM', style: GoogleFonts.cinzel(color: AppTheme.inkPrimary, fontWeight: FontWeight.bold)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Selecione o herói que você usará nesta mesa:', style: TextStyle(color: AppTheme.inkSecondary, fontSize: 13)),
              const SizedBox(height: 16),
              DropdownButtonFormField<Character>(
                value: selected,
                dropdownColor: AppTheme.parchment,
                items: myChars.map((c) => DropdownMenuItem(value: c, child: Text(c.name, style: const TextStyle(color: AppTheme.inkPrimary)))).toList(),
                onChanged: (val) => setDialogState(() => selected = val),
                decoration: InputDecoration(
                  border: const OutlineInputBorder(),
                  filled: true,
                  fillColor: AppTheme.woodMedium.withOpacity(0.05),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context), 
              child: Text('CANCELAR', style: TextStyle(color: AppTheme.inkSecondary.withOpacity(0.6)))
            ),
            ElevatedButton(
              onPressed: selected == null ? null : () async {
                final charId = selected!.id;
                Navigator.pop(context); // Fecha dialog
                await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => TabletopScreen(campaign: camp, characterId: charId)),
                );
                // Ao voltar da mesa, recarrega para atualizar os vínculos no Lobby
                context.read<CharacterBloc>().add(LoadMyCharacters());
                context.read<CampaignBloc>().add(LoadMyCampaigns());
              },
              child: const Text('ENTRAR'),
            ),
          ],
        ),
      ),
    );
  }


  void _showDeleteConfirmation(BuildContext context, Campaign camp) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.parchment,
        title: Text('ENCERRAR CAMPANHA', style: GoogleFonts.cinzel(color: Colors.redAccent, fontWeight: FontWeight.bold)),
        content: Text('Deseja apagar a mesa "${camp.title}"? Todos os dados serão perdidos.', style: const TextStyle(color: AppTheme.inkSecondary)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('CANCELAR')),
          TextButton(
            onPressed: () {
              context.read<CampaignBloc>().add(DeleteCampaignRequested(camp.id));
              Navigator.pop(context);
            }, 
            child: const Text('APAGAR', style: TextStyle(color: Colors.redAccent))
          ),
        ],
      ),
    );
  }

  void _showEditCampaignDialog(BuildContext context, Campaign camp) {
    final titleController = TextEditingController(text: camp.title);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.darkGrey,
        title: const Text('EDITAR MESA', style: TextStyle(color: AppTheme.primaryGold, fontFamily: 'Cinzel')),
        content: TextField(
          controller: titleController,
          decoration: const InputDecoration(labelText: 'Novo Título'),
          style: const TextStyle(color: Colors.white),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('CANCELAR')),
          ElevatedButton(
            onPressed: () {
              if (titleController.text.isNotEmpty) {
                context.read<CampaignBloc>().add(UpdateCampaignRequested(camp.id, {"title": titleController.text}));
                Navigator.pop(context);
              }
            },
            child: const Text('SALVAR'),
          ),
        ],
      ),
    );
  }

  void _handleNewCampaign(BuildContext context) {
    final charState = context.read<CharacterBloc>().state;
    if (charState is CharacterLoaded && charState.characters.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Crie um personagem primeiro na aba PERSONAGENS!")),
      );
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const CampaignCreationFlow()),
    );
  }

  void _showJoinCampaignDialog(BuildContext context) {
    final codeController = TextEditingController();
    Character? selectedCharacter;

    showDialog(
      context: context,
      builder: (context) {
        return BlocBuilder<CharacterBloc, CharacterState>(
          builder: (context, state) {
            List<Character> myChars = [];
            if (state is CharacterLoaded) myChars = state.characters;

            return StatefulBuilder(
              builder: (context, setDialogState) => AlertDialog(
                backgroundColor: AppTheme.parchment,
                title: Text("ENTRAR EM CAMPANHA", style: GoogleFonts.cinzel(color: AppTheme.inkPrimary, fontWeight: FontWeight.bold)),
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: codeController, 
                      style: const TextStyle(color: AppTheme.inkPrimary),
                      decoration: const InputDecoration(labelText: "Código de Convite"),
                    ),
                    const SizedBox(height: 16),
                    const Text("ESCOLHA SEU PERSONAGEM:", style: TextStyle(fontSize: 12, color: AppTheme.inkSecondary)),
                    DropdownButtonFormField<Character>(
                      value: selectedCharacter,
                      dropdownColor: AppTheme.parchment,
                      items: myChars.map((c) => DropdownMenuItem(value: c, child: Text(c.name, style: const TextStyle(color: AppTheme.inkPrimary)))).toList(),
                      onChanged: (val) => setDialogState(() => selectedCharacter = val),
                      decoration: InputDecoration(
                        border: const OutlineInputBorder(),
                        filled: true,
                        fillColor: AppTheme.woodMedium.withOpacity(0.05),
                      ),
                    ),
                  ],
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context), 
                    child: Text("CANCELAR", style: TextStyle(color: AppTheme.inkSecondary.withOpacity(0.6)))
                  ),
                  ElevatedButton(
                    onPressed: selectedCharacter == null ? null : () {
                      context.read<CampaignBloc>().add(JoinCampaignRequested(
                        codeController.text,
                        characterId: selectedCharacter!.id,
                      ));
                      Navigator.pop(context);
                    },
                    child: const Text("ENTRAR"),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

}
