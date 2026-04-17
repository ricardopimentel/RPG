import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../data/models.dart';
import '../../core/theme.dart';
import '../../core/constants.dart';
import '../widgets/character_card.dart';

class GameHUD extends StatelessWidget {
  final Character character;
  final bool isCompact;

  const GameHUD({super.key, required this.character, this.isCompact = false});

  @override
  Widget build(BuildContext context) {
    if (isCompact) {
      return _buildCompactHUD(context);
    }
    return _buildFullHUD(context);
  }

  // ── Full top-bar HUD ────────────────────────────────────────────────────────
  Widget _buildFullHUD(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.8),
        border: const Border(bottom: BorderSide(color: AppTheme.primaryGold, width: 1)),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.5), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: Row(
        children: [
          // Portrait — clickable to open character card modal
          _buildPortrait(context, size: 50),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Text(character.name.toUpperCase(),
                      style: GoogleFonts.cinzel(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                    const SizedBox(width: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryGold.withOpacity(0.2),
                        border: Border.all(color: AppTheme.primaryGold),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text("LVL ${character.level}",
                        style: const TextStyle(color: AppTheme.primaryGold, fontSize: 10, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                _buildStatBars(),
              ],
            ),
          ),
          const SizedBox(width: 20),
          _buildQuickStats(),
        ],
      ),
    );
  }

  // ── Compact drawer HUD ──────────────────────────────────────────────────────
  Widget _buildCompactHUD(BuildContext context) {
    return Drawer(
      backgroundColor: AppTheme.deepBlack,
      child: Container(
        decoration: const BoxDecoration(
          border: Border(right: BorderSide(color: AppTheme.primaryGold, width: 1)),
        ),
        child: Column(
          children: [
            DrawerHeader(
              decoration: BoxDecoration(
                color: AppTheme.darkGrey,
                border: const Border(bottom: BorderSide(color: AppTheme.primaryGold, width: 0.5)),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _buildPortrait(context, size: 80),
                  const SizedBox(height: 10),
                  Text(character.name.toUpperCase(),
                    style: GoogleFonts.cinzel(color: AppTheme.primaryGold, fontWeight: FontWeight.bold, fontSize: 18)),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("STATUS", style: GoogleFonts.cinzel(color: Colors.white54, fontSize: 12, letterSpacing: 2)),
                  const SizedBox(height: 15),
                  _buildStatBars(isVertical: true),
                  const SizedBox(height: 30),
                  Text("ATRIBUTOS", style: GoogleFonts.cinzel(color: Colors.white54, fontSize: 12, letterSpacing: 2)),
                  const SizedBox(height: 15),
                  _buildDetailedStats(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Portrait (profile image or icon fallback) — clickable ──────────────────
  Widget _buildPortrait(BuildContext context, {double size = 50}) {
    final hasPhoto = character.profileImageUrl != null && character.profileImageUrl!.isNotEmpty;
    final photoUrl = hasPhoto
        ? '${AppConstants.baseUrl}${character.profileImageUrl}?v=${character.profileImageUrl!.hashCode}'
        : null;

    IconData iconData = Icons.person;
    switch (character.occupation.toLowerCase()) {
      case 'guerreiro': iconData = Icons.shield; break;
      case 'mago': iconData = Icons.auto_stories; break;
      case 'clérigo': iconData = Icons.healing; break;
      case 'ladrão': iconData = Icons.visibility_off; break;
      case 'paladino': iconData = Icons.verified; break;
    }

    return Tooltip(
      message: 'Ver ficha de ${character.name}',
      child: GestureDetector(
        onTap: () => _openCharacterCard(context),
        child: Stack(
          children: [
            Container(
              width: size,
              height: size,
              decoration: BoxDecoration(
                color: AppTheme.darkGrey,
                shape: BoxShape.circle,
                border: Border.all(color: AppTheme.primaryGold, width: 2),
                boxShadow: [BoxShadow(color: AppTheme.primaryGold.withOpacity(0.3), blurRadius: 8)],
              ),
              child: hasPhoto
                  ? ClipOval(
                      child: Image.network(
                        photoUrl!,
                        fit: BoxFit.cover,
                        errorBuilder: (ctx, err, st) =>
                            Center(child: Icon(iconData, color: AppTheme.primaryGold, size: size * 0.6)),
                      ),
                    )
                  : Center(child: Icon(iconData, color: AppTheme.primaryGold, size: size * 0.6)),
            ),
            // Small "view card" indicator
            Positioned(
              bottom: 0,
              right: 0,
              child: Container(
                width: size * 0.32,
                height: size * 0.32,
                decoration: BoxDecoration(
                  color: AppTheme.primaryGold,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.black, width: 1.5),
                ),
                child: Icon(Icons.menu_book, color: Colors.black, size: size * 0.18),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Open CharacterCard modal (same as CharacterScreen) ──────────────────────
  void _openCharacterCard(BuildContext context) {
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: "Close",
      barrierColor: Colors.black.withOpacity(0.9),
      transitionDuration: const Duration(milliseconds: 300),
      pageBuilder: (ctx, anim1, anim2) => Center(
        child: Material(
          color: Colors.transparent,
          child: CharacterCard(char: character),
        ),
      ),
      transitionBuilder: (ctx, anim1, anim2, child) => ScaleTransition(
        scale: CurvedAnimation(parent: anim1, curve: Curves.easeOutBack),
        child: child,
      ),
    );
  }

  // ── Stat bars ───────────────────────────────────────────────────────────────
  Widget _buildStatBars({bool isVertical = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildProgressBar(
          label: "HP",
          current: character.hp,
          max: character.maxHp,
          color: const Color(0xFFE53935),
          icon: Icons.favorite,
        ),
        const SizedBox(height: 8),
        _buildProgressBar(
          label: "XP",
          current: character.xp,
          max: character.nextLevelXp,
          color: const Color(0xFF1E88E5),
          icon: Icons.bolt,
        ),
      ],
    );
  }

  Widget _buildProgressBar({
    required String label,
    required int current,
    required int max,
    required Color color,
    required IconData icon,
  }) {
    double progress = (current / max).clamp(0.01, 1.0);
    return Row(
      children: [
        Icon(icon, color: color, size: 12),
        const SizedBox(width: 5),
        Expanded(
          child: Stack(
            children: [
              Container(
                height: 8,
                decoration: BoxDecoration(
                  color: Colors.white10,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              FractionallySizedBox(
                widthFactor: progress,
                child: Container(
                  height: 8,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [color.withOpacity(0.7), color],
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                    ),
                    borderRadius: BorderRadius.circular(4),
                    boxShadow: [BoxShadow(color: color.withOpacity(0.5), blurRadius: 4)],
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Text("$current/$max",
          style: const TextStyle(color: Colors.white70, fontSize: 10, fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _buildQuickStats() {
    return Row(
      children: [
        _buildBadge(Icons.shield_outlined, "${character.stats['AC'] ?? 10}", "AC"),
        const SizedBox(width: 15),
        _buildBadge(Icons.monetization_on, "${character.gold}", "GOLD"),
      ],
    );
  }

  Widget _buildBadge(IconData icon, String value, String label) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: AppTheme.primaryGold, size: 18),
        Text(value, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
        Text(label, style: const TextStyle(color: Colors.white24, fontSize: 8)),
      ],
    );
  }

  Widget _buildDetailedStats() {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: character.stats.entries.map((e) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        width: 80,
        decoration: BoxDecoration(
          color: AppTheme.darkGrey,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.white10),
        ),
        child: Column(
          children: [
            Text(e.key, style: const TextStyle(color: Colors.white54, fontSize: 10, fontWeight: FontWeight.bold)),
            Text("${e.value}", style: const TextStyle(color: AppTheme.primaryGold, fontSize: 14, fontWeight: FontWeight.bold)),
          ],
        ),
      )).toList(),
    );
  }
}
