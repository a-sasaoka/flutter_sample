# 🎨 ゴールデンテスト画面状態 詳細仕様書 (Golden Test Details)

この資料は、アプリ内に導入されているすべてのゴールデンテスト（画面の見た目の写真テスト）が、どのような画面状態（背景色、データの中身、言語など）をテストしているかを詳しくまとめたものです。

実際のテスト結果（画像ファイル）を手元で開き、デザインが崩れていないか（文字化けやレイアウト崩れがないか）を確認するためのチェックリストとしても活用してください。

---

## 📌 ゴールデンテストとは？

画面の**「お手本の写真（スクリーンショット）」**をあらかじめ保存しておき、プログラムを変更したときに画面が崩れてしまっていないかを写真同士を重ね合わせて自動で比べるテストです。

- **お手本画像（Master）**: 各テストファイルと同じディレクトリにある `goldens/macos/` 内に保存されています。
- **今回のテスト実行結果（Test）**: テストが失敗したときのみ `failures/` 内に保存されます。

---

## 👁️ 画像の目視確認チェックリスト

手元のPCで、各項目にある **「📷 画像を表示する」** をクリックして画像を開き、以下のポイントを確認してください。

> ⚠️ **【重要】**
>
> - 文字が「□□□」のように文字化け（トーフ現象）していないか？
> - ライトモードとダークモードで、文字が背景色と同化して読みにくくなっていないか？
> - ボタンや入力フォームの位置がズレて重なったりしていないか？

---

### 1. 共通コンポーネント (Core Widgets)

#### 404エラー画面 (NotFoundScreen)

存在しない画面にアクセスした際のエラー画面です。

- **テスト対象**: ライトモード（パス表示あり/なし）、ダークモード（パスなし）の計3状態
- **チェックポイント**:
  - エラーメッセージ（Page Not Found / The page could not be found.）が正しく表示されているか。
  - 無効なパス情報がある場合（`/invalid/path/test`）に、そのパスがレイアウト内に綺麗に収まっているか。
- **画像リンク**: [📷 画像を表示する (not_found_screen.png)](../test/src/core/widgets/goldens/macos/not_found_screen.png)

#### バージョンアップ通知ダイアログ (VersionUpDialog)

新しいアプリアップデートがある場合に表示されるダイアログです。

- **テスト対象**: 任意アップデート（ライト/ダーク）、強制アップデート（ライト/ダーク）の計4状態
- **チェックポイント**:
  - 任意アップデート（`isCancelable: true`）のとき、「後で」と「更新」の2つのボタンが表示されているか。
  - 強制アップデート（`isCancelable: false`）のとき、「後で」ボタンが表示されず、「更新」ボタンだけになっているか。
- **画像リンク**: [📷 画像を表示する (version_up_dialog.png)](../test/src/core/widgets/goldens/macos/version_up_dialog.png)

#### オフラインバナー (OfflineBanner)

ネットワークの切断・復旧を全画面上部に通知するグローバルバナーです。

- **テスト対象**: オフライン状態（ライト/ダーク）、復旧状態（ライト/ダーク）の計4状態
- **チェックポイント**:
  - オフライン時: 赤色背景、`wifi_off` アイコン、「ネットワークに接続していません」のテキストが表示されているか。
  - 復旧時: 緑色背景、`wifi` アイコン、「インターネットに接続されました」のテキストが表示されているか。
  - ライトモードとダークモードの両方で、文字やアイコンの視認性が保たれているか。
- **画像リンク**: [📷 画像を表示する (offline_banner.png)](../test/src/core/widgets/goldens/macos/offline_banner.png)

#### 動的お知らせバナー (AnnouncementBanner)

Firebase Remote Config から配信されたお知らせメッセージをホーム画面上部に表示するバナーです。

- **テスト対象**: ライトモード（メッセージあり）、ダークモード（メッセージあり）の計2状態
- **チェックポイント**:
  - `campaign_outlined` アイコンとお知らせメッセージテキストが表示されているか。
  - `primaryContainer` の背景色と文字色のコントラストが、ライトモード・ダークモードの双方で正しく視認できるか。
- **画像リンク**: [📷 画像を表示する (announcement_banner.png)](../test/src/features/home/presentation/widgets/goldens/macos/announcement_banner.png)

---

### 2. 認証機能 (Auth Features)

#### Firebaseメール認証待ち画面 (FirebaseEmailVerificationScreen)

会員登録後、メールアドレスの認証完了を待つ画面です。

- **テスト対象**: ライトモード、ダークモードの計2状態
- **チェックポイント**:
  - 「メール認証」「確認メールを送信しました。」などのテキストが正しく表示されているか。
  - 「再送信する」「認証を完了したか確認する」「ログアウトして戻る」ボタンのレイアウト。
- **画像リンク**: [📷 画像を表示する (firebase_email_verification_screen.png)](../test/src/features/auth/presentation/goldens/macos/firebase_email_verification_screen.png)

#### Firebaseログイン画面 (FirebaseLoginScreen)

Firebase Auth を使用したログイン画面です。

- **テスト対象**: ライトモード、ダークモードの計2状態
- **チェックポイント**:
  - メールアドレス・パスワードの入力欄、および「Googleでログイン」ボタンなどのレイアウト。
  - 「新規登録へ」や「パスワードをお忘れですか？」といったリンクテキストの配置。
