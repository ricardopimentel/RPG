import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../logic/blocs/auth_bloc.dart';
import 'dashboard_screen.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocListener<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is AuthAuthenticated) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => const DashboardScreen()),
            );
          } else if (state is AuthFailure) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message)),
            );
          }
        },
        child: Stack(
          children: [
            // Background Image/Gradient
            Container(
              decoration: const BoxDecoration(
                image: DecorationImage(
                  image: NetworkImage("https://img.freepik.com/premium-photo/fantasy-rpg-table-top-background-with-dice-character-sheets-ancient-scrolls-dark-candlelight_1025753-15784.jpg"),
                  fit: BoxFit.cover,
                  colorFilter: ColorFilter.mode(Colors.black87, BlendMode.darken),
                ),
              ),
            ),
            Center(
              child: Padding(
                padding: const EdgeInsets.all(32.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      "AI RPG",
                      style: GoogleFonts.cinzel(
                        fontSize: 72, 
                        fontWeight: FontWeight.bold, 
                        color: AppTheme.primaryGold,
                        shadows: [
                          const Shadow(color: Colors.black, blurRadius: 10, offset: Offset(2, 2)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      "PLATAFORMA MULTIPLAYER",
                      style: GoogleFonts.cinzel(
                        fontSize: 14, 
                        letterSpacing: 6, 
                        color: AppTheme.parchment.withOpacity(0.8),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 64),
                    BlocBuilder<AuthBloc, AuthState>(
                      builder: (context, state) {
                        if (state is AuthLoading) {
                          return const CircularProgressIndicator(color: Colors.amber);
                        }
                        return Column(
                          children: [
                            Text(
                              "MODO DESENVOLVEDOR",
                              style: TextStyle(
                                color: AppTheme.primaryGold.withOpacity(0.5),
                                fontSize: 10,
                                letterSpacing: 2,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 16),
                            _buildLoginButton(
                              context,
                              label: "ENTRAR COMO JOGADOR 1",
                              icon: Icons.person,
                              token: "mock-token-1",
                              color: AppTheme.primaryGold,
                            ),
                            const SizedBox(height: 16),
                            _buildLoginButton(
                              context,
                              label: "ENTRAR COMO JOGADOR 2",
                              icon: Icons.person_outline,
                              token: "mock-token-2",
                              color: Colors.white70,
                            ),
                          ],
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoginButton(BuildContext context, {
    required String label,
    required IconData icon,
    required String token,
    required Color color,
  }) {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton.icon(
        onPressed: () {
          context.read<AuthBloc>().add(AuthLoginRequested(token));
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          foregroundColor: color,
          side: BorderSide(color: color.withOpacity(0.5), width: 1.5),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          elevation: 0,
        ).copyWith(
          overlayColor: MaterialStateProperty.all(color.withOpacity(0.1)),
        ),
        icon: Icon(icon, size: 20),
        label: Text(
          label,
          style: GoogleFonts.cinzel(fontWeight: FontWeight.bold, fontSize: 13, letterSpacing: 1),
        ),
      ),
    );
  }
}
