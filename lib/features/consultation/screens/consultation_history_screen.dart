import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/colors.dart';
import '../../../core/providers.dart';
import '../../../core/strings.dart';
import '../../../data/models/booking_model.dart';
import '../../../shared/widgets/widgets.dart';

class ConsultationHistoryScreen extends ConsumerStatefulWidget {
  const ConsultationHistoryScreen({super.key});
  @override
  ConsumerState<ConsultationHistoryScreen> createState() => _ConsultationHistoryScreenState();
}

class _ConsultationHistoryScreenState extends ConsumerState<ConsultationHistoryScreen> {
  String _filter = 'Semua';
  final _filters = const ['Semua', 'Akan datang', 'Selesai', 'Dibatalkan'];

  bool _match(BookingModel b) {
    if (_filter == 'Semua') return true;
    final s = b.status.toLowerCase();
    if (_filter == 'Akan datang') return s == 'upcoming' || s == 'confirmed' || s == 'rescheduled';
    if (_filter == 'Selesai') return s == 'completed' || s == 'done';
    if (_filter == 'Dibatalkan') return s == 'cancelled' || s == 'canceled';
    return true;
  }

  Color _statusColor(String status) {
    final s = status.toLowerCase();
    if (s == 'completed' || s == 'done') return const Color(0xFF16A34A);
    if (s == 'cancelled' || s == 'canceled') return const Color(0xFFDC2626);
    return C.ink;
  }