- **画像リンク**: [📷 画像を表示する (firebase_login_screen.png)](../test/src/features/auth/presentation/goldens/macos/firebase_login_screen.png)

#### Firebaseパスワード再設定画面 (FirebaseResetPasswordScreen)

パスワード再設定用のメール送信画面です。

- **テスト対象**: ライトモード、ダークモードの計2状態
- **チェックポイント**:
  - メールアドレス入力フィールドと「送信する」ボタンの配置。
- **画像リンク**: [📷 画像を表示する (firebase_reset_password_screen.png)](../test/src/features/auth/presentation/goldens/macos/firebase_reset_password_screen.png)

#### Firebase新規登録画面 (FirebaseSignUpScreen)

新規会員登録画面です。

- **テスト対象**: ライトモード、ダークモードの計2状態
- **チェックポイント**:
  - メールアドレスとパスワードの入力フォーム、「登録する」ボタン、および「ログインへ戻る」ボタンの配置。
- **画像リンク**: [📷 画像を表示する (firebase_sign_up_screen.png)](../test/src/features/auth/presentation/goldens/macos/firebase_sign_up_screen.png)

#### 通常のログイン画面 (LoginScreen)

Firebaseを使用しない、通常のメール・パスワードによるログイン画面です。

- **テスト対象**: ライトモード、ダークモードの計2状態
- **チェックポイント**:
  - シンプルなメール/パスワード入力フォームと「ログインする」ボタン。
- **画像リンク**: [📷 画像を表示する (login_screen.png)](../test/src/features/auth/presentation/goldens/macos/login_screen.png)

---

### 3. グラフ機能 (Chart Features)

#### グラフ表示画面 (ChartDisplayScreen)

各種グラフの描画画面です。

- **テスト対象**: 折れ線グラフ（ライト）、棒グラフ（ダーク）、円グラフ（ライト）、データなし空状態（ライト）の計4状態
- **チェックポイント**:
  - グラフ（折れ線・棒・円）が綺麗にレンダリングされ、線や面がはみ出ていないか。
  - データが空のとき、「データがありません」というメッセージが適切に表示されているか。
- **画像リンク**: [📷 画像を表示する (chart_display_screen.png)](../test/src/features/chart/presentation/goldens/macos/chart_display_screen.png)

#### グラフ用データ入力画面 (ChartInputScreen)

グラフ用データを入力・編集する画面です。

- **テスト対象**: ライトモード、ダークモードの計2状態
- **チェックポイント**:
  - データ追加のための入力フォーム、追加されたデータの一覧表示。
  - AppBar右上に売上推移グラフ画面への遷移ボタンが表示されているか。
- **画像リンク**: [📷 画像を表示する (chart_input_screen.png)](../test/src/features/chart/presentation/goldens/macos/chart_input_screen.png)

#### 売上推移チャート画面 (SalesChartScreen)

期間切り替えに対応した売上推移の折れ線グラフ画面です。

- **テスト対象**: 7日間（ライトモード）、14日間（ダークモード）の計2状態
- **チェックポイント**:
  - AppBar 右上にレポート出力アイコンボタン（`Icons.picture_as_pdf_outlined`）が配置されているか。
  - 上部に期間切り替えボタン（7日間 / 14日間）が正しく配置されているか。
  - 合計売上および日別平均のサマリーカードが表示され、数値（¥表記）が正しく整形されているか。
  - 折れ線グラフが下部グラデーションと共にはみ出さずに綺麗にレンダリングされているか。
  - ライトモードとダークモードの両方で、グラフや文字の視認性が保たれているか。
- **画像リンク**: [📷 画像を表示する (sales_chart_screen.png)](../test/src/features/chart/presentation/goldens/macos/sales_chart_screen.png)

---

### 4. AIチャット機能 (Chat Features)

#### AIチャット画面 (ChatScreen)

Vertex AI（Gemini API）等とやりとりするチャット画面です。

- **テスト対象**: 会話履歴がある状態、AIが考え中のローディング状態、画像付きメッセージがある状態、アプリ操作アクション（Function Calling）実行完了チップが表示された状態の計4状態
- **チェックポイント**:
  - ユーザーの発言（右側・青色吹き出し）とAIの発言（左側・グレー吹き出し）が正しく配置されているか。
  - ユーザーが画像を添付したメッセージにおいて、吹き出し内に角丸の画像プレビューが表示されているか。
  - 入力欄の左側に写真添付ボタン（カメラ・アルバム選択）が正しく配置されているか。
  - AIがアプリ機能（Function Calling: メモ作成など）を実行した際に、アクションチップ（アイコン、操作ラベル）がタイムライン中央に正しく配置されているか。
  - AIが考え中のときに、メッセージ末尾にローディングアニメーションの枠（Shimmer）が表示されているか。
- **画像リンク**: [📷 画像を表示する (chat_screen.png)](../test/src/features/chat/presentation/goldens/macos/chat_screen.png)

---

### 5. 開発者用ツール (Dev Tools Features)

#### 開発者用データ管理画面 (DeveloperStorageScreen)

ローカルストレージに保存されているデータを確認・編集する開発者向け画面です。

