// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Japanese (`ja`).
class AppLocalizationsJa extends AppLocalizations {
  AppLocalizationsJa([String locale = 'ja']) : super(locale);

  @override
  String get appTitle => 'フラッターサンプル';

  @override
  String get hello => 'こんにちは';

  @override
  String get ok => 'OK';

  @override
  String get cancel => 'キャンセル';

  @override
  String get loading => '読み込み中';

  @override
  String get send => '送信';

  @override
  String get close => '閉じる';

  @override
  String get delete => '削除';

  @override
  String get retry => '再試行';

  @override
  String get login => 'ログイン';

  @override
  String get logout => 'ログアウト';

  @override
  String get loginTitle => 'ログイン';

  @override
  String get loginEmailLabel => 'メールアドレス';

  @override
  String get loginPasswordLabel => 'パスワード';

  @override
  String get loginButton => 'ログイン';

  @override
  String get loginSuccess => 'ログイン成功！';

  @override
  String get semanticsEmailInput => 'メールアドレス入力欄';

  @override
  String get semanticsPasswordInput => 'パスワード入力欄';

  @override
  String get semanticsLoginButton => 'ログイン実行ボタン';

  @override
  String get signUpTitle => '新規登録';

  @override
  String get signUp => '登録';

  @override
  String get googleSignUp => 'Googleでログイン';

  @override
  String get emailVerificationTitle => 'メール確認';

  @override
  String get emailVerificationDescription => '登録したメールアドレスに確認メールを送信しました。';

  @override
  String get checkVerificationStatus => '認証を完了したか確認する';

  @override
  String get resendVerificationMail => '確認メールを再送する';

  @override
  String get resendVerificationMailSuccess => '確認メールを再送信しました';

  @override
  String get emailVerificationWaiting => 'メールを確認後、この画面に戻ると自動的に次の画面へ進みます。';

  @override
  String get resetPassword => 'パスワード再設定';

  @override
  String get resetPasswordMailSent => '再設定メールを送信しました';

  @override
  String get errorNetwork => 'インターネット接続を確認してください。';

  @override
  String get errorTimeout => '通信に時間がかかっています。電波の良い場所で再度お試しください。';

  @override
  String get errorUnknown => 'エラーが発生しました。アプリの再起動や、時間をおいての実行をお試しください。';

  @override
  String get errorOccurred => 'エラーが発生しました。';

  @override
  String get errorServer => 'サーバーで一時的な問題が発生しました。時間をおいて再度お試しください。';

  @override
  String get errorUnauthenticated => 'ログインが必要です。再度ログインしてください。';

  @override
  String get errorUnauthorized => 'この操作を行う権限がありません。';

  @override
  String get errorDataParse => 'データの解析に失敗しました。最新版への更新をお試しください。';

  @override
  String get errorDatabase => 'ローカルデータの保存または読み込みに失敗しました。';

  @override
  String get errorBadRequest => 'リクエストが正しくありません。';

  @override
  String get errorDialogTitle => 'エラーが発生しました';

  @override
  String get errorLoginFailed => 'ログインに失敗しました。';

  @override
  String get errorInvalidEmail => 'メールアドレスの形式が正しくありません。';

  @override
  String get errorUserDisabled => 'このアカウントは無効化されています。';

  @override
  String get errorEmailAlreadyInUse => 'このメールアドレスは既に登録されています。';

  @override
  String get errorWeakPassword => 'パスワードが弱すぎます。もう少し複雑にしてください。';

  @override
  String get errorRequiresRecentLogin =>
      '操作を続けるには再認証が必要です。再度認証を行ってからもう一度お試しください。';

  @override
  String get errorUserMismatch =>
      '現在ログイン中のアカウントと異なるアカウントが選択されました。ログイン中のアカウントで再度お試しください。';

  @override
  String get errorWrongPassword => 'パスワードが正しくありません。';

  @override
  String get errorReauthInvalidCredential =>
      '再認証の資格情報を確認できませんでした。再度認証をお試しください。';

  @override
  String get errorTooManyRequests => '試行回数が上限に達しました。しばらく時間をおいてから再度お試しください。';

  @override
  String get errorReauthCancelled => '再認証がキャンセルされました。';

  @override
  String get errorMissingEmail => '現在のアカウントにメールアドレスが設定されていません。別の認証方法をお試しください。';

  @override
  String get homeTitle => 'ホーム';

  @override
  String get homeDescription => '👋 ここはホーム画面です。下のボタンから各画面へ移動してみましょう。';

  @override
  String get homeCurrentEnv => '現在の環境';

  @override
  String get homeToSettings => '設定画面へ';

  @override
  String get homeToUserList => 'ユーザー一覧画面へ（APIで情報取得）';

  @override
  String get homeToResetPassword => 'パスワードリセット画面へ';

  @override
  String get homeToChat => 'AIチャット画面へ';

  @override
  String get homeToMemos => 'メモ一覧画面へ';

  @override
  String get homeToNotFound => '存在しないパスに遷移（NotFoundの動作確認）';

  @override
  String get homeGetAppInfo => 'アプリ情報取得';

  @override
  String get homeAppName => 'アプリ名';

  @override
  String get homeBundleId => 'バンドルID';

  @override
  String get homeCrashTest => 'クラッシュテスト';

  @override
  String get homeAnalyticsTest => 'アナリティクステスト';

  @override
  String get homeToGraph => 'グラフ作成画面へ';

  @override
  String get chatTitle => 'Gemini アシスタント';

  @override
  String get chatHint => 'メッセージを入力...';

  @override
  String get thinking => 'AIが考え中...';

  @override
  String get chatEmptyMessage => 'AIからの返答が空でした。';

  @override
  String get chatError => 'エラーが発生しました';

  @override
  String get chatAttachImage => '写真を添付';

  @override
  String get chatCamera => '写真を撮る';

  @override
  String get chatGallery => 'アルバムから選ぶ';

  @override
  String get chatRemoveImage => '写真を削除';

  @override
  String get chatDefaultPromptWithImage => 'この画像について詳しく説明してください';

  @override
  String chatActionMemoCreated(String title) {
    return 'メモ「$title」を作成しました';
  }

  @override
  String get chatActionMemoCreateFailed => 'メモの作成に失敗しました';

  @override
  String chatActionMemosListed(int count) {
    return 'メモ一覧を取得しました（$count件）';
  }

  @override
  String get chatActionMemosListFailed => 'メモ一覧の取得に失敗しました';

  @override
  String chatActionThemeChanged(String theme) {
    return 'テーマを$themeに変更しました';
  }

  @override
  String get chatActionThemeChangeFailed => 'テーマの変更に失敗しました';

