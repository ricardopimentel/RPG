import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:file_picker/file_picker.dart';
import '../../logic/blocs/game_config_bloc.dart';
import '../../logic/blocs/character_bloc.dart';
import '../../core/theme.dart';
import '../../data/models.dart';
import '../widgets/character_card.dart';

class CharacterCreationFlow extends StatefulWidget {
  const CharacterCreationFlow({super.key});

  @override
  State<CharacterCreationFlow> createState() => _CharacterCreationFlowState();
}

class _CharacterCreationFlowState extends State<CharacterCreationFlow> {
  final PageController _pageController = PageController();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _bioController = TextEditingController();
  
  // Separate controllers for each carousel step to manage navigation buttons
  final PageController _raceController = PageController(viewportFraction: 0.85);
  final PageController _classController = PageController(viewportFraction: 0.85);
  final PageController _alignController = PageController(viewportFraction: 0.85);

  int _currentStep = 0;
  String _selectedGender = 'Masculino';
  String _selectedRace = 'Humano';
  String _selectedClass = 'Guerreiro';
  String _selectedAlignment = 'Neutro';

  // Image upload state
  List<int>? _profileImageBytes;
  String? _profileImageName;
  List<int>? _bodyImageBytes;
  String? _bodyImageName;

  final List<Map<String, String>> _alignments = [
    {'name': 'Leal e Bom', 'id': 'good', 'desc': 'Age como uma pessoa boa deve agir, com honra e compaixão.', 'img': 'assets/images/cards/align_good.png'},
    {'name': 'Neutro', 'id': 'neutral', 'desc': 'Age de acordo com as circunstâncias, sem inclinações extremas.', 'img': 'assets/images/cards/align_neutral.png'},
    {'name': 'Caótico e Mau', 'id': 'evil', 'desc': 'Age com egoísmo e crueldade, sem respeito por regras.', 'img': 'assets/images/cards/align_evil.png'},
  ];

