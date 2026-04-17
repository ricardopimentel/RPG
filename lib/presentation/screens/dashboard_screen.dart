import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/theme.dart';
import '../../logic/blocs/character_bloc.dart';
import 'lobby_screen.dart';
import 'character_screen.dart';
import 'character_creation_flow.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _currentIndex = 0;
  
  final List<Widget> _screens = [
    const LobbyScreen(),
    const CharacterScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return BlocListener<CharacterBloc, CharacterState>(
      listener: (context, state) {
        if (state is CharacterLoaded && state.characters.isEmpty) {
          // Guided Onboarding: If no characters, open creation flow
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const CharacterCreationFlow()),
          );
        }
      },
      child: Scaffold(
        body: IndexedStack(
          index: _currentIndex,
          children: _screens,
        ),
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: _currentIndex,
          backgroundColor: AppTheme.deepBlack,
          selectedItemColor: AppTheme.primaryGold,
          unselectedItemColor: Colors.white38,
          onTap: (index) => setState(() => _currentIndex = index),
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.fort),
              label: 'CAMPANHAS',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person),
              label: 'PERSONAGENS',
            ),
          ],
        ),
      ),
    );
  }
}

