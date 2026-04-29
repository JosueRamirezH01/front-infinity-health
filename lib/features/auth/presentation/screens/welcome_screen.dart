import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../../../core/router/app_router.dart';
import '../../../../../../core/theme/app_theme.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Image.asset('assets/img/logo.png', fit: BoxFit.contain),
              const SizedBox(height: 16),
              Text('Tu plan de macros y rutinas\npersonalizadas con IA', style: GoogleFonts.poppins(fontSize: 18, color: Colors.white, height: 1.5),),
              const Spacer(flex: 2),
              // Beneficios rápidos
              _BenefitRow(icon: Icons.calculate_rounded, text: 'Calculadora de macros con IA'),
              const SizedBox(height: 12),
              _BenefitRow(icon: Icons.play_circle_rounded, text: 'Rutinas en video personalizadas'),
              const SizedBox(height: 12),
              _BenefitRow(icon: Icons.trending_up_rounded, text: 'Seguimiento de progreso diario'),
              const Spacer(flex: 2),
              // Botones
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => context.push(AppRoutes.register),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: AppColors.primary,
                    minimumSize: const Size(double.infinity, 54),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    elevation: 0,
                  ),
                  child: Text('Comenzar gratis', style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w700)),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: TextButton(
                  onPressed: () => context.push(AppRoutes.login),
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.white,
                    minimumSize: const Size(double.infinity, 54),
                  ),
                  child: Text('Ya tengo cuenta', style: GoogleFonts.poppins(fontSize: 16)),
                ),
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }
}

class _BenefitRow extends StatelessWidget {
  final IconData icon;
  final String text;
  const _BenefitRow({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 36, height: 36,
          decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(10)),
          child: Icon(icon, color: Colors.white, size: 20),
        ),
        const SizedBox(width: 12),
        Text(text, style: const TextStyle(fontSize: 15, color: Colors.white)),
      ],
    );
  }
}