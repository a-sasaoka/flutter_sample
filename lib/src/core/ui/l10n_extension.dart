import 'package:flutter_sample/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Material UI / Cupertino UI 対応のローカライゼーションデリゲート一覧
///
/// flutter gen-l10n が自動生成する AppLocalizations.localizationsDelegates は
/// 旧 flutter_localizations のデリゲートを含むため、material_ui 配下の
/// ウィジェットと互換性を保つためにこちらを使用します。
const List<LocalizationsDelegate<dynamic>> appLocalizationsDelegates = [
  AppLocalizations.delegate,
  ...GlobalMaterialLocalizations.delegates,
];

/// AppLocalizations へのアクセスを簡略化する拡張
extension AppLocalizationsX on BuildContext {
  /// [AppLocalizations] を取得します。
  ///
  /// 取得できない場合は [FlutterError] をスローします。
  /// 本来 [MaterialApp] の localizationsDelegates が正しく設定されていれば
  /// null になることはありません。
  AppLocalizations get l10n {
    final l10n = AppLocalizations.of(this);
    if (l10n == null) {
      throw FlutterError(
        'AppLocalizations not found in the current context. '
        'Make sure to wrap your widget tree with a Localizations widget.',
      );
    }
    return l10n;
  }
}