  @override
  String chatActionUnknown(String action) {
    return '未対応の操作です: $action';
  }

  @override
  String chatActionSearchWebExecuted(String query) {
    return '「$query」を検索しました';
  }

  @override
  String get chatActionSearchWebFailed => 'Web検索に失敗しました';

  @override
  String get settingsTitle => '設定';

  @override
  String get settingsThemeSection => '🎨 テーマ設定';

  @override
  String get settingsThemeSystem => 'システム';

  @override
  String get settingsThemeLight => 'ライト';

  @override
  String get settingsThemeDark => 'ダーク';

  @override
  String get settingsThemeToggle => 'ダークモードに切り替える（簡易）';

  @override
  String get settingsColorSection => '🎨 テーマカラー設定';

  @override
  String get settingsColorIndigo => 'インディゴ';

  @override
  String get settingsColorTeal => 'ティール';

  @override
  String get settingsColorOrange => 'オレンジ';

  @override
  String get settingsColorPink => 'ピンク';

  @override
  String get settingsTextScaleSection => '🔤 文字サイズ設定';

  @override
  String get settingsTextScaleSmall => '小';

  @override
  String get settingsTextScaleNormal => '標準';

  @override
  String get settingsTextScaleLarge => '大';

  @override
  String get settingsTextScalePreview => '文字サイズのプレビュー表示です';

  @override
  String get settingsLocaleSection => '🌐 ロケール設定';

  @override
  String get settingsLocaleSystem => 'システム';

  @override
  String get settingsLocaleJa => '日本語（ja）';

  @override
  String get settingsLocaleEn => '英語（en）';

  @override
  String get settingsPreview => 'プレビュー';

  @override
  String get memoTitle => 'オフラインメモ帳';

  @override
  String get memoEmpty => 'まだメモがありません！';

  @override
  String get memoInputTitleHint => 'タイトル';

  @override
  String get memoInputContentHint => '内容';

  @override
  String get memoAdd => 'メモを追加';

  @override
  String get memoSave => '保存';

  @override
  String get memoSyncing => '同期中...';

  @override
  String get memoSynced => '同期済み';

  @override
  String get memoUnsynced => '未同期';

  @override
  String get memoDeleteConfirm => 'このメモを削除しますか？';

  @override
  String get memoSearchHint => 'メモを検索...';

  @override
  String get memoSortCreatedAtDesc => '作成日時：新しい順';

  @override
  String get memoSortCreatedAtAsc => '作成日時：古い順';

  @override
  String get memoSortUpdatedAtDesc => '更新日時：新しい順';

  @override
  String get memoSortUpdatedAtAsc => '更新日時：古い順';

  @override
  String get memoSortTitleAsc => 'タイトル：昇順';

  @override
  String get memoSortTitleDesc => 'タイトル：降順';

  @override
  String get memoSortCustom => 'カスタム順（手動）';

  @override
  String get memoDeleted => 'メモを削除しました';

  @override
  String get memoUndo => '元に戻す';

  @override
  String get memoCategoryAll => 'すべて';

  @override
  String get memoCategoryWork => '仕事';

  @override
  String get memoCategoryPersonal => '個人';

  @override
  String get memoCategoryIdea => 'アイデア';

  @override
  String get memoCategorySelect => 'カテゴリ';

  @override
  String get memoFilterUnsyncedOnly => '未同期のみ';

  @override
  String get memoSearchEmpty => '検索条件に一致するメモがありません';

  @override
  String get memoClearFilter => '検索条件をクリア';

  @override
  String get widgetMemoEmptyTitle => 'メモがありません';

  @override
  String get widgetMemoEmptyContent => '＋ボタンから最初のメモを作成しましょう！';

  @override
  String get chartLine => '折れ線グラフ';

  @override
  String get chartBar => '棒グラフ';

  @override
  String get chartPie => '円グラフ';

  @override
  String chartDisplayTitle(String chartName) {
    return '$chartNameの表示';
  }

  @override
  String get chartInputTitle => 'グラフデータ入力';

  @override
  String get chartItemLabel => '項目名';

  @override
  String get chartItemValue => '値';

  @override
  String get chartViewGraph => 'グラフを表示';

  @override
  String get chartNoData => 'データがありません。まず項目を追加してください。';

  @override
  String get chartAddItem => '項目を追加';

  @override
  String get chartDataList => 'データ一覧';

  @override
  String get chartClearAll => 'すべて削除';

  @override
  String get chartClearConfirm => '全てのデータを削除しますか？';

  @override
  String get chartViewSales => '売上推移グラフを表示';

  @override
  String get salesChartTitle => '売上推移チャート';

  @override
  String get salesChartPeriod7Days => '7日間';

  @override
  String get salesChartPeriod14Days => '14日間';

  @override
  String get salesChartTotalSales => '合計売上';

  @override
  String get salesChartDailyAverage => '日別平均';

  @override
  String get userListTitle => 'ユーザー一覧';

  @override
  String userListLastFetched(String dateTime) {
    return '最終取得: $dateTime';
  }

  @override
  String get userListEmpty => 'ユーザーが見つかりませんでした。';

  @override
  String get userSearchHint => '名前やメールアドレスで検索...';

  @override
  String get userSearchEmpty => '検索条件に一致するユーザーがいません';

  @override
  String get userClearFilter => '検索条件をクリア';

  @override
  String get userListFetchError => 'ユーザー一覧の取得に失敗しました。下へスクロールして更新してください。';

  @override
  String get userListLoadingMore => 'さらに読み込み中...';

  @override
  String get userListNextPageError => '追加の読み込みに失敗しました';

  @override
  String get userListAllLoaded => 'すべてのデータを表示しました';

  @override
  String get notFoundTitle => 'ページが見つかりません';

  @override
  String get notFoundMessage => 'ページが見つかりませんでした。';

  @override
  String get notFoundBackToHome => 'ホームへ戻る';

  @override
  String get versionUpTitle => '最新版への更新';

  @override
  String get versionUpMessageOptional => '新しいバージョンが利用可能です。アップデートしますか？';

  @override
  String get versionUpMessageMandatory => 'アプリを利用するには最新版へのアップデートが必要です。';

  @override
  String get versionUpCancel => 'あとで';

  @override
  String get versionUpUpdate => 'アップデート';

  @override
  String get developerLogTitle => '開発者用ログ';

  @override
  String get navHome => 'ホーム';

  @override
  String get navChat => 'チャット';

  @override
  String get navMemos => 'メモ';

  @override
  String get navChart => 'グラフ';

  @override
  String get navUsers => 'ユーザー';