- **テスト対象**:
  - **SharedPreferencesデータあり**: [📷 画像を表示 (developer_storage_screen_prefs_data.png)](../test/src/features/dev_tools/presentation/goldens/macos/developer_storage_screen_prefs_data.png)（ライト/ダーク）
  - **SecureStorageデータあり**: [📷 画像を表示 (developer_storage_screen_secure_data.png)](../test/src/features/dev_tools/presentation/goldens/macos/developer_storage_screen_secure_data.png)（ライト/ダーク、SecureStorageタブ選択）
  - **データなし（空）状態**: [📷 画像を表示 (developer_storage_screen_empty.png)](../test/src/features/dev_tools/presentation/goldens/macos/developer_storage_screen_empty.png)（SharedPreferences/SecureStorage空、ライト）
- **チェックポイント**:
  - ストレージキーと値（文字列、数値、真偽値など）がリスト形式で綺麗に整列しているか。
  - SecureStorageタブでトークンなどの秘匿情報が表示されているか。
  - データが無いときに「データがありません」等のメッセージが見えるか。

#### Lottieアニメーションデモ画面 (LottieDemoScreen)

ベクターアニメーションの再生・制御・アセット切り替えを確認する開発者向け画面です。

- **テスト対象**: ライトモード、ダークモードの計2状態
- **チェックポイント**:
  - プレビューカード中央に Lottie アニメーションが正しく描画されているか。
  - シークバースライダー、再生/一時停止/逆再生/停止ボタン、ループ再生スイッチがレイアウト崩れなく配置されているか。
  - アセット切り替えチップ群（「オンボーディング1 (Memo)」「空データ表示 (Empty Box)」など）が文字化け（□）せずに日本語（Noto Sans JP）で綺麗に表示されているか。
  - ネットワーク読み込み例カードの見出しとアイコンが正しく配置されているか。
  - 状態連動Lottieボタン（`InteractiveLottieButton`）カードが表示され、送信ボタンと説明テキストが綺麗に配置されているか。
- **画像リンク**: [📷 画像を表示する (lottie_demo_screen.png)](../test/src/features/dev_tools/presentation/goldens/macos/lottie_demo_screen.png)

#### 状態連動Lottieボタン (InteractiveLottieButton)

ボタン押下時の非同期処理（送信など）と連動し、ローディングや成功アニメーションをシームレスに切り替える共通ボタンWidgetです。

- **テスト対象**: 待機（idle）状態のライトモード・ダークモード（計2状態）
- **チェックポイント**:
  - アイコン（`send`）とボタンラベル（「データを送信する」）が正しく配置されているか。
  - テーマカラー（Primary / OnPrimary）がライトモード・ダークモードの双方で適切に適用されているか。
- **画像リンク**: [📷 画像を表示する (interactive_lottie_button.png)](../test/src/features/ui_effects/presentation/widgets/goldens/macos/interactive_lottie_button.png)

#### Push通知・ディープリンク検証画面 (PushNotificationDemoScreen)

FCM トークンの確認・コピー、権限リクエスト、テスト通知発火（ディープリンク検証）を行う開発者向け画面です。

- **テスト対象**: ライトモード、ダークモードの計2状態
- **チェックポイント**:
  - FCM トークン文字列とコピーボタン（アイコン＋ラベル）が正しく配置されているか。
  - 通知権限ステータス（「許可 (Authorized)」等）と権限リクエストボタンが表示されているか。
  - テスト通知発火セクションに AIチャット・メモ詳細・プロフィール・10秒後スケジュール通知テストの各カードが並んでいるか。
  - 予約済み通知一覧カードに予約中のアイテム（「通知ID: 1001 • 明日の定例ミーティング資料を確認する」等）、再読込・キャンセルボタンが表示されているか。
  - 最新検知ペイロードカードに受信したペイロード内容が適切に表示され、全カードが縦幅（1340px）内に途切れず収まっているか。
- **画像リンク**: [📷 画像を表示する (push_notification_demo_screen.png)](../test/src/features/dev_tools/presentation/goldens/macos/push_notification_demo_screen.png)

#### 画像キャッシュデモ画面 (ImageCacheDemoScreen)

画像キャッシュ（CachedNetworkImage）の各種形状・状態およびキャッシュクリア動作を確認する開発者向け画面です。

- **テスト対象**: ライトモード、ダークモードの計2状態
- **チェックポイント**:
  - 「1. キャッシュ操作」カードに「画像キャッシュをクリア」ボタンが正しく配置されているか。
  - 「2. 形状バリエーション」セクションで通常（四角形）、角丸（Rounded）、円形（Circle Avatar）の画像が綺麗にレンダリングされているか。
  - 「3. 状態別表示（フォールバック）」セクションで、存在しない画像URL（404 Not Found）および未設定URL（null/空文字）のフォールバックアイコンが適切に表示されているか。
  - 各種見出しやラベルが文字化け（□）せずに日本語（Noto Sans JP）で綺麗に表示されているか。
- **画像リンク**: [📷 画像を表示する (image_cache_demo_screen.png)](../test/src/features/dev_tools/presentation/goldens/macos/image_cache_demo_screen.png)

#### 再ビルド最適化検証画面 (RebuildDemoScreen)

Riverpod の `select` や `const` ウィジェットの活用による不要な再ビルド撲滅効果を検証・可視化する画面です。

- **テスト対象**: Badモード（ライト/ダーク）、Goodモード（ライト/ダーク）の計4状態
- **チェックポイント**:
  - Badモード（赤系カード）とGoodモード（緑系カード）で説明テキストとステータス表示が適切に切り替わっているか。
  - 最適化切り替えスイッチ、検索バー、リセットボタンが正しく配置されているか。
  - 各リスト項目（Widget一覧）および再ビルドトラッカーバッジ（`Rebuild: 1回` 等）が綺麗にレンダリングされているか。
  - ダークモード時でも背景やカード、バッジの文字の視認性が保たれているか。