  @override
  void initState() {
    super.initState();
    final config = context.read<GameConfigBloc>().state;
    if (config is GameConfigLoaded) {
      if (config.races.isNotEmpty) _selectedRace = config.races[0]['name']!;
      if (config.classes.isNotEmpty) _selectedClass = config.classes[0]['name']!;
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    _nameController.dispose();
    _bioController.dispose();
    _raceController.dispose();
    _classController.dispose();
    _alignController.dispose();
    super.dispose();
  }

  void _nextPage() {
    if (_currentStep < 5) {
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
    if (_nameController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Dê um nome ao seu herói!")));
      return;
    }
    
    context.read<CharacterBloc>().add(CreateCharacterRequested(
      name: _nameController.text,
      race: _selectedRace,
      occupation: _selectedClass,
      alignment: _selectedAlignment,
      gender: _selectedGender,
      bio: _bioController.text,
      level: 1,
      stats: {"FOR": 12, "DES": 12, "CON": 12, "INT": 12, "SAB": 12, "CAR": 12},
      gold: 50,
      inventory: [{'name': 'Poção de Cura', 'quantity': 1}],
      profileImageBytes: _profileImageBytes,
      profileImageName: _profileImageName,
      bodyImageBytes: _bodyImageBytes,
      bodyImageName: _bodyImageName,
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
              child: BlocBuilder<GameConfigBloc, GameConfigState>(
                builder: (context, configState) {
                  final races = configState is GameConfigLoaded ? configState.races : <Map<String, String>>[];
                  final classes = configState is GameConfigLoaded ? configState.classes : <Map<String, String>>[];
                  
                  return PageView(
                    controller: _pageController,
                    physics: const NeverScrollableScrollPhysics(),
                    children: [
                      _buildNameStep(),
                      _buildCarouselStep("Escolha sua Raça", races, _selectedRace, 'race', _raceController, (val) => setState(() => _selectedRace = val)),
                      _buildCarouselStep("Escolha sua Classe", classes, _selectedClass, 'class', _classController, (val) => setState(() => _selectedClass = val)),
                      _buildCarouselStep("Escolha seu Alinhamento", _alignments, _selectedAlignment, 'align', _alignController, (val) => setState(() => _selectedAlignment = val)),
                      _buildImageUploadStep(),
                      _buildSummaryStep(),
                    ],
                  );
                },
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
          Text("CRIANDO SEU DESTINO", style: GoogleFonts.cinzel(color: AppTheme.primaryGold, fontWeight: FontWeight.bold, fontSize: 24, letterSpacing: 2)),
          const SizedBox(height: 12),
          LinearProgressIndicator(
            value: (_currentStep + 1) / 6,
            backgroundColor: AppTheme.woodMedium,
            valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.bloodRed),
            minHeight: 6,
            borderRadius: BorderRadius.circular(4),
          ),
        ],
      ),
    );
  }

  Widget _buildNameStep() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 20),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text("COMO DEVE SER CHAMADO?", style: GoogleFonts.cinzel(color: AppTheme.primaryGold, fontWeight: FontWeight.bold, fontSize: 20)),
          const SizedBox(height: 24),
          TextField(
            controller: _nameController,
            textAlign: TextAlign.center,
            style: GoogleFonts.cinzel(fontSize: 28, color: AppTheme.inkPrimary, fontWeight: FontWeight.bold),
            decoration: InputDecoration(
              hintText: "Nome do Herói",
              hintStyle: TextStyle(color: AppTheme.inkSecondary.withOpacity(0.3)),
              filled: true,
              fillColor: AppTheme.parchment,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
            ),
          ),
          const SizedBox(height: 32),
          Text("HISTÓRIA DO PERSONAGEM", style: GoogleFonts.cinzel(color: AppTheme.primaryGold.withOpacity(0.8), fontSize: 13, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          TextField(
            controller: _bioController,
            maxLines: 4,
            style: GoogleFonts.patrickHand(color: AppTheme.inkPrimary, fontSize: 16, height: 1.4),
            decoration: InputDecoration(
              hintText: "Resuma quem é seu personagem e seus objetivos...",
              hintStyle: TextStyle(color: AppTheme.inkSecondary.withOpacity(0.4)),
              filled: true,
              fillColor: AppTheme.parchment,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
            ),
          ),
          const SizedBox(height: 48),
          Text("GÊNERO", style: AppTheme.darkFantasyTheme.textTheme.titleMedium?.copyWith(color: Colors.white38)),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _genderOption("Masculino", Icons.male),
              const SizedBox(width: 20),
              _genderOption("Feminino", Icons.female),
            ],
          ),
        ],
      ),
    );
  }

  Widget _genderOption(String gender, IconData icon) {
    final isSelected = _selectedGender == gender;
    return GestureDetector(
      onTap: () => setState(() => _selectedGender = gender),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.primaryGold.withOpacity(0.1) : Colors.transparent,
          border: Border.all(color: isSelected ? AppTheme.primaryGold : Colors.white10),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            Icon(icon, color: isSelected ? AppTheme.primaryGold : AppTheme.parchment.withOpacity(0.4)),
            const SizedBox(width: 8),
            Text(gender, style: GoogleFonts.cinzel(color: isSelected ? AppTheme.primaryGold : AppTheme.parchment.withOpacity(0.4), fontWeight: isSelected ? FontWeight.bold : FontWeight.normal)),
          ],
        ),
      ),
    );
  }

  Widget _buildCarouselStep(String title, List<Map<String, String>> items, String selectedValue, String type, PageController controller, Function(String) onSelect) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final cardHeight = constraints.maxHeight * 0.8;
        
        return Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Text(title, style: GoogleFonts.cinzel(color: AppTheme.primaryGold, fontWeight: FontWeight.bold, fontSize: 20), textAlign: TextAlign.center),
            ),
            const SizedBox(height: 24),
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 800), // Prevent excessive width on PC
                child: Row(
                  children: [
                    _carouselButton(Icons.chevron_left, () => controller.previousPage(duration: const Duration(milliseconds: 300), curve: Curves.easeInOut)),
                    Expanded(
                      child: SizedBox(
                        height: cardHeight.clamp(300.0, 450.0),
                        child: PageView.builder(
                          onPageChanged: (index) => onSelect(items[index]['name']!),
                          itemCount: items.length,
                          controller: controller,
                          itemBuilder: (context, index) {
                            final item = items[index];
                            final isSelected = selectedValue == item['name'];
                            
                            // Dynamic path logic
                            String imgPath;
                            if (type == 'align') {
                              imgPath = item['img']!;
                            } else {
                              final genderSuffix = _selectedGender == 'Masculino' ? 'male' : 'female';
                              imgPath = 'assets/images/cards/${type}_${item['id']}_$genderSuffix.png';
                            }

                            return AnimatedScale(
                              scale: isSelected ? 1.0 : 0.85,
                              duration: const Duration(milliseconds: 300),
                              child: Center(
                                child: Container(
                                  constraints: const BoxConstraints(maxWidth: 320), // Target physical width
                                  margin: const EdgeInsets.symmetric(horizontal: 10),
                                  padding: const EdgeInsets.all(16),
                                  decoration: AppTheme.parchmentDecoration.copyWith(
                                    border: Border.all(color: isSelected ? AppTheme.primaryGold : AppTheme.woodMedium, width: 2.5),
                                  ),
                                  child: Column(
                                    children: [
                                      Expanded(
                                        child: Container(
                                          width: double.infinity,
                                          decoration: BoxDecoration(
                                            borderRadius: BorderRadius.circular(4),
                                            color: Colors.white10,
                                          ),
                                          child: ClipRRect(
                                            borderRadius: BorderRadius.circular(2),
                                            child: Image.asset(
                                              imgPath,
                                              fit: BoxFit.cover,
                                              errorBuilder: (context, error, stackTrace) => Icon(
                                                Icons.person, 
                                                size: 80, 
                                                color: isSelected ? AppTheme.primaryGold : Colors.white24
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 16),
                                      Text(item['name']!.toUpperCase(), 
                                          style: GoogleFonts.cinzel(color: AppTheme.inkPrimary, fontWeight: FontWeight.bold, fontSize: 18)),
                                      const SizedBox(height: 8),
                                      Text(item['desc']!, 
                                          textAlign: TextAlign.center, 
                                          maxLines: 3,
                                          overflow: TextOverflow.ellipsis,
                                          style: GoogleFonts.patrickHand(color: AppTheme.inkSecondary, fontSize: 13, height: 1.2)),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                    _carouselButton(Icons.chevron_right, () => controller.nextPage(duration: const Duration(milliseconds: 300), curve: Curves.easeInOut)),
                  ],
                ),
              ),
            ),
          ],
        );
      }
    );
  }

  Widget _carouselButton(IconData icon, VoidCallback onPressed) {
    return IconButton(
      icon: Icon(icon, color: AppTheme.primaryGold, size: 32),
      onPressed: onPressed,
    );
  }

  Widget _buildSummaryStep() {
    // Create a temporary character object for the preview card
    final tempChar = Character(
      id: "preview",
      name: _nameController.text,
      race: _selectedRace,
      occupation: _selectedClass,
      alignment: _selectedAlignment,
      gender: _selectedGender,
      bio: _bioController.text,
      level: 1,
      isAlive: true,
      attributes: {
        'stats': {"FOR": 12, "DES": 12, "CON": 12, "INT": 12, "SAB": 12, "CAR": 12},
        'combat': {
          'pv_atual': 20,
          'pv_max': 20,
          'ca': 12,
        },
        'gold': 50,
        'inventory': [{'name': 'Poção de Cura', 'quantity': 1}],
      },
      profileImageBytesPreview: _profileImageBytes != null ? Uint8List.fromList(_profileImageBytes!) : null,
      bodyImageBytesPreview: _bodyImageBytes != null ? Uint8List.fromList(_bodyImageBytes!) : null,
    );

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // The magic happens here: using the REUSABLE artistic card with scaling!
            CharacterCard(char: tempChar, isStatic: true, height: 420),
            const SizedBox(height: 16),
            const Text("Clica em CONFIRMAR para iniciar sua jornada", 
              style: TextStyle(color: Colors.white24, fontSize: 12)),
          ],
        ),
      ),
    );
  }

  Widget _summaryRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.black45, fontSize: 12, fontWeight: FontWeight.bold)),
          Text(value, style: const TextStyle(color: Colors.black87, fontWeight: FontWeight.bold, fontSize: 18, fontFamily: 'Cinzel')),
        ],
      ),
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
            child: Text(_currentStep == 5 ? "CONFIRMAR" : "PRÓXIMO"),
          ),
        ],
      ),
    );
  }

  Widget _buildImageUploadStep() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text("IMAGENS DO HERÓI", style: GoogleFonts.cinzel(color: AppTheme.primaryGold, fontWeight: FontWeight.bold, fontSize: 20)),
          const SizedBox(height: 8),
          const Text("Opcional — use imagens personalizadas para a carta e o chat",
              style: TextStyle(color: AppTheme.parchment, fontSize: 12, fontStyle: FontStyle.italic), textAlign: TextAlign.center),
          const SizedBox(height: 32),
          // Profile Image
          _buildImageUploadTile(
            label: "AVATAR DO CHAT",
            description: "Foto de perfil exibida nos balões de conversa",
            icon: Icons.face,
            hasImage: _profileImageBytes != null,
            previewBytes: _profileImageBytes,
            onPick: () async {
              final result = await FilePicker.platform.pickFiles(type: FileType.image, withData: true);
              if (result != null && result.files.single.bytes != null) {
                setState(() {
                  _profileImageBytes = result.files.single.bytes!.toList();
                  _profileImageName = result.files.single.name;
                });
              }
            },
            onClear: () => setState(() {
              _profileImageBytes = null;
              _profileImageName = null;
            }),
          ),
          const SizedBox(height: 24),
          // Body Image
          _buildImageUploadTile(
            label: "CARTA DO PERSONAGEM",
            description: "Imagem de corpo inteiro exibida na carta RPG",
            icon: Icons.person_pin,
            hasImage: _bodyImageBytes != null,
            previewBytes: _bodyImageBytes,
            onPick: () async {
              final result = await FilePicker.platform.pickFiles(type: FileType.image, withData: true);
              if (result != null && result.files.single.bytes != null) {
                setState(() {
                  _bodyImageBytes = result.files.single.bytes!.toList();
                  _bodyImageName = result.files.single.name;
                });
              }
            },
            onClear: () => setState(() {
              _bodyImageBytes = null;
              _bodyImageName = null;
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildImageUploadTile({
    required String label,
    required String description,
    required IconData icon,
    required bool hasImage,
    required List<int>? previewBytes,
    required VoidCallback onPick,
    required VoidCallback onClear,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.parchment.withOpacity(0.1),
        border: Border.all(
          color: hasImage ? AppTheme.primaryGold : AppTheme.woodMedium,
          width: hasImage ? 2 : 1,
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: hasImage ? AppTheme.primaryGold : Colors.white38, size: 20),
              const SizedBox(width: 8),
              Text(label, style: GoogleFonts.cinzel(
                color: hasImage ? AppTheme.primaryGold : AppTheme.parchment.withOpacity(0.6),
                fontWeight: FontWeight.bold, letterSpacing: 1,
                fontSize: 12,
              )),
              const Spacer(),
              if (hasImage)
                GestureDetector(
                  onTap: onClear,
                  child: const Icon(Icons.close, color: Colors.white38, size: 16),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(description, style: const TextStyle(color: Colors.white38, fontSize: 11)),
          const SizedBox(height: 12),
          if (hasImage && previewBytes != null)
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.memory(
                previewBytes is Uint8List ? previewBytes : Uint8List.fromList(previewBytes),
                height: 140,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
            )
          else
            GestureDetector(
              onTap: onPick,
              child: Container(
                height: 80,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.04),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.white12, width: 1),
                ),
                child: const Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.upload_rounded, color: Colors.white24, size: 28),
                    SizedBox(height: 4),
                    Text("Clique para selecionar", style: TextStyle(color: Colors.white24, fontSize: 12)),
                  ],
                ),
              ),
            ),
          if (hasImage) ...
            [
              const SizedBox(height: 8),
              TextButton.icon(
                onPressed: onPick,
                icon: const Icon(Icons.swap_horiz, size: 14),
                label: const Text("Trocar imagem", style: TextStyle(fontSize: 12)),
                style: TextButton.styleFrom(foregroundColor: Colors.white38),
              )
            ],
        ],
      ),
    );
  }
}
