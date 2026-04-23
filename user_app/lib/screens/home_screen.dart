import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:shared/shared.dart';
import 'package:intl/intl.dart';
import '../providers/auth_provider.dart';
import '../services/notification_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final InformationService _infoService = InformationService();
  InformationCategory? _selectedCategory;

  @override
  void initState() {
    super.initState();
    NotificationService().initialize(context);
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<UserAuthProvider>().currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text('インフォメーション'),
        actions: [
          IconButton(
            icon: const Icon(Icons.person_outline),
            onPressed: () => _showProfileSheet(context, user),
          ),
        ],
      ),
      body: Column(
        children: [
          // カテゴリフィルター
          SizedBox(
            height: 50,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              children: [
                _FilterChip(
                  label: 'すべて',
                  selected: _selectedCategory == null,
                  onSelected: () => setState(() => _selectedCategory = null),
                ),
                ...InformationCategory.values.map((c) => _FilterChip(
                      label: _categoryLabel(c),
                      selected: _selectedCategory == c,
                      onSelected: () =>
                          setState(() => _selectedCategory = c),
                    )),
              ],
            ),
          ),
          // インフォメーション一覧
          Expanded(
            child: StreamBuilder<List<InformationModel>>(
              stream: _infoService.getPublishedInformations(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(child: Text(AppMessages.errorWithDetail(snapshot.error!)));
                }
                var items = snapshot.data ?? [];
                if (_selectedCategory != null) {
                  items = items
                      .where((i) => i.category == _selectedCategory)
                      .toList();
                }
                if (items.isEmpty) {
                  return const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.inbox, size: 64, color: Colors.grey),
                        SizedBox(height: 16),
                        Text(AppMessages.noInformations,
                            style: TextStyle(color: Colors.grey)),
                      ],
                    ),
                  );
                }
                return RefreshIndicator(
                  onRefresh: () async {},
                  child: ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: items.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      return _InformationCard(
                        info: items[index],
                        onTap: () =>
                            context.push('/information/${items[index].id}'),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void _showProfileSheet(BuildContext context, UserModel? user) {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 32,
              child: Text(
                user?.displayName.isNotEmpty == true
                    ? user!.displayName[0].toUpperCase()
                    : '?',
                style: const TextStyle(fontSize: 24),
              ),
            ),
            const SizedBox(height: 12),
            Text(user?.displayName ?? '',
                style: Theme.of(context).textTheme.titleLarge),
            Text(user?.email ?? '',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Colors.grey,
                    )),
            const SizedBox(height: 24),
            OutlinedButton.icon(
              onPressed: () async {
                Navigator.pop(ctx);
                await context.read<UserAuthProvider>().signOut();
              },
              icon: const Icon(Icons.logout),
              label: const Text('ログアウト'),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(double.infinity, 48),
              ),
            ),
          ],
        ),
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

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onSelected;

  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => onSelected(),
      ),
    );
  }
}

class _InformationCard extends StatelessWidget {
  final InformationModel info;
  final VoidCallback onTap;

  const _InformationCard({required this.info, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final categoryColors = {
      InformationCategory.news: Colors.blue,
      InformationCategory.maintenance: Colors.orange,
      InformationCategory.campaign: Colors.green,
      InformationCategory.other: Colors.grey,
    };

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: categoryColors[info.category],
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      info.categoryLabel,
                      style: const TextStyle(
                          color: Colors.white, fontSize: 12),
                    ),
                  ),
                  const Spacer(),
                  Text(
                    DateFormat('yyyy/MM/dd').format(info.publishedAt),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.grey,
                        ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                info.title,
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.bold),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),
              Text(
                info.body,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Colors.grey[600],
                    ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
