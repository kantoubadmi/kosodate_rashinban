import 'package:flutter/material.dart';

class TermsOfServiceScreen extends StatelessWidget {
  const TermsOfServiceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('利用規約'),
        backgroundColor: Theme.of(context).colorScheme.surface,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '子育て羅針盤 利用規約',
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
            const SizedBox(height: 24),
            _buildSection(
              context,
              title: '第1条（適用）',
              content: '''
本規約は、子育て羅針盤（以下「本サービス」といいます）の利用に関する条件を定めるものです。ユーザーの皆様には、本規約に同意いただいた上で、本サービスをご利用いただきます。
''',
            ),
            _buildSection(
              context,
              title: '第2条（利用登録）',
              content: '''
1. 本サービスの利用を希望する方は、本規約に同意の上、所定の方法により利用登録を行うものとします。
2. 当社は、利用登録の申請者に以下の事由があると判断した場合、利用登録の申請を承認しないことがあります。
  - 虚偽の事項を届け出た場合
  - 本規約に違反したことがある者からの申請である場合
  - その他、当社が利用登録を相当でないと判断した場合
''',
            ),
            _buildSection(
              context,
              title: '第3条（ユーザーIDおよびパスワードの管理）',
              content: '''
1. ユーザーは、自己の責任において、本サービスのユーザーIDおよびパスワードを適切に管理するものとします。
2. ユーザーは、いかなる場合にも、ユーザーIDおよびパスワードを第三者に譲渡または貸与し、もしくは第三者と共用することはできません。
3. ユーザーIDとパスワードの組み合わせが登録情報と一致してログインされた場合には、そのユーザーIDを登録しているユーザー自身による利用とみなします。
''',
            ),
            _buildSection(
              context,
              title: '第4条（禁止事項）',
              content: '''
ユーザーは、本サービスの利用にあたり、以下の行為をしてはなりません。

1. 法令または公序良俗に違反する行為
2. 犯罪行為に関連する行為
3. 当社、本サービスの他のユーザー、または第三者の知的財産権、肖像権、プライバシー、名誉その他の権利または利益を侵害する行為
4. 本サービスの運営を妨害するおそれのある行為
5. 不正アクセスをし、またはこれを試みる行為
6. 他のユーザーに関する個人情報等を収集または蓄積する行為
7. 不正な目的を持って本サービスを利用する行為
8. 本サービスの他のユーザーまたはその他の第三者に不利益、損害、不快感を与える行為
9. 他のユーザーに成りすます行為
10. 反社会的勢力等への利益供与
11. その他、当社が不適切と判断する行為
''',
            ),
            _buildSection(
              context,
              title: '第5条（本サービスの提供の停止等）',
              content: '''
1. 当社は、以下のいずれかの事由があると判断した場合、ユーザーに事前に通知することなく本サービスの全部または一部の提供を停止または中断することができるものとします。
  - 本サービスにかかるコンピュータシステムの保守点検または更新を行う場合
  - 地震、落雷、火災、停電または天災などの不可抗力により、本サービスの提供が困難となった場合
  - コンピュータまたは通信回線等が事故により停止した場合
  - その他、当社が本サービスの提供が困難と判断した場合

2. 当社は、本サービスの提供の停止または中断により、ユーザーまたは第三者が被ったいかなる不利益または損害についても、一切の責任を負わないものとします。
''',
            ),
            _buildSection(
              context,
              title: '第6条（利用制限および登録抹消）',
              content: '''
1. 当社は、ユーザーが以下のいずれかに該当する場合には、事前の通知なく、ユーザーに対して、本サービスの全部もしくは一部の利用を制限し、またはユーザーとしての登録を抹消することができるものとします。
  - 本規約のいずれかの条項に違反した場合
  - 登録事項に虚偽の事実があることが判明した場合
  - 料金等の支払債務の不履行があった場合
  - 当社からの連絡に対し、一定期間返答がない場合
  - 本サービスについて、最終の利用から一定期間利用がない場合
  - その他、当社が本サービスの利用を適当でないと判断した場合
''',
            ),
            _buildSection(
              context,
              title: '第7条（免責事項）',
              content: '''
1. 当社は、本サービスに事実上または法律上の瑕疵（安全性、信頼性、正確性、完全性、有効性、特定の目的への適合性、セキュリティなどに関する欠陥、エラーやバグ、権利侵害などを含みます。）がないことを明示的にも黙示的にも保証しておりません。
2. 当社は、本サービスに起因してユーザーに生じたあらゆる損害について一切の責任を負いません。
3. 当社は、本サービスに関して、ユーザーと他のユーザーまたは第三者との間において生じた取引、連絡または紛争等について一切責任を負いません。
''',
            ),
            _buildSection(
              context,
              title: '第8条（サービス内容の変更等）',
              content: '''
当社は、ユーザーに通知することなく、本サービスの内容を変更しまたは本サービスの提供を中止することができるものとし、これによってユーザーに生じた損害について一切の責任を負いません。
''',
            ),
            _buildSection(
              context,
              title: '第9条（利用規約の変更）',
              content: '''
1. 当社は、必要と判断した場合には、ユーザーに通知することなくいつでも本規約を変更することができるものとします。
2. 変更後の利用規約は、当社ウェブサイトに掲載したときから効力を生じるものとします。
''',
            ),
            _buildSection(
              context,
              title: '第10条（準拠法・裁判管轄）',
              content: '''
1. 本規約の解釈にあたっては、日本法を準拠法とします。
2. 本サービスに関して紛争が生じた場合には、当社の本店所在地を管轄する裁判所を専属的合意管轄とします。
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
