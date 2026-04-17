import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/constants.dart';
import '../../core/theme.dart';
import '../../data/models.dart';
import '../../logic/blocs/gameplay_bloc.dart';
import '../widgets/chat_bubble.dart';
import '../widgets/channel_selector.dart';
import '../widgets/game_sidebar.dart';
import '../widgets/top_bar_hud.dart';
import '../widgets/character_card.dart';
import '../widgets/mention_autocomplete.dart';
import 'rules_screen.dart';

class TabletopScreen extends StatefulWidget {
  final Campaign campaign;
  final String? characterId; // New: optional character to link upon entry
  const TabletopScreen({super.key, required this.campaign, this.characterId});

  @override
  State<TabletopScreen> createState() => _TabletopScreenState();
}

class _TabletopScreenState extends State<TabletopScreen> {
  late final MarkdownTextEditingController _messageController;
  final ScrollController _scrollController = ScrollController();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final FocusNode _inputFocusNode = FocusNode();
  late GameplayBloc _gameplayBloc;
  String? _myUserId;
  int _viewedPlayerIndex = 0;  // for arrow navigation in HUD
  
  String? _mentionQuery;
  MentionEntity? _selectedMention;

  @override
  void initState() {
    super.initState();
    _gameplayBloc = GameplayBloc();
    _messageController = MarkdownTextEditingController(_gameplayBloc);
    _messageController.addListener(_onTextChanged);
    _connect();
  }

  void _onTextChanged() {
    final text = _messageController.text;
    
    // Check if we already have a mention. If so, don't allow tagging another one.
    final hasMention = RegExp(r'\[\[mention:.*?:.*?\]\]').hasMatch(text);
    if (hasMention) {
      if (_mentionQuery != null) setState(() => _mentionQuery = null);
      return;
    }

    final selection = _messageController.selection;
    if (!selection.isValid || selection.baseOffset < 0) return;

    final textBeforeCursor = text.substring(0, selection.baseOffset);
    final lastAtSymbol = textBeforeCursor.lastIndexOf('@');

    if (lastAtSymbol != -1 && (lastAtSymbol == 0 || textBeforeCursor[lastAtSymbol - 1] == ' ')) {
      final query = textBeforeCursor.substring(lastAtSymbol + 1);
      if (!query.contains(' ')) {
        if (_mentionQuery != query) {
          setState(() => _mentionQuery = query);
        }
        return;
      }
    }

    if (_mentionQuery != null) {
      setState(() => _mentionQuery = null);
    }
  }

  void _onMentionSelected(MentionEntity entity) {
    if (_mentionQuery == null) return;
    _mentionQuery = null;
    
    final text = _messageController.text;
    final selection = _messageController.selection;
    if (!selection.isValid || selection.baseOffset < 0) return;

    final textBeforeCursor = text.substring(0, selection.baseOffset);
    final lastAtSymbol = textBeforeCursor.lastIndexOf('@');
    
    if (lastAtSymbol != -1) {
      final mentionSyntax = '[[mention:${entity.id}:${entity.name}]]';
      // Adding a space after the mention helps with cursor navigation
      final newText = text.replaceRange(lastAtSymbol, selection.baseOffset, '$mentionSyntax ');
      _messageController.value = TextEditingValue(
        text: newText,
        selection: TextSelection.collapsed(offset: lastAtSymbol + mentionSyntax.length + 1),
      );
    }
    
    setState(() {
      _selectedMention = entity;
    });
    // WhatsApp style: keep focus after selection
    _inputFocusNode.requestFocus();
  }