  @override
  String get onboardingSkip => 'スキップ';

  @override
  String get onboardingNext => '次へ';

  @override
  String get onboardingStart => 'はじめる';

  @override
  String get onboardingPage1Title => 'シンプルなメモ機能';

  @override
  String get onboardingPage1Desc => '思いついたアイデアやタスクを、いつでもどこでもすばやくメモに残すことができます。';

  @override
  String get onboardingPage2Title => 'どこでもつながる同期機能';

  @override
  String get onboardingPage2Desc =>
      'インターネットがないオフライン環境でもメモを書くことができ、接続時に自動でクラウドへ同期されます。';

  @override
  String get onboardingPage3Title => 'AIチャットアシスタント';

  @override
  String get onboardingPage3Desc =>
      'メモのまとめを作ったり、アイデアのブレインストーミングをAIアシスタントがサポートします。';

  @override
  String get devStorageTitle => 'ストレージ確認・編集';

  @override
  String get devStoragePrefsTab => 'SharedPreferences';

  @override
  String get devStorageSecureTab => 'SecureStorage';

  @override
  String get devStorageEditDialogTitle => 'キーの編集';

  @override
  String get devStorageAddDialogTitle => 'キーの追加';

  @override
  String get devStorageConfirmClear => 'すべてのデータを削除しますか？';

  @override
  String get devStorageKey => 'キー';

  @override
  String get devStorageValue => '値';

  @override
  String get devStorageType => 'データ型';

  @override
  String get devStorageClearAll => '一括削除';

  @override
  String devStorageError(String message) {
    return 'エラー: $message';
  }

  @override
  String get devStorageNoPrefsData => 'SharedPreferencesのデータが見つかりません。';

  @override
  String get devStorageNoSecureData => 'SecureStorageのデータが見つかりません。';

  @override
  String get profileTitle => '会員情報登録・変更';

  @override
  String get profileSaveSuccess => '会員情報を保存しました';

  @override
  String get profileNameLabel => '氏名（必須）';

  @override
  String get profileNameHint => '山田 太郎';

  @override
  String get profileNameRequired => '氏名は必須入力です';

  @override
  String get profileNameEmpty => '氏名に空白のみを入力することはできません';

  @override
  String get profileNameMaxLength => '氏名は最大128文字までです';

  @override
  String get profileEmailLabel => 'メールアドレス（必須）';

  @override
  String get profileEmailRequired => 'メールアドレスは必須入力です';

  @override
  String get profileEmailInvalid => '有効なメールアドレス形式で入力してください';

  @override
  String get profileEmailMaxLength => 'メールアドレスは最大256文字までです';

  @override
  String get profileDisplayNameLabel => '表示名';

  @override
  String get profileDisplayNameHint => 'タロウ';

  @override
  String get profileDisplayNameMaxLength => '表示名は最大128文字までです';

  @override
  String get profilePhoneLabel => '電話番号（ハイフンなし）';

  @override
  String get profilePhoneInvalid => '半角数字のみで入力してください';

  @override
  String get profilePhoneMobileLength => '携帯電話・IP電話は11桁で入力してください';

  @override
  String get profilePhoneLandlineLength => '固定電話等は10桁で入力してください';

  @override
  String get profileSaveButton => '保存する';

  @override
  String profileCurrentValue(String value) {
    return '現在の設定: $value';
  }

  @override
  String get profileValueNotSet => '未設定';

  @override
  String get profileAvatarSelectTitle => 'アイコン写真の変更';

  @override
  String get profileAvatarCamera => 'カメラで撮影';

  @override
  String get profileAvatarGallery => 'アルバムから選択';

  @override
  String get profileAvatarDelete => '現在の写真を削除';

  @override
  String get profileAvatarPermissionDeniedTitle => 'アクセス許可が必要です';

  @override
  String get profileAvatarPermissionDeniedMessage =>
      '写真の選択または撮影を行うには、端末の設定からアクセスを許可してください。';

  @override
  String get profileAvatarOpenSettings => '設定を開く';

  @override
  String get profileAvatarCropperTitle => '写真の切り抜き';

  @override
  String get appLockSetupTitle => 'パスコードの設定';

  @override
  String get appLockSetupEnterFirst => '新しい4桁のパスコードを入力してください';

  @override
  String get appLockSetupEnterConfirm => '確認のため、もう一度入力してください';

  @override
  String get appLockSetupMismatch => 'パスコードが一致しません。最初からやり直してください';

  @override
  String get appLockBiometricPromptTitle => '生体認証の有効化';

  @override
  String get appLockBiometricPromptMessage =>
      '次回から生体認証（Face ID / Touch ID / 指紋）でロック解除できるようにしますか？';

  @override
  String get appLockBiometricAuthReason => 'アプリのロックを解除するために生体認証を使用します';

  @override
  String get appLockEnableBiometricButton => '有効にする';

  @override
  String get appLockSkipButton => 'スキップ';

  @override
  String get appLockEnterPasscodeTitle => 'パスコードを入力';

  @override
  String get appLockPasscodeIncorrect => 'パスコードが正しくありません';

  @override
  String appLockLockedOut(int seconds) {
    return 'ロックアウトされています。あと$seconds秒待ってください';
  }

  @override
  String get mapTitle => '地図 (Google Maps)';

  @override
  String get mapFetchLocation => '現在地へ移動';

  @override
  String get mapPermissionDenied => '位置情報の使用許可が必要です。';

  @override
  String get mapPermissionDeniedForever => '位置情報権限が拒否されています。端末設定から許可してください。';

  @override
  String get mapServiceDisabled => '端末の位置情報サービス (GPS) が無効です。';

  @override
  String get mapOpenSettings => '設定を開く';

  @override
  String get mapFetchError => '位置情報の取得に失敗しました';

  @override
  String get mapSearchHint => '住所やランドマークを検索';

  @override
  String mapSearchEmpty(String query) {
    return '「$query」に該当する場所が見つかりませんでした。';
  }

  @override
  String get mapSearchError => '検索に失敗しました';

  @override
  String get mapSearchClear => '検索をクリア';

  @override
  String get mapSearchSelectCandidateTitle => '検索結果を選択';

  @override
  String get mapSpotDetailTitle => 'スポット詳細';

  @override
  String get mapSpotCategoryCafe => 'カフェ';

  @override
  String get mapSpotCategoryPark => '公園';

  @override
  String get mapSpotCategoryRestaurant => 'レストラン';

  @override
  String get mapSpotCategorySightseeing => '観光地';

  @override
  String get mapSpotCategoryShopping => 'ショッピング';

  @override
  String get mapSpotCategoryOther => 'その他';

