import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../macros/domain/entities/macro_plan.dart';
import '../../../macros/presentation/providers/macro_provider.dart';
import 'onboarding_scaffold.dart';

class OnboardingPersonalScreen extends ConsumerStatefulWidget {
  const OnboardingPersonalScreen({super.key});

  @override
  ConsumerState<OnboardingPersonalScreen> createState() => _State();
}

class _State extends ConsumerState<OnboardingPersonalScreen> {
  Gender? _gender;
  final _ageCtrl = TextEditingController(text: '28');
  final _weightCtrl = TextEditingController(text: '70');
  final _heightCtrl = TextEditingController(text: '170');

  bool get _isValid =>
      _gender != null &&
          int.tryParse(_ageCtrl.text) != null &&
          double.tryParse(_weightCtrl.text) != null &&
          double.tryParse(_heightCtrl.text) != null;

  void _next() {
    if (!_isValid) return;
    final form = ref.read(onboardingFormProvider.notifier);
    form.setGender(_gender!);
    form.setAge(int.parse(_ageCtrl.text));
    form.setWeight(double.parse(_weightCtrl.text));
    form.setHeight(double.parse(_heightCtrl.text));
    context.push(AppRoutes.onboardingGoal);
  }

  @override
  Widget build(BuildContext context) {
    return OnboardingScaffold(
      step: 1,
      totalSteps: 3,
      title: 'Tus datos personales',
      subtitle: 'Calculamos tus macros exactos según tu cuerpo',
      onNext: _isValid ? _next : null,
      child: Column(
        children: [
          // Género
          const _SectionLabel('Sexo biológico'),
          const SizedBox(height: 10),
          Row(
            children: [
              _GenderChip(
                label: 'Hombre',
                icon: Icons.male_rounded,
                selected: _gender == Gender.male,
                onTap: () => setState(() => _gender = Gender.male),
              ),
              const SizedBox(width: 12),
              _GenderChip(
                label: 'Mujer',
                icon: Icons.female_rounded,
                selected: _gender == Gender.female,
                onTap: () => setState(() => _gender = Gender.female),
              ),
            ],
          ),
          const SizedBox(height: 24),
          // Campos numéricos
          _NumericField(label: 'Edad', unit: 'años', controller: _ageCtrl, hint: '25'),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(child: _NumericField(label: 'Peso', unit: 'kg', controller: _weightCtrl, hint: '70', decimal: true)),
              const SizedBox(width: 12),
              Expanded(child: _NumericField(label: 'Talla', unit: 'cm', controller: _heightCtrl, hint: '170', decimal: true)),
            ],
          ),
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.centerLeft,
    child: Text(text, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
  );
}

class _GenderChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _GenderChip({required this.label, required this.icon, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            color: selected ? AppColors.primary30 : AppColors.surfaceVariant,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: selected ? AppColors.primary70 : AppColors.border, width: selected ? 1.5 : 1),
          ),
          child: Column(
            children: [
              Icon(icon, color: selected ? AppColors.primary : AppColors.textHint, size: 28),
              const SizedBox(height: 6),
              Text(label, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: selected ? AppColors.primary : AppColors.textSecondary)),
            ],
          ),
        ),
      ),
    );
  }
}

class _NumericField extends StatelessWidget {
  final String label;
  final String unit;
  final String hint;
  final TextEditingController controller;
  final bool decimal;

  const _NumericField({required this.label, required this.unit, required this.controller, required this.hint, this.decimal = false});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          keyboardType: decimal ? const TextInputType.numberWithOptions(decimal: true) : TextInputType.number,
          decoration: InputDecoration(
            hintText: hint,
            suffixText: unit,
            suffixStyle:  TextStyle(color: AppColors.textHint, fontSize: 14),
          ),
        ),
      ],
    );
  }
}