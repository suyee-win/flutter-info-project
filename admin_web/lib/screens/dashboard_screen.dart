import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:go_router/go_router.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('ダッシュボード')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '概要',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                _StatCard(
                  title: 'ユーザー数',
                  icon: Icons.people,
                  color: Colors.blue,
                  stream: FirebaseFirestore.instance
                      .collection('users')
                      .snapshots()
                      .map((s) => s.size),
                  onTap: () => context.go('/users'),
                ),
                const SizedBox(width: 16),
                _StatCard(
                  title: 'インフォメーション数',
                  icon: Icons.article,
                  color: Colors.green,
                  stream: FirebaseFirestore.instance
                      .collection('informations')
                      .snapshots()
                      .map((s) => s.size),
                  onTap: () => context.go('/informations'),
                ),
                const SizedBox(width: 16),
                _StatCard(
                  title: '公開中',
                  icon: Icons.public,
                  color: Colors.orange,
                  stream: FirebaseFirestore.instance
                      .collection('informations')
                      .where('isPublished', isEqualTo: true)
                      .snapshots()
                      .map((s) => s.size),
                  onTap: () => context.go('/informations'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;
  final Stream<int> stream;
  final VoidCallback onTap;

  const _StatCard({
    required this.title,
    required this.icon,
    required this.color,
    required this.stream,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(icon, color: color, size: 32),
                const SizedBox(height: 12),
                Text(title,
                    style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                StreamBuilder<int>(
                  stream: stream,
                  builder: (context, snapshot) {
                    return Text(
                      '${snapshot.data ?? 0}',
                      style: Theme.of(context)
                          .textTheme
                          .headlineMedium
                          ?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: color,
                          ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
