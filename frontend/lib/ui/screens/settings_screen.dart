// 设置页 - BYOK 配置(D6)
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/action.dart';
import '../../data/state/settings_provider.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  final _apiKeyCtrl = TextEditingController();
  final _baseUrlCtrl = TextEditingController();
  final _modelCtrl = TextEditingController(text: 'gpt-4o-mini');
  final _providerCtrl = TextEditingController(text: 'openai');
  bool _obscureKey = true;
  bool _initialized = false;

  @override
  void dispose() {
    _apiKeyCtrl.dispose();
    _baseUrlCtrl.dispose();
    _modelCtrl.dispose();
    _providerCtrl.dispose();
    super.dispose();
  }

  void _syncFromState(ByokConfig? config) {
    if (_initialized || config == null) return;
    _apiKeyCtrl.text = config.apiKey;
    _baseUrlCtrl.text = config.baseURL ?? '';
    _modelCtrl.text = config.model;
    _providerCtrl.text = config.provider;
    _initialized = true;
  }

  Future<void> _save() async {
    final apiKey = _apiKeyCtrl.text.trim();
    if (apiKey.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('请输入 API Key')),
      );
      return;
    }
    final config = ByokConfig(
      apiKey: apiKey,
      baseURL: _baseUrlCtrl.text.trim().isEmpty
          ? null
          : _baseUrlCtrl.text.trim(),
      model: _modelCtrl.text.trim().isEmpty
          ? 'gpt-4o-mini'
          : _modelCtrl.text.trim(),
      provider: _providerCtrl.text.trim().isEmpty
          ? 'openai'
          : _providerCtrl.text.trim(),
    );
    await ref.read(byokProvider.notifier).save(config);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('BYOK 配置已保存')),
      );
    }
  }

  Future<void> _clear() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('清除配置'),
        content: const Text('确定清除 BYOK 配置吗?清除后将无法使用 AI 对话。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('确定'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await ref.read(byokProvider.notifier).clear();
    _apiKeyCtrl.clear();
    _baseUrlCtrl.clear();
    _modelCtrl.text = 'gpt-4o-mini';
    _providerCtrl.text = 'openai';
    _initialized = false;
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('已清除 BYOK 配置')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final byokAsync = ref.watch(byokProvider);
    byokAsync.whenData(_syncFromState);

    return Scaffold(
      appBar: AppBar(title: const Text('设置')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // 说明卡片
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Icon(Icons.info_outline,
                      color: Theme.of(context).colorScheme.primary),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'BYOK 模式:密钥仅存储在本机安全区域,直接用于调用 LLM API,不会上传到任何服务器。',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          // API Key
          TextField(
            controller: _apiKeyCtrl,
            obscureText: _obscureKey,
            decoration: InputDecoration(
              labelText: 'API Key *',
              hintText: 'sk-...',
              border: const OutlineInputBorder(),
              prefixIcon: const Icon(Icons.key),
              suffixIcon: IconButton(
                icon: Icon(_obscureKey
                    ? Icons.visibility_off
                    : Icons.visibility),
                onPressed: () =>
                    setState(() => _obscureKey = !_obscureKey),
              ),
            ),
          ),
          const SizedBox(height: 12),
          // Base URL
          TextField(
            controller: _baseUrlCtrl,
            decoration: const InputDecoration(
              labelText: 'Base URL(可选)',
              hintText: 'https://api.openai.com/v1',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.link),
            ),
          ),
          const SizedBox(height: 12),
          // Model
          TextField(
            controller: _modelCtrl,
            decoration: const InputDecoration(
              labelText: '模型',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.model_training),
            ),
          ),
          const SizedBox(height: 12),
          // Provider
          TextField(
            controller: _providerCtrl,
            decoration: const InputDecoration(
              labelText: 'Provider',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.cloud),
            ),
          ),
          const SizedBox(height: 24),
          // 保存按钮
          FilledButton.icon(
            onPressed: _save,
            icon: const Icon(Icons.save),
            label: const Text('保存配置'),
          ),
          const SizedBox(height: 8),
          // 清除按钮
          OutlinedButton.icon(
            onPressed: _clear,
            icon: const Icon(Icons.delete_outline),
            label: const Text('清除配置'),
          ),
          const SizedBox(height: 24),
          // 主题模式
          Text('外观', style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 8),
          Consumer(builder: (context, ref, _) {
            final themeMode = ref.watch(themeModeProvider);
            return SegmentedButton<ThemeMode>(
              segments: const [
                ButtonSegment(
                  value: ThemeMode.system,
                  icon: Icon(Icons.auto_mode),
                  label: Text('跟随系统'),
                ),
                ButtonSegment(
                  value: ThemeMode.light,
                  icon: Icon(Icons.light_mode),
                  label: Text('浅色'),
                ),
                ButtonSegment(
                  value: ThemeMode.dark,
                  icon: Icon(Icons.dark_mode),
                  label: Text('深色'),
                ),
              ],
              selected: {themeMode},
              onSelectionChanged: (selection) {
                ref.read(themeModeProvider.notifier).set(selection.first);
              },
            );
          }),
          const SizedBox(height: 24),
          // About
          const Divider(),
          const SizedBox(height: 16),
          Text('关于',
              style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 8),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('ThinkCanvas'),
            subtitle: const Text('口袋里的可视化 AI 教师 v1.0.0'),
          ),
        ],
      ),
    );
  }
}
