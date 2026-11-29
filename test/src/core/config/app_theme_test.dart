import 'package:checks/checks.dart';
import 'package:flutter_sample/src/core/config/app_theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('AppTheme テスト', () {
    test('light() が正常に実行され、ライトモード用の ThemeData を返すこと', () {
      // Act
      final theme = AppTheme.light();

      // Assert
      // 1. ちゃんと ThemeData 型のオブジェクトが生成されているか（内部でクラッシュしていないか）
      check(theme).isA<ThemeData>();

      // 2. 明るさ（Brightness）が正しく Light になっているか
      check(theme.brightness).equals(Brightness.light);

      // 3. Material 3 が有効になっているか（コードの意図通りか）
      check(theme.useMaterial3).equals(true);
    });

    test('dark() が正常に実行され、ダークモード用の ThemeData を返すこと', () {
      // Act
      final theme = AppTheme.dark();

      // Assert
      // 1. 生成の確認
      check(theme).isA<ThemeData>();

      // 2. 明るさ（Brightness）が正しく Dark になっているか
      check(theme.brightness).equals(Brightness.dark);

      // 3. Material 3 が有効になっているか
      check(theme.useMaterial3).equals(true);
    });
  });
}
