# 子育て羅針盤

地域と繋がる子育て応援アプリ

## 概要

子育て羅針盤は、子育て中の保護者をサポートするためのモバイルアプリケーションです。お子さまの成長記録、地域のイベント情報、保護者同士のコミュニティ機能を提供し、日々の子育てを応援します。

## 主な機能

### 成長記録
- **身長・体重の記録**: お子さまの成長データを記録し、グラフで可視化
- **マイルストーン**: 「初めての寝返り」「初めての言葉」など、発達の節目を記録
- **育児日記**: 日々の出来事や思い出を記録

### 健康管理
- **予防接種スケジュール**: 接種履歴の管理と次回接種の確認
- **緊急連絡先**: かかりつけ医や緊急時の連絡先を一元管理

### 地域情報
- **イベント検索**: お住まいの地域で開催される子育てイベントを検索
- **オンライン/オフライン対応**: 参加形式でフィルタリング可能

### コミュニティ
- **掲示板**: 子育ての悩みや情報を共有
- **いいね・返信機能**: 他の保護者との交流

## 技術スタック

- **フレームワーク**: Flutter 3.x
- **バックエンド**: Firebase (Authentication, Cloud Firestore)
- **状態管理**: Provider
- **グラフ描画**: fl_chart
- **対応プラットフォーム**: iOS, Android, Web

## プロジェクト構成

```
lib/
├── main.dart                 # アプリケーションエントリーポイント
├── firebase_options.dart     # Firebase設定
├── models/                   # データモデル
│   ├── user_model.dart
│   ├── child_model.dart
│   ├── record_model.dart
│   ├── forum_post_model.dart
│   ├── event_model.dart
│   ├── vaccination_model.dart
│   ├── milestone_model.dart
│   ├── diary_model.dart
│   └── emergency_info_model.dart
├── providers/                # 状態管理
│   ├── auth_provider.dart
│   ├── record_provider.dart
│   ├── forum_provider.dart
│   ├── event_provider.dart
│   ├── vaccination_provider.dart
│   ├── milestone_provider.dart
│   ├── diary_provider.dart
│   └── emergency_info_provider.dart
├── screens/                  # 画面
│   ├── home_screen.dart
│   ├── map_screen.dart
│   ├── forum_screen.dart
│   ├── record_screen.dart
│   ├── profile_screen.dart
│   └── auth/
│       ├── login_screen.dart
│       └── register_screen.dart
├── services/                 # 外部サービス連携
│   ├── auth_service.dart
│   ├── firestore_service.dart
│   └── event_fetch_service.dart
└── utils/                    # ユーティリティ
    ├── theme.dart
    └── japan_regions.dart
```

## セットアップ

### 必要な環境

- Flutter SDK 3.0.0以上
- Dart SDK 3.0.0以上
- Firebase プロジェクト

### インストール手順

1. リポジトリをクローン
```bash
git clone <repository-url>
cd kosodate_rashinban
```

2. 依存パッケージをインストール
```bash
flutter pub get
```

3. Firebase設定
   - Firebase Consoleでプロジェクトを作成
   - `flutterfire configure` を実行して `firebase_options.dart` を生成

4. アプリを実行
```bash
flutter run
```

## 認証方式

- メールアドレス/パスワード認証
- Googleアカウント認証
- Apple ID認証 (iOS)

## ライセンス

This project is private and not licensed for public use.
