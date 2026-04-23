import 'package:flutter/material.dart';
import 'package:shared/shared.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';

class InformationManagementScreen extends StatelessWidget {
  const InformationManagementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final infoService = InformationService();

    return Scaffold(
      appBar: AppBar(
        title: const Text('インフォメーション管理'),
        actions: [
          FilledButton.icon(
            onPressed: () => _showCreateDialog(context, infoService),
            icon: const Icon(Icons.add),
            label: const Text('新規作成'),
          ),
          const SizedBox(width: 16),
        ],
      ),
      body: StreamBuilder<List<InformationModel>>(
        stream: infoService.getAllInformations(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text(AppMessages.errorWithDetail(snapshot.error!)));
          }
          final items = snapshot.data ?? [];
          if (items.isEmpty) {
            return const Center(child: Text(AppMessages.noInformations));
          }
          return SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: DataTable(
              columns: const [
                DataColumn(label: Text('タイトル')),
                DataColumn(label: Text('カテゴリ')),
                DataColumn(label: Text('公開日')),
                DataColumn(label: Text('公開状態')),
                DataColumn(label: Text('操作')),
              ],
              rows: items.map((info) {
                return DataRow(cells: [
                  DataCell(
                    SizedBox(
                      width: 300,
                      child: Text(
                        info.title,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                  DataCell(_CategoryChip(category: info.category)),
                  DataCell(Text(
                    DateFormat('yyyy/MM/dd HH:mm').format(info.publishedAt),
                  )),
                  DataCell(
                    Switch(
                      value: info.isPublished,
                      onChanged: (val) =>
                          infoService.togglePublish(info.id, val),
                    ),
                  ),
                  DataCell(Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit),
                        onPressed: () =>
                            _showEditDialog(context, info, infoService),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () =>
                            _confirmDelete(context, info, infoService),
                      ),
                    ],
                  )),
                ]);
              }).toList(),
            ),
          );
        },
      ),
    );
  }

  void _showCreateDialog(
      BuildContext context, InformationService infoService) {
    final titleCtrl = TextEditingController();
    final bodyCtrl = TextEditingController();
    InformationCategory selectedCategory = InformationCategory.news;
    final uid =
        context.read<AdminAuthProvider>().currentUser?.uid ?? '';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: const Text('インフォメーション作成'),
          content: SizedBox(
            width: 600,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleCtrl,
                  decoration: const InputDecoration(labelText: 'タイトル'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: bodyCtrl,
                  maxLines: 5,
                  decoration: const InputDecoration(
                    labelText: '本文',
                    alignLabelWithHint: true,
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<InformationCategory>(
                  value: selectedCategory,
                  decoration: const InputDecoration(labelText: 'カテゴリ'),
                  items: InformationCategory.values
                      .map((c) => DropdownMenuItem(
                            value: c,
                            child: Text(_categoryLabel(c)),
                          ))
                      .toList(),
                  onChanged: (v) =>
                      setState(() => selectedCategory = v!),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('キャンセル'),
            ),
            FilledButton(
              onPressed: () async {
                final info = InformationModel(
                  id: '',
                  title: titleCtrl.text.trim(),
                  body: bodyCtrl.text.trim(),
                  category: selectedCategory,
                  publishedAt: DateTime.now(),
                  isPublished: false,
                  createdByUid: uid,
                );
                await infoService.createInformation(info);
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: const Text('作成'),
            ),
          ],
        ),
      ),
    );
  }

  void _showEditDialog(BuildContext context, InformationModel info,
      InformationService infoService) {
    final titleCtrl = TextEditingController(text: info.title);
    final bodyCtrl = TextEditingController(text: info.body);
    InformationCategory selectedCategory = info.category;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: const Text('インフォメーション編集'),
          content: SizedBox(
            width: 600,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleCtrl,
                  decoration: const InputDecoration(labelText: 'タイトル'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: bodyCtrl,
                  maxLines: 5,
                  decoration: const InputDecoration(
                    labelText: '本文',
                    alignLabelWithHint: true,
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<InformationCategory>(
                  value: selectedCategory,
                  decoration: const InputDecoration(labelText: 'カテゴリ'),
                  items: InformationCategory.values
                      .map((c) => DropdownMenuItem(
                            value: c,
                            child: Text(_categoryLabel(c)),
                          ))
                      .toList(),
                  onChanged: (v) =>
                      setState(() => selectedCategory = v!),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('キャンセル'),
            ),
            FilledButton(
              onPressed: () async {
                await infoService.updateInformation(info.id, {
                  'title': titleCtrl.text.trim(),
                  'body': bodyCtrl.text.trim(),
                  'category': selectedCategory.name,
                });
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: const Text('保存'),
            ),
          ],
        ),
      ),
    );
  }

  void _confirmDelete(BuildContext context, InformationModel info,
      InformationService infoService) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('削除確認'),
        content: Text(AppMessages.confirmDeleteInformation(info.title)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('キャンセル'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              await infoService.deleteInformation(info.id);
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('削除'),
          ),
        ],
      ),
    );
  }

  String _categoryLabel(InformationCategory c) {
    switch (c) {
      case InformationCategory.news:
        return '新着情報';
      case InformationCategory.maintenance:
        return 'メンテナンス';
      case InformationCategory.campaign:
        return 'キャンペーン';
      case InformationCategory.other:
        return 'その他';
    }
  }
}

class _CategoryChip extends StatelessWidget {
  final InformationCategory category;
  const _CategoryChip({required this.category});

  @override
  Widget build(BuildContext context) {
    final colors = {
      InformationCategory.news: Colors.blue,
      InformationCategory.maintenance: Colors.orange,
      InformationCategory.campaign: Colors.green,
      InformationCategory.other: Colors.grey,
    };
    return Chip(
      label: Text(
        _label(category),
        style: const TextStyle(color: Colors.white, fontSize: 12),
      ),
      backgroundColor: colors[category],
      padding: EdgeInsets.zero,
    );
  }

  String _label(InformationCategory c) {
    switch (c) {
      case InformationCategory.news:
        return '新着情報';
      case InformationCategory.maintenance:
        return 'メンテナンス';
      case InformationCategory.campaign:
        return 'キャンペーン';
      case InformationCategory.other:
        return 'その他';
    }
  }
}
