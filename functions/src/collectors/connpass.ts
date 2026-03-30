import axios from 'axios';
import { EventData, inferRegionFromAddress } from '../services/firestore';

/**
 * Connpass API レスポンスの型定義
 */
interface ConnpassEvent {
  event_id: number;
  title: string;
  catch: string;
  description: string;
  event_url: string;
  started_at: string;
  ended_at: string;
  limit: number | null;
  accepted: number;
  waiting: number;
  place: string | null;
  address: string | null;
  lat: number | null;
  lon: number | null;
  owner_nickname: string;
  owner_display_name: string;
}

interface ConnpassResponse {
  results_returned: number;
  results_available: number;
  results_start: number;
  events: ConnpassEvent[];
}

/**
 * 子育て関連のキーワードでフィルタリング
 */
const CHILDCARE_FILTER_KEYWORDS = [
  '子育て',
  '親子',
  '育児',
  'ベビー',
  'キッズ',
  'ママ',
  '赤ちゃん',
  '幼児',
  '保育',
  '子ども',
  '子供',
];

/**
 * 除外キーワード（IT系イベントを除外）
 */
const EXCLUDE_KEYWORDS = [
  'エンジニア',
  'プログラミング',
  'Python',
  'JavaScript',
  'React',
  'Vue',
  'AWS',
  'Docker',
  'Kubernetes',
  '機械学習',
  'AI',
  'LT大会',
  'もくもく会',
  'ハンズオン',
];

/**
 * Connpass APIからイベントを収集
 * @param keyword 検索キーワード
 * @param count 取得件数
 */
export async function collectConnpassEvents(
  keyword: string,
  count: number = 20
): Promise<EventData[]> {
  try {
    const url = 'https://connpass.com/api/v1/event/';
    const params = {
      keyword,
      count,
      order: 2, // 開催日順
    };

    const response = await axios.get<ConnpassResponse>(url, { params });
    const events = response.data.events;

    console.log(`Connpass: Found ${events.length} events for keyword "${keyword}"`);

    // 子育て関連イベントのみフィルタリング
    const filteredEvents = events.filter(event => {
      const text = `${event.title} ${event.catch} ${event.description}`.toLowerCase();

      // 除外キーワードが含まれていたら除外
      if (EXCLUDE_KEYWORDS.some(kw => text.includes(kw.toLowerCase()))) {
        return false;
      }

      // 子育て関連キーワードが含まれているか確認
      return CHILDCARE_FILTER_KEYWORDS.some(kw => text.includes(kw.toLowerCase()));
    });

    console.log(`Connpass: ${filteredEvents.length} events after filtering`);

    // EventData形式に変換
    return filteredEvents.map(event => convertConnpassEvent(event));
  } catch (error) {
    console.error('Error fetching Connpass events:', error);
    return [];
  }
}

/**
 * Connpassイベントを共通形式に変換
 */
function convertConnpassEvent(event: ConnpassEvent): EventData {
  const address = event.address || '';
  const { prefecture, city } = inferRegionFromAddress(address);

  // オンラインイベントの判定
  const isOnline = !event.place ||
    event.place.toLowerCase().includes('オンライン') ||
    event.place.toLowerCase().includes('online') ||
    event.place.toLowerCase().includes('zoom') ||
    event.place.toLowerCase().includes('teams');

  // 対象年齢を推定
  const ageRange = inferAgeRange(event.title + ' ' + event.catch);

  // タグを生成
  const tags = generateTags(event.title + ' ' + event.catch);

  return {
    title: event.title,
    description: event.catch || extractDescription(event.description),
    facilityName: event.place || 'オンライン',
    latitude: event.lat || 0,
    longitude: event.lon || 0,
    address: address,
    prefecture: isOnline ? null : prefecture,
    city: isOnline ? null : city,
    eventDate: new Date(event.started_at),
    eventEndDate: event.ended_at ? new Date(event.ended_at) : undefined,
    imageUrl: undefined,
    tags: tags,
    ageRange: ageRange,
    isOnline: isOnline,
    isFree: true, // Connpassは基本無料が多い
    capacity: event.limit || undefined,
    sourceUrl: event.event_url,
    sourceName: 'connpass',
    createdAt: new Date(),
    updatedAt: new Date(),
  };
}

/**
 * HTMLから説明文を抽出（簡易版）
 */
function extractDescription(html: string): string {
  // HTMLタグを除去
  const text = html.replace(/<[^>]+>/g, ' ').replace(/\s+/g, ' ').trim();
  // 最初の200文字を返す
  return text.substring(0, 200) + (text.length > 200 ? '...' : '');
}

/**
 * 対象年齢を推定
 */
function inferAgeRange(text: string): string {
  const lowerText = text.toLowerCase();

  if (lowerText.includes('赤ちゃん') || lowerText.includes('ベビー') || lowerText.includes('乳児')) {
    return '0〜1歳';
  }
  if (lowerText.includes('幼児')) {
    return '1〜3歳';
  }
  if (lowerText.includes('未就学')) {
    return '0〜6歳';
  }
  if (lowerText.includes('小学生')) {
    return '6〜12歳';
  }

  // デフォルト
  return '0〜6歳';
}

/**
 * タグを生成
 */
function generateTags(text: string): string[] {
  const tags: string[] = [];
  const lowerText = text.toLowerCase();

  const tagMap: Record<string, string> = {
    'リトミック': 'リトミック',
    '読み聞かせ': '読み聞かせ',
    '絵本': '絵本',
    'ヨガ': 'ヨガ',
    'マッサージ': 'マッサージ',
    '離乳食': '離乳食',
    '交流会': '交流会',
    'ワークショップ': 'ワークショップ',
    '工作': '工作',
    '音楽': '音楽',
    '運動': '運動',
    '英語': '英語',
    '無料': '無料',
    '託児': '託児あり',
  };

  for (const [keyword, tag] of Object.entries(tagMap)) {
    if (lowerText.includes(keyword.toLowerCase())) {
      tags.push(tag);
    }
  }

  // 最大5つまで
  return tags.slice(0, 5);
}
