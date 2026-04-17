import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../logic/blocs/campaign_bloc.dart';
import '../../logic/blocs/character_bloc.dart';
import '../../logic/blocs/game_config_bloc.dart';
import '../../core/theme.dart';
import '../../data/models.dart';
import '../widgets/character_card.dart';

class CampaignCreationFlow extends StatefulWidget {
  const CampaignCreationFlow({super.key});

  @override
  State<CampaignCreationFlow> createState() => _CampaignCreationFlowState();
}

class _CampaignCreationFlowState extends State<CampaignCreationFlow> {
  final PageController _pageController = PageController();
  final PageController _worldController = PageController(viewportFraction: 0.82); // Added for world carousel
  final PageController _charCarouselController = PageController(viewportFraction: 0.75);

  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _loreController = TextEditingController();

  int _currentStep = 0;
  String _selectedWorld = 'Senhor dos Anéis';
  Character? _selectedCharacter;

  @override
  void initState() {
    super.initState();
    final config = context.read<GameConfigBloc>().state;
    if (config is GameConfigLoaded && config.worlds.isNotEmpty) {
      _selectedWorld = config.worlds[0]['name']!;
      _loreController.text = config.worlds[0]['lore']!;
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    _worldController.dispose();
    _titleController.dispose();
    _loreController.dispose();
    _charCarouselController.dispose();
    super.dispose();
  }

  void _onWorldSelected(Map<String, String> world) {
    setState(() {
      _selectedWorld = world['name']!;
      _loreController.text = world['lore']!;
    });
  }

  void _nextPage() {
    if (_currentStep < 2) {
      if (_currentStep == 0 && _titleController.text.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Dê um nome à sua campanha!")));
        return;
      }
      setState(() => _currentStep++);
      _pageController.nextPage(duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
    } else {
      _finishCreation();
    }
  }

  void _prevPage() {
    if (_currentStep > 0) {
      setState(() => _currentStep--);
      _pageController.previousPage(duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
    }
  }

  void _finishCreation() {
    if (_selectedCharacter == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Selecione um herói para iniciar!")));
      return;
    }

    context.read<CampaignBloc>().add(CreateCampaignRequested(
      _titleController.text,
      _selectedWorld == 'Customizado' ? 'Original System' : _selectedWorld,
      _loreController.text,
      characterId: _selectedCharacter!.id,
    ));
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.woodDark,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            Expanded(
              child: PageView(
                controller: _pageController,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  _buildIdentityStep(),
                  _buildWorldStep(),
                  _buildCharacterStep(),
                ],
              ),
            ),
            _buildFooter(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        children: [
          Text("INICIANDO NOVA JORNADA", style: GoogleFonts.cinzel(color: AppTheme.primaryGold, fontSize: 22, fontWeight: FontWeight.bold, letterSpacing: 2)),
          const SizedBox(height: 12),
          LinearProgressIndicator(
            value: (_currentStep + 1) / 3,
            backgroundColor: AppTheme.woodMedium,
            valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.bloodRed),
            minHeight: 6,
            borderRadius: BorderRadius.circular(4),
          ),
        ],
      ),
    );
  }

