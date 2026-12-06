import 'package:flutter/services.dart';
import 'package:flutter_sample/gen/assets.gen.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'pdf_font_loader.g.dart';

/// アセットからバイナリデータを読み込む関数の型定義
typedef AssetByteDataLoader = Future<ByteData> Function(String key);

/// PDF生成用の日本語フォント（Noto Sans JP）を読み込み・メモリキャッシュするローダー
class PdfFontLoader {
  /// コンストラクタ
  new({AssetByteDataLoader? loadAsset, String? fontAssetPath})
    : _loadAsset = loadAsset ?? rootBundle.load,
      fontAssetPath = fontAssetPath ?? Assets.fonts.notoSansJPRegular;

  final AssetByteDataLoader _loadAsset;

  /// 読み込むフォントアセットのパス
  final String fontAssetPath;

  pw.Font? _cachedFont;
  Future<pw.Font>? _inFlightLoad;

  /// 日本語フォントを読み込んで返す（2回目以降はメモリキャッシュを返却）
  Future<pw.Font> loadJapaneseFont() {
    final cached = _cachedFont;
    if (cached != null) {
      return Future<pw.Font>.value(cached);
    }

    final inFlight = _inFlightLoad;
    if (inFlight != null) {
      return inFlight;
    }

    final loadTask = Future<pw.Font>.microtask(_loadAndCacheFont);
    _inFlightLoad = loadTask;
    return loadTask;
  }

  Future<pw.Font> _loadAndCacheFont() async {
    try {
      final fontData = await _loadAsset(fontAssetPath);
      final font = pw.Font.ttf(fontData);
      _cachedFont = font;
      return font;
    } finally {
      _inFlightLoad = null;
    }
  }
}

/// [PdfFontLoader] を提供するプロバイダー（キャッシュ維持のため keepAlive）
@Riverpod(keepAlive: true)
PdfFontLoader pdfFontLoader(Ref ref) => PdfFontLoader();
