import 'package:flutter/material.dart';
import '../../core/theme.dart';
import '../../data/models.dart';
import '../../core/constants.dart';
import 'package:google_fonts/google_fonts.dart';

class CharacterMiniCard extends StatelessWidget {
  final Character char;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onUpload; // Always available, even for linked chars

  const CharacterMiniCard({
    super.key, 
    required this.char, 
    required this.onTap,
    required this.onEdit,
    required this.onDelete,
    required this.onUpload,
  });

  @override
  Widget build(BuildContext context) {
    final parchmentColor = AppTheme.parchment;
    final inkColor = AppTheme.inkPrimary;
    final woodColor = AppTheme.woodMedium;

    final isLinked = char.campaignId != null && char.campaignId!.isNotEmpty;
    // Mini card uses the full-body image (same as CharacterCard)
    final hasCustomBody = char.bodyImageUrl != null && char.bodyImageUrl!.isNotEmpty;
    final customBodyUrl = hasCustomBody
        ? '${AppConstants.baseUrl}${char.bodyImageUrl}?v=${char.bodyImageUrl!.hashCode}'
        : null;

    final classMap = {'Guerreiro': 'warrior', 'Mago': 'mage', 'Clérigo': 'cleric', 'Ladrão': 'rogue', 'Paladino': 'paladin'};
    final classId = classMap[char.occupation] ?? 'warrior';
    final genderSuffix = char.gender == 'Feminino' ? 'female' : 'male';
    final portraitPath = 'assets/images/cards/class_${classId}_$genderSuffix.png';

    return Stack(
      children: [
        Container(
          decoration: BoxDecoration(
            color: parchmentColor,
            borderRadius: BorderRadius.circular(4),
            border: Border.all(
              color: isLinked ? AppTheme.primaryGold : woodColor,
              width: isLinked ? 2.5 : 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: isLinked
                    ? AppTheme.primaryGold.withOpacity(0.4)
                    : Colors.black.withOpacity(0.3),
                blurRadius: isLinked ? 8 : 4,
                offset: const Offset(2, 2),
              ),
            ],
          ),
          child: Column(
            children: [
              // Image Tap Area
              Expanded(
                child: GestureDetector(
                  onTap: onTap,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      ClipRRect(
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(2),
                          topRight: Radius.circular(2),
                        ),
                        child: hasCustomBody
                          ? Image.network(
                              customBodyUrl!,
                              fit: BoxFit.cover,
                              width: double.infinity,
                              alignment: Alignment.topCenter,
                              errorBuilder: (ctx, err, st) => Image.asset(portraitPath, fit: BoxFit.cover, width: double.infinity,
                                alignment: Alignment.topCenter,
                                errorBuilder: (ctx2, err2, st2) => const Center(child: Icon(Icons.person, size: 30, color: Colors.black12))),
                            )
                          : Image.asset(
                              portraitPath,
                              fit: BoxFit.cover,
                              width: double.infinity,
                              alignment: Alignment.topCenter,
                              errorBuilder: (ctx, err, st) => const Center(child: Icon(Icons.person, size: 30, color: Colors.black12)),
                            ),
                      ),
                      Positioned(
                        bottom: 0,
                        left: 0, right: 0,
                        child: Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.bottomCenter,
                              end: Alignment.topCenter,
                              colors: [woodColor.withOpacity(0.85), Colors.transparent],
                            ),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 2),
                          child: Text(
                            char.name.toUpperCase(),
                            textAlign: TextAlign.center,
                            style: GoogleFonts.patrickHand(
                              color: parchmentColor,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              // Info & Actions
              Container(
                padding: const EdgeInsets.symmetric(vertical: 2, horizontal: 4),
                color: woodColor.withOpacity(0.05),
                child: Column(
                  children: [
                    Text(
                      "Lvl ${char.level} | ${char.race}",
                      style: GoogleFonts.patrickHand(
                        color: inkColor.withOpacity(0.7),
                        fontSize: 8,
                      ),
                    ),
                    if (isLinked)
                      // Locked state: show lock icon + camera for upload
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Tooltip(
                            message: 'Em campanha — não pode ser editado',
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                  Icon(Icons.lock, size: 10, color: AppTheme.primaryGold.withOpacity(0.8)),
                                  const SizedBox(width: 2),
                                  Text(
                                    'CAMPANHA',
                                    style: GoogleFonts.patrickHand(
                                      color: AppTheme.primaryGold,
                                      fontSize: 7,
                                      fontWeight: FontWeight.bold,
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 6),
                          _miniAction(Icons.photo_camera, onUpload, Colors.teal),
                        ],
                      )
                    else
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _miniAction(Icons.photo_camera, onUpload, Colors.teal),
                          const SizedBox(width: 4),
                          _miniAction(Icons.edit, onEdit, Colors.blueGrey),
                          const SizedBox(width: 4),
                          _miniAction(Icons.delete, onDelete, Colors.redAccent.withOpacity(0.7)),
                        ],
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
        // Gold shield badge for linked chars
        if (isLinked)
          Positioned(
            top: 4, right: 4,
            child: Container(
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                color: AppTheme.primaryGold,
                shape: BoxShape.circle,
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.3), blurRadius: 4)],
              ),
              child: const Icon(Icons.shield, size: 10, color: Colors.white),
            ),
          ),
      ],
    );
  }

  Widget _miniAction(IconData icon, VoidCallback action, Color color) {
    return GestureDetector(
      onTap: action,
      child: Container(
        padding: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(2),
        ),
        child: Icon(icon, size: 14, color: color),
      ),
    );
  }
}
