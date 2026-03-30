import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../utils/japan_regions.dart';

class LocationSettingsScreen extends StatefulWidget {
  const LocationSettingsScreen({super.key});

  @override
  State<LocationSettingsScreen> createState() => _LocationSettingsScreenState();
}

class _LocationSettingsScreenState extends State<LocationSettingsScreen> {
  String? _selectedPrefecture;
  String? _selectedCity;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    // Load current location from AuthProvider
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final authProvider = context.read<AuthProvider>();
      setState(() {
        _selectedPrefecture = authProvider.userPrefecture;
        _selectedCity = authProvider.userCity;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final cities = _selectedPrefecture != null
        ? JapanRegions.getCities(_selectedPrefecture!)
        : <String>[];

    return Scaffold(
      appBar: AppBar(
        title: const Text('居住地設定'),
        backgroundColor: Theme.of(context).colorScheme.surface,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Info card
          Card(
            color: Theme.of(context).colorScheme.primaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Icon(
                    Icons.info_outline,
                    color: Theme.of(context).colorScheme.onPrimaryContainer,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      '居住地を設定すると、お住まいの地域の子育てイベント情報を優先的に表示します。',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Theme.of(context)
                                .colorScheme
                                .onPrimaryContainer,
                          ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Prefecture selector
          Text(
            '都道府県',
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(
            value: _selectedPrefecture,
            decoration: const InputDecoration(
              border: OutlineInputBorder(),
              hintText: '都道府県を選択',
            ),
            items: JapanRegions.prefectures.map((prefecture) {
              return DropdownMenuItem(
                value: prefecture,
                child: Text(prefecture),
              );
            }).toList(),
            onChanged: (value) {
              setState(() {
                _selectedPrefecture = value;
                _selectedCity = null; // Reset city when prefecture changes
              });
            },
          ),
          const SizedBox(height: 24),

          // City selector
          Text(
            '市区町村',
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(
            value: _selectedCity,
            decoration: const InputDecoration(
              border: OutlineInputBorder(),
              hintText: '市区町村を選択',
            ),
            items: cities.map((city) {
              return DropdownMenuItem(
                value: city,
                child: Text(city),
              );
            }).toList(),
            onChanged: _selectedPrefecture == null
                ? null
                : (value) {
                    setState(() {
                      _selectedCity = value;
                    });
                  },
          ),
          if (_selectedPrefecture != null && cities.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                '※ リストにない場合は都道府県のみの設定でも構いません',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context)
                          .colorScheme
                          .onSurface
                          .withOpacity(0.5),
                    ),
              ),
            ),
          const SizedBox(height: 32),

          // Current location display
          if (_selectedPrefecture != null)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '設定中の居住地',
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(
                          Icons.location_on,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          _selectedCity != null
                              ? '$_selectedPrefecture $_selectedCity'
                              : _selectedPrefecture!,
                          style:
                              Theme.of(context).textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 24),

          // Save button
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: _isSaving ? null : _saveLocation,
              child: _isSaving
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('保存する'),
            ),
          ),
          const SizedBox(height: 12),

          // Clear button
          if (_selectedPrefecture != null)
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: _isSaving ? null : _clearLocation,
                child: const Text('居住地をクリア'),
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _saveLocation() async {
    setState(() => _isSaving = true);

    try {
      await context.read<AuthProvider>().updateLocation(
            prefecture: _selectedPrefecture,
            city: _selectedCity,
          );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('居住地を保存しました')),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('保存に失敗しました: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  Future<void> _clearLocation() async {
    setState(() {
      _selectedPrefecture = null;
      _selectedCity = null;
    });

    setState(() => _isSaving = true);

    try {
      await context.read<AuthProvider>().updateLocation(
            prefecture: null,
            city: null,
          );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('居住地をクリアしました')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('クリアに失敗しました: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }
}
