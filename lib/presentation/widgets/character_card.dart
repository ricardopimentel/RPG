import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../data/models.dart';
import '../../core/theme.dart';
import '../../core/constants.dart';
import '../screens/character_screen.dart'; // For character deletion bloc if needed, wait.
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../logic/blocs/character_bloc.dart';

class CharacterCard extends StatefulWidget {
  final Character char;
  final bool isStatic; // If true, disable flipping or start on back
  final double? height; // Optional height to scale the card
  const CharacterCard({super.key, required this.char, this.isStatic = false, this.height});

  @override
  State<CharacterCard> createState() => _CharacterCardState();
}

class _CharacterCardState extends State<CharacterCard> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  bool _isFlipped = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(duration: const Duration(milliseconds: 600), vsync: this);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _toggleFlip() {
    if (widget.isStatic) return;
    setState(() => _isFlipped = !_isFlipped);
    if (_isFlipped) {
      _controller.forward();
    } else {
      _controller.reverse();
    }
  }

  @override
  Widget build(BuildContext context) {
    try {
      return GestureDetector(
        onTap: _toggleFlip,
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            final angle = _controller.value * math.pi;
            return Transform(
              transform: Matrix4.identity()
                ..setEntry(3, 2, 0.001)
                ..rotateY(angle),
              alignment: Alignment.center,
              child: angle < math.pi / 2
                  ? _buildFront()
                  : Transform(
                      transform: Matrix4.identity()..rotateY(math.pi),
                      alignment: Alignment.center,
                      child: _buildBack(),
                    ),
            );
          },
        ),
      );
    } catch (e) {
      return Container(
        height: 200,
        margin: const EdgeInsets.only(bottom: 24),
        decoration: BoxDecoration(color: Colors.red.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
        child: Center(child: Text("Erro ao carregar card: $e", style: const TextStyle(color: Colors.redAccent))),
      );
    }
  }

  Widget _buildFront() {
    final char = widget.char;
    const parchmentColor = Color(0xFFE8D5B7);
    const inkColor = Color(0xFF3E2723);
    const woodColor = Color(0xFF2D1B0D);

    final classMap = {'Guerreiro': 'warrior', 'Mago': 'mage', 'Clérigo': 'cleric', 'Ladrão': 'rogue', 'Paladino': 'paladin'};
    final classId = classMap[char.occupation] ?? 'warrior';
    final genderSuffix = char.gender == 'Feminino' ? 'female' : 'male';
    final portraitPath = 'assets/images/cards/class_${classId}_$genderSuffix.png';
    final hasCustomBody = char.bodyImageUrl != null && char.bodyImageUrl!.isNotEmpty;
    // Add cache-buster so updated images load immediately after upload
    final bodyImageFullUrl = hasCustomBody
        ? '${AppConstants.baseUrl}${char.bodyImageUrl}?v=${char.bodyImageUrl!.hashCode}'
        : null;

    // DEBUG: Verificando se a bio está chegando
    debugPrint("--- DEBUG CHARDARD [${char.name}] ---");
    debugPrint("Bio raw: '${char.bio}'");
    debugPrint("Bio length: ${char.bio?.length}");
    debugPrint("------------------------------------");

    Widget content = Center(
      child: Container(
        constraints: BoxConstraints(maxWidth: 400, minHeight: 560, maxHeight: 560),
        margin: widget.height != null ? EdgeInsets.zero : const EdgeInsets.only(bottom: 40),
        decoration: BoxDecoration(
          color: parchmentColor,
          borderRadius: BorderRadius.circular(4),
          border: Border.all(color: woodColor, width: 10),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.5), blurRadius: 8, offset: const Offset(4, 4)),
            const BoxShadow(color: Color(0xFF1B0F05), blurRadius: 0, spreadRadius: -2, offset: Offset(2, 2)), 
          ],
        ),
        child: Stack(
          clipBehavior: Clip.none, // Allow buttons to draw on border without clipping
          children: [
            Column(
              children: [
                // Scroll Header
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Container(
                      margin: const EdgeInsets.fromLTRB(16, 20, 16, 12), // Moved back up
                      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 24),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF9E3),
                        border: Border.symmetric(horizontal: BorderSide(color: inkColor.withOpacity(0.4), width: 2)),
                        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 4, offset: const Offset(0, 2))],
                      ),
                      child: Center(
                        child: Text(char.name.toUpperCase(), 
                          style: GoogleFonts.patrickHand(color: inkColor, fontSize: 34, fontWeight: FontWeight.bold, letterSpacing: 1.5)),
                      ),
                    ),
                    Positioned(left: 10, top: 36, child: _scrollEnd(inkColor)),
                    Positioned(right: 10, top: 36, child: _scrollEnd(inkColor)),
                  ],
                ),
                Container(
                  height: 210, width: double.infinity,
                  margin: const EdgeInsets.symmetric(horizontal: 24),
                  decoration: BoxDecoration(
                    border: Border.all(color: inkColor.withOpacity(0.5), width: 1),
                    boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 10)],
                  ),
                  child: Stack(
                    children: [
                      char.bodyImageBytesPreview != null
                        ? Image.memory(char.bodyImageBytesPreview!, fit: BoxFit.cover, width: double.infinity, height: double.infinity, alignment: Alignment.topCenter)
                        : hasCustomBody
                          ? Image.network(bodyImageFullUrl!, fit: BoxFit.cover, width: double.infinity, height: double.infinity, alignment: Alignment.topCenter,
                              errorBuilder: (ctx, err, st) => Image.asset(portraitPath, fit: BoxFit.cover, width: double.infinity, height: double.infinity, alignment: Alignment.topCenter,
                                errorBuilder: (ctx2, err2, st2) => const Center(child: Icon(Icons.person, size: 100, color: Colors.black12))))
                          : Image.asset(portraitPath, fit: BoxFit.cover, width: double.infinity, height: double.infinity, alignment: Alignment.topCenter,
                              errorBuilder: (ctx, err, st) => const Center(child: Icon(Icons.person, size: 100, color: Colors.black12))),
                      Positioned(top: 10, left: 10, child: _cornerDeco(0, inkColor)),
                      Positioned(top: 10, right: 10, child: _cornerDeco(1, inkColor)),
                      Positioned(bottom: 10, left: 10, child: _cornerDeco(3, inkColor)),
                      Positioned(bottom: 10, right: 10, child: _cornerDeco(2, inkColor)),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                _buildRibbon(char, inkColor),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: _buildBioSection(char.bio, inkColor),
                ),
                const Spacer(),
                if (!widget.isStatic)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: Text("Clica para virar a carta", style: GoogleFonts.patrickHand(color: inkColor.withOpacity(0.4), fontSize: 12)),
                  ),
              ],
            ),
            if (!widget.isStatic)
              Positioned(
                right: 36, top: 5, 
                child: _buildCircularActionButton(
                  icon: const Text("☠", style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                  color: Colors.black,
                  tooltip: "Excluir Herói",
                  onTap: () => _deleteMe(context, char),
                ),
              ),
            if (!widget.isStatic)
              Positioned(
                right: 6, top: 5, 
                child: _buildCircularActionButton(
                  icon: const Icon(Icons.close, color: Colors.white, size: 16),
                  color: const Color(0xFF8B0000),
                  tooltip: "Fechar Ficha",
                  onTap: () => Navigator.of(context).pop(),
                ),
              ),
          ],
        ),
      ),
    );

    if (widget.height != null) {
      return SizedBox(
        height: widget.height,
        child: FittedBox(
          fit: BoxFit.contain,
          child: content,
        ),
      );
    }
    return content;
  }

  Widget _buildBack() {
    final char = widget.char;
    const parchmentColor = Color(0xFFE8D5B7);
    const inkColor = Color(0xFF3E2723);
    const woodColor = Color(0xFF2D1B0D);

    Widget content = Center(
      child: Container(
        constraints: BoxConstraints(maxWidth: 400, minHeight: 560, maxHeight: 560),
        margin: widget.height != null ? EdgeInsets.zero : const EdgeInsets.only(bottom: 40),
        decoration: BoxDecoration(
          color: parchmentColor,
          borderRadius: BorderRadius.circular(4),
          border: Border.all(color: woodColor, width: 10),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.5), blurRadius: 8, offset: const Offset(4, 4)),
            const BoxShadow(color: Color(0xFF1B0F05), blurRadius: 0, spreadRadius: -2, offset: Offset(2, 2)), 
          ],
        ),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                   const SizedBox(height: 12), // Reduced from 20 to 12 to save height
                   Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                       _buildStatBadge("DEF", char.attributes['combat']?['ca']?.toString() ?? "10", Icons.shield, inkColor),
                        Column(
                          children: [
                            Text(char.name.toUpperCase(), style: GoogleFonts.patrickHand(color: inkColor, fontSize: 18, fontWeight: FontWeight.bold)),
                            Text("Lvl ${char.level} ${char.occupation}", style: GoogleFonts.patrickHand(color: inkColor.withOpacity(0.5), fontSize: 12)),
                            const SizedBox(height: 4),
                            // XP Progress Bar
                            Container(
                              width: 100,
                              height: 6,
                              decoration: BoxDecoration(
                                color: inkColor.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(3),
                              ),
                              child: FractionallySizedBox(
                                alignment: Alignment.centerLeft,
                                widthFactor: (char.xp / char.nextLevelXp).clamp(0.01, 1.0),
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFD32F2F), // Intense Red for XP
                                    borderRadius: BorderRadius.circular(3),
                                    boxShadow: [BoxShadow(color: const Color(0xFFD32F2F).withOpacity(0.3), blurRadius: 4)],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                       _buildStatBadge("HP", "${char.hp}/${char.maxHp}", Icons.favorite, const Color(0xFF8B0000)),
                    ],
                  ),
                  const SizedBox(height: 8), 
                  _sectionTitle("PERÍCIAS & MODS", inkColor),
                  const SizedBox(height: 4),
                  GridView.count(
                    shrinkWrap: true,
                    crossAxisCount: 3,
                    mainAxisSpacing: 2,
                    crossAxisSpacing: 4,
                    childAspectRatio: 4.0, // Increased from 3.5 to save height
                    physics: const NeverScrollableScrollPhysics(),
                    children: [
                      _skillRow("Inic.", "+2", inkColor),
                      _skillRow("Perc.", "+4", inkColor),
                      _skillRow("Atlet.", "+1", inkColor),
                      _skillRow("Intu.", "+0", inkColor),
                      _skillRow("Furt.", "+3", inkColor),
                      _skillRow("Pers.", "+2", inkColor),
                    ],
                  ),
                    const SizedBox(height: 2),
                    _sectionTitle("INVENTÁRIO & OURO", inkColor),
                    const SizedBox(height: 2),
                    SizedBox(
                      height: 50, // Reduced from 60 to 50 to compensate for taller attributes
                      child: SingleChildScrollView(
                        child: Wrap(
                          spacing: 8, runSpacing: 6,
                          children: [
                            _itemDoodle("Ouro", char.gold, inkColor),
                            ...char.inventory.map((i) => _itemDoodle(i['name'] ?? '', i['quantity'] ?? 1, inkColor)).toList(),
                          ],
                        ),
                      ),
                    ),
                  const SizedBox(height: 2), // Tightened for larger font space
                  _sectionTitle("PONTOS DE ATRIBUTO", inkColor),
                  const SizedBox(height: 2),
                   GridView.count(
                    shrinkWrap: true,
                    crossAxisCount: 3,
                    mainAxisSpacing: 2,
                    crossAxisSpacing: 6,
                    childAspectRatio: 1.3, // Changed from 1.45 to 1.3 to fix internal overflow
                    physics: const NeverScrollableScrollPhysics(),
                    children: [
                      _buildAttributeBox("FORÇA", char.stats['FOR'] ?? 10, inkColor),
                      _buildAttributeBox("DESTREZA", char.stats['DES'] ?? 10, inkColor),
                      _buildAttributeBox("CONSTITUIÇÃO", char.stats['CON'] ?? 10, inkColor),
                      _buildAttributeBox("INTELIGÊNCIA", char.stats['INT'] ?? 10, inkColor),
                      _buildAttributeBox("SABEDORIA", char.stats['SAB'] ?? 10, inkColor),
                      _buildAttributeBox("CARISMA", char.stats['CAR'] ?? 10, inkColor),
                    ],
                  ),
                  const Spacer(),
                ],
              ),
            ),
            if (!widget.isStatic)
              Positioned(
                right: 36, top: 5,
                child: _buildCircularActionButton(
                  icon: const Text("☠", style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                  color: Colors.black,
                  tooltip: "Excluir Herói",
                  onTap: () => _deleteMe(context, char),
                ),
              ),
            if (!widget.isStatic)
              Positioned(
                right: 6, top: 5,
                child: _buildCircularActionButton(
                  icon: const Icon(Icons.close, color: Colors.white, size: 16),
                  color: const Color(0xFF8B0000),
                  tooltip: "Fechar Ficha",
                  onTap: () => Navigator.of(context).pop(),
                ),
              ),
          ],
        ),
      ),
    );

    if (widget.height != null) {
      return SizedBox(
        height: widget.height,
        child: FittedBox(
          fit: BoxFit.contain,
          child: content,
        ),
      );
    }
    return content;
  }

  Widget _buildCircularActionButton({required Widget icon, required Color color, required String tooltip, required VoidCallback onTap}) {
    return Tooltip(
      message: tooltip,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: 28, height: 28,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.3), blurRadius: 4, offset: const Offset(0, 2))],
          ),
          child: Center(child: icon),
        ),
      ),
    );
  }

  Widget _buildStatBadge(String label, String value, IconData icon, Color color) {
    return Column(
      children: [
        Stack(
          alignment: Alignment.center,
          children: [
            Icon(icon, size: 64, color: color.withOpacity(0.2)),
            Icon(icon, size: 60, color: color.withOpacity(0.8)),
            Padding(
              padding: const EdgeInsets.only(bottom: 6), // Shift text up to the wider heart part
              child: Text(value, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
            ),
          ],
        ),
        Text(label, style: GoogleFonts.patrickHand(color: color, fontSize: 13, fontWeight: FontWeight.bold)), // Increased from 10
      ],
    );
  }

  Widget _buildAttributeBox(String label, int value, Color ink) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 4), // Added vertical padding
      decoration: BoxDecoration(
        color: ink.withOpacity(0.02), // Subtle background
        border: Border.all(color: ink.withOpacity(0.6), width: 1.5),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly, // Better distribution
        children: [
          FittedBox(fit: BoxFit.scaleDown, child: Text(label, style: GoogleFonts.patrickHand(color: ink, fontSize: 11, fontWeight: FontWeight.bold))),
          Text(value.toString(), style: GoogleFonts.patrickHand(color: ink, fontSize: 24, fontWeight: FontWeight.bold)),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
            decoration: BoxDecoration(color: ink.withOpacity(0.1), borderRadius: BorderRadius.circular(4)),
            child: Text(value >= 10 ? "+${(value-10)~/2}" : "${(value-10)~/2}", style: GoogleFonts.patrickHand(color: ink, fontSize: 14, fontWeight: FontWeight.bold)), // Increased to 14
          ),
        ],
      ),
    );
  }

  Widget _buildRibbon(Character char, Color ink) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: ink.withOpacity(0.05),
        border: Border.symmetric(horizontal: BorderSide(color: ink, width: 1)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _ribbonText(char.race, ink),
          _ribbonText(char.occupation, ink),
          _ribbonText(char.alignment, ink),
        ],
      ),
    );
  }

  Widget _ribbonText(String text, Color ink) {
    return Text(text.toUpperCase(), style: GoogleFonts.patrickHand(color: ink, fontSize: 16, fontWeight: FontWeight.bold));
  }

  Widget _sectionTitle(String title, Color ink) {
    return Text(title, style: GoogleFonts.patrickHand(color: ink, fontSize: 14, fontWeight: FontWeight.bold, letterSpacing: 1.2));
  }

  Widget _skillRow(String name, String mod, Color ink) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Expanded(child: Text(name, style: GoogleFonts.patrickHand(color: ink.withOpacity(0.7), fontSize: 15))),
          Text(mod, style: GoogleFonts.patrickHand(color: ink, fontWeight: FontWeight.bold, fontSize: 16)),
        ],
      ),
    );
  }

  Widget _itemDoodle(String name, dynamic qty, Color ink) {
    String emoji;
    Color bgColor;
    final lowerName = name.toLowerCase();
    
    if (lowerName.contains('ouro') || lowerName.contains('moeda')) {
      emoji = "💰";
      bgColor = const Color(0xFFFFD700); 
    } else if (lowerName.contains('poção') || lowerName.contains('cura')) {
      emoji = "🧪";
      bgColor = const Color(0xFFE91E63);
    } else if (lowerName.contains('espada') || lowerName.contains('lámina') || lowerName.contains('faca') || lowerName.contains('adaga')) {
      emoji = "⚔️";
      bgColor = Colors.blueGrey;
    } else if (lowerName.contains('cajado') || lowerName.contains('varinha')) {
      emoji = "🪄";
      bgColor = const Color(0xFF00BCD4);
    } else if (lowerName.contains('machado') || lowerName.contains('massa') || lowerName.contains('gandalo')) {
      emoji = "🪓";
      bgColor = const Color(0xFF795548);
    } else if (lowerName.contains('besta') || lowerName.contains('arco')) {
      emoji = "🏹";
      bgColor = const Color(0xFF4CAF50);
    } else if (lowerName.contains('escudo')) {
      emoji = "🛡️";
      bgColor = const Color(0xFF1976D2);
    } else {
      emoji = "🎒";
      bgColor = ink.withOpacity(0.4);
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: bgColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: bgColor.withOpacity(0.2), width: 1),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 2, offset: const Offset(0, 1))],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 16)),
          const SizedBox(width: 8),
          Text("${name.toLowerCase()} x$qty", style: GoogleFonts.patrickHand(color: ink, fontSize: 13, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildBioSection(String? bio, Color ink) {
    // Tratar bio nula, vazia ou apenas com espaços
    final bool hasBio = bio != null && bio.trim().isNotEmpty;
    final String displayBio = hasBio ? bio : "Sem história definida...";

    return Container(
      width: double.infinity,
      height: 65, // Even smaller for front integration
      margin: const EdgeInsets.only(top: 8),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        border: Border.all(color: ink.withOpacity(0.3)),
      ),
      child: Stack(
        children: [
          Column(
            children: List.generate(8, (i) => Expanded(child: Container(decoration: BoxDecoration(border: Border(bottom: BorderSide(color: ink.withOpacity(0.08))))))),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: SingleChildScrollView(
              child: Text(displayBio, style: GoogleFonts.patrickHand(color: ink.withOpacity(0.8), fontSize: 14, height: 1.4)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _scrollEnd(Color color) {
    return Container(
      width: 15, height: 50,
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: color, width: 2),
      ),
    );
  }

  Widget _cornerDeco(int rotation, Color color) {
    return Transform.rotate(
      angle: rotation * math.pi / 2,
      child: Icon(Icons.brush, size: 24, color: color.withOpacity(0.2)),
    );
  }

  void _deleteMe(BuildContext context, Character char) {
    showDialog(context: context, builder: (ctx) => AlertDialog(
      backgroundColor: AppTheme.darkGrey,
      title: const Text('EXCLUIR PERSONAGEM', style: TextStyle(color: Colors.redAccent, fontFamily: 'Cinzel')),
      content: Text('Tem certeza que deseja apagar ${char.name}?', style: const TextStyle(color: Colors.white70)),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('CANCELAR')),
        TextButton(onPressed: () { context.read<CharacterBloc>().add(DeleteCharacterRequested(char.id)); Navigator.pop(ctx); }, child: const Text('EXCLUIR', style: TextStyle(color: Colors.redAccent))),
      ],
    ));
  }
}
