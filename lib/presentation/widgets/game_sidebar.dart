import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../data/models.dart';
import '../../core/theme.dart';

class GameSidebar extends StatelessWidget {
  final List<ActivePlayer> activePlayers;
  final String campaignTitle;
  final VoidCallback? onHome;
  final VoidCallback? onInventory;
  final VoidCallback? onRules;
  final VoidCallback? onSettings;

  const GameSidebar({
    super.key,
    required this.activePlayers,
    required this.campaignTitle,
    this.onHome,
    this.onInventory,
    this.onRules,
    this.onSettings,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.woodMedium,
        border: Border(right: BorderSide(color: AppTheme.woodDark, width: 4)),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.5), blurRadius: 15, spreadRadius: -5),
        ],
      ),
      child: Column(
        children: [
          // ── Logo / Title ────────────────────────────────────────────────
          Container(
            padding: const EdgeInsets.fromLTRB(16, 24, 16, 20),
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: AppTheme.woodDark.withOpacity(0.5), width: 2)),
              color: AppTheme.woodDark.withOpacity(0.2),
            ),
            child: Column(
              children: [
                Text('⚔️ RPG IA', style: GoogleFonts.cinzel(
                  color: AppTheme.primaryGold,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 3,
                  shadows: [Shadow(color: Colors.black, blurRadius: 4, offset: Offset(2, 2))],
                )),
                const SizedBox(height: 6),
                Text(campaignTitle.toUpperCase(),
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.patrickHand(color: Colors.white24, fontSize: 13, letterSpacing: 1.1)),
              ],
            ),
          ),

          // ── Nav Menu ────────────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            child: Column(
              children: [
                _NavItem(icon: Icons.home_outlined, label: 'Início', onTap: onHome),
                _NavItem(icon: Icons.backpack_outlined, label: 'Inventário', onTap: onInventory),
                _NavItem(icon: Icons.menu_book_outlined, label: 'Regras do Jogo', onTap: onRules),
                _NavItem(icon: Icons.settings_outlined, label: 'Configurações', onTap: onSettings),
              ],
            ),
          ),

          const Divider(color: Colors.white10, height: 1),

          // ── Players Online ───────────────────────────────────────────────
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 20, 16, 12),
                  child: Row(
                    children: [
                      Container(
                        width: 8, height: 8,
                        decoration: const BoxDecoration(
                          color: Color(0xFF4CAF50),
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text('JOGADORES',
                        style: GoogleFonts.cinzel(
                          color: AppTheme.primaryGold.withOpacity(0.5),
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.5,
                        )),
                      const Spacer(),
                      Text('${activePlayers.length}',
                        style: TextStyle(color: AppTheme.primaryGold.withOpacity(0.5), fontSize: 11, fontFamily: 'Cinzel')),
                    ],
                  ),
                ),
                Expanded(
                  child: activePlayers.isEmpty
                      ? const Center(
                          child: Text('Nenhum jogador\nonline', textAlign: TextAlign.center,
                            style: TextStyle(color: Colors.white24, fontSize: 11)))
                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          itemCount: activePlayers.length,
                          itemBuilder: (ctx, i) => _PlayerTile(player: activePlayers[i]),
                        ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  const _NavItem({required this.icon, required this.label, this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.black.withOpacity(0.1),
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: Colors.white.withOpacity(0.05)),
          ),
          child: Row(
            children: [
              Icon(icon, color: AppTheme.primaryGold.withOpacity(0.7), size: 20),
              const SizedBox(width: 12),
              Text(label.toUpperCase(), 
                style: GoogleFonts.patrickHand(color: Colors.white70, fontSize: 14, fontWeight: FontWeight.bold, letterSpacing: 0.8)),
            ],
          ),
        ),
      ),
    );
  }
}

class _PlayerTile extends StatelessWidget {
  final ActivePlayer player;
  const _PlayerTile({required this.player});

  IconData _icon() {
    final occ = player.occupation.toLowerCase();
    if (occ.contains('guerreiro')) return Icons.shield;
    if (occ.contains('mago')) return Icons.auto_stories;
    if (occ.contains('cler')) return Icons.healing;
    if (occ.contains('ladrao')) return Icons.visibility_off;
    if (occ.contains('pala')) return Icons.verified;
    return Icons.person;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: AppTheme.parchment.withOpacity(0.9),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: AppTheme.woodMedium, width: 1.5),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 4, offset: const Offset(2, 2)),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 36, height: 36,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppTheme.parchment,
              border: Border.all(color: AppTheme.woodMedium, width: 2),
            ),
            child: Icon(_icon(), color: AppTheme.inkPrimary, size: 20),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(player.charName.toUpperCase(),
                  style: GoogleFonts.patrickHand(color: AppTheme.inkPrimary, fontSize: 14, fontWeight: FontWeight.bold),
                  overflow: TextOverflow.ellipsis),
                Text(player.occupation,
                  style: GoogleFonts.patrickHand(color: AppTheme.inkSecondary, fontSize: 11, fontStyle: FontStyle.italic),
                  overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
          Container(
            width: 8, height: 8,
            decoration: const BoxDecoration(color: Color(0xFF4CAF50), shape: BoxShape.circle, boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 2)]),
          ),
        ],
      ),
    );
  }
}