- **画像リンク**: [📷 画像を表示する (rebuild_demo_screen.png)](../test/src/features/dev_tools/presentation/goldens/macos/rebuild_demo_screen.png)

---

### 6. ホーム画面 & スプラッシュ・その他 (Main & Others)

#### ホーム画面 (HomeScreen)

開発用・デバッグ用メニューとアプリ情報を集約する画面です。

- **テスト対象**: ライトモード、ダークモードの計2状態
- **チェックポイント**:
  - 開発用ツール（画像キャッシュデモ、Lottieデモ、データ管理、Push通知デモ、再ビルド最適化検証、QRコードリーダー、SNSシェア機能、PDF・CSVレポート出力）やデバッグ用のメニュー、およびアプリ情報が正しく並んでいるか。
  - 画面下部にアプリ情報（アプリ名、バージョン、Bundle ID、現在の環境）が正しく配置されているか。
  - メニュー項目の追加に伴い、最下部のアプリ情報カードまで途切れずに確認できるよう、縦幅（1180px）が十分に確保されているか。
- **画像リンク**: [📷 画像を表示する (home_screen.png)](../test/src/features/home/presentation/goldens/macos/home_screen.png)

#### メモ帳画面 (MemoScreen)

Drift（SQLite）を使用したローカルメモ帳画面です。

- **テスト対象**: メモなし状態、メモあり状態（それぞれライト/ダークモード）、検索キーワード一致・ハイライト表示（ライトモード）、カテゴリタグ絞り込み表示（ライトモード）、検索結果0件・条件クリアボタン表示（ライトモード）の計7状態
- **チェックポイント**:
  - AppBar 右上にカレンダー表示切替アイコンボタン（`Icons.calendar_month`）、同期アイコンボタン、およびレポート出力アイコンボタン（`Icons.picture_as_pdf_outlined`）が正しく配置されているか。
  - メモがないとき、「メモがありません」というメッセージが表示されているか。
  - メモがあるとき、タイトル・内容、作成日時、および「同期済み」「未同期」のバッジが正しく表示されているか。
  - 400ms デバウンス検索バーおよび FilterChip 横スクロールバーが綺麗にレイアウトされているか。
  - 検索中、タイトルや内容の一致キーワード部分がハイライト色で強調されているか。
  - カテゴリタグ選択時、選択されたカテゴリがアクティブ表示され、一致するメモのみが表示されているか。
  - 検索結果が0件のとき、「条件に一致するメモが見つかりません」の文言とともに「条件をクリア」ボタンが表示されているか。
  - メモカード右端にドラッグハンドルアイコンが表示され、検索・絞り込み中には非活性表示となるか。
  - ダークモード時でもメモカードの文字やバッジの色が正しく表示され、視認できるか。
- **画像リンク**: [📷 画像を表示する (memo_screen.png)](../test/src/features/memos/presentation/goldens/macos/memo_screen.png)

#### メモ帳カレンダー表示 (MemoScreen - Calendar View)

`TableCalendar` を用いたメモ帳画面のカレンダー表示状態です（定義元: [memo_screen_golden_test.dart](../test/src/features/memos/presentation/memo_screen_golden_test.dart)）。

- **テスト対象**: カレンダー表示状態（ライトモード / ダークモード）の計2状態
- **チェックポイント**:
  - AppBar 右上のアイコンがリスト表示切替（`Icons.view_list`）に切り替わっているか。
  - 「2026年6月」、曜日行（日〜土）、フォーマット切替ボタン（「月」）がトーフ現象（□）なく日本語で表示され、ライト／ダーク双方で文字色が明瞭に視認できるか。
  - 予定日のドットマーカー（リマインダー通知あり・通常メモありの2色区別）と選択日（15日）のハイライトが崩れなく描画されているか。
  - 選択日ヘッダー（「2026/6/15」「2件のメモ」）および下部のメモカードにリマインダー日時バッジ（`2026/6/15 14:00`）が表示されているか。
- **画像リンク**: [📷 画像を表示する (memo_screen_calendar.png)](../test/src/features/memos/presentation/goldens/macos/memo_screen_calendar.png)

#### メモ帳 AI自動入力フォーム (MemoFormBottomSheet - AI Scan)

写真からAI構造化出力で自動入力を行う際のメモフォーム表示状態です（定義元: [memo_screen_golden_test.dart](../test/src/features/memos/presentation/memo_screen_golden_test.dart)）。

- **テスト対象**: 解析中状態（Shimmer ＋ Lottie）および抽出完了プレビュー状態（全6項目反映済み）（それぞれライトモード / ダークモード）の計4状態
- **チェックポイント**:
  - 解析中カードに選択画像のサムネイル、`onboarding_chat.json` Lottie、解析中メッセージ、Shimmer 骨組みが崩れずに並び、入力欄・カテゴリチップ・リマインダースイッチ・保存ボタンが非活性になっているか。
  - 抽出完了プレビューカードにサムネイル、`success_check.json` の完了チェックマーク、カテゴリ／金額（3桁区切り）／日付／タグ（`#` 重複なし）チップ、「別の写真で再スキャン」ボタンが整列して表示されているか。
  - タイトル・本文（5行表示）・カテゴリチップ（「仕事」選択済み）へ抽出結果が自動反映され、リマインダーはOFFのまま維持されているか。
  - ダークモード時もサムネイル・チップ・テキスト・ボタンのコントラストが十分に保たれているか。
