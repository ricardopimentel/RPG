import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:file_picker/file_picker.dart';
import '../../logic/blocs/character_bloc.dart';
import '../../logic/blocs/gameplay_bloc.dart';
import '../../data/models.dart';
import '../../core/theme.dart';
import 'character_creation_flow.dart';
import '../widgets/character_card.dart';
import '../widgets/character_mini_card.dart';

class CharacterScreen extends StatefulWidget {
  const CharacterScreen({super.key});

  @override
  State<CharacterScreen> createState() => _CharacterScreenState();
}

class _CharacterScreenState extends State<CharacterScreen> {
  @override
  void initState() {
    super.initState();
    context.read<CharacterBloc>().add(LoadMyCharacters());
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<CharacterBloc, CharacterState>(
      listener: (context, state) {
        if (state is CharacterLoaded) {
          try {
            // When images are uploaded, sync the updated character into
            // GameplayBloc (if it's in the widget tree, e.g. inside TabletopScreen)
            final gameBloc = context.read<GameplayBloc>();
            final gameState = gameBloc.state;
            if (gameState is GameplayConnected && gameState.activeCharacter != null) {
              final activeId = gameState.activeCharacter!.id;
              final updated = state.characters.where((c) => c.id == activeId).toList();
              if (updated.isNotEmpty) {
                gameBloc.add(GameCharacterUpdated(updated.first));
              }
            }
          } catch (_) {
            // GameplayBloc not in widget tree — user is in lobby, this is fine
          }
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text('SEUS HERÓIS', style: GoogleFonts.cinzel(color: AppTheme.primaryGold, fontWeight: FontWeight.bold, letterSpacing: 2)),
          backgroundColor: AppTheme.woodDark.withOpacity(0.8),
          elevation: 4,
          shadowColor: Colors.black54,
          centerTitle: true,
        ),
        body: BlocBuilder<CharacterBloc, CharacterState>(
          builder: (context, state) {
            if (state is CharacterLoading) {
              return const Center(child: CircularProgressIndicator());
            } else if (state is CharacterLoaded) {
              if (state.characters.isEmpty) return _buildEmptyState();
              return Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1200),
                  child: GridView.builder(
                    padding: const EdgeInsets.all(24),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 6,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 0.72,
                    ),
                    itemCount: state.characters.length,
                    itemBuilder: (context, index) {
                      final char = state.characters[index];
                      return CharacterMiniCard(
                        char: char,
                        onTap: () => _showDetailCard(context, char),
                        onUpload: () => _showUploadDialog(context, char),
                        onEdit: () {
                          if (char.campaignId != null && char.campaignId!.isNotEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                              content: Text("${char.name} está em campanha e não pode ser editado."),
                              backgroundColor: const Color(0xFF8B6914),
                              behavior: SnackBarBehavior.floating,
                            ));
                            return;
                          }
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text("Edição de ${char.name} em breve!")),
                          );
                        },
                        onDelete: () {
                          if (char.campaignId != null && char.campaignId!.isNotEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                              content: Text("${char.name} está em campanha e não pode ser excluído."),
                              backgroundColor: Colors.redAccent,
                              behavior: SnackBarBehavior.floating,
                            ));
                            return;
                          }
                          _showDeleteConfirmation(context, char);
                        },
                      );
                    },
                  ),
                ),
              );
            } else if (state is CharacterError) {
              return Center(child: Text('Erro: ${state.message}'));
            }
            return const SizedBox();
          },
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const CharacterCreationFlow()),
          ),
          backgroundColor: AppTheme.primaryGold,
          label: const Text('NOVO HERÓI', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
          icon: const Icon(Icons.add, color: Colors.black),
        ),
      ),
    );
  }

  void _showDetailCard(BuildContext context, Character char) {
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: "Close",
      barrierColor: Colors.black.withOpacity(0.9),
      transitionDuration: const Duration(milliseconds: 300),
      pageBuilder: (ctx, anim1, anim2) => Center(
        child: Material(color: Colors.transparent, child: CharacterCard(char: char)),
      ),
      transitionBuilder: (ctx, anim1, anim2, child) => ScaleTransition(
        scale: CurvedAnimation(parent: anim1, curve: Curves.easeOutBack),
        child: child,
      ),
    );
  }

  void _showDeleteConfirmation(BuildContext context, Character char) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.parchment,
        title: Text('EXCLUIR PERSONAGEM', style: GoogleFonts.cinzel(color: Colors.redAccent, fontWeight: FontWeight.bold)),
        content: Text('Tem certeza que deseja apagar ${char.name}?', style: const TextStyle(color: AppTheme.inkSecondary)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx), 
            child: Text('CANCELAR', style: TextStyle(color: AppTheme.inkSecondary.withOpacity(0.6)))
          ),
          TextButton(
            onPressed: () {
              context.read<CharacterBloc>().add(DeleteCharacterRequested(char.id));
              Navigator.pop(ctx);
            },
            child: const Text('EXCLUIR', style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  void _showUploadDialog(BuildContext context, Character char) {
    List<int>? profileBytes;
    String? profileName;
    List<int>? bodyBytes;
    String? bodyName;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          backgroundColor: AppTheme.parchment,
          title: Row(
            children: [
              const Icon(Icons.photo_camera, color: AppTheme.inkPrimary, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'IMAGENS — ${char.name.toUpperCase()}',
                  style: GoogleFonts.cinzel(color: AppTheme.inkPrimary, fontWeight: FontWeight.bold, fontSize: 13),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          content: SizedBox(
            width: 380,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _uploadTile(
                  ctx, setDialogState,
                  label: 'AVATAR DO CHAT',
                  icon: Icons.face,
                  currentUrl: char.profileImageUrl,
                  selectedBytes: profileBytes,
                  onPick: () async {
                    final result = await FilePicker.platform.pickFiles(type: FileType.image, withData: true);
                    if (result != null && result.files.single.bytes != null) {
                      setDialogState(() {
                        profileBytes = result.files.single.bytes!.toList();
                        profileName = result.files.single.name;
                      });
                    }
                  },
                  onClear: () => setDialogState(() { profileBytes = null; profileName = null; }),
                ),
                const SizedBox(height: 12),
                _uploadTile(
                  ctx, setDialogState,
                  label: 'CARTA DO PERSONAGEM',
                  icon: Icons.person_pin,
                  currentUrl: char.bodyImageUrl,
                  selectedBytes: bodyBytes,
                  onPick: () async {
                    final result = await FilePicker.platform.pickFiles(type: FileType.image, withData: true);
                    if (result != null && result.files.single.bytes != null) {
                      setDialogState(() {
                        bodyBytes = result.files.single.bytes!.toList();
                        bodyName = result.files.single.name;
                      });
                    }
                  },
                  onClear: () => setDialogState(() { bodyBytes = null; bodyName = null; }),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx), 
              child: Text('CANCELAR', style: TextStyle(color: AppTheme.inkSecondary.withOpacity(0.6)))
            ),
            ElevatedButton.icon(
              icon: const Icon(Icons.upload, size: 16),
              label: const Text('SALVAR'),
              onPressed: (profileBytes == null && bodyBytes == null)
                  ? null
                  : () {
                      context.read<CharacterBloc>().add(UploadCharacterImagesRequested(
                        characterId: char.id,
                        profileImageBytes: profileBytes,
                        profileImageName: profileName,
                        bodyImageBytes: bodyBytes,
                        bodyImageName: bodyName,
                      ));
                      Navigator.pop(ctx);
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                        content: Text('Imagens enviadas!'),
                        backgroundColor: AppTheme.inkPrimary,
                        behavior: SnackBarBehavior.floating,
                      ));
                    },
            ),
          ],
        ),
      ),
    );
  }

  Widget _uploadTile(
    BuildContext ctx,
    StateSetter setDialogState, {
    required String label,
    required IconData icon,
    required String? currentUrl,
    required List<int>? selectedBytes,
    required VoidCallback onPick,
    required VoidCallback onClear,
  }) {
    final hasNew = selectedBytes != null;
    final hasCurrent = currentUrl != null && currentUrl.isNotEmpty;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.woodMedium.withOpacity(0.05),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: hasNew ? AppTheme.inkPrimary : AppTheme.woodMedium.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: hasNew ? AppTheme.inkPrimary : AppTheme.inkSecondary, size: 16),
              const SizedBox(width: 6),
              Text(label, style: GoogleFonts.patrickHand(
                color: hasNew ? AppTheme.inkPrimary : AppTheme.inkSecondary,
                fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1,
              )),
              const Spacer(),
              if (hasCurrent && !hasNew)
                const Padding(
                  padding: EdgeInsets.only(right: 4),
                  child: Text('✓ atual', style: TextStyle(color: Colors.green, fontSize: 9)),
                ),
              if (hasNew)
                GestureDetector(
                  onTap: onClear,
                  child: const Icon(Icons.close, color: Colors.white38, size: 14),
                ),
            ],
          ),
          const SizedBox(height: 8),
          if (hasNew)
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: Image.memory(
                Uint8List.fromList(selectedBytes),
                height: 80, width: double.infinity, fit: BoxFit.cover,
              ),
            )
          else
            GestureDetector(
              onTap: onPick,
              child: Container(
                height: 50,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.03),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: Colors.white12),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.upload_rounded, color: Colors.white24, size: 18),
                    SizedBox(width: 6),
                    Text('Selecionar imagem', style: TextStyle(color: Colors.white24, fontSize: 11)),
                  ],
                ),
              ),
            ),
          if (hasNew)
            TextButton.icon(
              onPressed: onPick,
              icon: const Icon(Icons.swap_horiz, size: 12),
              label: Text('Trocar', style: GoogleFonts.patrickHand(fontSize: 12, fontWeight: FontWeight.bold)),
              style: TextButton.styleFrom(foregroundColor: AppTheme.inkSecondary, padding: EdgeInsets.zero),
            ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.person_outline, size: 80, color: Colors.white.withOpacity(0.1)),
          const SizedBox(height: 16),
          const Text('Nenhum herói criado ainda.', style: TextStyle(color: Colors.white38)),
          const SizedBox(height: 8),
          const Text('Sua jornada começa com um herói.', style: TextStyle(color: Colors.white24)),
        ],
      ),
    );
  }
}
