import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/auth_provider.dart';
import '../providers/milestone_provider.dart';
import '../models/milestone_model.dart';
import '../models/child_model.dart';

class MilestoneScreen extends StatefulWidget {
  const MilestoneScreen({super.key});

  @override
  State<MilestoneScreen> createState() => _MilestoneScreenState();
}

class _MilestoneScreenState extends State<MilestoneScreen> {
  String? _selectedChildId;
  String _selectedCategoryId = 'all';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<MilestoneProvider>().loadRecords();
    });
  }

  IconData _getCategoryIcon(String iconName) {
    switch (iconName) {
      case 'directions_run':
        return Icons.directions_run;
      case 'chat':
        return Icons.chat;
      case 'people':
        return Icons.people;
      case 'psychology':
        return Icons.psychology;
      case 'restaurant':
        return Icons.restaurant;
      default:
        return Icons.star;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('発達マイルストーン'),
        backgroundColor: Theme.of(context).colorScheme.surface,
      ),
      body: Consumer2<AuthProvider, MilestoneProvider>(
        builder: (context, authProvider, milestoneProvider, _) {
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
                ],
              ),
            );
          }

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

              // Progress card
              _buildProgressCard(context, selectedChild, milestoneProvider),

              // Category filter
              SizedBox(
                height: 50,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: [
                    _buildCategoryChip(context, 'all', 'すべて', Icons.apps),
                    ...milestoneCategories.map((cat) => _buildCategoryChip(
                          context,
                          cat.id,
                          cat.name,
                          _getCategoryIcon(cat.icon),
                        )),
                  ],
                ),
              ),
              const SizedBox(height: 8),

              // Milestone list
              Expanded(
                child: _buildMilestoneList(
                  context,
                  selectedChild,
                  milestoneProvider,
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildCategoryChip(
    BuildContext context,
    String categoryId,
    String label,
    IconData icon,
  ) {
    final isSelected = _selectedCategoryId == categoryId;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        selected: isSelected,
        label: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16),
            const SizedBox(width: 4),
            Text(label),
          ],
        ),
        onSelected: (_) {
          setState(() => _selectedCategoryId = categoryId);
        },
      ),
    );
  }

  Widget _buildProgressCard(
    BuildContext context,
    ChildModel child,
    MilestoneProvider provider,
  ) {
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
                          '${child.name}さんの成長記録',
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
                ],
              ),
              const SizedBox(height: 16),
              // Category progress
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: milestoneCategories.map((cat) {
                  final achieved =
                      provider.getCategoryCompletionCount(child.id, cat.id);
                  final total =
                      milestones.where((m) => m.categoryId == cat.id).length;
                  return Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          _getCategoryIcon(cat.icon),
                          size: 16,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '$achieved/$total',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMilestoneList(
    BuildContext context,
    ChildModel child,
    MilestoneProvider provider,
  ) {
    List<MilestoneModel> filteredMilestones;

    if (_selectedCategoryId == 'all') {
      filteredMilestones = List.from(milestones);
    } else {
      filteredMilestones = provider.getMilestonesByCategory(_selectedCategoryId);
    }

    // Sort by typical age
    filteredMilestones.sort((a, b) =>
        a.typicalAgeMonthsMin.compareTo(b.typicalAgeMonthsMin));

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: filteredMilestones.length,
      itemBuilder: (context, index) {
        final milestone = filteredMilestones[index];
        final isAchieved = provider.isAchieved(child.id, milestone.id);
        final record = provider.getRecord(child.id, milestone.id);
        final category = milestoneCategories.firstWhere(
          (c) => c.id == milestone.categoryId,
          orElse: () => milestoneCategories.first,
        );

        return Card(
          margin: const EdgeInsets.only(bottom: 8),
          child: InkWell(
            onTap: () => _showMilestoneDialog(
              context,
              child,
              milestone,
              provider,
              isAchieved,
              record,
            ),
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: isAchieved
                          ? Colors.green.withOpacity(0.1)
                          : Theme.of(context)
                              .colorScheme
                              .surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      isAchieved
                          ? Icons.check_circle
                          : _getCategoryIcon(category.icon),
                      color: isAchieved
                          ? Colors.green
                          : Theme.of(context).colorScheme.primary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          milestone.title,
                          style: Theme.of(context)
                              .textTheme
                              .titleSmall
                              ?.copyWith(
                                fontWeight: FontWeight.bold,
                                decoration: isAchieved
                                    ? TextDecoration.lineThrough
                                    : null,
                                color: isAchieved
                                    ? Theme.of(context)
                                        .colorScheme
                                        .onSurface
                                        .withOpacity(0.5)
                                    : null,
                              ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          milestone.description,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: Theme.of(context)
                                    .colorScheme
                                    .onSurface
                                    .withOpacity(0.6),
                              ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: Theme.of(context)
                                    .colorScheme
                                    .secondaryContainer,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                category.name,
                                style:
                                    Theme.of(context).textTheme.labelSmall,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '目安: ${milestone.typicalAgeDisplay}',
                              style:
                                  Theme.of(context).textTheme.labelSmall?.copyWith(
                                        color: Theme.of(context)
                                            .colorScheme
                                            .onSurface
                                            .withOpacity(0.5),
                                      ),
                            ),
                          ],
                        ),
                        if (isAchieved && record != null) ...[
                          const SizedBox(height: 4),
                          Text(
                            '達成日: ${DateFormat('yyyy/M/d').format(record.achievedDate)}',
                            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                  color: Colors.green,
                                  fontWeight: FontWeight.w500,
                                ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  Icon(
                    Icons.chevron_right,
                    color: Theme.of(context).colorScheme.onSurface.withOpacity(0.3),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _showMilestoneDialog(
    BuildContext context,
    ChildModel child,
    MilestoneModel milestone,
    MilestoneProvider provider,
    bool isAchieved,
    MilestoneRecord? record,
  ) async {
    DateTime selectedDate = record?.achievedDate ?? DateTime.now();
    final memoController = TextEditingController(text: record?.memo);

    await showModalBottomSheet(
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
                    Expanded(
                      child: Text(
                        milestone.title,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  milestone.description,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 4),
                Text(
                  '目安時期: ${milestone.typicalAgeDisplay}',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context)
                            .colorScheme
                            .onSurface
                            .withOpacity(0.6),
                      ),
                ),
                const SizedBox(height: 24),
                if (!isAchieved) ...[
                  InkWell(
                    onTap: () async {
                      final date = await showDatePicker(
                        context: context,
                        initialDate: selectedDate,
                        firstDate: child.birthDate,
                        lastDate: DateTime.now(),
                      );
                      if (date != null) {
                        setState(() => selectedDate = date);
                      }
                    },
                    child: InputDecorator(
                      decoration: const InputDecoration(
                        labelText: '達成日',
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
                      hintText: 'その時の様子など',
                    ),
                    maxLines: 2,
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: () async {
                        await provider.addRecord(
                          childId: child.id,
                          milestoneId: milestone.id,
                          achievedDate: selectedDate,
                          memo: memoController.text.isNotEmpty
                              ? memoController.text
                              : null,
                        );
                        if (context.mounted) {
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('${milestone.title}を記録しました！'),
                            ),
                          );
                        }
                      },
                      icon: const Icon(Icons.check),
                      label: const Text('達成を記録'),
                    ),
                  ),
                ] else ...[
                  Card(
                    color: Colors.green.withOpacity(0.1),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          const Icon(Icons.check_circle, color: Colors.green),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '達成日: ${DateFormat('yyyy年M月d日').format(record!.achievedDate)}',
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleSmall
                                      ?.copyWith(fontWeight: FontWeight.bold),
                                ),
                                if (record.memo != null) ...[
                                  const SizedBox(height: 4),
                                  Text(
                                    record.memo!,
                                    style:
                                        Theme.of(context).textTheme.bodySmall,
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        final confirm = await showDialog<bool>(
                          context: context,
                          builder: (context) => AlertDialog(
                            title: const Text('記録を削除'),
                            content: const Text('この達成記録を削除しますか？'),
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
                        if (confirm == true && context.mounted) {
                          await provider.removeRecord(child.id, milestone.id);
                          if (context.mounted) {
                            Navigator.pop(context);
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('記録を削除しました')),
                            );
                          }
                        }
                      },
                      icon: const Icon(Icons.delete_outline),
                      label: const Text('記録を削除'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.red,
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 8),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
