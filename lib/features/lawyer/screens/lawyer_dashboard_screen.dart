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
    final bookingsAsync = ref.watch(bookingsForUserProvider);
    final profile = ref.watch(myLawyerProfileProvider).valueOrNull;
    final bookings = bookingsAsync.valueOrNull ?? const <BookingModel>[];
    final today = DateTime.now();
    final todayCount = bookings
        .where((b) =>
            (b.status == 'upcoming' || b.status == 'confirmed') &&
            b.date.year == today.year &&
            b.date.month == today.month &&
            b.date.day == today.day)
        .length;
    final income = bookings
        .where((b) => b.status != 'cancelled')
        .fold<int>(0, (sum, b) => sum + b.priceNum);

    return Scaffold(
      body: SafeArea(
        child: Column(children: [
          // Header
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 8),
            child: Row(children: [
              Avatar(name: user?.name ?? 'Pengacara', url: user?.photoUrl ?? '', size: 44),
              const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(user?.name ?? 'Pengacara', maxLines: 1, overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: C.ink)),
                Text('Pengacara terverifikasi · Siapa saja boleh berkonsultasi', maxLines: 1, overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 12, color: C.gray)),
              ])),
              CircleBtn(icon: Icons.logout_rounded, onTap: () async {
                await ref.read(authProvider.notifier).logout();
                if (context.mounted) context.goNamed('login');
              }, semanticsLabel: 'Keluar'),
            ]),
          ),
          const SizedBox(height: 18),
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                // Stat cards (4 cards)
                Row(children: [
                  Expanded(child: _StatCard(title: 'Konsultasi hari ini', value: '$todayCount', icon: Icons.calendar_today_rounded, color: C.ink)),
                  const SizedBox(width: 12),
                  Expanded(child: _StatCard(title: 'Total pendapatan', value: 'Rp${income}rb', icon: Icons.attach_money_rounded, color: C.gold)),
                ]),
                const SizedBox(height: 12),
                Row(children: [
                  Expanded(child: _StatCard(title: 'Rating klien', value: profile == null ? '-' : profile.ratingNum.toStringAsFixed(1), icon: Icons.star_rounded, color: C.gold)),
                  const SizedBox(width: 12),
                  Expanded(child: _StatCard(title: 'Total kasus', value: profile?.cases ?? '-', icon: Icons.assignment_rounded, color: C.ink)),
                ]),

                const SizedBox(height: 20),

                // Quick actions
                const Text('Tindakan cepat', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: C.ink)),
                const SizedBox(height: 12),
                SizedBox(height: 110, child: ListView(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  children: [
                    _ActionChip(label: 'Ubah Profil', icon: Icons.edit, onTap: () => context.goNamed('profile')),
                    _ActionChip(label: 'Profil Pengacara', icon: Icons.workspace_premium_rounded, onTap: () => context.pushNamed('lawyerProfileEdit')),
                    _ActionChip(label: 'Lihat Riwayat', icon: Icons.history_rounded, onTap: () => context.goNamed('consultationHistory')),
                  ],
                )),

                const SizedBox(height: 24),

                // Konsultasi masuk section
                Row(children: [
                  const Expanded(child: Text('Konsultasi masuk', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: C.ink))),
                  GestureDetector(onTap: () {
ref.invalidate(bookingsForUserProvider);
                  ref.invalidate(myLawyerProfileProvider);
                  },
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
                        child: Column(children: [
                          Icon(Icons.event_busy_outlined, size: 56, color: C.line),
                          SizedBox(height: 12),
                          Text('Belum ada konsultasi masuk', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: C.ink)),
                          SizedBox(height: 6),
                          Text('Klien akan melihat profil Anda dan mengajukan konsultasi di sini.', textAlign: TextAlign.center, style: TextStyle(fontSize: 13, color: C.gray, height: 1.4)),
                        ]));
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
      Avatar(name: booking.clientName ?? (booking.lawyerName.isNotEmpty ? booking.lawyerName : 'Klien'), url: '', size: 44),
      const SizedBox(width: 12),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(booking.clientName ?? (booking.lawyerName.isNotEmpty ? booking.lawyerName : 'Klien'),
            maxLines: 1, overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: C.ink)),
        if (booking.lawyerRole.isNotEmpty) Text(booking.lawyerRole, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, color: C.gray)),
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

class _ActionChip extends StatelessWidget {
  final String label; final IconData icon; final VoidCallback? onTap;
  const _ActionChip({required this.label, required this.icon, this.onTap});
  @override
  Widget build(BuildContext context) => Container(
    width: 150,
    margin: const EdgeInsets.only(right: 12),
    child: OutlinedButton.icon(
      onPressed: onTap, icon: Icon(icon, size: 16, color: C.ink),
      label: Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: C.ink)),
      style: OutlinedButton.styleFrom(
        foregroundColor: C.ink, side: const BorderSide(color: C.line),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        padding: const EdgeInsets.symmetric(vertical: 12),
      ),
    ),
  );
}