  @override
  String mapSpotRating(String rating) {
    return '評価: $rating';
  }

  @override
  String get mapSpotStartRoute => 'ルート案内';

  @override
  String get mapRouteNavigationTitle => 'ルート案内';

  @override
  String get mapRouteDistance => '距離';

  @override
  String get mapRouteDuration => '所要時間';

  @override
  String mapRouteMinutes(int minutes) {
    return '$minutes分';
  }

  @override
  String mapRouteKm(String km) {
    return '$km km';
  }

  @override
  String get mapRouteClose => '案内を終了';

  @override
  String get mapRouteExpand => '詳細を展開';

  @override
  String get mapRouteCollapse => '折りたたむ';

  @override
  String get mapRouteCalculating => 'ルートを検索中...';

  @override
  String get mapRouteError => 'ルートの検索に失敗しました';

  @override
  String get mapTravelModeDriving => '車';

  @override
  String get mapTravelModeWalking => '徒歩';

  @override
  String get mapTravelModeBicycling => '自転車';

  @override
  String get mapTravelModeTransit => '公共交通';

  @override
  String get mapRouteWalkingWarning =>
      '徒歩ルートには歩道がない区間が含まれる場合があります。周囲の交通にご注意ください。';

  @override
  String get mapRouteBicyclingWarning =>
      '自転車ルートには専用道がない区間が含まれる場合があります。交通ルールに従って走行してください。';

  @override
  String get mapTransitGuideTitle => '公共交通機関のルート案内';

  @override
  String get mapTransitGuideApiNotice =>
      'Google Maps APIの仕様により、日本国内の公共交通機関（電車・バス等）のルート検索・描画には対応していません。';

  @override
  String get mapTransitGuidePrompt => '公式Googleマップで最新の乗換案内（運行情報・時刻表・運賃）を開きますか？';

  @override
  String get mapTransitGuideOpenMaps => 'Googleマップで開く';

  @override
  String get mapTransitGuideCancel => 'キャンセル';

  @override
  String get mapTransitGuideError => 'Googleマップを開けませんでした';

  @override
  String get devLottieTitle => 'Lottie アニメーションデモ';

  @override
  String get devLottieControlPlay => '再生';

  @override
  String get devLottieControlPause => '一時停止';

  @override
  String get devLottieControlStop => '停止';

  @override
  String get devLottieControlReverse => '逆再生';

  @override
  String devLottieProgress(int progress) {
    return '進捗（シークバー）: $progress%';
  }

  @override
  String get devLottieLoop => 'ループ再生';

  @override
  String get devLottieAssetSelect => '表示アセットの切り替え';

  @override
  String get devLottieAssetOnboardingMemo => 'オンボーディング1 (Memo)';

  @override
  String get devLottieAssetOnboardingSync => 'オンボーディング2 (Sync)';

  @override
  String get devLottieAssetOnboardingChat => 'オンボーディング3 (Chat)';

  @override
  String get devLottieAssetEmptyBox => '空データ表示 (Empty Box)';

  @override
  String get devLottieAssetNotFound => '404 エラー (Not Found)';

  @override
  String get devLottieAssetSuccessCheck => '成功チェック (Success)';

  @override
  String get devLottieCompleted => 'アニメーションが完了しました！';

  @override
  String get devLottieNetworkSection => 'ネットワーク読み込みの例';

  @override
  String get notificationChannelHighImportanceName => '高優先度通知';

  @override
  String get notificationChannelHighImportanceDescription =>
      '重要なメッセージやリマインダーを即時通知します。';

  @override
  String get notificationDefaultTitle => 'お知らせ';

  @override
  String get devNotificationTitle => 'Push通知・ディープリンク検証';

  @override
  String get devNotificationTokenLabel => 'FCM トークン';

  @override
  String get devNotificationTokenCopy => 'トークンをコピー';

  @override
  String get devNotificationTokenCopied => 'FCM トークンをクリップボードにコピーしました';

  @override
  String devNotificationPermissionLabel(String status) {
    return '通知許可ステータス: $status';
  }

  @override
  String get devNotificationRequestPermission => '通知権限をリクエスト';

  @override
  String get devNotificationTestSection => 'テスト通知の発火（ディープリンク検証）';

  @override
  String get devNotificationTestChatTitle => 'AIチャット通知テスト';

  @override
  String get devNotificationTestChatBody =>
      'AIアシスタントから新着メッセージがあります。タップしてチャットを開きます。';

  @override
  String get devNotificationTestMemoTitle => 'メモ詳細通知テスト';

  @override
  String get devNotificationTestMemoBody => '最新のメモが更新されました。タップして詳細を確認します。';

  @override
  String get devNotificationTestProfileTitle => 'プロフィール通知テスト';

  @override
  String get devNotificationTestProfileBody => '会員情報が更新されました。タップして確認します。';

  @override
  String get devNotificationSendTest => 'テスト通知を送信';

  @override
  String get devNotificationLatestPayloadLabel => '最後に検知した通知ペイロード';

  @override
  String get devNotificationTokenNotObtained => 'トークン未取得（実機またはシミュレータ環境）';

  @override
  String get devNotificationStatusAuthorized => '許可 (Authorized)';

  @override
  String get devNotificationStatusDenied => '拒否 (Denied)';

  @override
  String get devNotificationStatusNotDetermined => '未設定 (Not Determined)';

  @override
  String get devNotificationStatusProvisional => '仮許可 (Provisional)';

  @override
  String get notificationBannerTitle => '通知をオンにして最新情報を受け取ろう';

  @override
  String get notificationBannerBody => 'メッセージの返信や重要なお知らせをリアルタイムでお届けします。';

  @override
  String get notificationBannerEnableButton => '通知をオンにする';

  @override
  String get notificationBannerSettingsButton => '設定を開く';

  @override
  String get notificationBannerDismiss => '閉じる';

  @override
  String get devImageCacheTitle => '画像キャッシュデモ';

  @override
  String get devImageCacheDescription =>
      'cached_network_image を使用した画像の高速読み込み、シマープレースホルダー、エラーフォールバック、およびキャッシュクリアの動作確認ができます。';

  @override
  String get devImageCacheSectionShapes => '形状・表示バリエーション';

  @override
  String get devImageCacheStandard => '標準（四角形）';

  @override
  String get devImageCacheRounded => '角丸（Rounded）';

  @override
  String get devImageCacheCircle => '円形アバター（Circle）';

  @override
  String get devImageCacheSectionErrors => 'エラー・未設定時のフォールバック';

  @override
  String get devImageCacheErrorUrl => '存在しないURL（404エラー）';