  Future<void> _connect() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(AppConstants.tokenKey);
    _myUserId = prefs.getString(AppConstants.userIdKey);
    if (token != null && mounted) {
      _gameplayBloc.add(GameConnectRequested(
        widget.campaign.id, 
        token, 
        userId: _myUserId,
        characterId: widget.characterId,
      ));
    }
  }

  void _scrollToBottom({bool immediate = false}) {
    if (!mounted) return;
    
    // First attempt: immediate frame
    _doScroll(immediate: immediate);
    
    // Second attempt: short delay to catch any layout shifts (banners, late images, etc.)
    Future.delayed(const Duration(milliseconds: 50), () {
      if (mounted) _doScroll(immediate: immediate);
    });
    
    // Third attempt (safety): slightly longer delay for initial load
    if (immediate) {
      Future.delayed(const Duration(milliseconds: 250), () {
        if (mounted) _doScroll(immediate: true);
      });
    }
  }

  void _doScroll({bool immediate = false}) {
    if (!_scrollController.hasClients) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        final target = _scrollController.position.maxScrollExtent;
        if (immediate) {
          _scrollController.jumpTo(target);
        } else {
          _scrollController.animateTo(
            target,
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeOut,
          );
        }
      }
    });
  }

    void _send(ChatChannel channel, GameplayConnected state) {
    final text = _messageController.text.trim();
    if (text.isNotEmpty) {
      final reply = state.activeReplyMessage;
      String messageText = text;
      
      // Auto-prefix if this is a mandatory reply to a locker
      if (state.isTargetOfLock && state.lockerName != null) {
        messageText = '@${state.lockerName} $messageText';
      }

      // Convert internal [[mention:id:name]] to public @Name for the server/AI
      // We now keep the brackets for the server/database so the UI can render compound names correctly.
      // The backend will clean this up for the AI engine.
      // messageText = messageText.replaceAllMapped(RegExp(r'\[\[mention:.*?:(.*?)\]\]'), (m) => '@${m[1]}');

      String? targetNpcName;
      String? replyToUserId = reply?.userId;
      String? replyToUserName = reply?.userName;
      
      // Auto-extraction of target from the first mention in text if any
      final firstMentionMatch = RegExp(r'\[\[mention:([^:]*):([^\]]*)\]\]').firstMatch(text);
      if (firstMentionMatch != null) {
        final id = firstMentionMatch[1];
        final name = firstMentionMatch[2];
        // If it was an NPC syntax, handle it
        if (id!.startsWith('npc_') || name == 'Mestre') {
          targetNpcName = name;
        } else {
          replyToUserId = id;
          replyToUserName ??= name;
        }
      }

      if (channel == ChatChannel.inCharacter) {
        if (targetNpcName == null && replyToUserId == null && !messageText.contains('@')) {
          // Automatic Mention for Mestre when no one else is tagged
          messageText = '@Mestre $messageText';
          targetNpcName = 'Mestre';
        }
      }
      
      _gameplayBloc.add(GameMessageSent(
        messageText, 
        channel: channel,
        replyToId: reply?.id,
        replyToUser: replyToUserName, // Use the extracted name
        replyToContent: reply?.content,
        replyToUserId: state.isTargetOfLock ? state.lockerUserId : replyToUserId,
        targetNpcName: state.isTargetOfLock ? null : targetNpcName,
      ));
      
      _messageController.clear();
      setState(() {
        _selectedMention = null;
      });
      _scrollToBottom();
    }
  }

  void _openCharacterModal(BuildContext context, Character char, List<ActivePlayer> players) {
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: "Close",
      barrierColor: Colors.black.withOpacity(0.9),
      transitionDuration: const Duration(milliseconds: 300),
      pageBuilder: (ctx, anim1, anim2) => Center(
        child: Material(
          color: Colors.transparent,
          child: CharacterCard(char: char),
        ),
      ),
      transitionBuilder: (ctx, anim1, anim2, child) => ScaleTransition(
        scale: CurvedAnimation(parent: anim1, curve: Curves.easeOutBack),
        child: child,
      ),
    );
  }

  @override
  void dispose() {
    _gameplayBloc.close();
    _messageController.dispose();
    _scrollController.dispose();
    _inputFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _gameplayBloc,
      child: BlocConsumer<GameplayBloc, GameplayState>(
        bloc: _gameplayBloc,
        listenWhen: (prev, curr) {
          if (curr is GameplayConnected && prev is GameplayConnected) {
            return curr.icHistory.length != prev.icHistory.length ||
                curr.oocHistory.length != prev.oocHistory.length ||
                curr.isWaitingResponse != prev.isWaitingResponse ||
                curr.selectedChannel != prev.selectedChannel;
          }
          return curr is GameplayConnected && prev is! GameplayConnected;
        },
        listener: (context, state) {
          if (state is GameplayConnected) {
            // Check if this is the very first load of history
            final isFirstLoad = state.icHistory.isNotEmpty && _scrollController.hasClients && _scrollController.offset == 0;
            _scrollToBottom(immediate: isFirstLoad);
          }
        },
        builder: (context, state) {
          Character? char;
          List<GameMessage> messages = [];
          List<ActivePlayer> players = [];
          bool isWaiting = false;
          bool isConnecting = state is GameplayConnecting;
          int turnCount = 0;
          ChatChannel channel = ChatChannel.inCharacter;

          if (state is GameplayConnected) {
            char = state.activeCharacter;
            turnCount = state.turnCount;
            channel = state.selectedChannel;

            final isDesktop = MediaQuery.of(context).size.width >= 800;

            if (isDesktop) {
              return _buildDesktopLayout(context, char, state.activePlayers, turnCount, channel, state);
            }
            return _buildMobileLayout(context, char, state.activePlayers, turnCount, channel, state);
          }
          
          return const Scaffold(
            backgroundColor: Colors.black,
            body: Center(child: CircularProgressIndicator(color: AppTheme.primaryGold)),
          );
        },
      ),
    );
  }

  // ── Desktop Layout ─────────────────────────────────────────────────────────
  Widget _buildDesktopLayout(
    BuildContext context,
    Character? char,
    List<ActivePlayer> players,
    int turnCount,
    ChatChannel channel,
    GameplayConnected state,
  ) {
    final chatBody = _buildChatBody(context, false, state.currentHistory, state.isWaitingResponse, char, channel, players);
    
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppTheme.deepBlack,
      body: Row(
        children: [
          SizedBox(
            width: 240,
            child: GameSidebar(
              activePlayers: players,
              campaignTitle: widget.campaign.title,
              onHome: () => Navigator.of(context).pop(),
              onInventory: () => _showInventory(context, char),
              onRules: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const RulesScreen())),
              onSettings: null,
            ),
          ),
          Expanded(
            child: Column(
              children: [
                _buildTopBar(context, char, players, turnCount, channel, state, isDesktop: true),
                const Divider(height: 1, color: Colors.white10),
                Expanded(child: chatBody),
                _buildBottomBar(context, channel, state),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Mobile Layout ──────────────────────────────────────────────────────────
  Widget _buildMobileLayout(
    BuildContext context,
    Character? char,
    List<ActivePlayer> players,
    int turnCount,
    ChatChannel channel,
    GameplayConnected state,
  ) {
    final chatBody = _buildChatBody(context, false, state.currentHistory, state.isWaitingResponse, char, channel, players);

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppTheme.deepBlack,
      drawer: SizedBox(
        width: 260,
        child: GameSidebar(
          activePlayers: players,
          campaignTitle: widget.campaign.title,
          onHome: () => Navigator.of(context).pop(),
          onInventory: () => _showInventory(context, char),
          onRules: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const RulesScreen())),
          onSettings: null,
        ),
      ),
      body: Column(
        children: [
          _buildTopBar(context, char, players, turnCount, channel, state, isDesktop: false),
          const Divider(height: 1, color: Colors.white10),
          Expanded(child: chatBody),
          _buildBottomBar(context, channel, state),
        ],
      ),
    );
  }

  // ── Top Bar ────────────────────────────────────────────────────────────────
  Widget _buildTopBar(
    BuildContext context,
    Character? char,
    List<ActivePlayer> players,
    int turnCount,
    ChatChannel channel,
    GameplayConnected state, {
    required bool isDesktop,
  }) {
    return Container(
      color: Colors.black,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        children: [
          // Hamburger (mobile) or back (desktop)
          if (!isDesktop)
            IconButton(
              icon: const Icon(Icons.menu, color: Colors.white70, size: 22),
              onPressed: () => _scaffoldKey.currentState?.openDrawer(),
            )
          else
            IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.white54, size: 20),
              onPressed: () => Navigator.of(context).pop(),
            ),
          // Campaign title
          Expanded(
            child: Text(
              widget.campaign.title,
              style: GoogleFonts.cinzel(color: AppTheme.primaryGold, fontSize: 15),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          // HUD on the right
          if (char != null)
            TopBarHud(
              character: char,
              activePlayers: players,
              turnCount: turnCount,
              turnState: state.turnState,
              currentUserId: state.myUserId,
              onAvatarTap: () => _openCharacterModal(context, char, players),
              onPrevPlayer: () => setState(() {
                if (players.isNotEmpty) {
                  _viewedPlayerIndex = (_viewedPlayerIndex - 1 + players.length) % players.length;
                }
              }),
              onNextPlayer: () => setState(() {
                if (players.isNotEmpty) {
                  _viewedPlayerIndex = (_viewedPlayerIndex + 1) % players.length;
                }
              }),
            )
          else
            const SizedBox(
              height: 28,
              child: Center(child: Text('Sem personagem', style: TextStyle(color: Colors.white24, fontSize: 11))),
            ),
        ],
      ),
    );
  }

  // ── Chat Body ──────────────────────────────────────────────────────────────
  Widget _buildChatBody(
    BuildContext context,
    bool isConnecting,
    List<GameMessage> messages,
    bool isWaiting,
    Character? char,
    ChatChannel channel,
    List<ActivePlayer> players,
  ) {
    if (isConnecting) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(color: AppTheme.primaryGold),
            SizedBox(height: 16),
            Text('Conectando à mesa...', style: TextStyle(color: Colors.white38)),
          ],
        ),
      );
    }

    final isOoc = channel == ChatChannel.outOfCharacter;
    final bgGradient = isOoc
        ? const LinearGradient(
            colors: [Color(0xFF000000), Color(0xFF000510)], // Very discreet Blue
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          )
        : const LinearGradient(
            colors: [Color(0xFF000000), Color(0xFF0D0B00)], // Very discreet Yellow
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          );

    return Container(
      decoration: BoxDecoration(gradient: bgGradient),
      child: ListView.builder(
        controller: _scrollController,
        padding: const EdgeInsets.fromLTRB(12, 16, 12, 4),
        itemCount: messages.length + (isWaiting ? 1 : 0),
        itemBuilder: (context, index) {
          if (index == messages.length && isWaiting) {
            return _buildThinkingBubble();
          }
          return ChatBubble(
            key: ValueKey(messages[index].id ?? messages[index].hashCode),
            message: messages[index],
            myUserId: _myUserId,
            myChar: char,
            onReply: (m) => _gameplayBloc.add(GameReplyInitiated(m)),
          );
        },
      ),
    );
  }

  Widget _buildThinkingBubble() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16, right: 60),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 38, height: 38,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppTheme.primaryGold.withOpacity(0.12),
              border: Border.all(color: AppTheme.primaryGold, width: 1.5),
            ),
            child: const Center(child: Text('📖', style: TextStyle(fontSize: 16))),
          ),
          const SizedBox(width: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: const Color(0xFF1A1500),
              borderRadius: const BorderRadius.only(
                topRight: Radius.circular(16),
                bottomLeft: Radius.circular(16),
                bottomRight: Radius.circular(16),
              ),
              border: Border.all(color: AppTheme.primaryGold.withOpacity(0.2)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(
                  width: 14, height: 14,
                  child: CircularProgressIndicator(strokeWidth: 2, color: AppTheme.primaryGold),
                ),
                const SizedBox(width: 10),
                Text('O Mestre está narrando...',
                  style: TextStyle(
                    color: AppTheme.primaryGold.withOpacity(0.8),
                    fontStyle: FontStyle.italic,
                    fontSize: 13,
                  )),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Bottom Bar ─────────────────────────────────────────────────────────────
  Widget _buildBottomBar(BuildContext context, ChatChannel channel, GameplayConnected state) {
    final isOoc = channel == ChatChannel.outOfCharacter;
    final isLocked = state.isInputLocked && !isOoc;
    final isWaiting = state.isWaitingResponse && !isOoc;
    
    // Turn Logic
    final currentTurnUserId = state.turnState?.currentTurnUserId;
    
    // A player has the visual turn if: 
    // 1. They are the target of a lock (Beta)
    // 2. OR (They are the turn head AND NOBODY is locked)
    // 3. OR (They are in OOC channel)
    // This removes the "Your Turn" banner for the sender (Alpha) while waiting.
    final bool isMyTurn = isOoc || 
                         (state.isTargetOfLock) || 
                         (!state.isInputLocked && currentTurnUserId == state.myUserId && !state.hasActiveLock);
    
    final bool canType = !isWaiting && !isLocked && isMyTurn;

    final activePlayer = state.activePlayers.firstWhere(
      (p) => p.userId == currentTurnUserId,
      orElse: () => ActivePlayer(userId: currentTurnUserId ?? '', userName: 'Mestre', charId: '', charName: 'Mestre', occupation: 'Mestre', gender: ''),
    );
    
    // The "Visual" turn owner is the lock target if someone is locked, otherwise the queue head.
    final String displayTurnOwnerName = state.hasActiveLock 
        ? (state.isTargetOfLock ? 'Você' : (state.lockTargetName ?? '...'))
        : (isMyTurn ? 'Você' : activePlayer.charName);

    final hint = isLocked
        ? 'Aguardando resposta de @${state.waitingForName}...'
        : (isWaiting
            ? 'O mestre está pensando...'
            : (!isMyTurn
                ? 'Aguardando vez de $displayTurnOwnerName...'
                : (isOoc
                    ? 'Mensagem para o grupo (fora do personagem)...'
                    : 'O que seu personagem faz ou diz?')));

    return Container(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
      decoration: const BoxDecoration(
        color: Colors.black,
        border: Border(top: BorderSide(color: Colors.white10)),
      ),
      child: SafeArea(
        top: false,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Turn Status Banner
                // Turn Status Banner:
                // We show it for everyone in IC channels.
                if (!isOoc && currentTurnUserId != null)
                  _buildTurnBanner(isMyTurn, displayTurnOwnerName),
                const SizedBox(height: 4),

                // Dice Request
                if (state.diceRequest != null)
                  _buildDiceRequest(state.diceRequest!),
                  
                // Reply Preview Bar
                if (state.activeReplyMessage != null)
                  _buildReplyPreview(state.activeReplyMessage!),
                  
                // Channel selector
                Row(
                  children: [
                    ChannelSelector(
                      selected: channel,
                      icUnread: state.unreadICCount,
                      oocUnread: state.unreadOOCCount,
                      onChanged: (c) => _gameplayBloc.add(GameChannelToggled(c)),
                    ),
                    if (isLocked) ... [
                      const SizedBox(width: 12),
                      _buildLockIndicator(state.waitingForName ?? 'Jogador', isTarget: false),
                    ],
                    if (state.isTargetOfLock) ... [
                      const SizedBox(width: 12),
                      _buildLockIndicator(state.lockerName ?? 'Mestre', isTarget: true),
                    ],
                  ],
                ),
                const SizedBox(height: 8),
                // Input row
                Row(
                  children: [
                    Expanded(
                      child: CallbackShortcuts(
                        bindings: <ShortcutActivator, VoidCallback>{
                          const SingleActivator(LogicalKeyboardKey.enter): () {
                            if (_messageController.text.trim().isNotEmpty) {
                              if (!isWaiting && !isLocked) _send(channel, state);
                            }
                          },
                        },
                        child: TextField(
                          controller: _messageController,
                          focusNode: _inputFocusNode,
                          enabled: canType,
                          maxLines: null,
                          textInputAction: TextInputAction.send,
                          style: const TextStyle(color: Colors.white, fontSize: 14),
                          decoration: InputDecoration(
                            hintText: hint,
                            hintStyle: TextStyle(
                              color: (isWaiting || isLocked) ? Colors.white24 : Colors.white38,
                              fontSize: 13,
                            ),
                            filled: true,
                            fillColor: const Color(0xFF111111),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(24),
                              borderSide: BorderSide.none,
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(24),
                              borderSide: const BorderSide(color: Colors.white12),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(24),
                              borderSide: BorderSide(
                                color: isOoc ? Colors.blue.shade700 : AppTheme.primaryGold.withOpacity(0.7),
                              ),
                            ),
                          ),
                          onSubmitted: (_) {
                            if (canType) _send(channel, state);
                          },
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    if (isMyTurn && !isOoc)
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: TextButton(
                          onPressed: () => _gameplayBloc.add(GamePassTurnRequested()),
                          style: TextButton.styleFrom(
                            foregroundColor: Colors.white38,
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                          ),
                          child: const Text('PASSAR\nVEZ', 
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, letterSpacing: 1.1)),
                        ),
                      ),
                    GestureDetector(
                      onTap: canType ? () => _send(channel, state) : null,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: 46, height: 46,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: (isWaiting || isLocked)
                              ? Colors.white12
                              : (isOoc ? const Color(0xFF1E88E5) : AppTheme.primaryGold),
                        ),
                        child: Icon(
                          Icons.send_rounded,
                          color: (isWaiting || isLocked) ? Colors.white24 : Colors.black,
                          size: 20,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            
            if (_mentionQuery != null)
              Positioned(
                bottom: 60,
                left: 0,
                child: MentionAutocomplete(
                  query: _mentionQuery!,
                  players: state.activePlayers,
                  npcs: state.npcs,
                  onSelected: _onMentionSelected,
                  allowNPCs: !isOoc,
                  allowMaster: !isOoc,
                  useUsernames: isOoc,
                  excludeId: state.myUserId,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildDiceRequest(Map<String, dynamic> req) {
    int sides = req['sides'] ?? 20;
    String reason = req['reason'] ?? 'Ação Indefinida';
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [AppTheme.primaryGold.withOpacity(0.2), Colors.transparent]),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.primaryGold),
      ),
      child: Row(
        children: [
          const Icon(Icons.casino, color: AppTheme.primaryGold, size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('O Mestre solicitou uma rolagem', style: TextStyle(color: Colors.white70, fontSize: 11)),
                Text('D$sides - $reason', style: TextStyle(color: AppTheme.primaryGold, fontWeight: FontWeight.bold, fontSize: 14)),
              ],
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primaryGold),
            onPressed: () {
              // Simulate physical roll for now via pseudo-random time slice
              final result = 1 + (DateTime.now().millisecondsSinceEpoch % sides);
              _gameplayBloc.add(GameDiceRolled(result, sides));
            },
            child: const Text('ROLAR', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
          )
        ],
      ),
    );
  }

  Widget _buildReplyPreview(GameMessage reply) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white10,
        border: const Border(left: BorderSide(color: AppTheme.primaryGold, width: 4)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  reply.userName ?? 'JOGADOR',
                  style: const TextStyle(color: AppTheme.primaryGold, fontWeight: FontWeight.bold, fontSize: 12),
                ),
                Text(
                  reply.content ?? '',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.white54, fontSize: 11),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.close, size: 16, color: Colors.white38),
            onPressed: () => _gameplayBloc.add(GameCancelReplyRequested()),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
        ],
      ),
    );
  }

  Widget _buildLockIndicator(String name, {required bool isTarget}) {
    final color = isTarget ? Colors.blueAccent : Colors.redAccent;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (!isTarget) const SpinWaitingDots(),
          if (isTarget) const Icon(Icons.alternate_email, size: 10, color: Colors.blueAccent),
          const SizedBox(width: 6),
          Text(
            isTarget ? 'Respondendo a $name' : 'Aguardando $name',
            style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold),
          ),
          if (!isTarget) ... [
            const SizedBox(width: 4),
            GestureDetector(
              onTap: () => _gameplayBloc.add(GameCancelReplyRequested()),
              child: Icon(Icons.close, size: 12, color: color),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildTurnBanner(bool isMyTurn, String turnOwnerName) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: isMyTurn ? AppTheme.primaryGold.withOpacity(0.08) : Colors.white.withOpacity(0.03),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isMyTurn ? AppTheme.primaryGold.withOpacity(0.2) : Colors.white10,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isMyTurn ? Icons.stars : Icons.hourglass_empty,
            size: 14,
            color: isMyTurn ? AppTheme.primaryGold : Colors.white38,
          ),
          const SizedBox(width: 8),
          Text(
            isMyTurn ? 'SUA VEZ DE AGIR!' : 'VEZ DE: ${turnOwnerName.toUpperCase()}',
            style: GoogleFonts.cinzel(
              color: isMyTurn ? AppTheme.primaryGold : Colors.white38,
              fontSize: 10,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.2,
            ),
          ),
        ],
      ),
    );
  }

  // Redundant _buildDirectReplyBanner removed as per user request to use "balãozinho azul" instead.

  void _showInventory(BuildContext context, Character? char) {
    if (char == null) return;
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF0A0A0A),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _InventorySheet(character: char),
    );
  }
}



