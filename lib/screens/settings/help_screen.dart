import 'package:flutter/material.dart';

class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('ヘルプ'),
        backgroundColor: Theme.of(context).colorScheme.surface,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Search bar
          TextField(
            decoration: InputDecoration(
              hintText: 'キーワードで検索',
              prefixIcon: const Icon(Icons.search),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              filled: true,
              fillColor: Theme.of(context).colorScheme.surfaceContainerHighest,
            ),
          ),
          const SizedBox(height: 24),

          // FAQ Section
          Text(
            'よくある質問',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 12),

          _buildFaqItem(
            context,
            question: '成長記録はどのように入力しますか？',
            answer:
                'ホーム画面下部の「記録」タブを選択し、右下の「記録する」ボタンをタップします。記録の種類を選択し、必要な情報を入力して保存してください。身長・体重を記録する場合は「身長・体重」を選択すると、成長グラフにも反映されます。',
          ),
          _buildFaqItem(
            context,
            question: '成長グラフが表示されません',
            answer:
                '成長グラフを表示するには、記録画面で「身長・体重」タイプの記録を追加する必要があります。記録画面右上のグラフアイコンをタップすると成長グラフを確認できます。',
          ),
          _buildFaqItem(
            context,
            question: '子どもの情報を追加・編集するには？',
            answer:
                'プロフィール画面の「お子さま情報」セクションから、お子さまの追加や編集ができます。「お子さまを追加」ボタンをタップして、お名前と生年月日を入力してください。',
          ),
          _buildFaqItem(
            context,
            question: '掲示板に投稿するには？',
            answer:
                '掲示板画面右下の「投稿する」ボタンをタップし、タイトルと内容を入力して投稿できます。他のユーザーの投稿にはいいねやコメントをすることができます。',
          ),
          _buildFaqItem(
            context,
            question: '通知が届きません',
            answer:
                'プロフィール画面の「通知設定」から通知がオンになっているか確認してください。また、端末の設定でアプリの通知が許可されているかもご確認ください。',
          ),
          _buildFaqItem(
            context,
            question: 'アカウントを削除したい',
            answer:
                'アカウントの削除をご希望の場合は、お問い合わせフォームからご連絡ください。削除処理には数日かかる場合があります。なお、削除後はデータの復元はできませんのでご注意ください。',
          ),

          const SizedBox(height: 32),

          // Contact Section
          Text(
            'お問い合わせ',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 12),

          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.mail_outline),
                  title: const Text('メールでお問い合わせ'),
                  subtitle: const Text('support@kosodate-rashinban.example.com'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('メールアプリを開きます')),
                    );
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.chat_outlined),
                  title: const Text('チャットでお問い合わせ'),
                  subtitle: const Text('平日 9:00〜18:00'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('チャットサポートは準備中です')),
                    );
                  },
                ),
              ],
            ),
          ),

          const SizedBox(height: 32),

          // App info
          Center(
            child: Column(
              children: [
                Text(
                  '子育て羅針盤',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 4),
                Text(
                  'バージョン 1.0.0',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context)
                            .colorScheme
                            .onSurface
                            .withOpacity(0.5),
                      ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _buildFaqItem(
    BuildContext context, {
    required String question,
    required String answer,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ExpansionTile(
        title: Text(
          question,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w500,
              ),
        ),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Text(
              answer,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withOpacity(0.7),
                  ),
            ),
          ),
        ],
      ),
    );
  }
}