  @override
  String get devImageCacheEmptyUrl => '未設定（null / 空文字）';

  @override
  String get devImageCacheSectionOperations => 'キャッシュ操作';

  @override
  String get devImageCacheClearButton => '画像キャッシュをクリア';

  @override
  String get devImageCacheClearSuccess => '画像キャッシュをクリアしました';

  @override
  String devImageCacheClearError(String error) {
    return 'キャッシュのクリアに失敗しました: $error';
  }

  @override
  String get homeQrScannerTitle => 'QRコードリーダー';

  @override
  String get qrScannerTitle => 'QRコードリーダー';

  @override
  String get qrScannerHistoryTitle => 'スキャン履歴';

  @override
  String get qrScannerScanPrompt => '枠内にQRコードを合わせてください';

  @override
  String get qrScannerTorchOn => 'ライト点灯';

  @override
  String get qrScannerTorchOff => 'ライト消灯';

  @override
  String get qrScannerSwitchCamera => 'カメラ切り替え';

  @override
  String get qrScannerPickImage => '画像から読み取り';

  @override
  String get qrScannerPermissionDeniedTitle => 'カメラの権限が必要です';

  @override
  String get qrScannerPermissionDeniedMessage =>
      'QRコードをスキャンするには、カメラへのアクセスを許可してください。';

  @override
  String get qrScannerOpenSettings => '設定を開く';

  @override
  String get qrScannerUnsupportedTitle => 'カメラを利用できません';

  @override
  String get qrScannerUnsupportedMessage =>
      'この端末にはカメラが搭載されていないか、シミュレーター環境のためカメラを利用できません。実機にてお試しください。';

  @override
  String get qrScannerResultTitle => 'スキャン結果';

  @override
  String get qrScannerOpenUrl => 'URLを開く';

  @override
  String get qrScannerCopy => 'コピー';

  @override
  String get qrScannerCopied => 'クリップボードにコピーしました';

  @override
  String get qrScannerRescan => 'もう一度スキャン';

  @override
  String get qrScannerInvalidImage => '選択した画像からQRコードを検出できませんでした';

  @override
  String get qrScannerUnsupportedSimulator =>
      'iOSシミュレーター環境では、OSの制約により画像からのQRコード解析がサポートされていません。実機にてお試しください。';

  @override
  String get qrScannerHistoryEmpty => 'スキャン履歴はありません';

  @override
  String get qrScannerDeleteSingleConfirm => 'この履歴を削除しますか？';

  @override
  String get qrScannerDeleteAll => '全件削除';

  @override
  String get qrScannerDeleteAllConfirm => 'すべてのスキャン履歴を削除しますか？';

  @override
  String get qrScannerDeleteSuccess => '削除しました';

  @override
  String get qrScannerDeleteAllSuccess => 'すべての履歴を削除しました';

  @override
  String get qrScannerFailedToOpenUrl => 'URLを開けませんでした';

  @override
  String get qrScannerFailedToProcessImage => '画像の読み取りに失敗しました';

  @override
  String get settingsLegalSection => '📜 法的情報';

  @override
  String get termsOfServiceTitle => '利用規約';

  @override
  String get privacyPolicyTitle => 'プライバシーポリシー';

  @override
  String get legalLoadError => 'ドキュメントの読み込みに失敗しました';

  @override
  String get legalOpenUrlFailed => 'リンクを開けませんでした';

  @override
  String get signUpAgreementPrefix => '登録することで、';

  @override
  String get signUpAgreementAnd => 'および';

  @override
  String get signUpAgreementSuffix => 'に同意したものとみなされます。';

  @override
  String get offlineBannerOffline => 'ネットワークに接続していません';

  @override
  String get offlineBannerOnline => 'インターネットに接続されました';

  @override
  String get validationNotOnlyWhitespace => '空白のみの入力はできません';

  @override
  String get validationEmailRequired => 'メールアドレスを入力してください';

  @override
  String get validationEmailInvalid => '正しいメールアドレスの形式で入力してください';

  @override
  String get validationPasswordRequired => 'パスワードを入力してください';

  @override
  String validationPasswordMinLength(int minLength) {
    return '$minLength文字以上で入力してください';
  }

  @override
  String get devRebuildTitle => '再ビルド最適化検証';

  @override
  String get devRebuildModeBad => 'Badモード（非効率）';

  @override
  String get devRebuildModeGood => 'Goodモード（最適化済み）';

  @override
  String get devRebuildModeBadDesc => '親で全体watch・分割なし・constなし（全画面巻き添え再描画）';

  @override
  String get devRebuildModeGoodDesc => 'select・Widget小粒度分割・const徹底（局所再描画）';

  @override
  String get devRebuildSearchHint => 'Widget名・カテゴリ・説明で検索...';

  @override
  String devRebuildCountBadge(int count) {
    return 'Rebuild: $count回';
  }

  @override
  String get devRebuildResetButton => 'リセット';

  @override
  String get devRebuildEmpty => '該当するアイテムが見つかりません';

  @override
  String get devRebuildItemContainerCategory => 'レイアウト';

  @override
  String get devRebuildItemContainerDesc => 'サイズ・余白・背景色などを装飾する万能ボックスWidget';

  @override
  String get devRebuildItemListViewCategory => 'スクロール';

  @override
  String get devRebuildItemListViewDesc => '画面外のアイテムを遅延生成し、メモリを節約するスクロールリスト';

  @override
  String get devRebuildItemAnimatedContainerCategory => 'アニメーション';

  @override
  String get devRebuildItemAnimatedContainerDesc =>
      'プロパティの変更を検知して自動で滑らかにアニメーションするWidget';

  @override
  String get devRebuildItemTextFieldCategory => '入力';

  @override
  String get devRebuildItemTextFieldDesc => 'ユーザーがテキストを入力・編集できるフィールドWidget';

  @override
  String get devRebuildItemElevatedButtonCategory => 'ボタン';

  @override
  String get devRebuildItemElevatedButtonDesc =>
      '立体的な影とタップ時の波紋エフェクトを持つマテリアルボタン';

  @override
  String get devRebuildItemSwitchCategory => '入力';

  @override
  String get devRebuildItemSwitchDesc => '設定やフラグのON・OFFを直感的に切り替えるトグルスイッチ';

  @override
  String get devRebuildItemShimmerCategory => 'UI演出';

  @override
  String get devRebuildItemShimmerDesc => '読み込み中にキラリと光る骨組みを表示し、体感速度を高める演出';

  @override
  String get devRebuildItemCustomPaintCategory => '描画';

  @override
  String get devRebuildItemCustomPaintDesc =>
      'Canvas APIを使って自由自在なグラフィックや図形を描画するWidget';

