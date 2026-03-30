import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/auth_provider.dart';
import '../providers/vaccination_provider.dart';
import '../models/vaccination_model.dart';
import '../models/child_model.dart';

class VaccinationScreen extends StatefulWidget {
  const VaccinationScreen({super.key});

  @override
  State<VaccinationScreen> createState() => _VaccinationScreenState();
}

class _VaccinationScreenState extends State<VaccinationScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String? _selectedChildId;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);

    // Load vaccination records
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<VaccinationProvider>().loadRecords();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('予防接種スケジュール'),
        backgroundColor: Theme.of(context).colorScheme.surface,
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: '次回'),
            Tab(text: '未接種'),
            Tab(text: '接種済み'),
          ],
        ),
      ),
      body: Consumer2<AuthProvider, VaccinationProvider>(
        builder: (context, authProvider, vaccProvider, _) {
          final children = authProvider.children;

          if (children.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.child_care,
                    size: 64,
                    color: Theme.of(context).colorScheme.primary.withOpacity(0.3),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'お子さまを登録してください',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: Theme.of(context)
                              .colorScheme
                              .onSurface
                              .withOpacity(0.5),
                        ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'プロフィール画面からお子さま情報を追加できます',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Theme.of(context)
                              .colorScheme
                              .onSurface
                              .withOpacity(0.4),
                        ),
                  ),
                ],
              ),
            );
          }

          // Auto-select first child if not selected
          _selectedChildId ??= children.first.id;
          final selectedChild = children.firstWhere(
            (c) => c.id == _selectedChildId,
            orElse: () => children.first,
          );

          return Column(
            children: [
              // Child selector
              if (children.length > 1)
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: DropdownButtonFormField<String>(
                    value: _selectedChildId,
                    decoration: InputDecoration(
                      labelText: 'お子さまを選択',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      prefixIcon: const Icon(Icons.child_care),
                    ),
                    items: children.map((child) {
                      return DropdownMenuItem(
                        value: child.id,
                        child: Text('${child.name} (${child.ageDisplay})'),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() => _selectedChildId = value);
                    },
                  ),
                ),

              // Progress indicator
              _buildProgressCard(context, selectedChild, vaccProvider),

              // Tab content
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    _buildUpcomingTab(context, selectedChild, vaccProvider),
                    _buildPendingTab(context, selectedChild, vaccProvider),
                    _buildCompletedTab(context, selectedChild, vaccProvider),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildProgressCard(
    BuildContext context,
    ChildModel child,
    VaccinationProvider provider,
  ) {
    final completed = provider.getCompletedVaccinations(child.id).length;
    final total = japanVaccinationSchedule.length;
    final percentage = provider.getCompletionPercentage(child.id);

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    backgroundColor:
                        Theme.of(context).colorScheme.secondaryContainer,
                    child: Text(
                      child.name.isNotEmpty ? child.name[0] : '?',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.secondary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${child.name}さんの接種状況',
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        Text(
                          child.ageDisplay,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  Text(
                    '$percentage%',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              LinearProgressIndicator(
                value: percentage / 100,
                backgroundColor:
                    Theme.of(context).colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(4),
              ),
              const SizedBox(height: 8),
              Text(
                '$completed / $total 完了',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildUpcomingTab(
    BuildContext context,
    ChildModel child,
    VaccinationProvider provider,
  ) {
    final upcoming = provider.getUpcomingVaccinations(child.id, child.ageInMonths);

    if (upcoming.isEmpty) {
      return _buildEmptyState(
        context,
        Icons.check_circle_outline,
        '次回の予防接種はありません',
        '現在の月齢で推奨される予防接種はすべて完了しています',
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: upcoming.length,
      itemBuilder: (context, index) {
        final vaccination = upcoming[index];
        return _buildVaccinationCard(
          context,
          vaccination,
          child,
          provider,
          isCompleted: false,
          isPending: false,
        );
      },
    );
  }

  Widget _buildPendingTab(
    BuildContext context,
    ChildModel child,
    VaccinationProvider provider,
  ) {
    final pending = provider.getPendingVaccinations(child.id, child.ageInMonths);

    if (pending.isEmpty) {
      return _buildEmptyState(
        context,
        Icons.check_circle_outline,
        '未接種の予防接種はありません',
        'すべての推奨される予防接種が完了しています',
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: pending.length,
      itemBuilder: (context, index) {
        final vaccination = pending[index];
        return _buildVaccinationCard(
          context,
          vaccination,
          child,
          provider,
          isCompleted: false,
          isPending: true,
        );
      },
    );
  }

  Widget _buildCompletedTab(
    BuildContext context,
    ChildModel child,
    VaccinationProvider provider,
  ) {
    final completed = provider.getCompletedVaccinations(child.id);

    if (completed.isEmpty) {
      return _buildEmptyState(
        context,
        Icons.vaccines,
        '接種済みの予防接種はありません',
        '接種した予防接種を記録しましょう',
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: completed.length,
      itemBuilder: (context, index) {
        final vaccination = completed[index];
        return _buildVaccinationCard(
          context,
          vaccination,
          child,
          provider,
          isCompleted: true,
          isPending: false,
        );
      },
    );
  }

  Widget _buildEmptyState(
    BuildContext context,
    IconData icon,
    String title,
    String subtitle,
  ) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            size: 64,
            color: Theme.of(context).colorScheme.primary.withOpacity(0.3),
          ),
          const SizedBox(height: 16),
          Text(
            title,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
                ),
          ),
          const SizedBox(height: 8),
          Text(
            subtitle,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurface.withOpacity(0.4),
                ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildVaccinationCard(
    BuildContext context,
    VaccinationModel vaccination,
    ChildModel child,
    VaccinationProvider provider, {
    required bool isCompleted,
    required bool isPending,
  }) {
    final record = provider.getVaccinationRecord(child.id, vaccination.id);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: isCompleted
                        ? Colors.green.withOpacity(0.1)
                        : isPending
                            ? Colors.orange.withOpacity(0.1)
                            : Theme.of(context)
                                .colorScheme
                                .primaryContainer
                                .withOpacity(0.5),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    isCompleted
                        ? Icons.check_circle
                        : isPending
                            ? Icons.warning
                            : Icons.vaccines,
                    color: isCompleted
                        ? Colors.green
                        : isPending
                            ? Colors.orange
                            : Theme.of(context).colorScheme.primary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              '${vaccination.name} ${vaccination.doseDisplay}',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(fontWeight: FontWeight.bold),
                            ),
                          ),
                          if (vaccination.isRequired)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: Theme.of(context)
                                    .colorScheme
                                    .primaryContainer,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                '定期',
                                style: Theme.of(context).textTheme.labelSmall,
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        isCompleted && record != null
                            ? '接種日: ${DateFormat('yyyy/M/d').format(record.vaccinatedDate)}'
                            : '推奨時期: ${vaccination.recommendedAgeDisplay}',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Theme.of(context)
                                  .colorScheme
                                  .onSurface
                                  .withOpacity(0.6),
                            ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              vaccination.description,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            if (isPending)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.orange.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.warning_amber,
                        size: 16,
                        color: Colors.orange,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '推奨時期を過ぎています',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: Colors.orange,
                            ),
                      ),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (isCompleted)
                  TextButton.icon(
                    onPressed: () => _showDeleteConfirmDialog(
                      context,
                      child.id,
                      vaccination,
                      provider,
                    ),
                    icon: const Icon(Icons.delete_outline, size: 18),
                    label: const Text('記録を削除'),
                    style: TextButton.styleFrom(
                      foregroundColor: Colors.red,
                    ),
                  )
                else
                  FilledButton.icon(
                    onPressed: () => _showRecordDialog(
                      context,
                      child.id,
                      vaccination,
                      provider,
                    ),
                    icon: const Icon(Icons.check, size: 18),
                    label: const Text('接種を記録'),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showRecordDialog(
    BuildContext context,
    String childId,
    VaccinationModel vaccination,
    VaccinationProvider provider,
  ) async {
    DateTime selectedDate = DateTime.now();
    final memoController = TextEditingController();

    final result = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: Container(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '接種を記録',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.pop(context, false),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  '${vaccination.name} ${vaccination.doseDisplay}',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 16),
                InkWell(
                  onTap: () async {
                    final date = await showDatePicker(
                      context: context,
                      initialDate: selectedDate,
                      firstDate: DateTime(2010),
                      lastDate: DateTime.now(),
                    );
                    if (date != null) {
                      setState(() => selectedDate = date);
                    }
                  },
                  child: InputDecorator(
                    decoration: const InputDecoration(
                      labelText: '接種日',
                      border: OutlineInputBorder(),
                      suffixIcon: Icon(Icons.calendar_today),
                    ),
                    child: Text(
                      DateFormat('yyyy年M月d日').format(selectedDate),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: memoController,
                  decoration: const InputDecoration(
                    labelText: 'メモ（任意）',
                    border: OutlineInputBorder(),
                    hintText: '病院名など',
                  ),
                  maxLines: 2,
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () => Navigator.pop(context, true),
                    child: const Text('記録する'),
                  ),
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),
        ),
      ),
    );

    if (result == true && context.mounted) {
      await provider.addRecord(
        childId: childId,
        vaccinationId: vaccination.id,
        vaccinatedDate: selectedDate,
        memo: memoController.text.isNotEmpty ? memoController.text : null,
      );
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${vaccination.name}の接種を記録しました')),
        );
      }
    }
  }

  Future<void> _showDeleteConfirmDialog(
    BuildContext context,
    String childId,
    VaccinationModel vaccination,
    VaccinationProvider provider,
  ) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('記録を削除'),
        content: Text('${vaccination.name}の接種記録を削除しますか？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('キャンセル'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            child: const Text('削除'),
          ),
        ],
      ),
    );

    if (result == true && context.mounted) {
      await provider.removeRecord(childId, vaccination.id);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${vaccination.name}の記録を削除しました')),
        );
      }
    }
  }
}