// ── Inventory Sheet ────────────────────────────────────────────────────────
class _InventorySheet extends StatelessWidget {
  final Character character;
  const _InventorySheet({required this.character});

  @override
  Widget build(BuildContext context) {
    final items = character.inventory;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              const Icon(Icons.backpack, color: AppTheme.primaryGold),
              const SizedBox(width: 8),
              Text('Inventário', style: GoogleFonts.cinzel(color: AppTheme.primaryGold, fontSize: 16)),
              const Spacer(),
              Row(children: [
                const Icon(Icons.monetization_on, color: AppTheme.primaryGold, size: 16),
                const SizedBox(width: 4),
                Text('${character.gold}', style: const TextStyle(color: AppTheme.primaryGold, fontWeight: FontWeight.bold)),
              ]),
            ],
          ),
        ),
        const Divider(color: Colors.white12, height: 1),
        if (items.isEmpty)
          const Padding(
            padding: EdgeInsets.all(32),
            child: Text('Inventário vazio', style: TextStyle(color: Colors.white38)),
          )
        else
          Flexible(
            child: ListView.builder(
              shrinkWrap: true,
              padding: const EdgeInsets.all(16),
              itemCount: items.length,
              itemBuilder: (ctx, i) {
                final item = items[i];
                return ListTile(
                  leading: const Icon(Icons.inventory_2_outlined, color: Colors.white54),
                  title: Text(item.toString(), style: const TextStyle(color: Colors.white70)),
                );
              },
            ),
          ),
        const SizedBox(height: 16),
      ],
    );
  }
}

