import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../data/models.dart';
import '../../core/theme.dart';
import '../../core/constants.dart';

/// Premium top-bar HUD widget displaying character quick info (right side).
class TopBarHud extends StatelessWidget {
  final Character character;
  final List<ActivePlayer> activePlayers;
  final int turnCount;
  final TurnState? turnState;
  final String? currentUserId;
  final VoidCallback? onAvatarTap;
  final VoidCallback? onPrevPlayer;
  final VoidCallback? onNextPlayer;

  const TopBarHud({
    super.key,
    required this.character,
    required this.activePlayers,
    required this.turnCount,
    this.turnState,
    this.currentUserId,
    this.onAvatarTap,
    this.onPrevPlayer,
    this.onNextPlayer,
  });

  IconData _occupationIcon(String occ) {
    final o = occ.toLowerCase();
    if (o.contains('guerreiro') || o.contains('warrior')) return Icons.shield;
    if (o.contains('mago') || o.contains('mage')) return Icons.auto_stories;
    if (o.contains('cler')) return Icons.healing;
    if (o.contains('ladrao') || o.contains('rogue')) return Icons.visibility_off;
    if (o.contains('pala')) return Icons.verified;
    return Icons.person;
  }

  @override
  Widget build(BuildContext context) {
    final hpPct = character.maxHp > 0
        ? (character.hp / character.maxHp).clamp(0.0, 1.0)
        : 0.0;
    final xpPct = character.nextLevelXp > 0
        ? (character.xp / character.nextLevelXp).clamp(0.0, 1.0)
        : 0.0;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: AppTheme.parchment,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppTheme.woodMedium, width: 2),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.3), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // ── Turn counter ──────────────────────────────────────────────────
          _HudBadge(
            icon: Icons.repeat,
            label: 'TURNO',
            value: '$turnCount',
            color: (turnState?.currentTurnUserId == currentUserId) ? AppTheme.primaryGold : Colors.deepPurple.shade900,
            isHighlight: turnState?.currentTurnUserId == currentUserId,
          ),
          const SizedBox(width: 12),

          // ── XP Bar ────────────────────────────────────────────────────────
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text('XP ${character.xp}/${character.nextLevelXp}',
                style: const TextStyle(color: AppTheme.inkSecondary, fontSize: 9, letterSpacing: 0.5, fontWeight: FontWeight.bold)),
              const SizedBox(height: 3),
              SizedBox(
                width: 80,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: xpPct.toDouble(),
                    backgroundColor: AppTheme.inkPrimary.withOpacity(0.1),
                    valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFFB71C1C)),
                    minHeight: 6,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(width: 16),

          // ── Gold ──────────────────────────────────────────────────────────
          _HudBadge(
            icon: Icons.monetization_on,
            label: 'OURO',
            value: '${character.gold}',
            color: const Color(0xFFB8860B), // Darker gold for parchment contrast
          ),
          const SizedBox(width: 12),

          // ── HP ────────────────────────────────────────────────────────────
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.favorite, color: _hpColor(hpPct), size: 16),
              const SizedBox(width: 4),
              Text('${character.hp}',
                style: TextStyle(
                  color: _hpColor(hpPct),
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                  fontFamily: 'Cinzel',
                )),
            ],
          ),
          const SizedBox(width: 16),

          // ── Player navigation + avatar ────────────────────────────────────
          if (activePlayers.length > 1)
            GestureDetector(
              onTap: onPrevPlayer,
              child: const Icon(Icons.chevron_left, color: AppTheme.inkSecondary, size: 22),
            ),

          // Avatar (clickable)
          GestureDetector(
            onTap: onAvatarTap,
            child: Hero(
              tag: 'char_avatar_${character.id}',
              child: Container(
                width: 42, height: 42,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppTheme.parchment,
                  border: Border.all(color: AppTheme.woodMedium, width: 2),
                  boxShadow: [
                    BoxShadow(color: AppTheme.woodDark.withOpacity(0.35), blurRadius: 4),
                  ],
                ),
                child: _buildAvatarContent(),
              ),
            ),
          ),

          if (activePlayers.length > 1)
            GestureDetector(
              onTap: onNextPlayer,
              child: const Icon(Icons.chevron_right, color: AppTheme.inkSecondary, size: 22),
            ),
        ],
      ),
    );
  }

  Widget _buildAvatarContent() {
    final hasPhoto = character.profileImageUrl != null && character.profileImageUrl!.isNotEmpty;
    final photoUrl = hasPhoto
        ? '${AppConstants.baseUrl}${character.profileImageUrl}?v=${character.profileImageUrl!.hashCode}'
        : null;

    if (hasPhoto) {
      return ClipOval(
        child: Image.network(
          photoUrl!,
          fit: BoxFit.cover,
          errorBuilder: (ctx, err, st) => Icon(_occupationIcon(character.occupation), color: AppTheme.inkPrimary, size: 22),
        ),
      );
    }
    return Icon(_occupationIcon(character.occupation), color: AppTheme.inkPrimary, size: 22);
  }

  Color _hpColor(double pct) {
    if (pct > 0.5) return const Color(0xFF2E7D32); // Darker green for parchment
    if (pct > 0.25) return const Color(0xFFF57C00); // Darker orange
    return const Color(0xFFC62828); // Darker red
  }
}

class _HudBadge extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;
  final bool isHighlight;

  const _HudBadge({
    required this.icon, 
    required this.label, 
    required this.value, 
    required this.color,
    this.isHighlight = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: isHighlight ? const EdgeInsets.symmetric(horizontal: 4, vertical: 2) : null,
      decoration: isHighlight ? BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: color.withOpacity(0.3)),
      ) : null,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 14),
          Text(value, 
            style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 13, fontFamily: 'Cinzel')),
          Text(label, 
            style: TextStyle(color: isHighlight ? color.withOpacity(0.7) : AppTheme.inkPrimary.withOpacity(0.4), fontSize: 8, letterSpacing: 0.5, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