  String _statusLabel(String status) {
    final s = status.toLowerCase();
    if (s == 'completed' || s == 'done') return 'Selesai';
    if (s == 'cancelled' || s == 'canceled') return 'Dibatalkan';
    if (s == 'rescheduled') return 'Dijadwalkan ulang';
    return 'Akan datang';
  }

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(myBookingsProvider);
    final user = ref.watch(authProvider);
    return Scaffold(
      body: SafeArea(
        child: Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 8),
            child: Row(children: [
              Container(width: 46, height: 46, decoration: BoxDecoration(gradient: const LinearGradient(colors: [C.ink, Color(0xFF2A2A35)]), borderRadius: BorderRadius.circular(14)), child: const Icon(Icons.history_rounded, color: C.white, size: 22)),
              const SizedBox(width: 12),
              const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Riwayat Konsultasi', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: C.ink)),
                Text('Daftar booking konsultasi Anda', style: TextStyle(fontSize: 12.5, color: C.gray)),
              ])),
              CircleBtn(icon: Icons.refresh_rounded, onTap: () => ref.invalidate(myBookingsProvider), semanticsLabel: 'Muat ulang'),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
            child: SingleChildScrollView(scrollDirection: Axis.horizontal, physics: const BouncingScrollPhysics(), child: Row(children: [for (final f in _filters) ...[GestureDetector(onTap: () => setState(() => _filter = f), child: AnimatedContainer(duration: const Duration(milliseconds: 160), padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9), decoration: BoxDecoration(color: _filter == f ? C.ink : C.card, borderRadius: BorderRadius.circular(20), border: Border.all(color: _filter == f ? C.ink : C.line)), child: Text(f, style: TextStyle(fontSize: 13, fontWeight: _filter == f ? FontWeight.w700 : FontWeight.w500, color: _filter == f ? C.white : C.ink)))), const SizedBox(width: 8)]])),
          ),
          Expanded(
            child: user == null
                ? Center(child: Padding(padding: const EdgeInsets.all(28), child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                    const Icon(Icons.lock_outline_rounded, size: 52, color: C.line),
                    const SizedBox(height: 14),
                    const Text('Masuk untuk melihat riwayat', textAlign: TextAlign.center, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: C.ink)),
                    const SizedBox(height: 8),
                    const Text('Riwayat konsultasi tersedia setelah Anda masuk.', textAlign: TextAlign.center, style: TextStyle(fontSize: 14, color: C.gray, height: 1.45)),
                    const SizedBox(height: 18),
                    SizedBox(width: 190, child: BlackButton(label: 'Masuk', onTap: () => context.goNamed('login'))),
                  ])))
                : async.when(
                    loading: () => const Center(child: CircularProgressIndicator(color: C.ink)),
                    error: (e, _) => Center(child: Padding(padding: const EdgeInsets.all(24), child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                      const Icon(Icons.cloud_off_outlined, size: 48, color: C.line),
                      const SizedBox(height: 12),
                      const Text('Gagal memuat riwayat', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: C.ink)),
                      const SizedBox(height: 8),
                      Text('$e', textAlign: TextAlign.center, maxLines: 4, overflow: TextOverflow.ellipsis, style: const TextStyle(color: C.gray)),
                      const SizedBox(height: 16),
                      SizedBox(width: 180, child: BlackButton(label: 'Coba lagi', onTap: () => ref.invalidate(myBookingsProvider))),
                    ]))),
                    data: (bookings) {
                      final items = bookings.where(_match).toList();
                      if (items.isEmpty) {
                        return Center(child: Padding(padding: const EdgeInsets.all(28), child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                          const Icon(Icons.event_note_outlined, size: 52, color: C.line),
                          const SizedBox(height: 14),
                          const Text('Belum ada riwayat konsultasi', textAlign: TextAlign.center, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: C.ink)),
                          const SizedBox(height: 8),
                          const Text('Booking konsultasi dengan pengacara akan muncul di sini.', textAlign: TextAlign.center, style: TextStyle(fontSize: 14, color: C.gray, height: 1.45)),
                        ])));
                      }
                      return RefreshIndicator(
                        color: C.ink,
                        onRefresh: () async => ref.invalidate(myBookingsProvider),
                        child: ListView.separated(
                          physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
                          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                          itemCount: items.length,
                          separatorBuilder: (_, __) => const SizedBox(height: 12),
                          itemBuilder: (_, i) {
                            final b = items[i];
                            return Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(color: C.white, borderRadius: BorderRadius.circular(20), border: Border.all(color: C.line), boxShadow: const [BoxShadow(color: Color(0x120A0A0F), blurRadius: 12, offset: Offset(0, 4))]),
                              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                Avatar(name: b.lawyerName, url: b.lawyerPhoto, size: 48),
                                const SizedBox(width: 12),
                                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                  Text(b.lawyerName, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: C.ink)),
                                  if (b.lawyerRole.isNotEmpty) Text(b.lawyerRole, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, color: C.gray)),
                                  const SizedBox(height: 8),
                                  Row(children: [
                                    const Icon(Icons.calendar_today_rounded, size: 13, color: C.gray),
                                    const SizedBox(width: 4),
                                    Text('${b.date.day}/${b.date.month}/${b.date.year}', style: const TextStyle(fontSize: 12, color: C.gray)),
                                    const SizedBox(width: 10),
                                    const Icon(Icons.access_time_rounded, size: 13, color: C.gray),
                                    const SizedBox(width: 4),
                                    Text(b.time, style: const TextStyle(fontSize: 12, color: C.gray)),
                                  ]),
                                  const SizedBox(height: 4),
                                  Row(children: [
                                    const Icon(Icons.videocam_outlined, size: 13, color: C.gray),
                                    const SizedBox(width: 4),
                                    Text(b.typeLabel, style: const TextStyle(fontSize: 12, color: C.gray)),
                                    const Spacer(),
                                    Text(b.price, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: C.ink)),
                                  ]),
                                ])),
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(color: _statusColor(b.status).withAlpha(20), borderRadius: BorderRadius.circular(12)),
                                  child: Text(_statusLabel(b.status), style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: _statusColor(b.status))),
                                ),
                              ]),
                            );
                          },
                        ),
                      );
                    },
                  ),
          ),
        ]),
      ),
    );
  }
}
