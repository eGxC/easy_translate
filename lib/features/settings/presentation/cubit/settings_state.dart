part of 'settings_cubit.dart';

class SettingsState extends Equatable {
  final SettingsEntity settings;
  final bool isLoading;

  const SettingsState({
    required this.settings,
    this.isLoading = false,
  });

  SettingsState copyWith({
    SettingsEntity? settings,
    bool? isLoading,
  }) {
    return SettingsState(
      settings: settings ?? this.settings,
      isLoading: isLoading ?? this.isLoading,
    );
  }

  @override
  List<Object?> get props => [settings, isLoading];
}