- **画像リンク**: [📷 画像を表示する (memo_screen_ai_scan.png)](../test/src/features/memos/presentation/goldens/macos/memo_screen_ai_scan.png)

#### チュートリアル画面 (OnboardingScreen)

アプリ初回起動時に表示されるチュートリアル画面です。

- **テスト対象**: 最初のスライド状態（ライト/ダークモード）の計2状態
- **チェックポイント**:
  - イラスト、説明タイトル、説明文、および「Skip」と「次へ」ボタンが正しく表示されているか。
  - ダークモード時でも背景や説明文、各種ボタンの視認性が保たれているか。
- **画像リンク**: [📷 画像を表示する (onboarding_screen.png)](../test/src/features/onboarding/presentation/goldens/macos/onboarding_screen.png)

#### プロフィール編集画面 (ProfileEditScreen)

ユーザー情報の編集画面です。

- **テスト対象**:
  - **正常系**: [📷 画像を表示 (profile_edit_screen_basic.png)](../test/src/features/profile/presentation/goldens/macos/profile_edit_screen_basic.png)（ライト/ダーク）
  - **ローディング状態**: [📷 画像を表示 (profile_edit_screen_loading.png)](../test/src/features/profile/presentation/goldens/macos/profile_edit_screen_loading.png)（ライト）
  - **エラー状態**: [📷 画像を表示 (profile_edit_screen_error.png)](../test/src/features/profile/presentation/goldens/macos/profile_edit_screen_error.png)（ライト）
- **チェックポイント**:
  - 正常系（初期表示）で、画面上部に丸型のアバター領域（人物シルエットのデフォルトアイコン）およびカメラバッジアイコンが表示され、氏名やメールアドレスの入力フォームに初期データ（テスト太郎など）が入っているか。
  - ダークモード時でもアバター背景や入力フォーム、保存ボタンの視認性が保たれているか。
  - ローディング状態で中央に読み込みインジケータが表示されているか。
  - エラー状態で適切なエラーメッセージが表示されているか。
  - ※アバター画像設定済みの画像表示および切り替えロジックは、ウィジェットテスト（`profile_edit_screen_test.dart`）にて検証されています。

#### 設定画面 (SettingsScreen)

テーマモード、テーマカラー、文字サイズ、言語切り替えができる設定画面です。

- **テスト対象**: ライトモード、ダークモードの計2状態
- **チェックポイント**:
  - テーマ設定（システム、ライト、ダーク）のボタンが選択したテーマに応じてアクティブに切り替わっているか。
  - テーマカラー設定（インディゴ、ティール、オレンジ、ピンク）のチップが表示され、選択状態が分かりやすいか。
  - 文字サイズ設定（小、標準、大）のボタンと、プレビューテキスト（「文字サイズのプレビュー表示です」）が正しく配置されているか。
  - 言語設定（システム依存、日本語、英語）、法的情報（利用規約、プライバシーポリシー）、ログアウトボタン、およびアカウント削除（退会）ボタンが表示されているか。
  - ダークモード時にもスイッチや設定項目が正しく視認できるか。
  - 全カードが途切れずに確認できるよう、縦幅（1460px）が十分に確保されているか。
- **画像リンク**: [📷 画像を表示する (settings_screen.png)](../test/src/features/settings/presentation/goldens/macos/settings_screen.png)

#### アカウント削除確認ダイアログ群 (AccountDeletionDialogs)

アカウント退会操作時に段階的に表示される確認ダイアログ・処理中ダイアログです（定義元: [account_deletion_dialogs_golden_test.dart](../test/src/features/settings/presentation/widgets/account_deletion_dialogs_golden_test.dart)）。

- **テスト対象**:
  - **Step 1（影響範囲説明）**: [📷 画像を表示 (account_deletion_step1_dialog.png)](../test/src/features/settings/presentation/widgets/goldens/macos/account_deletion_step1_dialog.png)（ライト/ダークモード）
  - **Step 2（最終確認）**: [📷 画像を表示 (account_deletion_step2_dialog.png)](../test/src/features/settings/presentation/widgets/goldens/macos/account_deletion_step2_dialog.png)（ライト/ダークモード）
  - **処理中ローディング**: [📷 画像を表示 (account_deletion_processing_dialog.png)](../test/src/features/settings/presentation/widgets/goldens/macos/account_deletion_processing_dialog.png)（ライト/ダークモード）
- **チェックポイント**:
  - Step 1 で警告アイコン、赤系ハイライトボックス内の削除項目一覧、および「キャンセル」「退会手続きへ進む」ボタンが正しく表示されているか。
  - Step 2 で最終確認の赤い破壊的アクションボタン（「アカウントを完全に削除する」）がライト/ダーク双方で視認できるか。
  - 処理中ダイアログでインジケータと処理中メッセージが枠内に綺麗に収まっているか。

#### 本人確認（再認証）ダイアログ (ReauthenticateDialog)

アカウント退会前の本人確認および `requires-recent-login` 発生時に表示される再認証モーダルです（定義元: [reauthenticate_dialog_golden_test.dart](../test/src/features/settings/presentation/widgets/reauthenticate_dialog_golden_test.dart)）。

