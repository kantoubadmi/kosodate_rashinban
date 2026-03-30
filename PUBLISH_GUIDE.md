# Google Play Store 公開手順

## 前提条件

1. **Google Play Developer アカウント**
   - https://play.google.com/console で登録（初回 $25）
   - アカウント登録後、審査に1〜2日かかる場合があります

2. **Java Development Kit (JDK)**
   - JDK 11以上が必要
   - `java -version` で確認

---

## Step 1: Firebase設定の更新

パッケージ名を `jp.kosodate.rashinban` に変更したため、Firebaseの設定を更新する必要があります。

1. [Firebase Console](https://console.firebase.google.com/) にアクセス
2. プロジェクト「kosodate-rashinban」を選択
3. 左メニューの「プロジェクトの設定」→「全般」
4. 「マイアプリ」セクションで「アプリを追加」→「Android」
5. パッケージ名に `jp.kosodate.rashinban` を入力
6. 新しい `google-services.json` をダウンロード
7. `android/app/google-services.json` を新しいファイルで置き換え

---

## Step 2: 署名キーの作成

### Windowsの場合:

```bash
keytool -genkey -v -keystore C:\Users\YOUR_USER\upload-keystore.jks -storetype JKS -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

### Mac/Linuxの場合:

```bash
keytool -genkey -v -keystore ~/upload-keystore.jks -storetype JKS -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

質問に答えてください：
- キーストアのパスワード（記録しておくこと）
- 名前、組織単位、組織名、市区町村、都道府県、国コード（JP）

⚠️ **重要**: このキーストアファイルとパスワードは絶対に失くさないでください。アプリの更新に必要です。

---

## Step 3: key.propertiesの設定

`android/key.properties.template` をコピーして `android/key.properties` を作成：

```properties
storePassword=YOUR_STORE_PASSWORD
keyPassword=YOUR_KEY_PASSWORD
keyAlias=upload
storeFile=C:\\Users\\YOUR_USER\\upload-keystore.jks
```

⚠️ **注意**: Windowsのパスは `\\` でエスケープしてください。

---

## Step 4: App Bundleのビルド

プロジェクトディレクトリで以下を実行：

```bash
# 依存関係を取得
flutter pub get

# リリースビルド
flutter build appbundle --release
```

ビルドが成功すると、以下に出力されます：
```
build/app/outputs/bundle/release/app-release.aab
```

---

## Step 5: Google Play Consoleでのアプリ作成

1. [Google Play Console](https://play.google.com/console) にアクセス
2. 「アプリを作成」をクリック
3. 以下の情報を入力：
   - **アプリ名**: 子育て羅針盤
   - **デフォルトの言語**: 日本語
   - **アプリまたはゲーム**: アプリ
   - **有料/無料**: 無料（後から有料への変更不可）

---

## Step 6: ストアの掲載情報

### 必須情報:

| 項目 | 内容 |
|------|------|
| **アプリ名** | 子育て羅針盤 |
| **簡単な説明** | 地域と繋がる子育て応援アプリ。イベント情報、成長記録、予防接種管理など |
| **詳しい説明** | （下記参照） |

### 詳しい説明（例）:

```
「子育て羅針盤」は、子育て中のママ・パパを応援する総合育児サポートアプリです。

【主な機能】
📅 イベント情報
・地域の子育てイベント、親子教室の情報をチェック
・オンライン/対面の絞り込み検索
・お気に入り登録でいつでもアクセス

📊 成長記録
・身長・体重の推移をグラフで可視化
・日々の育児日記
・発達マイルストーンの記録

💉 予防接種管理
・日本の定期予防接種スケジュールに対応
・接種済み/未接種の管理
・次回接種のお知らせ

🆘 緊急連絡先
・かかりつけ医、緊急連絡先の管理
・ワンタップで電話発信
・血液型、アレルギー情報の記録

💬 掲示板
・他のママ・パパとの情報交換
・悩み相談、アドバイスの共有

【対象】
・0歳〜6歳のお子さまを持つ保護者の方
・これから出産を迎える方
・子育て支援に関わる方
```

---

## Step 7: 画像アセット

### 必須画像:

| 種類 | サイズ | 数量 |
|------|--------|------|
| アプリアイコン | 512 x 512 px | 1枚 |
| フィーチャーグラフィック | 1024 x 500 px | 1枚 |
| スクリーンショット（携帯電話） | 最小: 320 x 320 px | 2〜8枚 |

### スクリーンショットのヒント:
- ホーム画面
- イベント一覧
- 成長グラフ
- 予防接種管理
- 育児日記

---

## Step 8: アプリの詳細設定

### プライバシーポリシー

Google Play Storeで公開するには、プライバシーポリシーが必要です。
以下の内容を含むウェブページを作成してください：

- 収集するデータの種類
- データの利用目的
- データの保存期間
- 第三者への提供について
- ユーザーの権利
- 連絡先

### コンテンツのレーティング

Play Consoleの質問票に回答して、コンテンツのレーティングを取得してください。
（子育てアプリは通常「全ユーザー対象」になります）

### ターゲット ユーザー層

- 13歳以上のユーザーを対象（子どものデータを扱うため）
- 子ども向けアプリではないことを確認

---

## Step 9: アプリのリリース

1. 「本番環境」→「リリースを作成」
2. ビルドした `.aab` ファイルをアップロード
3. リリースノートを入力（例：「初回リリース」）
4. 「リリースを確認」→「本番環境へのリリースを開始」

---

## 審査について

- 通常、審査には1〜7日かかります
- 問題があればメールで通知されます
- 初回リリースは審査が厳しい傾向があります

---

## トラブルシューティング

### ビルドエラーの場合

```bash
# クリーンビルド
flutter clean
flutter pub get
flutter build appbundle --release
```

### 署名エラーの場合

- `key.properties` のパスが正しいか確認
- パスワードが正しいか確認
- キーストアファイルが存在するか確認

### Firebase関連のエラー

- `google-services.json` が新しいパッケージ名に対応しているか確認
- Firebase Consoleで正しいアプリが登録されているか確認

---

## 参考リンク

- [Flutter公式: Android向けビルド](https://docs.flutter.dev/deployment/android)
- [Google Play Console ヘルプ](https://support.google.com/googleplay/android-developer)
- [Firebase Console](https://console.firebase.google.com/)
