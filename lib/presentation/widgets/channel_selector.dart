import 'package:flutter/material.dart';
import '../../data/models.dart';
import '../../core/theme.dart';

class ChannelSelector extends StatelessWidget {
  final ChatChannel selected;
  final int icUnread;
  final int oocUnread;
  final ValueChanged<ChatChannel> onChanged;

  const ChannelSelector({
    super.key,
    required this.selected,
    required this.icUnread,
    required this.oocUnread,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 38,
      decoration: BoxDecoration(
        color: const Color(0xFF0F0F0F),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _Tab(
            icon: Icons.theater_comedy,
            isSelected: selected == ChatChannel.inCharacter,
            unreadCount: icUnread,
            onTap: () => onChanged(ChatChannel.inCharacter),
            activeColor: AppTheme.primaryGold,
            isLeft: true,
          ),
          _Tab(
            icon: Icons.groups_rounded,
            isSelected: selected == ChatChannel.outOfCharacter,
            unreadCount: oocUnread,
            onTap: () => onChanged(ChatChannel.outOfCharacter),
            activeColor: Colors.blue,
            isLeft: false,
          ),
        ],
      ),
    );
  }
}

class _Tab extends StatelessWidget {
  final IconData icon;
  final bool isSelected;
  final int unreadCount;
  final VoidCallback onTap;
  final Color activeColor;
  final bool isLeft;

  const _Tab({
    required this.icon,
    required this.isSelected,
    required this.unreadCount,
    required this.onTap,
    required this.activeColor,
    required this.isLeft,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        width: 50,
        height: 38,
        decoration: BoxDecoration(
          color: isSelected ? activeColor.withOpacity(0.12) : Colors.transparent,
          borderRadius: BorderRadius.only(
            topLeft: isLeft ? const Radius.circular(24) : Radius.zero,
            bottomLeft: isLeft ? const Radius.circular(24) : Radius.zero,
            topRight: !isLeft ? const Radius.circular(24) : Radius.zero,
            bottomRight: !isLeft ? const Radius.circular(24) : Radius.zero,
          ),
          border: isSelected ? Border.all(color: activeColor.withOpacity(0.3), width: 1) : null,
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Icon(
              icon,
              size: 18,
              color: isSelected ? activeColor : Colors.white24,
            ),
            if (!isSelected && unreadCount > 0)
              Positioned(
                right: 8,
                top: 8,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(
                    color: Colors.redAccent,
                    shape: BoxShape.circle,
                  ),
                  constraints: const BoxConstraints(minWidth: 14, minHeight: 14),
                  child: Text(
                    unreadCount > 9 ? '9+' : '$unreadCount',
                    style: const TextStyle(color: Colors.white, fontSize: 8, fontWeight: FontWeight.bold),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
