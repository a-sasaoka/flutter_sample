import 'package:flutter_sample/src/app/constants/storage_keys.dart';
import 'package:flutter_sample/src/core/storage/shared_preferences_provider.dart';
import 'package:material_ui/material_ui.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'locale_provider.g.dart';

/// アプリ全体のロケールを管理するプロバイダ
@Riverpod(keepAlive: true)
class LocaleNotifier extends _$LocaleNotifier {
  @override
  Future<Locale?> build() async {
    // SharedPreferences を読み込み、保存されていればその Locale を返す
    final prefs = ref.watch(sharedPreferencesProvider);
    final code = await prefs.getString(SharedPrefKeys.localeCode);

    if (code == null || code.isEmpty) {
      return null; // システムに従う
    }
    return Locale(code);
  }

  /// ロケールを設定（"ja", "en" など）
  Future<void> setLocale(String? languageCode) async {
    final prefs = ref.read(sharedPreferencesProvider);

    if (languageCode == null) {
      // システム設定に戻す
      await prefs.remove(SharedPrefKeys.localeCode);
      state = const AsyncData(null);
      return;
    }

    await prefs.setString(SharedPrefKeys.localeCode, languageCode);
    state = AsyncData(Locale(languageCode));
  }
}
