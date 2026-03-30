import axios from 'axios';
import * as cheerio from 'cheerio';
import { EventData } from '../services/firestore';

/**
 * 子育て支援センター・自治体サイトからイベント情報を収集
 *
 * 注意: 実際のスクレイピングを行う場合は、各サイトの利用規約を確認してください。
 * このコードは構造のサンプルであり、実際のサイトに対応させる場合は
 * 各サイトのHTML構造に合わせて調整が必要です。
 */

/**
 * 自治体・子育て支援サイトの設定
 */
interface SiteConfig {
  name: string;
  url: string;
  prefecture: string;
  enabled: boolean;
  // セレクタ設定（サイトごとに異なる）
  selectors?: {
    eventList: string;
    title: string;
    date: string;
    description: string;
    location: string;
  };
}

/**
 * サイト設定一覧
 * 実際に利用する場合は、各自治体のオープンデータAPIを使用することを推奨
 */
const SITE_CONFIGS: SiteConfig[] = [
  {
    name: '埼玉県子育て支援（サンプル）',
    url: '', // 実際のURLを設定
    prefecture: '埼玉県',
    enabled: false, // 実装完了後にtrueに
  },
  {
    name: '東京都子育て支援（サンプル）',
    url: '',
    prefecture: '東京都',
    enabled: false,
  },
  // 他の自治体を追加
];

/**
 * 子育て支援サイトからイベントを収集
 * @param prefecture 対象の都道府県
 */
export async function collectKokoseiEvents(prefecture: string): Promise<EventData[]> {
  const events: EventData[] = [];

  // 該当する都道府県の設定を検索
  const config = SITE_CONFIGS.find(
    c => c.prefecture === prefecture && c.enabled
  );

  if (!config) {
    // 設定がない場合はサンプルイベントを生成（開発用）
    return generateSampleEvents(prefecture);
  }

  try {
    const response = await axios.get(config.url, {
      headers: {
        'User-Agent': 'KosodateRashinban/1.0 (Event Collector)',
      },
      timeout: 10000,
    });

    const $ = cheerio.load(response.data);

    // サイトの構造に応じてイベントを抽出
    // 以下はサンプル実装（実際のサイト構造に合わせて調整が必要）
    if (config.selectors) {
      $(config.selectors.eventList).each((_, element) => {
        const title = $(element).find(config.selectors!.title).text().trim();
        const dateStr = $(element).find(config.selectors!.date).text().trim();
        const description = $(element).find(config.selectors!.description).text().trim();
        const location = $(element).find(config.selectors!.location).text().trim();

        if (title && dateStr) {
          const eventDate = parseJapaneseDate(dateStr);
          if (eventDate) {
            events.push({
              title,
              description,
              facilityName: location || '未定',
              latitude: 0,
              longitude: 0,
              address: location,
              prefecture: config.prefecture,
              city: null,
              eventDate,
              tags: ['自治体イベント'],
              ageRange: '0〜6歳',
              isOnline: false,
              sourceUrl: config.url,
              sourceName: config.name,
              createdAt: new Date(),
              updatedAt: new Date(),
            });
          }
        }
      });
    }

    console.log(`${config.name}: Collected ${events.length} events`);
  } catch (error) {
    console.error(`Error collecting from ${config.name}:`, error);
  }

  return events;
}

/**
 * 日本語の日付文字列をパース
 */
function parseJapaneseDate(dateStr: string): Date | null {
  try {
    // パターン1: 2024年1月15日
    const pattern1 = dateStr.match(/(\d{4})年(\d{1,2})月(\d{1,2})日/);
    if (pattern1) {
      return new Date(
        parseInt(pattern1[1]),
        parseInt(pattern1[2]) - 1,
        parseInt(pattern1[3])
      );
    }

    // パターン2: 1/15（当年と仮定）
    const pattern2 = dateStr.match(/(\d{1,2})\/(\d{1,2})/);
    if (pattern2) {
      const now = new Date();
      return new Date(
        now.getFullYear(),
        parseInt(pattern2[1]) - 1,
        parseInt(pattern2[2])
      );
    }

    // パターン3: ISO形式
    const isoDate = new Date(dateStr);
    if (!isNaN(isoDate.getTime())) {
      return isoDate;
    }

    return null;
  } catch {
    return null;
  }
}

