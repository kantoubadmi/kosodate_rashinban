import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../providers/auth_provider.dart';
import '../providers/emergency_info_provider.dart';
import '../models/emergency_info_model.dart';
import '../models/child_model.dart';

class EmergencyInfoScreen extends StatefulWidget {
  const EmergencyInfoScreen({super.key});

  @override
  State<EmergencyInfoScreen> createState() => _EmergencyInfoScreenState();
}

class _EmergencyInfoScreenState extends State<EmergencyInfoScreen> {
  String? _selectedChildId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<EmergencyInfoProvider>().loadInfo();
    });
  }

  Future<void> _makePhoneCall(String phoneNumber) async {
    final Uri launchUri = Uri(
      scheme: 'tel',
      path: phoneNumber,
    );
    if (await canLaunchUrl(launchUri)) {
      await launchUrl(launchUri);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('緊急連絡先・医療情報'),
        backgroundColor: Theme.of(context).colorScheme.surface,
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () {
              final children = context.read<AuthProvider>().children;
              if (children.isNotEmpty && _selectedChildId != null) {
                final child = children.firstWhere((c) => c.id == _selectedChildId);
                _showEditDialog(context, child);
              }
            },
          ),
        ],
      ),
      body: Consumer2<AuthProvider, EmergencyInfoProvider>(
        builder: (context, authProvider, emergencyProvider, _) {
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
          final info = emergencyProvider.getInfoForChild(selectedChild.id);

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Child selector
                if (children.length > 1)
                  DropdownButtonFormField<String>(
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
                const SizedBox(height: 24),

                // Emergency card
                _buildEmergencyCard(context, selectedChild, info),
                const SizedBox(height: 16),

                // Medical info
                _buildMedicalInfo(context, selectedChild, info),
                const SizedBox(height: 16),

                // Emergency contacts
                _buildEmergencyContacts(context, selectedChild, info, emergencyProvider),
                const SizedBox(height: 16),

                // Notes
                if (info?.notes != null && info!.notes!.isNotEmpty)
                  _buildNotesCard(context, info),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildEmergencyCard(
    BuildContext context,
    ChildModel child,
    EmergencyInfo? info,
  ) {
    return Card(
      color: Colors.red.shade50,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.red.shade100,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    Icons.emergency,
                    color: Colors.red.shade700,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${child.name}',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      Text(
                        child.ageDisplay,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildInfoItem(
                    context,
                    '血液型',
                    info?.bloodType ?? '未登録',
                    Icons.bloodtype,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildInfoItem(
                    context,
                    'アレルギー',
                    info?.allergies.isNotEmpty == true
                        ? info!.allergies.join(', ')
                        : 'なし',
                    Icons.warning_amber,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoItem(
    BuildContext context,
    String label,
    String value,
    IconData icon,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 16, color: Colors.red.shade700),
            const SizedBox(width: 4),
            Text(
              label,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: Colors.red.shade700,
                  ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
      ],
    );
  }

  Widget _buildMedicalInfo(
    BuildContext context,
    ChildModel child,
    EmergencyInfo? info,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.local_hospital,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  '医療情報',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ],
            ),
            const Divider(),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.business),
              title: const Text('かかりつけ医'),
              subtitle: Text(info?.regularHospital ?? '未登録'),
              trailing: info?.hospitalPhone != null
                  ? IconButton(
                      icon: const Icon(Icons.phone, color: Colors.green),
                      onPressed: () => _makePhoneCall(info!.hospitalPhone!),
                    )
                  : null,
            ),
            if (info?.medicalConditions.isNotEmpty == true) ...[
              const Divider(),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.medical_information),
                title: const Text('既往症・持病'),
                subtitle: Wrap(
                  spacing: 8,
                  children: info!.medicalConditions.map((condition) {
                    return Chip(
                      label: Text(condition),
                      backgroundColor:
                          Theme.of(context).colorScheme.surfaceContainerHighest,
                    );
                  }).toList(),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildEmergencyContacts(
    BuildContext context,
    ChildModel child,
    EmergencyInfo? info,
    EmergencyInfoProvider provider,
  ) {
    final contacts = info?.emergencyContacts ?? [];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.contact_phone,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  '緊急連絡先',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const Spacer(),
                TextButton.icon(
                  onPressed: () => _showAddContactDialog(context, child, provider),
                  icon: const Icon(Icons.add),
                  label: const Text('追加'),
                ),
              ],
            ),
            if (contacts.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Center(
                  child: Text(
                    '緊急連絡先を登録してください',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Theme.of(context)
                              .colorScheme
                              .onSurface
                              .withOpacity(0.5),
                        ),
                  ),
                ),
              )
            else
              ...contacts.asMap().entries.map((entry) {
                final index = entry.key;
                final contact = entry.value;
                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: CircleAvatar(
                    backgroundColor:
                        Theme.of(context).colorScheme.primaryContainer,
                    child: Text(
                      contact.name.isNotEmpty ? contact.name[0] : '?',
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  title: Text(contact.name),
                  subtitle: Text('${contact.relationship} ・ ${contact.phone}'),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.phone, color: Colors.green),
                        onPressed: () => _makePhoneCall(contact.phone),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline, color: Colors.red),
                        onPressed: () async {
                          final confirm = await showDialog<bool>(
                            context: context,
                            builder: (context) => AlertDialog(
                              title: const Text('連絡先を削除'),
                              content: Text('${contact.name}を削除しますか？'),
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
                          if (confirm == true) {
                            await provider.removeEmergencyContact(child.id, index);
                          }
                        },
                      ),
                    ],
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }

  Widget _buildNotesCard(BuildContext context, EmergencyInfo info) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.note,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  'その他メモ',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(info.notes!),
          ],
        ),
      ),
    );
  }

  Future<void> _showAddContactDialog(
    BuildContext context,
    ChildModel child,
    EmergencyInfoProvider provider,
  ) async {
    final nameController = TextEditingController();
    final relationController = TextEditingController();
    final phoneController = TextEditingController();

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
                    '緊急連絡先を追加',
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
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: '名前',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: relationController,
                decoration: const InputDecoration(
                  labelText: '続柄（例：祖母、叔父）',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: phoneController,
                decoration: const InputDecoration(
                  labelText: '電話番号',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () => Navigator.pop(context, true),
                  child: const Text('追加'),
                ),
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );

    if (result == true && context.mounted) {
      if (nameController.text.isNotEmpty && phoneController.text.isNotEmpty) {
        await provider.addEmergencyContact(
          child.id,
          EmergencyContact(
            name: nameController.text,
            relationship: relationController.text.isNotEmpty
                ? relationController.text
                : '緊急連絡先',
            phone: phoneController.text,
          ),
        );
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('連絡先を追加しました')),
          );
        }
      }
    }
  }

  Future<void> _showEditDialog(BuildContext context, ChildModel child) async {
    final provider = context.read<EmergencyInfoProvider>();
    final currentInfo = provider.getInfoForChild(child.id);

    String? selectedBloodType = currentInfo?.bloodType;
    List<String> selectedAllergies = List.from(currentInfo?.allergies ?? []);
    final hospitalController = TextEditingController(
      text: currentInfo?.regularHospital ?? '',
    );
    final hospitalPhoneController = TextEditingController(
      text: currentInfo?.hospitalPhone ?? '',
    );
    final conditionsController = TextEditingController(
      text: currentInfo?.medicalConditions.join(', ') ?? '',
    );
    final notesController = TextEditingController(
      text: currentInfo?.notes ?? '',
    );

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => DraggableScrollableSheet(
          initialChildSize: 0.9,
          maxChildSize: 0.95,
          minChildSize: 0.5,
          expand: false,
          builder: (context, scrollController) => Container(
            padding: const EdgeInsets.all(24),
            child: ListView(
              controller: scrollController,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '医療情報を編集',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Blood type
                DropdownButtonFormField<String>(
                  value: selectedBloodType,
                  decoration: const InputDecoration(
                    labelText: '血液型',
                    border: OutlineInputBorder(),
                  ),
                  items: bloodTypes.map((type) {
                    return DropdownMenuItem(value: type, child: Text(type));
                  }).toList(),
                  onChanged: (value) {
                    setState(() => selectedBloodType = value);
                  },
                ),
                const SizedBox(height: 16),

                // Allergies
                Text(
                  'アレルギー',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: commonAllergies.map((allergy) {
                    final isSelected = selectedAllergies.contains(allergy);
                    return FilterChip(
                      label: Text(allergy),
                      selected: isSelected,
                      onSelected: (selected) {
                        setState(() {
                          if (selected) {
                            selectedAllergies.add(allergy);
                          } else {
                            selectedAllergies.remove(allergy);
                          }
                        });
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),

                // Hospital
                TextField(
                  controller: hospitalController,
                  decoration: const InputDecoration(
                    labelText: 'かかりつけ医',
                    border: OutlineInputBorder(),
                    hintText: '病院名',
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: hospitalPhoneController,
                  decoration: const InputDecoration(
                    labelText: '病院の電話番号',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.phone,
                ),
                const SizedBox(height: 16),

                // Conditions
                TextField(
                  controller: conditionsController,
                  decoration: const InputDecoration(
                    labelText: '既往症・持病（カンマ区切り）',
                    border: OutlineInputBorder(),
                    hintText: '例：喘息, アトピー',
                  ),
                ),
                const SizedBox(height: 16),

                // Notes
                TextField(
                  controller: notesController,
                  decoration: const InputDecoration(
                    labelText: 'その他メモ',
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 3,
                ),
                const SizedBox(height: 24),

                // Save button
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () async {
                      final conditions = conditionsController.text
                          .split(',')
                          .map((s) => s.trim())
                          .where((s) => s.isNotEmpty)
                          .toList();

                      final info = EmergencyInfo(
                        childId: child.id,
                        bloodType: selectedBloodType,
                        allergies: selectedAllergies,
                        medicalConditions: conditions,
                        regularHospital: hospitalController.text.isNotEmpty
                            ? hospitalController.text
                            : null,
                        hospitalPhone: hospitalPhoneController.text.isNotEmpty
                            ? hospitalPhoneController.text
                            : null,
                        emergencyContacts:
                            currentInfo?.emergencyContacts ?? [],
                        notes: notesController.text.isNotEmpty
                            ? notesController.text
                            : null,
                      );

                      await provider.saveInfo(info);

                      if (context.mounted) {
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('医療情報を保存しました')),
                        );
                      }
                    },
                    child: const Text('保存'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
