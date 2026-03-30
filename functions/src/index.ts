import * as functions from 'firebase-functions';
import * as admin from 'firebase-admin';
import { collectConnpassEvents } from './collectors/connpass';
import { collectKokoseiEvents } from './collectors/kokoseil';
import { EventData, saveEventsToFirestore, cleanupOldEvents } from './services/firestore';

// Firebase Admin 初期化
admin.initializeApp();

/**
 * 子育てイベント収集のキーワード
 */
const CHILDCARE_KEYWORDS = [
  '子育て',
  '親子',
  '育児',
  'ベビー',
  'キッズ',
  'ママ',
  '赤ちゃん',
  '幼児',
  '乳児',
  '読み聞かせ',
  'リトミック',
];

/**
 * 収集対象の都道府県
 */
const TARGET_PREFECTURES = [
  '北海道',
  '東京都',
  '神奈川県',
  '埼玉県',
  '千葉県',
  '大阪府',
  '愛知県',
  '福岡県',
  // 必要に応じて追加
];

/**
 * 定期実行: イベント情報を収集してFirestoreに保存
 * 毎日午前6時に実行
 */
export const scheduledEventCollection = functions
  .region('asia-northeast1')
  .pubsub.schedule('0 6 * * *')
  .timeZone('Asia/Tokyo')
  .onRun(async (context) => {
    console.log('Starting scheduled event collection...');

    try {
      const allEvents: EventData[] = [];

      // 各キーワードでConnpassからイベントを収集
      for (const keyword of CHILDCARE_KEYWORDS.slice(0, 5)) { // API制限を考慮して5件に制限
        try {
          const events = await collectConnpassEvents(keyword, 20);
          allEvents.push(...events);

          // API制限を避けるため少し待機
          await sleep(1000);
        } catch (error) {
          console.error(`Error collecting events for keyword "${keyword}":`, error);
        }
      }

      // 子育て支援サイトからイベントを収集
      for (const prefecture of TARGET_PREFECTURES) {
        try {
          const events = await collectKokoseiEvents(prefecture);
          allEvents.push(...events);
        } catch (error) {
          console.error(`Error collecting events for prefecture "${prefecture}":`, error);
        }
      }

      // 重複を除去
      const uniqueEvents = removeDuplicates(allEvents);

      console.log(`Collected ${uniqueEvents.length} unique events`);

      // Firestoreに保存
      await saveEventsToFirestore(uniqueEvents);

      // 古いイベントを削除
      await cleanupOldEvents();

      console.log('Event collection completed successfully');
      return null;
    } catch (error) {
      console.error('Error in scheduled event collection:', error);
      throw error;
    }
  });

/**
 * HTTP トリガー: 手動でイベント収集を実行
 * テストやデバッグ用
 */
export const manualEventCollection = functions
  .region('asia-northeast1')
  .https.onRequest(async (req, res) => {
    // 認証チェック（本番環境では適切な認証を実装）
    const authHeader = req.headers.authorization;
    if (!authHeader || !authHeader.startsWith('Bearer ')) {
      res.status(401).json({ error: 'Unauthorized' });
      return;
    }

    try {
      const keyword = req.query.keyword as string || '子育て';
      const prefecture = req.query.prefecture as string;

      console.log(`Manual collection started: keyword=${keyword}, prefecture=${prefecture}`);

      const events: EventData[] = [];

      // Connpassから収集
      const connpassEvents = await collectConnpassEvents(keyword, 30);
      events.push(...connpassEvents);

      // 指定された都道府県のイベントを収集
      if (prefecture) {
        const prefectureEvents = await collectKokoseiEvents(prefecture);
        events.push(...prefectureEvents);
      }

      // 重複を除去
      const uniqueEvents = removeDuplicates(events);

      // Firestoreに保存
      await saveEventsToFirestore(uniqueEvents);

      res.json({
        success: true,
        message: `Collected and saved ${uniqueEvents.length} events`,
        events: uniqueEvents.slice(0, 10), // 最初の10件を返す
      });
    } catch (error) {
      console.error('Error in manual event collection:', error);
      res.status(500).json({ error: 'Internal server error' });
    }
  });