class MarkdownTextEditingController extends TextEditingController {
  final GameplayBloc _gameplayBloc;

  MarkdownTextEditingController(this._gameplayBloc);

  @override
  set value(TextEditingValue newValue) {
    final oldText = text;
    final newText = newValue.text;
    
    // 1. Atomic Deletion Protection
    if (newText.length < oldText.length) {
      final mentionRegex = RegExp(r'\[\[mention:.*?:.*?\]\]');
      final oldMatches = mentionRegex.allMatches(oldText).toList();
      
      for (final match in oldMatches) {
        final start = match.start;
        final end = match.end;
        
        final cursor = newValue.selection.start;
        if (cursor > start && cursor < end) {
          final cleanText = oldText.replaceRange(start, end, '');
          super.value = TextEditingValue(
            text: cleanText,
            selection: TextSelection.collapsed(offset: start),
          );
          return;
        }
      }
    }

    // 2. Cursor Snapping & Atomic Selection
    final sanitizedSelection = _sanitizeSelection(newText, newValue.selection);
    super.value = newValue.copyWith(selection: sanitizedSelection);
  }

  TextSelection _sanitizeSelection(String text, TextSelection selection) {
    if (!selection.isValid) return selection;
    
    final mentions = RegExp(r'\[\[mention:.*?:.*?\]\]').allMatches(text);
    int base = selection.baseOffset;
    int extent = selection.extentOffset;
    bool modified = false;

    for (final m in mentions) {
      // Se a marcação está vazia ou corrompida, ignoramos (já tratado pela proteção atômica)
      if (m.start == m.end) continue;

      // Snap base: Só movemos se estiver ESTRITAMENTE dentro (start + 1 até end - 1)
      if (base > m.start && base < m.end) {
        final mid = (m.start + m.end) / 2;
        base = base < mid ? m.start : m.end;
        modified = true;
      }
      // Snap extent: Só movemos se estiver ESTRITAMENTE dentro
      if (extent > m.start && extent < m.end) {
        final mid = (m.start + m.end) / 2;
        extent = extent < mid ? m.start : m.end;
        modified = true;
      }
    }
    
    return modified ? selection.copyWith(baseOffset: base, extentOffset: extent) : selection;
  }

