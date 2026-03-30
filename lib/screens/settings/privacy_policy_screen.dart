import 'package:flutter/material.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('プライバシーポリシー'),
        backgroundColor: Theme.of(context).colorScheme.surface,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'プライバシーポリシー',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              '最終更新日: 2024年1月1日',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withOpacity(0.5),
                  ),
            ),
            const SizedBox(height: 16),
            Text(
              '子育て羅針盤（以下「本サービス」といいます）は、ユーザーの皆様のプライバシーを尊重し、個人情報の保護に努めています。本プライバシーポリシーでは、本サービスがどのような情報を収集し、どのように利用・保護するかについて説明します。',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    height: 1.6,
                  ),
            ),
            const SizedBox(height: 24),
            _buildSection(
              context,
              title: '1. 収集する情報',
              content: '''
本サービスでは、以下の情報を収集することがあります。

【アカウント情報】
- メールアドレス
- ニックネーム（表示名）
- プロフィール画像（任意）

【お子さまの情報】
- お名前
- 生年月日
- 成長記録（身長・体重など）

【利用情報】
- アプリの利用履歴
- デバイス情報（OS、機種など）
- IPアドレス

【投稿情報】
- 掲示板への投稿内容
- コメント・返信内容
''',
            ),
            _buildSection(
              context,
              title: '2. 情報の利用目的',
              content: '''
収集した情報は、以下の目的で利用します。

- 本サービスの提供・運営・改善
- ユーザーサポートの提供
- お子さまの成長記録の管理・表示
- 掲示板機能の提供
- 通知の送信（イベントリマインダー、予防接種リマインダーなど）
- サービスの利用状況の分析
- 不正利用の防止
- 利用規約違反への対応
''',
            ),
            _buildSection(
              context,
              title: '3. 情報の共有',
              content: '''
本サービスは、以下の場合を除き、ユーザーの個人情報を第三者に提供することはありません。

- ユーザーの同意がある場合
- 法令に基づく場合
- 人の生命、身体または財産の保護のために必要がある場合
- サービス提供に必要な業務委託先への提供（秘密保持契約を締結の上）

なお、掲示板に投稿された内容は、他のユーザーに公開されます。個人を特定できる情報の投稿はお控えください。
''',
            ),
            _buildSection(
              context,
              title: '4. 情報の保護',
              content: '''
本サービスは、収集した個人情報を適切に管理し、不正アクセス、紛失、破壊、改ざん、漏洩などを防止するため、以下のセキュリティ対策を実施しています。

- SSL/TLS暗号化通信の使用
- アクセス権限の管理
- 定期的なセキュリティ監査
- ファイアウォールの設置
''',
            ),
            _buildSection(
              context,
              title: '5. Cookieの使用',
              content: '''
本サービスでは、サービスの利便性向上のためにCookieを使用することがあります。Cookieの使用を希望されない場合は、ブラウザの設定で無効にすることができますが、一部の機能が利用できなくなる場合があります。
''',
            ),
            _buildSection(
              context,
              title: '6. お子さまの情報の取り扱い',
              content: '''
本サービスでは、お子さまの成長記録機能を提供するため、お子さまに関する情報を収集します。これらの情報は、保護者であるユーザーのみがアクセスでき、ユーザーの同意なく第三者に開示されることはありません。

お子さまの情報は、ユーザーがいつでも編集・削除することができます。
''',
            ),
            _buildSection(
              context,
              title: '7. ユーザーの権利',
              content: '''
ユーザーは、ご自身の個人情報について、以下の権利を有しています。

- 個人情報へのアクセス権
- 個人情報の訂正・更新権
- 個人情報の削除権
- 個人情報の処理に対する異議申立権

これらの権利を行使する場合は、アプリ内の設定画面から操作するか、お問い合わせフォームからご連絡ください。
''',
            ),
            _buildSection(
              context,
              title: '8. データの保存期間',
              content: '''
ユーザーの個人情報は、アカウントが有効な間、またはサービス提供に必要な期間保存されます。アカウント削除をご希望の場合は、お問い合わせフォームからご連絡ください。削除後は、法令で定められた期間を除き、個人情報は削除されます。
''',
            ),
            _buildSection(
              context,
              title: '9. プライバシーポリシーの変更',
              content: '''
本プライバシーポリシーは、必要に応じて変更されることがあります。重要な変更がある場合は、アプリ内通知またはメールでお知らせします。変更後も本サービスを継続して利用された場合、変更後のプライバシーポリシーに同意したものとみなします。
''',
            ),
            _buildSection(
              context,
              title: '10. お問い合わせ',
              content: '''
本プライバシーポリシーに関するお問い合わせは、以下の連絡先までお願いいたします。

メール: privacy@kosodate-rashinban.example.com
''',
            ),
            const SizedBox(height: 32),
            Center(
              child: Text(
                '以上',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(
    BuildContext context, {
    required String title,
    required String content,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 8),
          Text(
            content.trim(),
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  height: 1.6,
                ),
          ),
        ],
      ),
    );
  }
}
