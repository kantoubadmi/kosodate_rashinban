# Cloud Functions - イベント収集システム

子育て羅針盤アプリのイベント情報を自動収集するCloud Functionsです。

## 機能概要

### 1. 定期イベント収集 (`scheduledEventCollection`)
- 毎日午前6時に自動実行
- Connpass APIから子育て関連イベントを収集
- 各都道府県の子育て支援サイトからイベントを収集
- 重複を除去してFirestoreに保存
- 30日以上経過したイベントを自動削除

### 2. 手動イベント収集 (`manualEventCollection`)
- HTTP経由で手動実行可能
- テストやデバッグ用

### 3. 都道府県別イベント取得 (`getEventsByPrefecture`)
- Callable Function
- アプリから直接呼び出し可能

## セットアップ

### 前提条件
- Node.js 18以上
- Firebase CLI (`npm install -g firebase-tools`)
- Firebaseプロジェクト

### 1. Firebase CLIにログイン
```bash
firebase login
```

### 2. プロジェクトを選択
```bash
firebase use your-project-id
```

### 3. 依存関係をインストール
```bash
cd functions
npm install
```

### 4. ビルド
```bash
npm run build
```

### 5. デプロイ
```bash
npm run deploy
# または
firebase deploy --only functions
```

## ローカルテスト

### エミュレータで実行
```bash
npm run serve
```

### 関数シェルで実行
```bash
npm run shell
```

## 収集ソース

### Connpass API
- 子育て関連キーワードでイベントを検索
- IT系イベントは除外フィルタで除去
- API制限を考慮して適度な間隔で実行

### 子育て支援サイト（準備中）
- 各自治体の子育て支援サイトからスクレイピング
- 現在はサンプルデータを生成
- 実運用時は各サイトの利用規約を確認

## Firestoreインデックス

以下のインデックスが必要です：

```
Collection: events
Fields: prefecture (Ascending), eventDate (Ascending)

Collection: events
Fields: sourceUrl (Ascending)

Collection: events
Fields: eventDate (Ascending)
```

## 環境変数（オプション）

`.env`ファイルを作成して設定：

```
# API認証用のシークレット（手動実行用）
API_SECRET=your-secret-key
```

## ディレクトリ構造

```
functions/
├── src/
│   ├── index.ts              # エントリーポイント
│   ├── collectors/
│   │   ├── connpass.ts       # Connpass API コレクター
│   │   └── kokoseil.ts       # 子育て支援サイトコレクター
│   └── services/
│       └── firestore.ts      # Firestore保存サービス
├── lib/                      # コンパイル済みJS（自動生成）
├── package.json
├── tsconfig.json
└── README.md
```

## 拡張方法

### 新しい収集ソースを追加

1. `src/collectors/` に新しいコレクターを作成
2. `EventData` 形式でデータを返す
3. `src/index.ts` でコレクターを呼び出し

### サンプル

```typescript
// src/collectors/mysite.ts
import { EventData } from '../services/firestore';

export async function collectMySiteEvents(): Promise<EventData[]> {
  // サイトからイベントを収集
  const events: EventData[] = [];
  // ...収集処理
  return events;
}
```

## トラブルシューティング

### デプロイエラー
- Node.jsバージョンを確認（18以上）
- `npm run build` でTypeScriptエラーがないか確認

### イベントが収集されない
- Cloud Functionsのログを確認
- APIの制限に達していないか確認

### Firestoreエラー
- インデックスが作成されているか確認
- セキュリティルールを確認

## ライセンス

MIT License