  @override
  String get devRebuildItemStackCategory => 'レイアウト';

  @override
  String get devRebuildItemStackDesc => '複数の子Widgetを前後に重ね合わせて立体的に配置するレイアウト';

  @override
  String get devRebuildItemHeroCategory => '画面遷移';

  @override
  String get devRebuildItemHeroDesc => '2つの画面間をまたいで同じ要素が飛行するように移動するアニメーション';

  @override
  String get homeShareTitle => 'SNSシェア機能';

  @override
  String get shareTitle => 'SNSシェア機能';

  @override
  String get shareTextSectionTitle => 'テキスト・URL共有（OS標準）';

  @override
  String get shareTextLabel => '共有テキスト';

  @override
  String get shareUrlLabel => '共有URL（任意）';

  @override
  String get shareSubjectLabel => '件名（メール等・任意）';

  @override
  String get shareExecuteButton => 'シェアシートを開く';

  @override
  String get shareImageSectionTitle => '画像共有（OS標準）';

  @override
  String get sharePickImageButton => '端末から画像を選択';

  @override
  String get shareSampleImageButton => 'サンプル画像を即時シェア';

  @override
  String shareSelectedImage(String fileName) {
    return '選択中の画像: $fileName';
  }

  @override
  String get shareClearImage => '選択解除';

  @override
  String get shareDirectSnsSectionTitle => '特定のSNSへ直接共有';

  @override
  String get shareToXButton => 'X (旧Twitter) でポスト';

  @override
  String get shareToLineButton => 'LINEで送る';

  @override
  String get shareSuccess => '共有が完了しました';

  @override
  String get shareDismissed => '共有がキャンセルされました';

  @override
  String get shareUnavailable => '共有機能を利用できません';

  @override
  String shareDirectSuccess(String snsName) {
    return '$snsNameを開きました';
  }

  @override
  String shareDirectFailed(String snsName) {
    return '$snsNameを開けませんでした';
  }

  @override
  String get shareDefaultText => 'Flutter Sample App からシェアしています！ #Flutter';

  @override
  String get uiEffectsSectionTitle => '状態連動Lottieボタン（実践）';

  @override
  String get uiEffectsSectionDesc =>
      'ボタンタップでローディングが回り、完了時にチェックマークアニメーションが弾けます。';

  @override
  String get uiEffectsSubmitButton => 'データを送信する';

  @override
  String get uiEffectsRetryButton => '再試行する';

  @override
  String get uiEffectsResetButton => '状態をリセット';

  @override
  String get uiEffectsSubmitSuccess => 'データの送信が完了しました！';

  @override
  String get accountDeletionButton => 'アカウントを削除（退会）';

  @override
  String get accountDeletionStep1Title => 'アカウント削除の確認';

  @override
  String get accountDeletionStep1Description =>
      'アカウントを削除すると、以下のデータが完全に消去され、元に戻すことはできません。';

  @override
  String get accountDeletionItemAccount => '・アカウントおよびログイン情報';

  @override
  String get accountDeletionItemProfile => '・プロフィール情報およびアバター画像';

  @override
  String get accountDeletionItemMemos => '・クラウドおよび端末内のすべてのメモ';

  @override
  String get accountDeletionItemHistory => '・QRスキャン履歴・キャッシュ・アプリロック設定';

  @override
  String get accountDeletionStep1Continue => '退会手続きへ進む';

  @override
  String get accountDeletionStep2Title => '最終確認';

  @override
  String get accountDeletionStep2Description =>
      '本当によろしいですか？\nこの操作は取り消せません。アカウントと関連する全データが完全に削除されます。';

  @override
  String get accountDeletionStep2Confirm => 'アカウントを完全に削除する';

  @override
  String get accountDeletionProcessing => 'アカウントとデータを削除しています...';

  @override
  String get accountDeletionCompleted => 'アカウントを削除しました';

  @override
  String get reauthDialogTitle => '本人確認（再認証）';

  @override
  String get reauthDialogDescription => '安全のため、退会を完了する前にもう一度本人確認を行ってください。';

  @override
  String reauthTargetEmailLabel(String email) {
    return '対象アカウント: $email';
  }

  @override
  String get reauthPasswordTab => 'パスワード';

  @override
  String get reauthGoogleTab => 'Google';

  @override
  String get reauthPasswordSubmit => 'パスワードで確認して続行';

  @override
  String get reauthGoogleSubmit => 'Googleアカウントで再認証';

  @override
  String get reauthUnavailableProvider =>
      '再認証に利用できる認証方法が見つかりませんでした。一度ログアウトして再度ログイン後にお試しください。';

  @override
  String get memoEdit => 'メモを編集';

  @override
  String get memoViewList => 'リスト表示';

  @override
  String get memoViewCalendar => 'カレンダー表示';

  @override
  String get memoCalendarFormatMonth => '月';

  @override
  String get memoCalendarFormatTwoWeeks => '2週間';

  @override
  String get memoCalendarFormatWeek => '週';

  @override
  String memoCalendarSelectedDateCount(int count) {
    return '$count件のメモ';
  }

  @override
  String get memoCalendarDayEmpty => '選択した日のメモはありません';

  @override
  String get memoReminderSection => 'リマインダー通知';

  @override
  String get memoReminderEnable => '指定日時に通知する';

  @override
  String get memoReminderDateLabel => '日付';

  @override
  String get memoReminderTimeLabel => '時刻';

  @override
  String get memoReminderClear => '解除';

  @override
  String get memoReminderPastError => '現在より未来の日時を指定してください';

  @override
  String get memoReminderExpired => '期限切れ';

  @override
  String get memoReminderPermissionDenied => 'リマインダー通知を予約するには通知権限の許可が必要です';

  @override
  String get memoReminderOpenSettings => '設定を開く';

  @override
  String get memoNotFound => '指定されたメモが見つかりませんでした';

  @override
  String get devNotificationScheduleTestTitle => '10秒後スケジュール通知テスト';

  @override
  String get devNotificationScheduleTestBody => '10秒後に届く予約通知です。タップしてメモ画面を開きます。';

  @override
  String get devNotificationScheduleReserved => '10秒後の通知を予約しました';

  @override
  String get devNotificationPendingSection => '予約済み通知一覧';

  @override
  String get devNotificationPendingEmpty => '予約済みの通知はありません';

  @override
  String devNotificationPendingId(int id) {
    return '通知ID: $id';
  }

  @override
  String get devNotificationRefresh => '再読込';

  @override
  String get devNotificationCancel => 'キャンセル';