/**
 * サンプルイベントを生成（開発・テスト用）
 * 実際の運用では、オープンデータAPIやRSSフィードを使用
 */
function generateSampleEvents(prefecture: string): EventData[] {
  const now = new Date();
  const events: EventData[] = [];

  // 都道府県ごとのサンプルデータ
  const prefectureData: Record<string, { cities: string[]; facilities: string[] }> = {
    '埼玉県': {
      cities: ['川口市', 'さいたま市', '川越市', '所沢市', '越谷市'],
      facilities: ['子育て支援センター', '公民館', '図書館', '児童館', '市民センター'],
    },
    '東京都': {
      cities: ['世田谷区', '練馬区', '大田区', '杉並区', '板橋区'],
      facilities: ['子ども家庭支援センター', '区民センター', '図書館', '児童館'],
    },
    '神奈川県': {
      cities: ['横浜市', '川崎市', '相模原市', '藤沢市', '横須賀市'],
      facilities: ['地域子育て支援拠点', '公民館', 'こどもログハウス', '地区センター'],
    },
    '大阪府': {
      cities: ['大阪市', '堺市', '東大阪市', '枚方市', '豊中市'],
      facilities: ['子育て支援センター', '市民センター', '図書館', 'つどいの広場'],
    },
    '愛知県': {
      cities: ['名古屋市', '豊田市', '岡崎市', '一宮市', '豊橋市'],
      facilities: ['子育て支援センター', '公民館', '生涯学習センター', '児童館'],
    },
    '福岡県': {
      cities: ['福岡市', '北九州市', '久留米市', '飯塚市', '大牟田市'],
      facilities: ['子育て支援センター', '公民館', '市民センター', '児童館'],
    },
  };

  const data = prefectureData[prefecture];
  if (!data) {
    return [];
  }

  // イベントテンプレート
  const eventTemplates = [
    { title: '親子リトミック教室', tags: ['リトミック', '音楽', '親子'], ageRange: '0〜3歳' },
    { title: '絵本の読み聞かせ会', tags: ['絵本', '読み聞かせ'], ageRange: '1〜5歳' },
    { title: 'ベビーマッサージ体験', tags: ['ベビーマッサージ', 'スキンシップ'], ageRange: '0〜1歳' },
    { title: '子育て相談会', tags: ['相談', '育児相談'], ageRange: '0〜6歳' },
    { title: '親子で工作教室', tags: ['工作', '親子'], ageRange: '2〜6歳' },
    { title: 'ママのためのヨガ教室', tags: ['ヨガ', 'リフレッシュ', '託児あり'], ageRange: '0〜3歳' },
    { title: '離乳食講座', tags: ['離乳食', '栄養'], ageRange: '5ヶ月〜1歳半' },
    { title: 'パパと遊ぼう！', tags: ['パパ', '親子', '運動'], ageRange: '1〜4歳' },
  ];

  // 各都市につき1〜2件のイベントを生成
  for (const city of data.cities) {
    const numEvents = Math.floor(Math.random() * 2) + 1;

    for (let i = 0; i < numEvents; i++) {
      const template = eventTemplates[Math.floor(Math.random() * eventTemplates.length)];
      const facility = data.facilities[Math.floor(Math.random() * data.facilities.length)];
      const daysFromNow = Math.floor(Math.random() * 14) + 1;
      const eventDate = new Date(now);
      eventDate.setDate(eventDate.getDate() + daysFromNow);

      events.push({
        title: template.title,
        description: `${city}${facility}で開催される${template.title}です。お気軽にご参加ください。`,
        facilityName: `${city}${facility}`,
        latitude: 0,
        longitude: 0,
        address: `${prefecture}${city}`,
        prefecture: prefecture,
        city: city,
        eventDate: eventDate,
        tags: template.tags,
        ageRange: template.ageRange,
        isOnline: false,
        isFree: Math.random() > 0.3, // 70%の確率で無料
        sourceUrl: undefined,
        sourceName: 'sample',
        createdAt: new Date(),
        updatedAt: new Date(),
      });
    }
  }

  console.log(`Generated ${events.length} sample events for ${prefecture}`);
  return events;
}