- **テスト対象**:
  - **パスワードのみ・エラーバナー表示**: [📷 画像を表示 (reauthenticate_dialog_password.png)](../test/src/features/settings/presentation/widgets/goldens/macos/reauthenticate_dialog_password.png)（計4状態: 通常 ライト/ダーク、エラー表示 ライト/ダーク）
  - **Googleのみ・両方連携タブ**: [📷 画像を表示 (reauthenticate_dialog_providers.png)](../test/src/features/settings/presentation/widgets/goldens/macos/reauthenticate_dialog_providers.png)（計4状態: Googleのみ ライト/ダーク、両方連携 ライト/ダーク）
- **チェックポイント**:
  - 対象メールアドレス表示、パスワード入力欄と表示切替アイコン、エラーバナー（`errorContainer` 背景）の文字コントラストが適切に保たれているか。
  - Google のみ連携時は Google 再認証ボタンのみが表示され、両方連携時は `SegmentedButton`（「パスワード」「Google」）が折り返しやクリップなく整列しているか。

#### 起動画面 (SplashScreen)

アプリ起動時に一瞬だけ表示されるスプラッシュ画面です。

- **テスト対象**: ライトモード、ダークモードの計2状態
- **チェックポイント**:
  - グラデーション背景の中央に、アプリタイトル「Flutter Sample App」が綺麗に配置されているか。
- **画像リンク**: [📷 画像を表示する (splash_screen.png)](../test/src/features/splash/presentation/goldens/macos/splash_screen.png)

#### ユーザー一覧画面 (UserListScreen)

API経由で取得したユーザー一覧を表示する画面です。

- **テスト対象**: ユーザーあり状態（ライト/ダーク）、ユーザーなし状態（ライト/ダーク）、検索キーワード一致・ハイライト表示（ライト/ダークモード）、検索結果0件・Clear filterボタン表示（ライト/ダークモード）、追加読み込み中（ライト/ダークモード）、追加読み込みエラー・Retryボタン表示（ライト/ダークモード）、全件取得完了表示（ライト/ダークモード）の計14状態
- **チェックポイント**:
  - ユーザーありのとき、円形アバター画像（`AppCachedImage.circle`）、名前やメールアドレス、電話番号などのカードが正しくリスト表示されているか。
  - 画面上部に 400ms デバウンス検索バーが正しく配置されているか。
  - 検索中、氏名やメールアドレスのキーワード一致箇所がハイライト色で強調されているか。
  - ユーザーなしのとき、「No users found.」というメッセージが表示されているか。
  - 検索結果が0件のとき、「No matching users.」と「Clear filter」ボタンが表示されているか。
  - 追加読み込み中（`Loading Next Page`）のとき、リスト最下部に `CircularProgressIndicator` と「Loading more users...」が表示されているか。
  - 追加読み込みエラー（`Next Page Error`）のとき、既存ユーザーカードを維持したままリスト最下部に「Failed to load more users.」と「Retry」ボタンが適切なコントラストで表示されているか。
  - 全件取得完了（`All Loaded`）のとき、リスト最下部に「All users loaded」が表示されているか。
- **画像リンク**: [📷 画像を表示する (user_list_screen.png)](../test/src/features/user/presentation/goldens/macos/user_list_screen.png)

---

### 7. 地図機能 (Map Features)

#### 7.1 地図画面 (MapScreen)

Google Maps による地図描画および現在地取得アクションボタンを表示する画面です。

- **テスト対象**: ライトモード、ダークモードの計2状態
- **チェックポイント**:
  - アッパーバーにタイトル「地図」が表示されているか。
  - 中央に地図（ダミービュー）が綺麗に描画されているか。
  - 右下に現在地を取得するフローティングアクションボタン（FAB、「現在地を取得」）が正しく配置されているか。
- **画像リンク**: [📷 画像を表示する (map_screen.png)](../test/src/features/map/presentation/goldens/macos/map_screen.png)

#### 7.2 スポット詳細ボトムシート (SpotDetailBottomSheet)

スポットピンタップ時に画面下部に表示される詳細情報モーダルウィジェットです。

- **テスト対象**: ライトモード、ダークモードの計2状態
- **チェックポイント**:
  - カテゴリバッジ（例：「観光地」）、スポット名称、評価（★）、住所、および説明が正しく表示されているか。
  - 下部にルート案内アクションボタンが正しく配置されているか。
- **画像リンク**: [📷 画像を表示する (spot_detail_bottom_sheet.png)](../test/src/features/map/presentation/goldens/macos/spot_detail_bottom_sheet.png)

#### 7.3 ルート案内カード (RouteNavigationCard)

ルート案内中に地図画面上部にオーバーレイ表示されるナビゲーション情報カードです。

- **テスト対象**: ライトモード、ダークモードの計2状態
- **チェックポイント**:
  - ナビゲーションアイコン、目的地名（例：「東京タワー」）、および案内終了（×）ボタンが表示されているか。
  - 所要時間（例：「6分」）と総移動距離（例：「3.5 km」）が分かりやすく左右に配置されているか。
- **画像リンク**: [📷 画像を表示する (route_navigation_card.png)](../test/src/features/map/presentation/goldens/macos/route_navigation_card.png)

#### 7.4 公共交通機関案内ボトムシート (TransitGuideBottomSheet)

