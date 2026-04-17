import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../logic/blocs/auth_bloc.dart';
import '../../core/theme.dart';
import '../../core/constants.dart';
import 'login_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        if (state is AuthAuthenticated) {
          final user = state.user;
          return Scaffold(
            appBar: AppBar(
              title: Text("PERFIL DO JOGADOR", style: GoogleFonts.cinzel(color: AppTheme.primaryGold, fontWeight: FontWeight.bold)),
              centerTitle: true,
              backgroundColor: AppTheme.woodDark,
              elevation: 0,
            ),
            body: Container(
              width: double.infinity,
              height: double.infinity,
              decoration: const BoxDecoration(color: AppTheme.woodDark),
              child: Center(
                child: SingleChildScrollView(
                  child: Container(
                    margin: const EdgeInsets.all(32),
                    padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 60),
                    decoration: AppTheme.parchmentDecoration.copyWith(
                      boxShadow: [
                        BoxShadow(color: Colors.black.withOpacity(0.5), blurRadius: 30, spreadRadius: 5),
                      ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _buildUserAvatar(user.profileImageUrl),
                        const SizedBox(height: 32),
                        Text(user.name.toUpperCase(), 
                          textAlign: TextAlign.center,
                          style: GoogleFonts.cinzel(color: AppTheme.inkPrimary, fontSize: 28, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),
                        Text("AVENTUREIRO LENDÁRIO", 
                          style: GoogleFonts.cinzel(color: AppTheme.inkSecondary.withOpacity(0.6), fontSize: 13, letterSpacing: 2)),
                        const SizedBox(height: 48),
                        _buildInfoRow(Icons.email, "CORREIO", user.email),
                        _buildInfoRow(Icons.fingerprint, "IDENTIDADE", user.id.length > 10 ? "${user.id.substring(0, 10)}..." : user.id),
                        const SizedBox(height: 64),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: () {
                              context.read<AuthBloc>().add(AuthLogoutRequested());
                              Navigator.pushAndRemoveUntil(
                                context,
                                MaterialPageRoute(builder: (context) => const LoginScreen()),
                                (route) => false,
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.bloodRed.withOpacity(0.8),
                              foregroundColor: AppTheme.parchment,
                            ),
                            icon: const Icon(Icons.exit_to_app),
                            label: const Text("ABANDONAR MESA"),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        }
        return const Scaffold(body: Center(child: CircularProgressIndicator()));
      },
    );
  }

  Widget _buildUserAvatar(String? profileImageUrl) {
    if (profileImageUrl == null || profileImageUrl.isEmpty) {
      return const Icon(Icons.account_circle, size: 80, color: AppTheme.inkPrimary);
    }

    final photoUrl = profileImageUrl.startsWith('http')
        ? profileImageUrl
        : '${AppConstants.baseUrl}$profileImageUrl?v=${DateTime.now().millisecondsSinceEpoch}';

    return Container(
      width: 100, height: 100,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppTheme.parchment,
        border: Border.all(color: AppTheme.inkPrimary, width: 2),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 10, offset: const Offset(0, 5)),
        ],
      ),
      child: ClipOval(
        child: Image.network(
          photoUrl,
          fit: BoxFit.cover,
          errorBuilder: (ctx, err, st) => const Icon(Icons.account_circle, size: 80, color: AppTheme.inkPrimary),
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24.0),
      child: Row(
        children: [
          Icon(icon, color: AppTheme.inkSecondary, size: 20),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: GoogleFonts.cinzel(color: AppTheme.inkSecondary.withOpacity(0.5), fontSize: 10, fontWeight: FontWeight.bold)),
              Text(value, style: GoogleFonts.patrickHand(color: AppTheme.inkPrimary, fontSize: 18)),
            ],
          ),
        ],
      ),
    );
  }
}
