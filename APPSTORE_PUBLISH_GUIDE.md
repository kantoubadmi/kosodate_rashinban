# App Store 公開ガイド - 子育て羅針盤

このガイドでは、「子育て羅針盤」アプリをApple App Storeに公開するための手順を説明します。

## 前提条件

- Apple Developer Program（年間$99）への登録
- macOSとXcode（最新版推奨）がインストールされたMac
- Apple IDとApp Store Connectへのアクセス

## 1. Apple Developer Programへの登録

1. [Apple Developer](https://developer.apple.com/programs/) にアクセス
2. 「Enroll」をクリック
3. Apple IDでサインイン（または新規作成）
4. 個人または組織として登録
5. 年間費用$99を支払い

## 2. 証明書とプロビジョニングプロファイルの作成

### 2.1 証明書署名要求（CSR）の作成

1. Macで「キーチェーンアクセス」を開く
2. メニュー: キーチェーンアクセス → 証明書アシスタント → 認証局に証明書を要求
3. メールアドレスと名前を入力
4. 「ディスクに保存」を選択
5. CSRファイルを保存

### 2.2 配布証明書の作成

1. [Apple Developer Portal](https://developer.apple.com/account/resources/certificates/list) にアクセス
2. 「+」ボタンをクリック
3. 「Apple Distribution」を選択
4. CSRファイルをアップロード
5. 証明書をダウンロードし、ダブルクリックでインストール

### 2.3 App IDの作成

1. [Identifiers](https://developer.apple.com/account/resources/identifiers/list) にアクセス
2. 「+」ボタンをクリック
3. 「App IDs」を選択 → 「App」を選択
4. 以下を入力:
   - Description: `子育て羅針盤`
   - Bundle ID: `jp.kosodate.rashinban`（Explicit）
5. Capabilitiesで以下を有効化:
   - Push Notifications
   - Sign In with Apple（必要な場合）
6. 「Continue」→「Register」

### 2.4 プロビジョニングプロファイルの作成

1. [Profiles](https://developer.apple.com/account/resources/profiles/list) にアクセス
2. 「+」ボタンをクリック
3. 「App Store Connect」を選択
4. 作成したApp ID（jp.kosodate.rashinban）を選択
5. 配布証明書を選択
6. プロファイル名を入力: `子育て羅針盤 AppStore`
7. ダウンロードし、ダブルクリックでインストール

## 3. Firebase設定の更新

### 3.1 Firebase ConsoleでiOSアプリを追加

1. [Firebase Console](https://console.firebase.google.com/) にアクセス
2. プロジェクト「kosodate-rashinban」を選択
3. 「アプリを追加」→「iOS」を選択
4. Bundle ID: `jp.kosodate.rashinban` を入力
5. アプリのニックネーム: `子育て羅針盤 iOS`
6. 「アプリを登録」をクリック
7. `GoogleService-Info.plist` をダウンロード
8. ダウンロードしたファイルで `ios/Runner/GoogleService-Info.plist` を置き換え

### 3.2 APNs設定（プッシュ通知用）

1. [Apple Developer Portal](https://developer.apple.com/account/resources/authkeys/list) で「Keys」に移動
2. 「+」で新しいキーを作成
3. 「Apple Push Notifications service (APNs)」を有効化
4. キーをダウンロード（.p8ファイル）
5. Firebase Console → プロジェクト設定 → Cloud Messagingタブ
6. 「APNs認証キー」セクションでキーをアップロード

## 4. Xcodeでのプロジェクト設定

### 4.1 プロジェクトを開く

```bash
cd /path/to/kosodate_rashinban
flutter pub get
cd ios
pod install
open Runner.xcworkspace
```

### 4.2 署名設定

1. Xcodeで「Runner」プロジェクトを選択
2. 「Signing & Capabilities」タブを選択
3. 「Team」でApple Developer Teamを選択
4. 「Automatically manage signing」のチェックを外す（推奨）
5. Provisioning Profile: 作成した「子育て羅針盤 AppStore」を選択

### 4.3 ビルド設定の確認

1. 「Build Settings」タブを選択
2. 以下を確認:
   - iOS Deployment Target: 13.0
   - Product Bundle Identifier: jp.kosodate.rashinban

## 5. アプリアイコンの設定

### 5.1 アイコン画像の準備

以下のサイズのアイコンが必要です:
- 20x20, 29x29, 40x40, 58x58, 60x60, 76x76, 80x80, 87x87, 120x120, 152x152, 167x167, 180x180, 1024x1024

### 5.2 アイコンの配置

1. `ios/Runner/Assets.xcassets/AppIcon.appiconset/` にアイコンを配置
2. または [App Icon Generator](https://appicon.co/) などのツールを使用

## 6. スクリーンショットの準備

App Store用に以下のデバイスサイズのスクリーンショットが必要:

### 必須
- iPhone 6.9インチ（iPhone 16 Pro Max）: 1320 x 2868 px
- iPhone 6.7インチ（iPhone 15 Plus等）: 1290 x 2796 px

### 推奨
- iPhone 6.5インチ（iPhone 11 Pro Max等）: 1284 x 2778 px
- iPhone 5.5インチ（iPhone 8 Plus等）: 1242 x 2208 px
- iPad Pro 12.9インチ: 2048 x 2732 px

各言語で3〜10枚のスクリーンショットを準備してください。

## 7. App Store Connectでのアプリ設定

### 7.1 新規アプリの作成

1. [App Store Connect](https://appstoreconnect.apple.com/) にアクセス
2. 「マイApp」→「+」→「新規App」
3. 以下を入力:
   - プラットフォーム: iOS
   - 名前: `子育て羅針盤`
   - プライマリ言語: 日本語
   - バンドルID: `jp.kosodate.rashinban`
   - SKU: `kosodate-rashinban-001`

### 7.2 アプリ情報の入力

#### 基本情報
- カテゴリ: ライフスタイル または 健康&フィットネス
- 副カテゴリ: ファミリー
- コンテンツ権利: 自社で権利を保有
- 年齢制限: 4+

#### バージョン情報
- スクリーンショットをアップロード
- プロモーションテキスト（170文字以内）:
  ```
  お子様の成長記録から予防接種管理まで、子育てに必要な情報を一元管理。地域のイベント情報や専門家への相談機能で、安心の子育てをサポートします。
  ```
- 説明文（4000文字以内）:
  ```
  「子育て羅針盤」は、忙しいパパママの毎日をサポートする総合子育てアプリです。

  【主な機能】

  ■ 成長記録
  身長・体重の記録とグラフ表示で、お子様の成長を見える化。

  ■ マイルストーン管理
  「初めての寝返り」「初めての言葉」など、大切な成長の瞬間を記録。

  ■ 育児日記
  日々の出来事や思い出を写真付きで記録。

  ■ 予防接種スケジュール
  予防接種の管理とリマインダー機能で接種忘れを防止。

  ■ 緊急連絡先
  かかりつけ医や緊急連絡先をすぐに確認・発信可能。

  ■ 地域イベント情報
  お住まいの地域の子育てイベント情報を配信。

  ■ 専門家相談
  育児の悩みを専門家に相談できる安心サポート。

  ■ コミュニティ
  同じ悩みを持つ保護者同士で情報交換。

  【対象】
  0歳〜6歳のお子様を持つ保護者の方

  【安心設計】
  - データはFirebaseで安全に管理
  - プライバシーに配慮した設計
  ```
- キーワード:
  ```
  子育て,育児,成長記録,予防接種,マイルストーン,日記,赤ちゃん,乳幼児,パパ,ママ
  ```
- サポートURL: （ウェブサイトURL）
- マーケティングURL: （オプション）

### 7.3 プライバシーポリシー

プライバシーポリシーのURLが必要です。以下の内容を含むページを作成:
- 収集するデータの種類
- データの使用目的
- 第三者との共有
- データの保管期間
- ユーザーの権利

### 7.4 App Privacy（データ収集について）

App Store Connectで以下を設定:
1. 「Appのプライバシー」セクションに移動
2. 収集するデータタイプを選択:
   - 連絡先情報（メールアドレス）
   - ユーザーコンテンツ（写真、投稿）
   - 使用状況データ
3. 各データの使用目的を選択

## 8. アプリのビルドとアップロード

### 8.1 リリースビルドの作成

```bash
# Flutterプロジェクトのルートで実行
flutter build ios --release
```

### 8.2 Xcodeでアーカイブ

1. Xcodeで `Runner.xcworkspace` を開く
2. スキームを「Runner」、デバイスを「Any iOS Device」に設定
3. メニュー: Product → Archive
4. アーカイブが完了したらOrganizerが開く

### 8.3 App Store Connectにアップロード

1. Organizerで作成したアーカイブを選択
2. 「Distribute App」をクリック
3. 「App Store Connect」を選択
4. 「Upload」を選択
5. オプションを確認して「Next」
6. 署名を確認して「Upload」

### 8.4 TestFlight（ベータテスト）

1. App Store Connect → 「TestFlight」タブ
2. アップロードしたビルドを選択
3. 「輸出コンプライアンス情報」を入力
4. 内部テスターまたは外部テスターを追加
5. テストを開始

## 9. 審査への提出

### 9.1 最終チェックリスト

- [ ] すべてのスクリーンショットがアップロードされている
- [ ] アプリの説明が完成している
- [ ] プライバシーポリシーURLが設定されている
- [ ] 連絡先情報が正確である
- [ ] 審査用のテストアカウント情報（必要な場合）

### 9.2 審査への提出

1. App Store Connect → 「App Store」タブ
2. バージョン情報を確認
3. 「審査へ提出」をクリック
4. 質問に回答
5. 「送信」をクリック

### 9.3 審査プロセス

- 通常1〜3日程度で審査完了
- 却下された場合は「解決センター」で理由を確認
- 必要な修正を行い再提出

## 10. よくある却下理由と対策

### 10.1 Guideline 2.1 - App Completeness
- アプリがクラッシュする
- 機能が動作しない
- **対策**: 十分なテストを行う

### 10.2 Guideline 4.2 - Minimum Functionality
- Webサイトのラッパーに過ぎない
- 機能が少なすぎる
- **対策**: ネイティブ機能を活用

### 10.3 Guideline 5.1.1 - Data Collection and Storage
- プライバシーポリシーがない
- 必要以上のデータを収集
- **対策**: 適切なプライバシーポリシーを用意

### 10.4 Guideline 2.3.3 - Accurate Metadata
- スクリーンショットが実際のアプリと異なる
- 説明が誇張されている
- **対策**: 正確な情報を記載

## 11. リリース後

### 11.1 アプリの公開

審査通過後:
1. 「バージョンのリリース」→「このバージョンを今すぐリリース」
2. または特定の日付にリリース予約

### 11.2 アップデートの公開

1. App Store Connect → 新しいバージョンを作成
2. 変更内容を「新機能」に記載
3. 新しいビルドをアップロード
4. 審査に提出

## コマンドリファレンス

```bash
# 依存関係のインストール
flutter pub get
cd ios && pod install && cd ..

# iOSビルド（リリース）
flutter build ios --release

# クリーンビルド
flutter clean
flutter pub get
cd ios && pod deintegrate && pod install && cd ..
flutter build ios --release
```

## トラブルシューティング

### Pod installエラー
```bash
cd ios
pod deintegrate
pod cache clean --all
pod install --repo-update
```

### 署名エラー
1. Xcodeで「Automatically manage signing」を一度有効にしてから無効に
2. プロビジョニングプロファイルを再ダウンロード
3. キーチェーンアクセスで古い証明書を削除

### アーカイブエラー
1. Product → Clean Build Folder
2. DerivedDataを削除: `rm -rf ~/Library/Developer/Xcode/DerivedData`
3. 再度ビルド

## サポート

- [Apple Developer Documentation](https://developer.apple.com/documentation/)
- [App Store Connect Help](https://help.apple.com/app-store-connect/)
- [Flutter iOS Deployment](https://docs.flutter.dev/deployment/ios)

---

このガイドに従ってアプリを公開してください。不明な点があればApple Developerサポートにお問い合わせください。
