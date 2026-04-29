// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'macro_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$onboardingFormHash() => r'5c835e25f8801ae6396531a1a20b47f514489555';

/// See also [OnboardingForm].
@ProviderFor(OnboardingForm)
final onboardingFormProvider =
    NotifierProvider<OnboardingForm, OnboardingFormState>.internal(
  OnboardingForm.new,
  name: r'onboardingFormProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$onboardingFormHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef _$OnboardingForm = Notifier<OnboardingFormState>;
String _$macroPlanNotifierHash() => r'fdccc75ae2f09ceedabf912a6d628a88d6a0b2ea';

/// See also [MacroPlanNotifier].
@ProviderFor(MacroPlanNotifier)
final macroPlanNotifierProvider =
    AutoDisposeAsyncNotifierProvider<MacroPlanNotifier, MacroPlan?>.internal(
  MacroPlanNotifier.new,
  name: r'macroPlanNotifierProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$macroPlanNotifierHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef _$MacroPlanNotifier = AutoDisposeAsyncNotifier<MacroPlan?>;
String _$dailyMacrosNotifierHash() =>
    r'6168fc279622263bd49209de209b6ab1b8c5242d';

/// See also [DailyMacrosNotifier].
@ProviderFor(DailyMacrosNotifier)
final dailyMacrosNotifierProvider =
    AutoDisposeNotifierProvider<DailyMacrosNotifier, DailyMacros>.internal(
  DailyMacrosNotifier.new,
  name: r'dailyMacrosNotifierProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$dailyMacrosNotifierHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef _$DailyMacrosNotifier = AutoDisposeNotifier<DailyMacros>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member
