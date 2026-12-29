import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/colors.dart';
import '../../../core/providers.dart';
import '../../../data/models/booking_model.dart';
import '../../../shared/widgets/widgets.dart';

class AdminDashboardScreen extends ConsumerWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider);
    final bookingsAsync = ref.watch(myBookingsProvider);
    final usersAsync = ref.watch(adminUsersProvider);
    final usersCount = usersAsync.valueOrNull?.length;
    final totalBookings = bookingsAsync.valueOrNull?.length;

    return Scaffold(
      body: SafeArea(
        child: Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 8),
            child: Row(children: [
              Container(width: 44, height: 44, decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: [C.ink, Color(0xFF2A2A35)]),
                  borderRadius: BorderRadius.circular(14)),
                  child: const Icon(Icons.admin_panel_settings_rounded, color: C.white, size: 22)),
              const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(user?.name ?? 'Admin HukumIn', maxLines: 1, overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: C.ink)),
                Text('Administrator sistem', maxLines: 1, overflow: TextOverflow.ellipsis,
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
                Row(children: [
                  Expanded(child: _StatCard(title: 'Pengguna terdaftar', value: usersCount == null ? '...' : '$usersCount', icon: Icons.people_rounded, color: C.ink)),
                  const SizedBox(width: 12),
                  Expanded(child: _StatCard(title: 'Konsultasi total', value: totalBookings == null ? '...' : '$totalBookings', icon: Icons.chat_bubble_rounded, color: C.gold)),
                ]),
                const SizedBox(height: 16),
                Row(children: [
                  const Expanded(child: Text('Konsultasi terbaru', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: C.ink))),
                  GestureDetector(onTap: () {
                    ref.invalidate(myBookingsProvider);
                    ref.invalidate(adminUsersProvider);
                  },
                      child: const Text('Muat ulang', style: TextStyle(color: C.ink, fontSize: 13, fontWeight: FontWeight.w600))),
                ]),
                const SizedBox(height: 12),
                bookingsAsync.when(
                  loading: () => Column(
                    children: List.generate(3, (_) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Container(
                        height: 110,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          color: C.card,
                          border: Border.all(color: C.line),
                        ),
                      ),
                    )),
                  ),
                  error: (e, _) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Text('Gagal memuat data: $e', style: const TextStyle(color: C.gray)),
                  ),
                  data: (bookings) {
                    if (bookings.isEmpty) {
                      return const Padding(padding: EdgeInsets.symmetric(vertical: 24),
                          child: Text('Belum ada data konsultasi.', style: TextStyle(color: C.gray)));
                    }
                    return Column(children: [
                      for (final b in bookings) ...[
                        _BookingRow(booking: b),
                        const SizedBox(height: 12),
                      ],
                    ]);
                  },
                ),
                const SizedBox(height: 24),
                const Text('Tindakan cepat admin', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: C.ink)),
                const SizedBox(height: 12),
                SizedBox(height: 54, child: ListView(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  children: [
                    _ActionChip(label: 'Kelola Pengguna', icon: Icons.person_add_rounded, onTap: () => context.pushNamed('adminUserManagement')),
                    _ActionChip(label: 'Verifikasi Pengacara', icon: Icons.verified_rounded, onTap: () => context.pushNamed('adminLawyerVerification')),
                  ],
                )),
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
      Avatar(name: booking.lawyerName, url: booking.lawyerPhoto, size: 44),
      const SizedBox(width: 12),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(booking.lawyerName, maxLines: 1, overflow: TextOverflow.ellipsis,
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
