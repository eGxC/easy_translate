import 'package:get_it/get_it.dart';
import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/datasources/settings_local_datasource.dart';
import '../presentation/cubit/settings_cubit.dart';

final getIt = GetIt.instance;

@module
abstract class SettingsModule {
  @lazySingleton
  SettingsLocalDataSource settingsLocalDataSource(SharedPreferences prefs) =>
      SettingsLocalDataSourceImpl(prefs);

  @lazySingleton
  SettingsCubit settingsCubit(SettingsLocalDataSource dataSource) =>
      SettingsCubit(dataSource);
}
