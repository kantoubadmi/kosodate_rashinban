import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/record_provider.dart';
import '../models/record_model.dart';
import 'growth_chart_screen.dart';

class RecordScreen extends StatelessWidget {
  const RecordScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('成長記録'),
        backgroundColor: Theme.of(context).colorScheme.surface,
        actions: [
          IconButton(
            icon: const Icon(Icons.show_chart),
            tooltip: '成長グラフ',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const GrowthChartScreen()),
              );
            },
          ),
        ],
      ),
      body: Consumer<RecordProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.records.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.book_outlined,
                    size: 64,
                    color:
                        Theme.of(context).colorScheme.primary.withOpacity(0.3),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    '記録がありません',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: Theme.of(context)
                              .colorScheme
                              .onSurface
                              .withOpacity(0.5),
                        ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'お子さまの成長を記録しましょう',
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

          return RefreshIndicator(
            onRefresh: provider.refresh,
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: provider.records.length,
              itemBuilder: (context, index) {
                final record = provider.records[index];
                return _RecordCard(record: record);
              },
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'record_fab',
        onPressed: () => _showAddRecordDialog(context),
        icon: const Icon(Icons.add),
        label: const Text('記録する'),
      ),
    );
  }

  Future<void> _showAddRecordDialog(BuildContext context) async {
    final titleController = TextEditingController();
    final contentController = TextEditingController();
    final heightController = TextEditingController();
    final weightController = TextEditingController();
    RecordType selectedType = RecordType.memory;

    final result = await showModalBottomSheet<Map<String, dynamic>>(
      context: context,
      isScrollControlled: true,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: SingleChildScrollView(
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
                        '新しい記録',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () => Navigator.pop(context, null),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    '記録の種類',
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: RecordType.values.map((type) {
                      return ChoiceChip(
                        label: Text(_getTypeLabel(type)),
                        selected: selectedType == type,
                        onSelected: (selected) {
                          if (selected) {
                            setState(() => selectedType = type);
                          }
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: titleController,
                    decoration: InputDecoration(
                      labelText: 'タイトル',
                      hintText: selectedType == RecordType.growth
                          ? '例: 6ヶ月健診'
                          : '例: 初めてのハイハイ！',
                      border: const OutlineInputBorder(),
                    ),
                  ),
                  // Height and weight inputs for growth type
                  if (selectedType == RecordType.growth) ...[
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: heightController,
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            decoration: const InputDecoration(
                              labelText: '身長',
                              suffixText: 'cm',
                              border: OutlineInputBorder(),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextField(
                            controller: weightController,
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            decoration: const InputDecoration(
                              labelText: '体重',
                              suffixText: 'kg',
                              border: OutlineInputBorder(),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 16),
                  TextField(
                    controller: contentController,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'メモ (任意)',
                      hintText: '詳細を記録しましょう',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: () {
                        Map<String, dynamic>? metadata;
                        if (selectedType == RecordType.growth) {
                          final height = double.tryParse(heightController.text);
                          final weight = double.tryParse(weightController.text);
                          if (height != null || weight != null) {
                            metadata = {};
                            if (height != null) metadata['height'] = height;
                            if (weight != null) metadata['weight'] = weight;
                          }
                        }
                        Navigator.pop(context, {
                          'type': selectedType,
                          'title': titleController.text.trim(),
                          'content': contentController.text.trim(),
                          'metadata': metadata,
                        });
                      },
                      child: const Text('記録する'),
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    if (result != null && context.mounted) {
      final success = await context.read<RecordProvider>().addRecord(
            type: result['type'] as RecordType,
            title: result['title'] as String,
            content: (result['content'] as String).isEmpty
                ? null
                : result['content'] as String,
            recordDate: DateTime.now(),
            metadata: result['metadata'] as Map<String, dynamic>?,
          );

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(success ? '記録しました' : '記録に失敗しました'),
          ),
        );
      }
    }
  }

  String _getTypeLabel(RecordType type) {
    switch (type) {
      case RecordType.milestone:
        return '成長記録';
      case RecordType.health:
        return '健康記録';
      case RecordType.growth:
        return '身長・体重';
      case RecordType.memory:
        return '思い出';
    }
  }
}

class _RecordCard extends StatelessWidget {
  final RecordModel record;

  const _RecordCard({required this.record});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () => _showRecordOptions(context),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: _getTypeColor(record.type).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      _getTypeIcon(record.type),
                      size: 20,
                      color: _getTypeColor(record.type),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          record.typeDisplay,
                          style: Theme.of(context).textTheme.labelMedium?.copyWith(
                                color: _getTypeColor(record.type),
                              ),
                        ),
                        Text(
                          DateFormat('yyyy/M/d').format(record.recordDate),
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
                  PopupMenuButton<String>(
                    onSelected: (value) {
                      if (value == 'edit') {
                        _showEditRecordDialog(context, record);
                      } else if (value == 'delete') {
                        _showDeleteConfirmDialog(context, record);
                      }
                    },
                    itemBuilder: (context) => [
                      const PopupMenuItem(
                        value: 'edit',
                        child: Row(
                          children: [
                            Icon(Icons.edit),
                            SizedBox(width: 8),
                            Text('編集'),
                          ],
                        ),
                      ),
                      const PopupMenuItem(
                        value: 'delete',
                        child: Row(
                          children: [
                            Icon(Icons.delete, color: Colors.red),
                            SizedBox(width: 8),
                            Text('削除', style: TextStyle(color: Colors.red)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Title
              Text(
                record.title,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),

              // Content
              if (record.content != null) ...[
                const SizedBox(height: 8),
                Text(
                  record.content!,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],

              // Metadata (for growth records)
              if (record.metadata != null) ...[
                const SizedBox(height: 12),
                Row(
                  children: [
                    if (record.metadata!['height'] != null)
                      _buildMetadataChip(
                        context,
                        '身長',
                        '${record.metadata!['height']}cm',
                      ),
                    if (record.metadata!['weight'] != null) ...[
                      const SizedBox(width: 12),
                      _buildMetadataChip(
                        context,
                        '体重',
                        '${record.metadata!['weight']}kg',
                      ),
                    ],
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  void _showRecordOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.edit),
              title: const Text('編集する'),
              onTap: () {
                Navigator.pop(context);
                _showEditRecordDialog(context, record);
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete, color: Colors.red),
              title: const Text('削除する', style: TextStyle(color: Colors.red)),
              onTap: () {
                Navigator.pop(context);
                _showDeleteConfirmDialog(context, record);
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showEditRecordDialog(BuildContext context, RecordModel record) async {
    final titleController = TextEditingController(text: record.title);
    final contentController = TextEditingController(text: record.content ?? '');

    final result = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (context) => Padding(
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
                    '記録を編集',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context, false),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextField(
                controller: titleController,
                decoration: const InputDecoration(
                  labelText: 'タイトル',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: contentController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'メモ (任意)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () => Navigator.pop(context, true),
                  child: const Text('保存する'),
                ),
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );

    if (result == true && context.mounted) {
      final success = await context.read<RecordProvider>().updateRecord(
            recordId: record.id,
            title: titleController.text.trim(),
            content: contentController.text.trim().isEmpty
                ? null
                : contentController.text.trim(),
          );

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(success ? '更新しました' : '更新に失敗しました'),
          ),
        );
      }
    }
  }

  Future<void> _showDeleteConfirmDialog(BuildContext context, RecordModel record) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('記録を削除'),
        content: Text('「${record.title}」を削除しますか?\nこの操作は取り消せません。'),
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
      final success = await context.read<RecordProvider>().deleteRecord(record.id);

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(success ? '削除しました' : '削除に失敗しました'),
          ),
        );
      }
    }
  }

  Widget _buildMetadataChip(BuildContext context, String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '$label: ',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          Text(
            value,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
        ],
      ),
    );
  }

  IconData _getTypeIcon(RecordType type) {
    switch (type) {
      case RecordType.milestone:
        return Icons.star;
      case RecordType.health:
        return Icons.medical_services;
      case RecordType.growth:
        return Icons.straighten;
      case RecordType.memory:
        return Icons.photo_camera;
    }
  }

  Color _getTypeColor(RecordType type) {
    switch (type) {
      case RecordType.milestone:
        return Colors.amber;
      case RecordType.health:
        return Colors.green;
      case RecordType.growth:
        return Colors.blue;
      case RecordType.memory:
        return Colors.pink;
    }
  }
}
