import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/colors.dart';
import '../../../core/providers.dart';
import '../../../shared/widgets/widgets.dart';

class AdminUserManagementScreen extends ConsumerStatefulWidget {
  const AdminUserManagementScreen({super.key});

  @override
  ConsumerState<AdminUserManagementScreen> createState() => _AdminUserManagementScreenState();
}

class _AdminUserManagementScreenState extends ConsumerState<AdminUserManagementScreen> {
  List<Map<String, dynamic>> users = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final res = await ref.read(authRepositoryProvider).listUsers();
      setState(() => users = res);
    } catch (_) {}
    setState(() => loading = false);
  }

  Future<void> _editRole(String id, String currentRole) async {
    final roles = ['client', 'lawyer', 'admin'];
    final newRole = await showDialog<String>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: const Text('Ubah Role'),
        children: roles.map((r) => SimpleDialogOption(
          onPressed: () => Navigator.pop(ctx, r),
          child: Row(children: [
            const Icon(Icons.person_outlined, size: 20, color: C.ink),
            const SizedBox(width: 12),
            Expanded(child: Text(r == 'admin' ? 'Administrator' : r == 'lawyer' ? 'Pengacara' : 'Klien')),
            if (r == currentRole) const Icon(Icons.check_circle, color: C.green, size: 18),
          ]),
        )).toList(),
      ),
    );
    if (newRole == null || newRole == currentRole) return;
    try {
      await ref.read(authRepositoryProvider).updateUser(id, role: newRole);
      ref.invalidate(adminUsersProvider);
      await _load();
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Role berhasil diperbarui'), backgroundColor: C.green),
      );
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal: $e'), backgroundColor: C.red),
      );
    }
  }

  Future<void> _deleteUser(String id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Pengguna'),
        content: const Text('Yakin ingin menghapus pengguna ini? Tindakan tidak dapat dibatalkan.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Hapus', style: TextStyle(color: C.red))),
        ],
      ),
    );
    if (confirm != true) return;
    try {
      await ref.read(authRepositoryProvider).deleteUser(id);
      ref.invalidate(adminUsersProvider);
      await _load();
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pengguna berhasil dihapus'), backgroundColor: C.green),
      );
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal: $e'), backgroundColor: C.red),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 8),
              child: Row(children: [
                CircleBtn(icon: Icons.arrow_back_ios_new_rounded, onTap: () => context.pop(), semanticsLabel: 'Kembali'),
                const SizedBox(width: 12),
                const Expanded(child: Text('Kelola Pengguna', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: C.ink))),
              ]),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: loading
                  ? const Center(child: CircularProgressIndicator(color: C.ink))
                  : users.isEmpty
                  ? const Center(child: Text('Tidak ada pengguna.', style: TextStyle(color: C.gray)))
                  : ListView.builder(
                      itemCount: users.length,
                      itemBuilder: (ctx, i) {
                        final u = users[i];
                        final role = u['role'] ?? 'client';
                        final isCurrentUser = u['id'] == ref.read(authProvider)?.id;
                        return Container(
                          margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
                          decoration: BoxDecoration(color: C.white, borderRadius: BorderRadius.circular(18), border: Border.all(color: C.line)),
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: C.card,
                              child: Text((u['name']?.toString().trim().isNotEmpty ?? false) ? u['name'].toString().trim()[0].toUpperCase() : '?', style: const TextStyle(fontWeight: FontWeight.w700, color: C.ink)),
                            ),
                            title: Text(u['name'] ?? '-', style: const TextStyle(fontWeight: FontWeight.w700, color: C.ink)),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(u['email'] ?? '-', style: const TextStyle(fontSize: 13, color: C.gray)),
                                const SizedBox(height: 4),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: (role == 'admin' ? Colors.purple : role == 'lawyer' ? C.gold : C.ink).withAlpha(45),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Text(
                                    role == 'admin' ? 'Administrator' : role == 'lawyer' ? 'Pengacara' : 'Klien',
                                    style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: C.ink),
                                  ),
                                ),
                              ],
                            ),
                            trailing: isCurrentUser
                                ? const Text('Anda', style: TextStyle(fontSize: 12, color: C.gray))
                                : Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      IconButton(
                                        icon: const Icon(Icons.edit_outlined, color: C.ink),
                                        onPressed: () => _editRole(u['id'], role),
                                        tooltip: 'Ubah role',
                                      ),
                                      IconButton(
                                        icon: const Icon(Icons.delete_outline, color: C.red),
                                        onPressed: () => _deleteUser(u['id']),
                                        tooltip: 'Hapus pengguna',
                                      ),
                                    ],
                                  ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
