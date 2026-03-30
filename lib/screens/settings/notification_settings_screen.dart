import 'package:flutter/material.dart';

class NotificationSettingsScreen extends StatefulWidget {
  const NotificationSettingsScreen({super.key});

  @override
  State<NotificationSettingsScreen> createState() =>
      _NotificationSettingsScreenState();
}

class _NotificationSettingsScreenState
    extends State<NotificationSettingsScreen> {
  bool _pushNotification = true;
  bool _eventReminder = true;
  bool _vaccinationReminder = true;
  bool _forumReply = true;
  bool _dailyTips = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('通知設定'),
        backgroundColor: Theme.of(context).colorScheme.surface,
      ),
      body: ListView(
        children: [
          // Main toggle
          SwitchListTile(
            title: const Text('プッシュ通知'),
            subtitle: const Text('すべての通知のオン/オフを切り替えます'),
            value: _pushNotification,
            onChanged: (value) {
              setState(() {
                _pushNotification = value;
                if (!value) {
                  _eventReminder = false;
                  _vaccinationReminder = false;
                  _forumReply = false;
                  _dailyTips = false;
                }
              });
            },
          ),
          const Divider(),

          // Section header
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Text(
              '通知の種類',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: Theme.of(context).colorScheme.primary,
                    fontWeight: FontWeight.bold,
                  ),
            ),
          ),

          // Event reminder
          SwitchListTile(
            title: const Text('イベントリマインダー'),
            subtitle: const Text('予定しているイベントの前日にお知らせします'),
            value: _eventReminder && _pushNotification,
            onChanged: _pushNotification
                ? (value) {
                    setState(() => _eventReminder = value);
                  }
                : null,
          ),

          // Vaccination reminder
          SwitchListTile(
            title: const Text('予防接種リマインダー'),
            subtitle: const Text('予防接種の予定日が近づいたらお知らせします'),
            value: _vaccinationReminder && _pushNotification,
            onChanged: _pushNotification
                ? (value) {
                    setState(() => _vaccinationReminder = value);
                  }
                : null,
          ),

          // Forum reply
          SwitchListTile(
            title: const Text('掲示板の返信'),
            subtitle: const Text('投稿に返信があったときにお知らせします'),
            value: _forumReply && _pushNotification,
            onChanged: _pushNotification
                ? (value) {
                    setState(() => _forumReply = value);
                  }
                : null,
          ),

          // Daily tips
          SwitchListTile(
            title: const Text('育児のヒント'),
            subtitle: const Text('毎日の育児に役立つ情報をお届けします'),
            value: _dailyTips && _pushNotification,
            onChanged: _pushNotification
                ? (value) {
                    setState(() => _dailyTips = value);
                  }
                : null,
          ),

          const SizedBox(height: 24),

          // Info card
          Padding(
            padding: const EdgeInsets.all(16),
            child: Card(
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Icon(
                      Icons.info_outline,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        '通知設定はデバイスの設定からも変更できます',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
