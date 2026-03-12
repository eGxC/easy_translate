import 'package:get_it/get_it.dart';
import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/premium_service.dart';
import '../theme/theme_cubit.dart';

final getIt = GetIt.instance;

@module
abstract class CoreModule {
  @lazySingleton
  ThemeCubit themeCubit(SharedPreferences prefs) => ThemeCubit(prefs);

  @lazySingleton
  PremiumService premiumService() => PremiumService();
}