/**
 * HTTP トリガー: 初回セットアップ用のイベント収集
 * 認証なしで呼び出し可能（初回のみ使用）
 */
export const initializeEvents = functions
  .region('asia-northeast1')
  .https.onRequest(async (req, res) => {
    // CORSヘッダーを設定
    res.set('Access-Control-Allow-Origin', '*');
    res.set('Access-Control-Allow-Methods', 'GET, POST');

    if (req.method === 'OPTIONS') {
      res.status(204).send('');
      return;
    }

    try {
      console.log('Starting initial event collection...');

      const allEvents: EventData[] = [];

      // 主要キーワードでConnpassからイベントを収集
      const keywords = ['子育て', '親子', 'ベビー', 'ママ'];
      for (const keyword of keywords) {
        try {
          const events = await collectConnpassEvents(keyword, 20);
          allEvents.push(...events);
          await sleep(1000); // API制限回避
        } catch (error) {
          console.error(`Error collecting for keyword "${keyword}":`, error);
        }
      }

      // 主要都道府県のサンプルイベントを生成
      for (const prefecture of TARGET_PREFECTURES) {
        try {
          const events = await collectKokoseiEvents(prefecture);
          allEvents.push(...events);
        } catch (error) {
          console.error(`Error collecting for prefecture "${prefecture}":`, error);
        }
      }

      // 重複を除去
      const uniqueEvents = removeDuplicates(allEvents);

      console.log(`Total unique events: ${uniqueEvents.length}`);

      // Firestoreに保存
      await saveEventsToFirestore(uniqueEvents);

      res.json({
        success: true,
        message: `初期イベント収集完了: ${uniqueEvents.length}件のイベントを保存しました`,
        summary: {
          total: uniqueEvents.length,
          prefectures: [...new Set(uniqueEvents.map(e => e.prefecture).filter(Boolean))],
        },
      });
    } catch (error) {
      console.error('Error in initial event collection:', error);
      res.status(500).json({
        success: false,
        error: 'イベント収集中にエラーが発生しました',
        details: String(error),
      });
    }
  });

/**
 * HTTP トリガー: 特定の都道府県のイベントを取得
 */
export const getEventsByPrefecture = functions
  .region('asia-northeast1')
  .https.onCall(async (data, context) => {
    const { prefecture, city } = data;

    if (!prefecture) {
      throw new functions.https.HttpsError('invalid-argument', 'Prefecture is required');
    }

    try {
      const db = admin.firestore();
      let query = db.collection('events')
        .where('prefecture', '==', prefecture)
        .where('eventDate', '>=', new Date())
        .orderBy('eventDate', 'asc')
        .limit(50);

      const snapshot = await query.get();
      const events = snapshot.docs.map(doc => ({
        id: doc.id,
        ...doc.data()
      }));

      // 市区町村でフィルタリング（Firestoreの制限を回避）
      if (city) {
        return events.filter((e: any) => e.city === city || e.isOnline);
      }

      return events;
    } catch (error) {
      console.error('Error getting events by prefecture:', error);
      throw new functions.https.HttpsError('internal', 'Failed to get events');
    }
  });

/**
 * 重複イベントを除去
 */
function removeDuplicates(events: EventData[]): EventData[] {
  const seen = new Set<string>();
  return events.filter(event => {
    // タイトルと日付でユニーク判定
    const key = `${event.title}-${event.eventDate.toISOString().split('T')[0]}`;
    if (seen.has(key)) {
      return false;
    }
    seen.add(key);
    return true;
  });
}

/**
 * スリープ関数
 */
function sleep(ms: number): Promise<void> {
  return new Promise(resolve => setTimeout(resolve, ms));
}