移動手段で「公共交通」を選択した際に表示される、日本国内API制限の説明と公式Googleマップへの案内モーダルです。

- **テスト対象**: ライトモード、ダークモードの計2状態
- **チェックポイント**:
  - 電車アイコン、案内タイトル「公共交通機関のルート案内」、および丁寧な説明文が中央に表示されているか。
  - 「Googleマップで開く」アクションボタンおよび「キャンセル」ボタンが正しく配置されているか。
  - 背景色やカードの境界、テキストのコントラストがライト／ダークモードで適切に保たれているか。
- **画像リンク**: [📷 画像を表示する (transit_guide_bottom_sheet.png)](../test/src/features/map/presentation/goldens/macos/transit_guide_bottom_sheet.png)

---

### 8. アプリロック機能 (App Lock Features)

#### 8.1 パスコード設定画面 (PasscodeSetupScreen)

アプリロックの初期パスコードを設定する画面です。

- **テスト対象**: ライトモード、ダークモードの計2状態
- **チェックポイント**:
  - タイトル「パスコードの設定」、説明文、PINドット表示、および数値キーパッド（0-9、削除ボタン）が正しく配置されているか。
  - ライト／ダークモードでPINドットや数字キーのコントラストが適切に保たれているか。
- **画像リンク**: [📷 画像を表示する (passcode_setup_screen.png)](../test/src/features/app_lock/presentation/goldens/macos/passcode_setup_screen.png)

#### 8.2 パスコードロック画面 (PasscodeLockScreen)

アプリ復帰時やロック時に最前面に表示される認証画面です。

- **テスト対象**: 生体認証有効状態（ライトモード）、生体認証無効状態（ダークモード）の計2状態
- **チェックポイント**:
  - タイトル「パスコードを入力」、PINドット表示、数値キーパッドが正しく表示されているか。
  - 生体認証有効時（`isBiometricEnabled: true`）に、左下に生体認証アイコンボタン（指紋・顔認証）が表示されているか。
  - 生体認証無効時（`isBiometricEnabled: false`）に、左下の生体認証ボタンが非表示になっているか。
- **画像リンク**: [📷 画像を表示する (passcode_lock_screen.png)](../test/src/features/app_lock/presentation/goldens/macos/passcode_lock_screen.png)

---

### 9. QRコードリーダー機能 (QR Scanner Features)

#### 9.1 QRコードスキャナー画面 (QrScannerScreen)

カメラファインダーによるQRコード読み取り画面です。

- **テスト対象**:
  - **通常スキャン中**: [📷 画像を表示 (qr_scanner_screen_scanning.png)](../test/src/features/qr_scanner/presentation/goldens/macos/qr_scanner_screen_scanning.png)（ライト/ダークモード）
  - **カメラ権限エラー**: [📷 画像を表示 (qr_scanner_screen_error.png)](../test/src/features/qr_scanner/presentation/goldens/macos/qr_scanner_screen_error.png)（ライト/ダークモード）
  - **カメラ非対応（シミュレーター等）**: [📷 画像を表示 (qr_scanner_screen_unsupported.png)](../test/src/features/qr_scanner/presentation/goldens/macos/qr_scanner_screen_unsupported.png)（ライト/ダークモード）
- **チェックポイント**:
  - 通常スキャン時、スキャンガイド枠（四隅のアクセントコーナー）およびアニメーションスキャンラインが表示され、下部にフラッシュ切替・カメラ反転・アルバム選択・履歴画面へのアイコンボタンが配置されているか。
  - カメラ権限拒否時、`Icons.videocam_off`、権限エラーメッセージ（「カメラの権限が必要です」）、および「設定を開く」ボタンが中央に表示されているか。
  - シミュレーター等のカメラ非対応端末時、`Icons.no_photography`、非対応メッセージ（「カメラを利用できません」）、および「画像から読み取り」ボタンが中央に表示されているか。

#### 9.2 スキャン結果ボトムシート (QrScanResultSheet)

QRコード検出時、またはアルバム画像からQRコードを読み取った際に表示される結果モーダルです。

- **テスト対象**: URLスキャン結果（ライトモード）、通常テキストスキャン結果（ダークモード）の計2状態
- **チェックポイント**:
  - タイトル「スキャン結果」およびスキャンした文字列・URLがプレビュー表示されているか。
  - URLの場合、「開く」（外部ブラウザ起動）ボタンが表示されているか。
  - テキスト・URL共通で「コピー」ボタンと「再スキャン」ボタンが使いやすく配置されているか。
- **画像リンク**: [📷 画像を表示する (qr_scan_result_sheet.png)](../test/src/features/qr_scanner/presentation/goldens/macos/qr_scan_result_sheet.png)

#### 9.3 QRスキャン履歴画面 (QrScannerHistoryScreen)

スキャンしたQRコードの履歴（Drift SQLiteに保存）を一覧表示する画面です。

- **テスト対象**:
  - **履歴データあり**: [📷 画像を表示 (qr_scanner_history_screen_data.png)](../test/src/features/qr_scanner/presentation/goldens/macos/qr_scanner_history_screen_data.png)（ライト/ダークモード）
  - **履歴データなし（空）状態**: [📷 画像を表示 (qr_scanner_history_screen_empty.png)](../test/src/features/qr_scanner/presentation/goldens/macos/qr_scanner_history_screen_empty.png)（ライトモード）
