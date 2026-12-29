import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/colors.dart';
import '../../../core/providers.dart';
import '../../../shared/widgets/widgets.dart';

class AdminLawyerVerificationScreen extends ConsumerStatefulWidget {
  const AdminLawyerVerificationScreen({super.key});

  @override
  ConsumerState<AdminLawyerVerificationScreen> createState() => _AdminLawyerVerificationScreenState();
}

class _AdminLawyerVerificationScreenState extends ConsumerState<AdminLawyerVerificationScreen> {
  List<Map<String, dynamic>> lawyers = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final res = await ref.read(lawyersApiProvider).fetch();
      setState(() => lawyers = res.map((l) => {
        'id': l.id,
        'name': l.name,
        'specialty': l.role,
        'city': l.city,
        'verified': l.verified,
      }).toList());
    } catch (_) {}
    setState(() => loading = false);
  }

  Future<void> _toggleVerify(String id, bool current) async {
    try {
      await ref.read(lawyersApiProvider).verifyLawyer(id, verified: !current);
      ref.invalidate(lawyersProvider);
      await _load();
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Verifikasi berhasil diperbarui'), backgroundColor: C.green),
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
                const Expanded(child: Text('Verifikasi Pengacara', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: C.ink))),
              ]),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: loading
                  ? const Center(child: CircularProgressIndicator(color: C.ink))
                  : lawyers.isEmpty
                  ? const Center(child: Text('Tidak ada pengacara terdaftar.', style: TextStyle(color: C.gray)))
                  : ListView.builder(
                      itemCount: lawyers.length,
                      itemBuilder: (ctx, i) {
                        final l = lawyers[i];
                        final verified = l['verified'] == true;
                        return Container(
                          margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
                          decoration: BoxDecoration(color: C.white, borderRadius: BorderRadius.circular(18), border: Border.all(color: C.line)),
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: C.card,
                              child: Text((l['name']?.toString().trim().isNotEmpty ?? false) ? l['name'].toString().trim()[0].toUpperCase() : '?', style: const TextStyle(fontWeight: FontWeight.w700, color: C.ink)),
                            ),
                            title: Text(l['name'] ?? '-', style: const TextStyle(fontWeight: FontWeight.w700, color: C.ink)),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('${l['specialty'] ?? '-'} · ${l['city'] ?? '-'}', style: const TextStyle(fontSize: 13, color: C.gray)),
                                const SizedBox(height: 4),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: verified ? C.green.withAlpha(45) : C.line.withAlpha(60),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Text(
                                    verified ? 'Terverifikasi' : 'Belum diverifikasi',
                                    style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: C.ink),
                                  ),
                                ),
                              ],
                            ),
                            trailing: Switch(
                              value: verified,
                              onChanged: (v) => _toggleVerify(l['id'], verified),
                              activeColor: C.green,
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
