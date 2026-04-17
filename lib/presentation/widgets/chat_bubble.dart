import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import '../../data/models.dart';
import '../../core/theme.dart';
import '../../core/constants.dart';

/// A single chat bubble, styled based on message type and sender.
class ChatBubble extends StatelessWidget {
  final GameMessage message;
  final String? myUserId;   // to determine if right-aligned (my message)
  final Character? myChar;
  final Function(GameMessage)? onReply;

  const ChatBubble({
    super.key,
    required this.message,
    this.myUserId,
    this.myChar,
    this.onReply,
  });

  @override
  Widget build(BuildContext context) {
    final type = message.type;

    // ── System notification (join/leave) ────────────────────────────────────
    if (type == 'system') {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.05),
                borderRadius: BorderRadius.circular(4),
                border: Border.all(color: Colors.white10),
              ),
              child: MarkdownBody(
                data: _processMentions(message.content),
                styleSheet: MarkdownStyleSheet(
                  p: GoogleFonts.patrickHand(
                    color: Colors.white24,
                    fontSize: 12,
                    fontStyle: FontStyle.italic,
                  ),
                  a: const TextStyle(color: AppTheme.primaryGold, fontWeight: FontWeight.bold),
                ),
              ),
            ),
            if (message.createdAt != null)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  _formatTime(message.createdAt),
                  style: const TextStyle(color: Colors.white12, fontSize: 8),
                ),
              ),
          ],
        ),
      );
    }

    // ── DM (Master) message ──────────────────────────────────────────────────
    if (type == 'dm_message') {
      return Padding(
        padding: const EdgeInsets.only(bottom: 16, right: 60),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // DM Avatar
            Container(
              width: 38, height: 38,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppTheme.parchment,
                border: Border.all(color: AppTheme.woodMedium, width: 2),
                boxShadow: [
                  BoxShadow(color: AppTheme.primaryGold.withOpacity(0.5), blurRadius: 8, spreadRadius: 1),
                ],
              ),
              child: ClipOval(
                child: Image.network(
                  'https://img.freepik.com/premium-photo/old-wizard-with-white-beard-pointed-hat_1025753-15794.jpg',
                  fit: BoxFit.cover,
                  errorBuilder: (ctx, err, st) => const Center(child: Text('🧙', style: TextStyle(fontSize: 18))),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('MESTRE',
                    style: GoogleFonts.cinzel(
                      color: AppTheme.primaryGold,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.5,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppTheme.parchment,
                      borderRadius: const BorderRadius.only(
                        topRight: Radius.circular(16),
                        bottomLeft: Radius.circular(4),
                        bottomRight: Radius.circular(16),
                      ),
                      border: Border.all(color: AppTheme.primaryGold, width: 1.5),
                      boxShadow: [
                        BoxShadow(color: AppTheme.primaryGold.withOpacity(0.4), blurRadius: 12, spreadRadius: 2),
                        BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 4, offset: const Offset(2, 2)),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        MarkdownBody(
                          data: _processMentions(message.content),
                          styleSheet: MarkdownStyleSheet(
                            p: GoogleFonts.patrickHand(
                              color: AppTheme.inkPrimary,
                              fontSize: 16,
                              height: 1.4,
                            ),
                            a: TextStyle(color: Colors.blue.shade800, fontWeight: FontWeight.bold),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Text(
                              _formatTime(message.createdAt),
                              style: TextStyle(color: AppTheme.inkSecondary.withOpacity(0.8), fontSize: 9, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }



    // ── OOC / Group message ──────────────────────────────────────────────────
    if (message.channel == ChatChannel.outOfCharacter) {
      final isMe = message.userId == myUserId;
      final isSystem = message.userId == 'system';
      
      return Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Row(
          mainAxisAlignment: isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            if (!isMe) ...[
              _buildUserAvatar(message.userName ?? '?', isSystem: isSystem, imageUrl: message.userProfileUrl),
              const SizedBox(width: 8),
            ],
            Flexible(
              child: Column(
                crossAxisAlignment: isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: EdgeInsets.only(bottom: 4, left: isMe ? 0 : 4, right: isMe ? 4 : 0),
                    child: Text(
                      (isMe ? 'VOCÊ' : (message.userName ?? 'Jogador')).toUpperCase(),
                      style: GoogleFonts.cinzel(
                        color: isSystem ? AppTheme.primaryGold : Colors.white54,
                        fontSize: 9,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ),
                  Container(
                    constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.7),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: isMe ? const Color(0xFFE3F2FD) : const Color(0xFF1565C0), // Light blue for me, Dark blue for others
                      borderRadius: BorderRadius.only(
                        topLeft: const Radius.circular(8),
                        topRight: const Radius.circular(8),
                        bottomLeft: Radius.circular(isMe ? 8 : 2),
                        bottomRight: Radius.circular(isMe ? 2 : 8),
                      ),
                      border: Border.all(
                        color: isMe ? Colors.blue.shade200 : Colors.blue.shade900, 
                        width: 1.2,
                      ),
                      boxShadow: [
                        BoxShadow(color: Colors.black.withOpacity(0.15), blurRadius: 4, offset: const Offset(1, 1)),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                      children: [
                        if (message.replyToId != null)
                          _buildQuoteHeader(
                            message.replyToUser ?? 'Jogador',
                            message.replyToContent ?? '',
                            isMe: isMe,
                          ),
                        MarkdownBody(
                          data: _processMentions(message.content),
                          styleSheet: MarkdownStyleSheet(
                            p: GoogleFonts.lora(
                              color: isMe ? AppTheme.inkPrimary : Colors.white.withOpacity(0.9),
                              fontSize: 14,
                              height: 1.3,
                            ),
                            a: TextStyle(color: isMe ? Colors.blue.shade800 : Colors.lightBlueAccent, fontWeight: FontWeight.bold),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              _formatTime(message.createdAt),
                              style: TextStyle(
                                color: isMe ? AppTheme.inkSecondary.withOpacity(0.6) : Colors.white70,
                                fontSize: 8,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            if (onReply != null && !isSystem) ...[
                              const SizedBox(width: 8),
                              GestureDetector(
                                onTap: () => onReply!(message),
                                child: Icon(Icons.reply, size: 12, color: AppTheme.inkSecondary.withOpacity(0.5)),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            if (isMe) ...[
              const SizedBox(width: 8),
              _buildUserAvatar('Eu', isMe: true, imageUrl: message.userProfileUrl),
            ],
          ],
        ),
      );
    }

    // ── Player message (In-Character) ────────────────────────────────────────
    final isMe = message.userId == myUserId;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!isMe) ...[
            _buildPlayerAvatar(message.userName ?? '?', null, message.userProfileUrl),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Column(
              crossAxisAlignment: isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
              children: [
                if (!isMe)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4, left: 4),
                    child: Text(
                      (message.userName ?? 'Jogador').toUpperCase(),
                      style: GoogleFonts.cinzel(
                        color: Colors.white54,
                        fontSize: 9,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ),
                Container(
                  constraints: BoxConstraints(
                    maxWidth: MediaQuery.of(context).size.width * 0.65,
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: isMe ? const Color(0xFFF1F8E9) : AppTheme.parchment, // Light Greenish Parchment for 'Me'
                    borderRadius: BorderRadius.only(
                      topLeft: const Radius.circular(8),
                      topRight: const Radius.circular(8),
                      bottomLeft: Radius.circular(isMe ? 8 : 2),
                      bottomRight: Radius.circular(isMe ? 2 : 8),
                    ),
                    border: Border.all(color: isMe ? const Color(0xFF2E7D32).withOpacity(0.4) : AppTheme.woodMedium, width: 1.2),
                    boxShadow: [
                      BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 4, offset: const Offset(1, 1)),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                    children: [
                      if (message.replyToId != null)
                        _buildQuoteHeader(
                          message.replyToUser ?? 'Jogador',
                          message.replyToContent ?? '',
                          isMe: isMe,
                        ),
                      MarkdownBody(
                        data: _processMentions(message.content),
                        styleSheet: MarkdownStyleSheet(
                          p: GoogleFonts.patrickHand(
                            color: AppTheme.inkPrimary,
                            fontSize: 15,
                            height: 1.3,
                          ),
                          a: TextStyle(color: Colors.blue.shade800, fontWeight: FontWeight.bold),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            _formatTime(message.createdAt),
                            style: TextStyle(
                              color: isMe ? const Color(0xFF2E7D32).withOpacity(0.7) : AppTheme.inkSecondary.withOpacity(0.7),
                              fontSize: 9,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          if (onReply != null) ...[
                            const SizedBox(width: 8),
                            GestureDetector(
                                onTap: () => onReply!(message),
                                child: Icon(Icons.reply, size: 12, color: isMe ? const Color(0xFF2E7D32).withOpacity(0.4) : AppTheme.inkSecondary.withOpacity(0.4)),
                              ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (isMe) ...[
            const SizedBox(width: 8),
            _buildPlayerAvatar(myChar?.name ?? '?', myChar?.occupation, myChar?.profileImageUrl),
          ],
        ],
      ),
    );
  }

  Widget _buildPlayerAvatar(String name, String? occupation, [String? profileImageUrl]) {
    final hasPhoto = profileImageUrl != null && profileImageUrl.isNotEmpty;
    // Cache-buster so updated photos load immediately
    final photoUrl = hasPhoto
        ? '${AppConstants.baseUrl}$profileImageUrl?v=${profileImageUrl.hashCode}'
        : null;

    IconData icon = Icons.person;
    if (occupation != null) {
      final occ = occupation.toLowerCase();
      if (occ.contains('guerreiro') || occ.contains('warrior')) icon = Icons.shield;
      if (occ.contains('mago') || occ.contains('mage')) icon = Icons.auto_stories;
      if (occ.contains('cler')) icon = Icons.healing;
      if (occ.contains('ladrao') || occ.contains('rogue')) icon = Icons.visibility_off;
      if (occ.contains('pala')) icon = Icons.verified;
    }

    return Container(
      width: 34, height: 34,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppTheme.parchment,
        border: Border.all(color: AppTheme.woodMedium, width: 1.5),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 2),
        ],
      ),
      child: hasPhoto
        ? ClipOval(
            child: Image.network(
              photoUrl!,
              fit: BoxFit.cover,
              errorBuilder: (ctx, err, st) => Icon(icon, color: AppTheme.inkPrimary, size: 18),
            ),
          )
        : Icon(icon, color: AppTheme.inkPrimary, size: 18),
    );
  }

  Widget _buildUserAvatar(String name, {bool isMe = false, bool isSystem = false, String? imageUrl}) {
    // Add cache-buster to ensure updated photos load immediately
    final photoUrlBase = (imageUrl != null && imageUrl.isNotEmpty)
        ? (imageUrl.startsWith('http') ? imageUrl : '${AppConstants.baseUrl}$imageUrl')
        : null;
    final photoUrl = photoUrlBase != null 
        ? '$photoUrlBase?v=${DateTime.now().millisecondsSinceEpoch}'
        : null;

    return Container(
      width: 34, height: 34,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isSystem ? AppTheme.woodMedium : (isMe ? AppTheme.parchment : AppTheme.parchmentDark),
        border: Border.all(
          color: isSystem ? AppTheme.primaryGold : AppTheme.woodMedium, 
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 2),
        ],
      ),
      child: ClipOval(
        child: photoUrl != null
          ? Image.network(
              photoUrl,
              fit: BoxFit.cover,
              errorBuilder: (ctx, err, st) => const Icon(Icons.person, color: AppTheme.inkPrimary, size: 18),
            )
          : Icon(
              isSystem ? Icons.auto_stories : Icons.person_outline, 
              color: isSystem ? AppTheme.primaryGold : AppTheme.inkPrimary, 
              size: 20,
            ),
      ),
    );
  }

  String _processMentions(String? text) {
    if (text == null) return '';
    
    // Unified Regex Indices:
    // 1: ID (structured)
    // 2: Name (structured)
    // 3: @ (legacy)
    // 4: Name (legacy)
    final regex = RegExp(r'\[\[mention:([^:]*):([^\]]*)\]\]|(@)(\S+)');

    return text.replaceAllMapped(regex, (match) {
      final structId = match.group(1);
      if (structId != null) {
        // Structured mention match
        final name = match.group(2) ?? '...';
        return '[@$name](mention:$structId)';
      } else {
        // Legacy @Name match
        final legacyAt = match.group(3);
        final legacyName = match.group(4);
        if (legacyAt == null || legacyName == null) return match.group(0)!;
        return '[@$legacyName](mention:$legacyName)';
      }
    });
  }

  String _formatTime(DateTime? dt) {
    if (dt == null) return '';
    final local = dt.toLocal();
    return '${local.hour.toString().padLeft(2, '0')}:${local.minute.toString().padLeft(2, '0')}';
  }

  Widget _buildQuoteHeader(String user, String content, {required bool isMe}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.05),
        border: Border(
          left: BorderSide(
            color: isMe ? const Color(0xFF2E7D32).withOpacity(0.5) : AppTheme.primaryGold,
            width: 3,
          ),
        ),
        borderRadius: const BorderRadius.only(
          topRight: Radius.circular(4),
          bottomRight: Radius.circular(4),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            user.toUpperCase(),
            style: GoogleFonts.cinzel(
              fontSize: 8,
              fontWeight: FontWeight.bold,
              color: isMe ? const Color(0xFF2E7D32) : AppTheme.primaryGold,
            ),
          ),
          Text(
            content,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.patrickHand(
              fontSize: 12,
              color: AppTheme.inkSecondary,
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ),
    );
  }
}
