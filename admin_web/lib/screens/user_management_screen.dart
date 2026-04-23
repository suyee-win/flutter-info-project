import 'package:flutter/material.dart';
import 'package:shared/shared.dart';
import 'package:intl/intl.dart';

class UserManagementScreen extends StatelessWidget {
  const UserManagementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final userService = UserService();
    final authService = AuthService();

    return Scaffold(
      appBar: AppBar(
        title: const Text('ユーザー管理'),
        actions: [
          FilledButton.icon(
            onPressed: () => _showCreateUserDialog(context, authService),
            icon: const Icon(Icons.person_add),
            label: const Text('ユーザー追加'),
          ),
          const SizedBox(width: 16),
        ],
      ),
      body: StreamBuilder<List<UserModel>>(
        stream: userService.getAllUsers(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text(AppMessages.errorWithDetail(snapshot.error!)));
          }
          final users = snapshot.data ?? [];
          if (users.isEmpty) {
            return const Center(child: Text(AppMessages.noUsers));
          }
          return SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: DataTable(
              columns: const [
                DataColumn(label: Text('名前')),
                DataColumn(label: Text('メールアドレス')),
                DataColumn(label: Text('権限')),
                DataColumn(label: Text('ステータス')),
                DataColumn(label: Text('登録日')),
                DataColumn(label: Text('操作')),
              ],
              rows: users.map((user) {
                return DataRow(cells: [
                  DataCell(Text(user.displayName)),
                  DataCell(Text(user.email)),
                  DataCell(_RoleChip(role: user.role)),
                  DataCell(
                    Switch(
                      value: user.isActive,
                      onChanged: (val) =>
                          userService.updateUser(user.uid, isActive: val),
                    ),
                  ),
                  DataCell(Text(
                    DateFormat('yyyy/MM/dd').format(user.createdAt),
                  )),
                  DataCell(Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit),
                        onPressed: () => _showEditUserDialog(
                            context, user, userService),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () =>
                            _confirmDelete(context, user, userService),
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

  void _showCreateUserDialog(BuildContext context, AuthService authService) {
    final emailCtrl = TextEditingController();
    final passwordCtrl = TextEditingController();
    final nameCtrl = TextEditingController();
    UserRole selectedRole = UserRole.user;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: const Text('ユーザー追加'),
          content: SizedBox(
            width: 400,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(labelText: '名前'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: emailCtrl,
                  decoration:
                      const InputDecoration(labelText: 'メールアドレス'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: passwordCtrl,
                  obscureText: true,
                  decoration:
                      const InputDecoration(labelText: 'パスワード'),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<UserRole>(
                  value: selectedRole,
                  decoration: const InputDecoration(labelText: '権限'),
                  items: UserRole.values
                      .map((r) => DropdownMenuItem(
                            value: r,
                            child: Text(r == UserRole.admin ? 'Admin' : 'User'),
                          ))
                      .toList(),
                  onChanged: (v) => setState(() => selectedRole = v!),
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
                await authService.createUser(
                  email: emailCtrl.text.trim(),
                  password: passwordCtrl.text,
                  displayName: nameCtrl.text.trim(),
                  role: selectedRole,
                );
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: const Text('作成'),
            ),
          ],
        ),
      ),
    );
  }

  void _showEditUserDialog(
      BuildContext context, UserModel user, UserService userService) {
    final nameCtrl = TextEditingController(text: user.displayName);
    UserRole selectedRole = user.role;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: const Text('ユーザー編集'),
          content: SizedBox(
            width: 400,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(labelText: '名前'),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<UserRole>(
                  value: selectedRole,
                  decoration: const InputDecoration(labelText: '権限'),
                  items: UserRole.values
                      .map((r) => DropdownMenuItem(
                            value: r,
                            child: Text(r == UserRole.admin ? 'Admin' : 'User'),
                          ))
                      .toList(),
                  onChanged: (v) => setState(() => selectedRole = v!),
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
                await userService.updateUser(
                  user.uid,
                  displayName: nameCtrl.text.trim(),
                  role: selectedRole,
                );
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: const Text('保存'),
            ),
          ],
        ),
      ),
    );
  }

  void _confirmDelete(
      BuildContext context, UserModel user, UserService userService) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('ユーザー削除'),
        content: Text(AppMessages.confirmDeleteUser(user.displayName)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('キャンセル'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
                backgroundColor: Colors.red),
            onPressed: () async {
              await userService.deleteUser(user.uid);
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('削除'),
          ),
        ],
      ),
    );
  }
}

class _RoleChip extends StatelessWidget {
  final UserRole role;
  const _RoleChip({required this.role});

  @override
  Widget build(BuildContext context) {
    return Chip(
      label: Text(
        role == UserRole.admin ? 'Admin' : 'User',
        style: const TextStyle(color: Colors.white, fontSize: 12),
      ),
      backgroundColor:
          role == UserRole.admin ? Colors.red : Colors.blue,
      padding: EdgeInsets.zero,
    );
  }
}
