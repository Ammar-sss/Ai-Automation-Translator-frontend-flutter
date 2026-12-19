part of 'theme_cubit.dart';

@immutable
sealed class ThemeState {
  const new({required this.themeMode});
  final ThemeMode themeMode;
}

final class ThemeLoaded extends ThemeState {
  const new({required super.themeMode});
}
