import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/colors.dart';
import '../../../core/providers.dart';
import '../../../shared/widgets/lawyer_card.dart';
import '../../../shared/widgets/widgets.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider);
    final unread = ref.watch(unreadCountProvider);
    final lawyersAsync = ref.watch(lawyersProvider);

    return Scaffold(
      body: SafeArea(
        child: Column(children: [
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                // Header
                Row(children: [
                  Container(width: 44, height: 44, decoration: BoxDecoration(color: C.ink, borderRadius: BorderRadius.circular(14)), child: const Icon(Icons.balance_rounded, color: C.white, size: 22)),
                  const SizedBox(width: 10),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(user == null ? 'HukumIn' : 'Halo, ${user.name.split(' ').first}', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: C.ink)),
                    Text(user == null ? 'Masuk untuk sinkron data' : 'Backend terhubung', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, color: C.gray)),
                  ])),
                  const SizedBox(width: 8),
                  CircleBtn(icon: Icons.notifications_none_rounded, dot: unread > 0, semanticsLabel: 'Notifications', onTap: () => context.pushNamed('notifications')),
                ]),
                const SizedBox(height: 18),
                // Quick actions
                SizedBox(height: 100, child: ListView(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  children: [
                    _QuickChip(icon: Icons.search_rounded, label: 'Cari Pengacara', onTap: () => context.goNamed('consultation')),
                    _QuickChip(icon: Icons.auto_awesome_rounded, label: 'Chatbot AI', onTap: () => context.goNamed('chat')),
                    _QuickChip(icon: Icons.history_rounded, label: 'Riwayat', onTap: () => context.goNamed('consultationHistory')),
                    _QuickChip(icon: Icons.person_rounded, label: 'Profile', onTap: () => context.goNamed('profile')),
                  ],
                )),
                const SizedBox(height: 20),
                // Hero
                Container(width: double.infinity, padding: const EdgeInsets.all(18), decoration: BoxDecoration(gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [C.ink, Color(0xFF30303C)]), borderRadius: BorderRadius.circular(24), boxShadow: const [BoxShadow(color: Color(0x240A0A0F), blurRadius: 18, offset: Offset(0, 8))]), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text('Ceritakan kasusmu,\nAI bantu langkah awal', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: C.white, height: 1.2)),
                  const SizedBox(height: 8),
                  const Text('Chat, rekomendasi pengacara, booking, dan notifikasi terhubung ke backend HukumIn.', style: TextStyle(fontSize: 13, color: Color(0xD9FFFFFF), height: 1.4)),
                  const SizedBox(height: 14),
                  GestureDetector(onTap: () => context.goNamed('chat'), child: Container(padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10), decoration: BoxDecoration(color: C.white, borderRadius: BorderRadius.circular(14)), child: const Row(mainAxisSize: MainAxisSize.min, children: [Icon(Icons.auto_awesome_rounded, size: 18, color: C.ink), SizedBox(width: 8), Flexible(child: Text('Mulai Chatbot', maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: C.ink)))]))),
                ])),
                const SizedBox(height: 20),
                // Lawyer list
                Row(children: [
                  const Expanded(child: Text('Daftar Pengacara', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: C.ink))),
                  GestureDetector(onTap: () => context.goNamed('consultation'), child: const Text('Lihat semua', style: TextStyle(color: C.ink, fontSize: 13, fontWeight: FontWeight.w600))),
                ]),
                const SizedBox(height: 12),
                lawyersAsync.when(
                  loading: () => Column(children: List.generate(3, (_) => Padding(padding: const EdgeInsets.only(bottom: 12), child: Container(height: 170, decoration: BoxDecoration(borderRadius: BorderRadius.circular(24), color: C.card, border: Border.all(color: C.line)))))),
                  error: (e, _) => Padding(padding: const EdgeInsets.symmetric(vertical: 12), child: Text('Gagal memuat pengacara: $e', style: const TextStyle(color: C.gray))),
                  data: (lawyers) {
                    if (lawyers.isEmpty) {
                      return const Padding(padding: EdgeInsets.symmetric(vertical: 24), child: Center(child: Text('Belum ada pengacara terdaftar.', style: TextStyle(color: C.gray))));
                    }
                    return Column(children: [
                      for (final l in lawyers.take(6)) ...[
                        LawyerCard(lawyer: l, width: double.infinity),
                        const SizedBox(height: 12),
                      ],
                    ]);
                  },
                ),
              ]),
            ),
          ),
        ]),
      ),
    );
  }
}

class _QuickChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _QuickChip({required this.icon, required this.label, required this.onTap});
  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      width: 110,
      margin: const EdgeInsets.only(right: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: C.white, borderRadius: BorderRadius.circular(18), border: Border.all(color: C.line),
          boxShadow: const [BoxShadow(color: Color(0x120A0A0F), blurRadius: 10, offset: Offset(0, 4))]),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Container(width: 40, height: 40, decoration: BoxDecoration(color: C.ink.withAlpha(20), borderRadius: BorderRadius.circular(12)), child: Icon(icon, color: C.ink, size: 20)),
        const SizedBox(height: 8),
        Text(label, textAlign: TextAlign.center, style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: C.ink), maxLines: 2, overflow: TextOverflow.ellipsis),
      ]),
    ),
  );
}