- **チェックポイント**:
  - 履歴データがあるとき、QRコードアイコンまたは外部リンクアイコン、スキャン内容、日時が表示されているか。
  - アプリバー右上に「全削除」アイコンボタンが配置されているか。
  - 履歴が空のとき、中央に空状態の案内メッセージ（「スキャン履歴はありません」）が表示されているか。

---

### 10. 法的情報・Markdown閲覧機能 (Legal Features)

#### 10.1 利用規約画面 (LegalDocumentScreen - termsOfService)

アプリ内アセットから読み込んだ利用規約のMarkdown表示画面です。

- **テスト対象**: ライトモード、ダークモードの計2状態
- **チェックポイント**:
  - AppBarのタイトルが「利用規約」になっているか。
  - 見出し（H1, H2）、本文、箇条書きリスト、リンク、引用文のMarkdownスタイルが綺麗に適用されているか。
  - ライト／ダークモードでテキストのコントラストが確保されているか。
- **画像リンク**: [📷 画像を表示する (terms_of_service_screen.png)](../test/src/features/legal/presentation/goldens/macos/terms_of_service_screen.png)

#### 10.2 プライバシーポリシー画面 (LegalDocumentScreen - privacyPolicy)

アプリ内アセットから読み込んだプライバシーポリシーのMarkdown表示画面です。

- **テスト対象**: ライトモード、ダークモードの計2状態
- **チェックポイント**:
  - AppBarのタイトルが「プライバシーポリシー」になっているか。
  - Markdownの見出しや箇条書き、本文が正しくレンダリングされているか。
  - ダークモード時に背景色とテキスト色が適切に調和しているか。
- **画像リンク**: [📷 画像を表示する (privacy_policy_screen.png)](../test/src/features/legal/presentation/goldens/macos/privacy_policy_screen.png)

---

### 11. SNSシェア機能 (Share Features)

#### 11.1 SNSシェアデモ画面 (ShareDemoScreen)

OS標準シェアシートや特定SNSへの直接投稿を検証するデモ画面です。

- **テスト対象**: ライトモード、ダークモードの計2状態
- **チェックポイント**:
  - タイトル「SNSシェア機能」および各セクション（テキスト・URL共有、画像共有、特定SNS直接共有）のカードUIが正しく表示されているか。
  - テキスト・URL・件名入力欄および各操作ボタンが綺麗に配置されているか。
  - ダークモード時にXのボタンが白背景・黒文字に自動反転し、背景と同化せず良好なコントラストが維持されているか。
- **画像リンク**: [📷 画像を表示する (share_demo_screen.png)](../test/src/features/share/presentation/goldens/macos/share_demo_screen.png)

---

### 12. 日本語PDFレポート＆CSV出力機能 (PDF Export Features)

#### 12.1 レポート出力・プレビュー画面 (PdfExportScreen)

メモ一覧または売上集計データの日本語PDFプレビュー表示と、印刷・PDF共有・CSV共有操作を行う画面です（定義元: [pdf_export_screen_golden_test.dart](../test/src/features/pdf_export/presentation/pdf_export_screen_golden_test.dart)）。

- **テスト対象**: メモ一覧レポート（ライトモード / ダークモード）、売上集計レポート（ライトモード）の計3状態
- **チェックポイント**:
  - 上部コントロールパネルに出力対象切り替え（メモ一覧 / 売上集計）、対象範囲チップまたは期間切り替え（7日間 / 14日間）、および CSV 用 UTF-8 BOM トグルスイッチが崩れずに配置されているか。
  - 中央プレビュー領域にページ数表示（全 2 ページ）とピンチ操作案内、およびドロップシャドウ付きの A4 比率ページカードが正しく描画されているか。
  - 下部アクションバーに「印刷」「PDF共有」「CSV共有」の3ボタンが横並びで欠け・テキスト溢れなく配置され、ライト／ダーク双方で良好なコントラストが保たれているか。
- **画像リンク**: [📷 画像を表示する (pdf_export_screen.png)](../test/src/features/pdf_export/presentation/goldens/macos/pdf_export_screen.png)

---

### 13. サブスクリプション＆ペイウォール機能 (Subscription Features)

#### 13.1 ペイウォール画面 (PaywallScreen)

月額・年額プランの比較、購入・復元操作、契約状況確認、および `ProFeatureGate` 体験デモを表示する画面です（定義元: [paywall_screen_golden_test.dart](../test/src/features/subscription/presentation/paywall_screen_golden_test.dart)）。

- **テスト対象**: Free（ライト / ダーク）、Pro Active 年額（ライト / ダーク）、Expired（ライト）、Unconfigured 本番スタブ（ライト）の計 6 状態
- **チェックポイント**:
  - 上部の環境バナー（シミュレーションモード / 未接続スタブ）とヒーローカードのステータスバッジ（`Free` / `Pro` / `期限切れ`）が明確に識別できるか。
  - Free・Expired 状態では年額（おすすめ・割引バッジ付き）・月額カード、アップグレードボタン、自動更新規約の説明、復元ボタン、利用規約・プライバシーポリシーリンクが欠けなく配置されているか。
  - Pro Active 状態では加入中サマリーカード・管理ボタンと解放済み `ProFeatureGate` デモが表示され、ライト／ダーク双方で十分なコントラストが維持されているか。
- **画像リンク**: [📷 画像を表示する (paywall_screen.png)](../test/src/features/subscription/presentation/goldens/macos/paywall_screen.png)