  Widget _buildIdentityStep() {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 40),
        child: Column(
          children: [
            Text("QUAL O TÍTULO DESTA CRÔNICA?", style: GoogleFonts.cinzel(color: AppTheme.parchment.withOpacity(0.8), fontSize: 16)),
            const SizedBox(height: 32),
            TextField(
              controller: _titleController,
              textAlign: TextAlign.center,
              style: GoogleFonts.cinzel(fontSize: 28, color: AppTheme.inkPrimary, fontWeight: FontWeight.bold),
              decoration: InputDecoration(
                hintText: "Nome da Campanha",
                hintStyle: TextStyle(color: AppTheme.inkSecondary.withOpacity(0.3)),
                filled: true,
                fillColor: AppTheme.parchment,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
              ),
            ),
            const SizedBox(height: 16),
            const Text("Escolha um nome heróico ou misterioso para sua mesa.", style: TextStyle(color: Colors.white24, fontSize: 12)),
          ],
        ),
      ),
    );
  }


  Widget _buildWorldStep() {
    return BlocBuilder<GameConfigBloc, GameConfigState>(
      builder: (context, state) {
        final worlds = state is GameConfigLoaded ? state.worlds : <Map<String, String>>[];
        return Column(
          children: [
            const SizedBox(height: 12),
            Text("EM QUAL CENÁRIO OCORRE?", style: GoogleFonts.cinzel(color: AppTheme.primaryGold, fontSize: 14, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            // Poster Carousel
            Expanded(
              flex: 4,
              child: Row(
                children: [
                  _carouselNavButton(Icons.chevron_left, () => _worldController.previousPage(duration: const Duration(milliseconds: 300), curve: Curves.easeInOut)),
                  Expanded(
                    child: PageView.builder(
                      controller: _worldController,
                      itemCount: worlds.length,
                      onPageChanged: (index) => _onWorldSelected(worlds[index]),
                      itemBuilder: (context, index) {
                        final world = worlds[index];
                    final isSelected = _selectedWorld == world['name'];
                    
                    return AnimatedScale(
                      scale: isSelected ? 1.0 : 0.85,
                      duration: const Duration(milliseconds: 300),
                      child: Opacity(
                        opacity: isSelected ? 1.0 : 0.5,
                        child: Container(
                          margin: const EdgeInsets.symmetric(vertical: 10),
                          decoration: AppTheme.woodenDecoration.copyWith(
                            border: Border.all(color: isSelected ? AppTheme.primaryGold : AppTheme.woodDark, width: 2.5),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              // Background World Poster Image
                              Image.asset(
                                world['img']!, 
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => Container(
                                  color: Colors.white10,
                                  child: Icon(Icons.public, size: 60, color: Colors.white.withOpacity(0.05)),
                                ),
                              ),
                              // Darkness Overlay
                              Container(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.bottomCenter,
                                    end: Alignment.topCenter,
                                    colors: [Colors.black.withAlpha(230), Colors.transparent],
                                  ),
                                ),
                              ),
                              // Info
                              Positioned(
                                bottom: 20, left: 20, right: 20,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(world['desc']!, style: const TextStyle(color: AppTheme.primaryGold, fontSize: 10, letterSpacing: 2, fontWeight: FontWeight.bold)),
                                    const SizedBox(height: 4),
                                    Text(world['name']!.toUpperCase(), style: GoogleFonts.cinzel(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                                  ],
                                ),
                              ),
                              if (isSelected) 
                                const Positioned(top: 10, right: 10, child: Icon(Icons.check_circle, color: AppTheme.primaryGold)),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              _carouselNavButton(Icons.chevron_right, () => _worldController.nextPage(duration: const Duration(milliseconds: 300), curve: Curves.easeInOut)),
            ],
          ),
        ),
        const SizedBox(height: 12),
        // Lore Editor
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 40),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("LORE & CENÁRIO", style: GoogleFonts.cinzel(color: AppTheme.primaryGold.withOpacity(0.5), fontSize: 11)),
              const SizedBox(height: 6),
              TextField(
                controller: _loreController,
                maxLines: 4,
                style: GoogleFonts.patrickHand(color: AppTheme.inkPrimary, fontSize: 16, height: 1.3),
                decoration: InputDecoration(
                  hintText: "Descreva o cenário da sua campanha...",
                  hintStyle: TextStyle(color: AppTheme.inkSecondary.withOpacity(0.4)),
                  filled: true,
                  fillColor: AppTheme.parchment,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
      ],
    );
  },
);
}

  Widget _carouselNavButton(IconData icon, VoidCallback onPressed) {
    return IconButton(
      icon: Icon(icon, color: AppTheme.primaryGold, size: 36),
      onPressed: onPressed,
    );
  }

  Widget _buildCharacterStep() {
    return BlocBuilder<CharacterBloc, CharacterState>(
      builder: (context, state) {
        if (state is! CharacterLoaded) {
          return const Center(child: CircularProgressIndicator());
        }

        final myChars = state.characters;
        if (myChars.isEmpty) {
          return const Center(child: Text("Crie um personagem primeiro!", style: TextStyle(color: Colors.white)));
        }

        return Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text("ESCOLHA SEU HERÓI", style: GoogleFonts.cinzel(color: AppTheme.primaryGold, fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text("Este será seu avatar nesta campanha", style: GoogleFonts.patrickHand(color: AppTheme.parchment.withOpacity(0.6), fontSize: 14)),
            const SizedBox(height: 12),
            Expanded(
              child: PageView.builder(
                controller: _charCarouselController,
                itemCount: myChars.length,
                onPageChanged: (index) => setState(() => _selectedCharacter = myChars[index]),
                itemBuilder: (context, index) {
                  final char = myChars[index];
                  final isSelected = _selectedCharacter?.id == char.id;
                  
                  // Initialize selected character on first load
                  if (_selectedCharacter == null && index == 0) {
                     Future.microtask(() => setState(() => _selectedCharacter = char));
                  }

                  return AnimatedScale(
                    duration: const Duration(milliseconds: 300),
                    scale: isSelected ? 1.0 : 0.85,
                    child: Opacity(
                      opacity: isSelected ? 1.0 : 0.4,
                       child: CharacterCard(char: char, isStatic: true, height: 420),
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildFooter() {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          if (_currentStep > 0)
            TextButton(
              onPressed: _prevPage,
              child: Text("VOLTAR", style: GoogleFonts.cinzel(color: AppTheme.parchment.withOpacity(0.5), fontWeight: FontWeight.bold)),
            )
          else
            const SizedBox(),
          ElevatedButton(
            onPressed: _nextPage,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryGold,
              foregroundColor: Colors.black,
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
            ),
            child: Text(_currentStep == 2 ? "INICIAR JORNADA" : "PRÓXIMO", 
              style: const TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.2)),
          ),
        ],
      ),
    );
  }
}
