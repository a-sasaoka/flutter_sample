import 'dart:async';
import 'dart:io';

import 'package:checks/checks.dart';
import 'package:flutter/services.dart';
import 'package:flutter_sample/src/features/pdf_export/data/pdf_font_loader.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  ByteData loadFontBytesSync() {
    final bytes = File('assets/fonts/NotoSansJP-Regular.ttf').readAsBytesSync();
    return ByteData.sublistView(bytes);
  }

  group('PdfFontLoader', () {
    test('初回ロード後はメモリキャッシュから返却し、読込関数を1回しか呼ばないこと', () async {
      var loadCount = 0;
      String? requestedKey;
      final loader = PdfFontLoader(
        loadAsset: (key) async {
          loadCount++;
          requestedKey = key;
          return loadFontBytesSync();
        },
      );

      final first = await loader.loadJapaneseFont();
      final second = await loader.loadJapaneseFont();

      check(requestedKey).equals('assets/fonts/NotoSansJP-Regular.ttf');
      check(identical(first, second)).isTrue();
      check(loadCount).equals(1);
    });

    test('並列で呼ばれた場合も重複ロードせず同一 Future を共有すること', () async {
      var loadCount = 0;
      final completer = Completer<ByteData>();
      final loader = PdfFontLoader(
        loadAsset: (_) {
          loadCount++;
          return completer.future;
        },
      );

      final future1 = loader.loadJapaneseFont();
      final future2 = loader.loadJapaneseFont();
      completer.complete(loadFontBytesSync());

      final results = await Future.wait([future1, future2]);
      check(identical(results[0], results[1])).isTrue();
      check(loadCount).equals(1);
    });

    test('読込失敗時は例外を再スローし、次回呼び出しでリトライできること', () async {
      var attempt = 0;
      final loader = PdfFontLoader(
        loadAsset: (_) async {
          attempt++;
          if (attempt == 1) {
            throw StateError('Asset load failed');
          }
          return loadFontBytesSync();
        },
      );

      await check(loader.loadJapaneseFont()).throws<StateError>();

      final font = await loader.loadJapaneseFont();
      check(font).isNotNull();
      check(attempt).equals(2);
    });

    test('同期例外で失敗した場合も _inFlightLoad を残さず次回リトライできること', () async {
      var attempt = 0;
      final loader = PdfFontLoader(
        loadAsset: (_) {
          attempt++;
          if (attempt == 1) {
            throw StateError('Sync asset load failed');
          }
          return Future.value(loadFontBytesSync());
        },
      );

      await check(loader.loadJapaneseFont()).throws<StateError>();

      final font = await loader.loadJapaneseFont();
      check(font).isNotNull();
      check(attempt).equals(2);
    });

    test('デフォルトの rootBundle ローダーとプロバイダーが正常動作すること', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final loader = container.read(pdfFontLoaderProvider);
      final font = await loader.loadJapaneseFont();
      check(font).isNotNull();
    });
  });
}