  @override
  String get devNotificationCancelled => '予約通知をキャンセルしました';

  @override
  String get homePdfExportTitle => 'PDF・CSVレポート出力';

  @override
  String get memoExportReport => 'レポート出力';

  @override
  String get salesChartExportReport => 'レポート出力';

  @override
  String get pdfExportTitle => 'レポート出力・プレビュー';

  @override
  String get pdfExportSourceMemos => 'メモ一覧';

  @override
  String get pdfExportSourceSales => '売上集計';

  @override
  String get pdfExportMemoFilterApplied => '絞り込み適用中';

  @override
  String get pdfExportMemoAllScope => 'すべてのメモ';

  @override
  String get pdfExportMemoAllToggle => '絞り込みを解除して全件出力';

  @override
  String get pdfExportCsvBomLabel => 'UTF-8 (BOM付き / Excel向け)';

  @override
  String get pdfExportCsvBomDescription => 'ONにするとExcelで開いた際の日本語文字化けを防げます';

  @override
  String pdfExportPageCount(int count) {
    return '全 $count ページ';
  }

  @override
  String get pdfExportGenerating => '日本語PDFプレビューを生成中...';

  @override
  String get pdfExportPinchHint => 'ピンチ操作で拡大・スクロールできます';

  @override
  String get pdfExportEmptyPreview => 'プレビューできるページがありません';

  @override
  String get pdfExportGenerateFailed => 'PDFプレビューの生成に失敗しました';

  @override
  String get pdfExportPrintButton => '印刷';

  @override
  String get pdfExportSharePdfButton => 'PDF共有';

  @override
  String get pdfExportShareCsvButton => 'CSV共有';

  @override
  String get pdfExportPrintCompleted => '印刷処理が完了しました';

  @override
  String get pdfExportPrintCancelled => '印刷がキャンセルされました';

  @override
  String get pdfExportMemoReportTitle => 'メモ一覧レポート';

  @override
  String get pdfExportSalesReportTitle => '売上集計レポート';

  @override
  String get pdfExportGeneratedAtLabel => '出力日時';

  @override
  String get pdfExportScopeLabel => '対象範囲';

  @override
  String get pdfExportPeriodLabel => '集計期間';

  @override
  String get pdfExportTotalCountLabel => '総件数';

  @override
  String get pdfExportUnsyncedCountLabel => '未同期';

  @override
  String get pdfExportReminderCountLabel => 'リマインダー';

  @override
  String get pdfExportCategorySummaryLabel => 'カテゴリ別内訳';

  @override
  String get pdfExportMaxSalesLabel => '最高売上';

  @override
  String get pdfExportEmptyMemoReport => '出力対象のメモがありません。';

  @override
  String get pdfExportEmptySalesReport => '出力対象の売上データがありません。';

  @override
  String get pdfExportPageLabel => 'ページ';

  @override
  String get pdfExportColumnNo => 'No.';

  @override
  String get pdfExportColumnTitle => 'タイトル';

  @override
  String get pdfExportColumnCategory => 'カテゴリ';

  @override
  String get pdfExportColumnContent => '内容';

  @override
  String get pdfExportColumnUpdatedAt => '更新日時';

  @override
  String get pdfExportColumnReminder => 'リマインダー';

  @override
  String get pdfExportColumnSyncStatus => '同期状態';

  @override
  String get pdfExportColumnDate => '日付';

  @override
  String get pdfExportColumnAmount => '売上金額';

  @override
  String get pdfExportColumnDiffFromAverage => '平均との差額';

  @override
  String get pdfExportCategoryNone => '未設定';

  @override
  String get pdfExportReminderNone => '-';

  @override
  String pdfExportFormattedCount(int count) {
    return '$count件';
  }

  @override
  String get memoAiScanButton => 'AIで写真から自動入力';

  @override
  String get memoAiScanRescan => '別の写真で再スキャン';

  @override
  String get memoAiScanOfflineHint => 'オフライン中はAI解析を利用できません';

  @override
  String get memoAiScanAnalyzing => 'AIが画像を解析して項目を抽出しています...';

  @override
  String get memoAiScanPreviewTitle => 'AI抽出結果（確認・編集できます）';

  @override
  String get memoAiScanPrompt =>
      'この画像（レシート・名刺・手書きメモ・書類）の内容を読み取り、指定されたJSONスキーマに従って情報を抽出してください。title、summary、tagsは自然な日本語で作成してください。categoryはwork、personal、ideaのいずれかを選び、レシートや名刺などの書類種別はtagsに含めてください。金額や日付が明確に読み取れない場合はnullにしてください。';

  @override
  String memoAiScanFieldAmount(String amount) {
    return '金額: $amount';
  }

  @override
  String memoAiScanFieldDate(String date) {
    return '日付: $date';
  }

  @override
  String memoAiScanFieldTags(String tags) {
    return 'タグ: $tags';
  }

  @override
  String get memoAiScanConfirmTitle => '入力中の内容に反映しますか？';

  @override
  String get memoAiScanConfirmMessage =>
      '現在のタイトルや本文をAIの抽出結果で上書きするか、末尾に追記するかを選択してください。';

  @override
  String get memoAiScanOverwrite => '上書き';

  @override
  String get memoAiScanAppend => '末尾に追記';

  @override
  String get memoAiScanErrorUnsupportedImage =>
      '対応していない画像形式です（PNG / JPEG / WebP を選択してください）';

  @override
  String get memoAiScanErrorParse => '画像の解析結果を読み取れませんでした。別の写真でもう一度お試しください。';

  @override
  String get memoAiScanErrorEmpty => '画像から情報を抽出できませんでした。文字が鮮明な写真をお試しください。';

  @override
  String get memoAiScanErrorPermission => 'カメラまたは写真へのアクセス権限が許可されていません。';

  @override
  String get memoAiScanErrorGeneric => 'AI解析中にエラーが発生しました。時間をおいて再度お試しください。';

  @override
  String get subscriptionSectionTitle => 'サブスクリプション';

  @override
  String get subscriptionTitle => 'プラン管理・Proアップグレード';

  @override
  String get subscriptionBadgeFree => 'Free';

  @override
  String get subscriptionBadgePro => 'Pro';

  @override
  String get subscriptionBadgeExpired => '期限切れ';

  @override
  String get subscriptionBadgeLoading => '確認中';

  @override
  String get subscriptionMockBanner => 'シミュレーションモード（実際の課金は発生しません）';

  @override
  String get subscriptionUnconfiguredBanner => '課金エンジンは未接続です（準備中）';

  @override
  String get subscriptionHeroFreeTitle => 'Proプランでもっと快適に';

