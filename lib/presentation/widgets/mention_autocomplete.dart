import 'package:flutter/material.dart';
import '../../data/models.dart';
import '../../core/theme.dart';

class MentionEntity {
  final String id;
  final String name;
  final bool isNPC;

  MentionEntity({required this.id, required this.name, this.isNPC = false});
}

class MentionAutocomplete extends StatelessWidget {
  final String query;
  final List<ActivePlayer> players;
  final List<NPC> npcs;
  final bool allowNPCs;
  final bool allowMaster;
  final bool useUsernames;
  final String? excludeId;
  final ValueChanged<MentionEntity> onSelected;

  const MentionAutocomplete({
    Key? key,
    required this.query,
    required this.players,
    required this.npcs,
    required this.onSelected,
    this.allowNPCs = true,
    this.allowMaster = true,
    this.useUsernames = false,
    this.excludeId,
  }) : super(key: key);

  List<MentionEntity> _getFilteredEntities() {
    final cleanQuery = query.toLowerCase();
    final List<MentionEntity> items = [];
    
    // Add Players
    for (var p in players) {
      if (excludeId != null && p.userId == excludeId) continue;
      
      final charName = p.charName.toLowerCase();
      final userName = p.userName.toLowerCase();
      
      // We search in BOTH fields to make it easier to find people
      if (charName.contains(cleanQuery) || userName.contains(cleanQuery)) {
        final nameToShow = useUsernames ? p.userName : p.charName;
        items.add(MentionEntity(id: p.userId, name: nameToShow));
      }
    }
    
    // Add Mestre
    if (allowMaster && 'mestre'.contains(cleanQuery)) {
      items.add(MentionEntity(id: 'system', name: 'Mestre', isNPC: true));
    }
    
    // Add NPCs
    if (allowNPCs) {
      for (var n in npcs) {
        if (n.name.toLowerCase().contains(cleanQuery)) {
          items.add(MentionEntity(id: n.id, name: n.name, isNPC: true));
        }
      }
    }
    
    return items;
  }

  @override
  Widget build(BuildContext context) {
    final results = _getFilteredEntities();
    if (results.isEmpty) return const SizedBox.shrink();

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF161616),
        border: Border.all(color: AppTheme.primaryGold.withOpacity(0.3)),
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [BoxShadow(color: Colors.black54, blurRadius: 10, offset: Offset(0, -4))],
      ),
      constraints: const BoxConstraints(maxHeight: 200, maxWidth: 300),
      child: ListView.separated(
        shrinkWrap: true,
        itemCount: results.length,
        separatorBuilder: (_, __) => const Divider(height: 1, color: Colors.white10),
        itemBuilder: (context, index) {
          final item = results[index];
          return InkWell(
            onTap: () => onSelected(item),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  Icon(
                    item.isNPC ? Icons.smart_toy : Icons.person,
                    size: 16,
                    color: item.isNPC ? Colors.redAccent : AppTheme.primaryGold,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    item.name,
                    style: TextStyle(
                      color: item.isNPC ? Colors.white70 : Colors.white,
                      fontSize: 14,
                      fontWeight: item.isNPC ? FontWeight.normal : FontWeight.bold,
                    ),
                  ),
                  if (item.isNPC && item.name != 'Mestre') ... [
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                      decoration: BoxDecoration(
                        color: Colors.white10,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: const Text('NPC', style: TextStyle(fontSize: 8, color: Colors.white54)),
                    )
                  ]
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
