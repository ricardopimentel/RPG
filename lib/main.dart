import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'core/api_client.dart';
import 'core/theme.dart';
import 'data/repositories/auth_repository.dart';
import 'data/repositories/campaign_repository.dart';
import 'data/repositories/character_repository.dart';
import 'logic/blocs/auth_bloc.dart';
import 'logic/blocs/campaign_bloc.dart';
import 'logic/blocs/character_bloc.dart';
import 'logic/blocs/game_config_bloc.dart';
import 'data/repositories/game_config_repository.dart';
import 'presentation/screens/login_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final apiClient = ApiClient();
  final authRepository = AuthRepository(apiClient);
  final campaignRepository = CampaignRepository(apiClient);
  final characterRepository = CharacterRepository(apiClient);

  runApp(MyApp(
    authRepository: authRepository,
    campaignRepository: campaignRepository,
    characterRepository: characterRepository,
    gameConfigRepository: GameConfigRepository(),
  ));
}

class MyApp extends StatelessWidget {
  final AuthRepository authRepository;
  final CampaignRepository campaignRepository;
  final CharacterRepository characterRepository;
  final GameConfigRepository gameConfigRepository;

  const MyApp({
    super.key,
    required this.authRepository,
    required this.campaignRepository,
    required this.characterRepository,
    required this.gameConfigRepository,
  });

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider.value(value: authRepository),
        RepositoryProvider.value(value: campaignRepository),
        RepositoryProvider.value(value: characterRepository),
        RepositoryProvider.value(value: gameConfigRepository),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(create: (context) => AuthBloc(authRepository: authRepository)),
          BlocProvider(create: (context) => CampaignBloc(repository: campaignRepository)),
          BlocProvider(create: (context) => CharacterBloc(repository: characterRepository)),
          BlocProvider(create: (context) => GameConfigBloc(repository: gameConfigRepository)..add(LoadGameConfig())),
        ],
        child: MaterialApp(
          title: 'AI RPG Platform',
          theme: AppTheme.darkFantasyTheme,
          home: const LoginScreen(),
          debugShowCheckedModeBanner: false,
        ),
      ),
    );
  }
}