  @override
  TextSpan buildTextSpan({
    required BuildContext context,
    TextStyle? style,
    required bool withComposing,
  }) {
    final List<InlineSpan> children = [];
    int lastIndex = 0;

    text.splitMapJoin(
      RegExp(r'(\*\*.*?\*\*|\[\[mention:.*?:.*?\]\]|@[^\s]+)'),
      onMatch: (Match match) {
        final String matchText = match[0]!;
        
        children.add(TextSpan(text: text.substring(lastIndex, match.start), style: style));
        
        if (matchText.startsWith('**')) {
          children.add(TextSpan(
            text: matchText,
            style: style?.copyWith(fontWeight: FontWeight.bold, color: Colors.white),
          ));
        } else if (matchText.startsWith('[[mention:')) {
          final parts = matchText.substring(10, matchText.length - 2).split(':');
          final id = parts[0];
          final name = parts.length > 1 ? parts[1] : '...';
          
          final isFirst = match.start == 0;
          final state = _gameplayBloc.state;
          bool isMandatory = false;
          if (state is GameplayConnected && state.isTargetOfLock && id == state.lockerUserId) {
            isMandatory = isFirst;
          }

          children.add(WidgetSpan(
            alignment: PlaceholderAlignment.middle,
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 2),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.blueAccent.shade700,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.white24),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    name,
                    style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                  ),
                  if (!isMandatory) ... [
                    const SizedBox(width: 4),
                    GestureDetector(
                      onTap: () {
                        final currentText = text;
                        final newText = currentText.replaceRange(match.start, match.end, '');
                        value = TextEditingValue(
                          text: newText,
                          selection: TextSelection.collapsed(offset: match.start),
                        );
                      },
                      child: const Icon(Icons.close, size: 14, color: Colors.white70),
                    ),
                  ],
                ],
              ),
            ),
          ));

          // HIDDEN TEXT: This is critical for cursor alignment.
          // It fills the character indices occupied by the [[mention:...]] pattern
          // so the TextField's logical length matches the rendered length.
          // We use Zero Width Space (\u200B) to ensure it takes NO visual space.
          if (matchText.length > 1) {
            children.add(TextSpan(
              text: '\u200B' * (matchText.length - 1),
              style: style?.copyWith(
                fontSize: 0, 
                letterSpacing: 0, 
                wordSpacing: 0, 
                height: 0,
                color: Colors.transparent,
              ),
            ));
          }
        } else if (matchText.startsWith('@')) {
          children.add(TextSpan(
            text: matchText,
            style: style?.copyWith(
              color: AppTheme.primaryGold,
              fontWeight: FontWeight.bold,
              decoration: TextDecoration.underline,
              decorationColor: AppTheme.primaryGold.withOpacity(0.3),
            ),
          ));
        }
        
        lastIndex = match.end;
        return '';
      },
      onNonMatch: (String nonMatch) {
        return '';
      },
    );

    if (lastIndex < text.length) {
      children.add(TextSpan(text: text.substring(lastIndex), style: style));
    }

    return TextSpan(style: style, children: children);
  }
}

class SpinWaitingDots extends StatefulWidget {
  const SpinWaitingDots({super.key});
  @override
  State<SpinWaitingDots> createState() => _SpinWaitingDotsState();
}

class _SpinWaitingDotsState extends State<SpinWaitingDots> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(seconds: 1))..repeat();
  }
  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    return RotationTransition(
      turns: _controller,
      child: const Icon(Icons.sync, size: 10, color: Colors.redAccent),
    );
  }
}
