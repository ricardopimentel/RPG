import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import '../../core/theme.dart';

class RulesScreen extends StatelessWidget {
  const RulesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.deepBlack,
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: const Text('📖 Regras do Jogo',
          style: TextStyle(fontFamily: 'Cinzel', color: AppTheme.primaryGold, fontSize: 16)),
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.white70),
          onPressed: () => Navigator.of(context).pop(),
        ),
        elevation: 0,
      ),
      body: FutureBuilder<String>(
        future: DefaultAssetBundle.of(context).loadString('assets/docs/game_rules.md'),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: AppTheme.primaryGold));
          }
          if (snapshot.hasError || !snapshot.hasData) {
            return const Center(child: Text('Não foi possível carregar as regras.',
              style: TextStyle(color: Colors.white54)));
          }
          return Markdown(
            data: snapshot.data!,
            styleSheet: MarkdownStyleSheet(
              h1: const TextStyle(fontFamily: 'Cinzel', color: AppTheme.primaryGold, fontSize: 22, fontWeight: FontWeight.bold),
              h2: const TextStyle(fontFamily: 'Cinzel', color: AppTheme.primaryGold, fontSize: 17),
              h3: TextStyle(color: Colors.white.withOpacity(0.9), fontSize: 14, fontWeight: FontWeight.bold),
              p: const TextStyle(color: Colors.white70, fontSize: 14, height: 1.6),
              tableHead: const TextStyle(color: AppTheme.primaryGold, fontWeight: FontWeight.bold, fontSize: 13),
              tableBody: const TextStyle(color: Colors.white70, fontSize: 13),
              tableBorder: TableBorder.all(color: Colors.white12),
              blockquote: const TextStyle(color: Colors.white54, fontStyle: FontStyle.italic),
              blockquoteDecoration: BoxDecoration(
                border: Border(left: BorderSide(color: AppTheme.primaryGold, width: 3)),
                color: AppTheme.primaryGold.withOpacity(0.05),
              ),
              code: const TextStyle(color: Colors.white, backgroundColor: Color(0xFF1A1A1A), fontSize: 12),
              horizontalRuleDecoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: Colors.white12, width: 1)),
              ),
            ),
            padding: const EdgeInsets.all(20),
          );
        },
      ),
    );
  }
}