  @override
  String get subscriptionHeroFreeSubtitle => 'いつでも変更・解約できる月額・年額プランから選べます。';

  @override
  String get subscriptionHeroProTitle => 'Proプランをご利用中です';

  @override
  String get subscriptionHeroProSubtitle => 'すべてのPro特典が解放されています。';

  @override
  String get subscriptionHeroExpiredTitle => 'Proプランの有効期限が切れました';

  @override
  String get subscriptionHeroExpiredSubtitle => '再度アップグレードするか、購入を復元してください。';

  @override
  String get subscriptionBenefitsTitle => 'Proプランの特典';

  @override
  String get subscriptionBenefitAiLimit => 'AIチャット・自動入力の利用枠を拡張';

  @override
  String get subscriptionBenefitPdfExport => '高度なレポート出力テンプレートを解放';

  @override
  String get subscriptionBenefitThemes => 'カスタムテーマ・UI演出の拡張利用';

  @override
  String get subscriptionBenefitPrioritySupport => '今後の新機能を先行して体験';

  @override
  String get subscriptionSelectPlanTitle => 'プランを選択';

  @override
  String get subscriptionPlanMonthly => 'Pro 月額プラン';

  @override
  String get subscriptionPlanYearly => 'Pro 年額プラン';

  @override
  String get subscriptionPriceMonthly => '¥680';

  @override
  String get subscriptionPriceYearly => '¥5,800';

  @override
  String get subscriptionPeriodMonthly => '/ 月';

  @override
  String get subscriptionPeriodYearly => '/ 年';

  @override
  String get subscriptionYearlyBadge => '約29%お得';

  @override
  String get subscriptionYearlyMonthlyEquivalent => '月あたり約¥483（年間¥2,360お得）';

  @override
  String get subscriptionUpgradeButton => 'Proにアップグレード';

  @override
  String get subscriptionRestoreButton => '購入を復元';

  @override
  String get subscriptionManageButton => 'サブスクリプションを管理';

  @override
  String get subscriptionManageMockNotice =>
      'シミュレーションモードのため、OSストアの定期購入管理画面は開かれません。';

  @override
  String get subscriptionCurrentPlanLabel => '現在のプラン';

  @override
  String get subscriptionExpiresAtLabel => '有効期限 / 次回更新';

  @override
  String get subscriptionAutoRenewLabel => '自動更新';

  @override
  String get subscriptionAutoRenewOn => 'オン';

  @override
  String get subscriptionAutoRenewOff => 'オフ';

  @override
  String get subscriptionAutoRenewNotice =>
      'お支払いは確認時にストアアカウントへ請求されます。現在の期間終了の24時間前までに解約しない限り、同じ価格で自動更新されます。購入後はストアのアカウント設定からいつでも管理・解約できます。';

  @override
  String get subscriptionPurchaseSuccessTitle => 'アップグレード完了！';

  @override
  String subscriptionPurchaseSuccessBody(String plan) {
    return '$plan が有効になりました。';
  }

  @override
  String get subscriptionPurchaseSuccess => 'Proプランが有効になりました';

  @override
  String get subscriptionPurchaseCancelled => '購入がキャンセルされました';

  @override
  String get subscriptionPurchaseExpiredNotice => '期限切れ状態のモックレシートとして記録されました';

  @override
  String get subscriptionRestoreSuccess => '購入を復元しました';

  @override
  String get subscriptionRestoreExpired => '購入履歴は見つかりましたが、有効期限が切れています';

  @override
  String get subscriptionRestoreEmpty => '復元できる購入履歴が見つかりませんでした';

  @override
  String get subscriptionErrorPaymentFailed => '決済処理に失敗しました。時間をおいて再度お試しください。';

  @override
  String get subscriptionErrorNotConfigured => '現在この環境では課金機能が未接続のため利用できません。';

  @override
  String get subscriptionLoadError => 'サブスクリプション情報の読み込みに失敗しました';

  @override
  String get proGateDefaultTitle => 'この機能は Pro プラン限定です';

  @override
  String get proGateDefaultDescription =>
      'アップグレードすると、Pro 向けのデモコンテンツが即座に解放されます。';

  @override
  String get proGateUpgradeButton => 'Proプランを見る';

  @override
  String get proGateDemoSectionTitle => 'Pro機能ロック解除デモ';

  @override
  String get proGateDemoUnlockedTitle => 'Pro限定コンテンツが解放されています';

  @override
  String get proGateDemoUnlockedDescription =>
      'Entitlement 判定（isProProvider）が true のため表示中です。';

  @override
  String get devSubscriptionTitle => 'サブスクリプション検証';

  @override
  String get devSubscriptionStatusTitle => '現在の利用権（Entitlement）';

  @override
  String get devSubscriptionUserIdLabel => 'ユーザーID';

  @override
  String get devSubscriptionStatusLabel => 'ステータス';

  @override
  String get devSubscriptionEngineLabel => '課金エンジン';

  @override
  String get devSubscriptionMockUnavailable =>
      'この環境（または未ログイン状態）ではモック課金設定を利用できません。';

  @override
  String get devSubscriptionPurchaseScenarioTitle => '購入シミュレーション設定';

  @override
  String get devSubscriptionRestoreScenarioTitle => '復元シミュレーション設定';

  @override
  String get devSubscriptionScenarioSuccess => '成功';

  @override
  String get devSubscriptionScenarioCancel => 'キャンセル';

  @override
  String get devSubscriptionScenarioPaymentError => '決済エラー';

  @override
  String get devSubscriptionScenarioExpired => '即期限切れ';

  @override
  String get devSubscriptionRestoreFollowPersisted => '保存済みレシート参照';

  @override
  String get devSubscriptionRestoreActiveMonthly => '有効（月額）';

  @override
  String get devSubscriptionRestoreActiveYearly => '有効（年額）';

  @override
  String get devSubscriptionRestoreExpired => '期限切れ';

  @override
  String get devSubscriptionRestoreEmpty => '履歴なし';

  @override
  String get devSubscriptionRestoreError => '復元エラー';

  @override
  String get devSubscriptionQuickActionsTitle => 'クイック状態切替';

  @override
  String get devSubscriptionGrantMonthly => 'Pro月額を付与';

  @override
  String get devSubscriptionGrantYearly => 'Pro年額を付与';

  @override
  String get devSubscriptionExpireNow => '期限切れにする';

  @override
  String get devSubscriptionResetFree => 'Freeへリセット';

  @override
  String get devSubscriptionStateUpdated => 'モック利用権を更新しました';

  @override
  String get devSubscriptionOpenPaywall => 'ペイウォール画面を開く';
}
