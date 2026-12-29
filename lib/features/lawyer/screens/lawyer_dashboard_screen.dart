import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/colors.dart';
import '../../../core/providers.dart';
import '../../../data/models/booking_model.dart';
import '../../../shared/widgets/widgets.dart';

class LawyerDashboardScreen extends ConsumerWidget {
  const LawyerDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider);
    final bookingsAsync = ref.watch(myBookingsProvider);

    return Scaffold(
      body: SafeArea(
        child: Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 8),
            child: Row(children: [
              Avatar(name: user?.name ?? 'Pengacara', url: user?.photoUrl ?? '', size: 44),
              const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(user?.name ?? 'HukumIn', maxLines: 1, overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: C.ink)),
                Text('Pengacara terverifikasi', maxLines: 1, overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 12, color: C.gray)),
              ])),
              CircleBtn(icon: Icons.logout_rounded, onTap: () => ref.read(authProvider.notifier).logout(),
                  semanticsLabel: 'Keluar'),
            ]),
          ),
          const SizedBox(height: 18),
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Expanded(child: _StatCard(title: 'Konsultasi hari ini', value: '0', icon: Icons.calendar_today_rounded, color: C.ink)),
                  const SizedBox(width: 12),
                  Expanded(child: _StatCard(title: 'Total pendapatan', value: 'Rp0rb', icon: Icons.attach_money_rounded, color: C.gold)),
                ]),
                const SizedBox(height: 16),
                Row(children: [
                  const Expanded(child: Text('Konsultasi masuk', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: C.ink))),
                  GestureDetector(onTap: () => ref.invalidate(myBookingsProvider),
                      child: const Text('Muat ulang', style: TextStyle(color: C.ink, fontSize: 13, fontWeight: FontWeight.w600))),
                ]),
                const SizedBox(height: 12),
                bookingsAsync.when(
                  loading: () => Column(
                    children: List.generate(3, (_) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Container(height: 110,
                          decoration: BoxDecoration(borderRadius: BorderRadius.circular(20), color: C.card, border: Border.all(color: C.line))),
                    )),
                  ),
                  error: (e, _) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Text('Gagal memuat konsultasi: $e', style: const TextStyle(color: C.gray)),
                  ),
                  data: (bookings) {
                    final mine = bookings.where((b) => b.status == 'upcoming' || b.status == 'confirmed').toList();
                    if (mine.isEmpty) {
                      return const Padding(padding: EdgeInsets.symmetric(vertical: 24),
                          child: Text('Belum ada konsultasi masuk.', style: TextStyle(color: C.gray)));
                    }
                    return Column(children: [
                      for (final b in mine) ...[
                        _BookingRow(booking: b),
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

class _StatCard extends StatelessWidget {
  final String title; final String value; final IconData icon; final Color color;
  const _StatCard({required this.title, required this.value, required this.icon, required this.color});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(color: C.white, borderRadius: BorderRadius.circular(20),
        border: Border.all(color: C.line),
        boxShadow: const [BoxShadow(color: Color(0x120A0A0F), blurRadius: 12, offset: Offset(0, 4))]),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [Icon(icon, size: 20, color: color), const Spacer()]),
      const SizedBox(height: 12),
      Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: C.ink)),
      const SizedBox(height: 4),
      Text(title, style: const TextStyle(fontSize: 12, color: C.gray)),
    ]),
  );
}

class _BookingRow extends StatelessWidget {
  final BookingModel booking;
  const _BookingRow({required this.booking});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(color: C.white, borderRadius: BorderRadius.circular(20),
        border: Border.all(color: C.line),
        boxShadow: const [BoxShadow(color: Color(0x120A0A0F), blurRadius: 12, offset: Offset(0, 4))]),
    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Avatar(name: 'Klien', url: '', size: 44),
      const SizedBox(width: 12),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(booking.lawyerName.isNotEmpty ? booking.lawyerName : 'Klien',
            maxLines: 1, overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: C.ink)),
        const SizedBox(height: 4),
        Text('${booking.date.day}/${booking.date.month}/${booking.date.year} · ${booking.time}',
            style: const TextStyle(fontSize: 12, color: C.gray)),
        const SizedBox(height: 6),
        Row(children: [
          const Icon(Icons.videocam_outlined, size: 13, color: C.gray),
          const SizedBox(width: 4),
          Text(booking.typeLabel, style: const TextStyle(fontSize: 12, color: C.gray)),
          const Spacer(),
          Text(booking.price, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: C.ink)),
        ]),
      ])),
    ]),
  );
}
