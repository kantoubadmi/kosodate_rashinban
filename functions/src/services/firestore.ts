import * as admin from 'firebase-admin';

/**
 * イベントデータの型定義
 */
export interface EventData {
  id?: string;
  title: string;
  description: string;
  facilityName: string;
  latitude: number;
  longitude: number;
  address: string;
  prefecture: string | null;
  city: string | null;
  eventDate: Date;
  eventEndDate?: Date;
  imageUrl?: string;
  tags: string[];
  ageRange: string;
  isOnline: boolean;
  isFree?: boolean;
  capacity?: number;
  sourceUrl?: string;
  sourceName: string;
  createdAt: Date;
  updatedAt: Date;
}

/**
 * イベントをFirestoreに保存
 */
export async function saveEventsToFirestore(events: EventData[]): Promise<void> {
  const db = admin.firestore();
  const batch = db.batch();
  const eventsRef = db.collection('events');

  let batchCount = 0;
  const BATCH_LIMIT = 500; // Firestoreのバッチ制限

  for (const event of events) {
    // 既存のイベントをチェック（sourceUrlで重複判定）
    if (event.sourceUrl) {
      const existingQuery = await eventsRef
        .where('sourceUrl', '==', event.sourceUrl)
        .limit(1)
        .get();

      if (!existingQuery.empty) {
        // 既存のイベントを更新
        const docRef = existingQuery.docs[0].ref;
        batch.update(docRef, {
          ...eventToFirestore(event),
          updatedAt: admin.firestore.FieldValue.serverTimestamp(),
        });
      } else {
        // 新規イベントを追加
        const newDocRef = eventsRef.doc();
        batch.set(newDocRef, {
          ...eventToFirestore(event),
          createdAt: admin.firestore.FieldValue.serverTimestamp(),
          updatedAt: admin.firestore.FieldValue.serverTimestamp(),
        });
      }
    } else {
      // sourceUrlがない場合は新規追加
      const newDocRef = eventsRef.doc();
      batch.set(newDocRef, {
        ...eventToFirestore(event),
        createdAt: admin.firestore.FieldValue.serverTimestamp(),
        updatedAt: admin.firestore.FieldValue.serverTimestamp(),
      });
    }

    batchCount++;

    // バッチ制限に達したらコミット
    if (batchCount >= BATCH_LIMIT) {
      await batch.commit();
      batchCount = 0;
    }
  }

  // 残りをコミット
  if (batchCount > 0) {
    await batch.commit();
  }

  console.log(`Saved ${events.length} events to Firestore`);
}

/**
 * 古いイベントを削除（開催日が過ぎたもの）
 */
export async function cleanupOldEvents(): Promise<void> {
  const db = admin.firestore();
  const eventsRef = db.collection('events');

  // 30日以上前のイベントを削除
  const thirtyDaysAgo = new Date();
  thirtyDaysAgo.setDate(thirtyDaysAgo.getDate() - 30);

  const oldEventsQuery = await eventsRef
    .where('eventDate', '<', thirtyDaysAgo)
    .get();

  if (oldEventsQuery.empty) {
    console.log('No old events to cleanup');
    return;
  }

  const batch = db.batch();
  oldEventsQuery.docs.forEach(doc => {
    batch.delete(doc.ref);
  });

  await batch.commit();
  console.log(`Deleted ${oldEventsQuery.size} old events`);
}

/**
 * イベントデータをFirestore形式に変換
 */
function eventToFirestore(event: EventData): Record<string, any> {
  return {
    title: event.title,
    description: event.description,
    facilityName: event.facilityName,
    latitude: event.latitude,
    longitude: event.longitude,
    address: event.address,
    prefecture: event.prefecture,
    city: event.city,
    eventDate: admin.firestore.Timestamp.fromDate(event.eventDate),
    eventEndDate: event.eventEndDate
      ? admin.firestore.Timestamp.fromDate(event.eventEndDate)
      : null,
    imageUrl: event.imageUrl || null,
    tags: event.tags,
    ageRange: event.ageRange,
    isOnline: event.isOnline,
    isFree: event.isFree ?? true,
    capacity: event.capacity || null,
    sourceUrl: event.sourceUrl || null,
    sourceName: event.sourceName,
  };
}

/**
 * 都道府県から地域を推定
 */
export function inferRegionFromAddress(address: string): { prefecture: string | null; city: string | null } {
  // 都道府県パターン
  const prefecturePatterns = [
    /^(北海道)/,
    /^(東京都)/,
    /^(大阪府|京都府)/,
    /^(.+?県)/,
  ];

  let prefecture: string | null = null;
  let city: string | null = null;

  for (const pattern of prefecturePatterns) {
    const match = address.match(pattern);
    if (match) {
      prefecture = match[1];
      break;
    }
  }

  if (prefecture) {
    // 市区町村を抽出
    const addressWithoutPref = address.replace(prefecture, '');
    const cityMatch = addressWithoutPref.match(/^(.+?[市区町村])/);
    if (cityMatch) {
      city = cityMatch[1];
    }
  }

  return { prefecture, city };
}
