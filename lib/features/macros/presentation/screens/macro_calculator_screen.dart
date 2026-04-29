import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_theme.dart';

class MacroCalculatorScreen extends StatelessWidget {
  const MacroCalculatorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Recalcular macros', style: GoogleFonts.montserrat(fontSize: 18, fontWeight: FontWeight.w600),)),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.repeat_on, size: 56, color: AppColors.primary),
              const SizedBox(height: 20),
              Text('Actualiza tu plan', style: GoogleFonts.poppins(fontSize: 22, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
              const SizedBox(height: 10),
              Text('Si tu peso, objetivo o actividad cambiaron, recalcula tus macros', textAlign: TextAlign.center, style: GoogleFonts.poppins(fontSize: 15, color: AppColors.textSecondary, height: 1.5)),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: () => context.push(AppRoutes.onboardingPersonal),
                child: Text('Iniciar recalculación', style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w600),),
              ),
            ],
          ),
        ),
      ),
    );
  }
}