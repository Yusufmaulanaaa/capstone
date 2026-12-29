import 'package:flutter/material.dart';
import '../../../core/colors.dart';
import '../../../shared/widgets/widgets.dart';

class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
          child: Column(children: [
            HukumAppBar(title: 'Bantuan', onBack: () => Navigator.of(context).maybePop()),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                children: const [
                  _HelpCard(
                    icon: Icons.chat_bubble_outline_rounded,
                    title: 'Butuh konsultasi awal?',
                    body: 'Gunakan menu Chatbot untuk menceritakan kasus Anda. HukumIn akan memberi gambaran awal dan merekomendasikan pengacara yang sesuai.',
                  ),
                  _HelpCard(
                    icon: Icons.event_available_outlined,
                    title: 'Cara booking pengacara',
                    body: 'Buka profil pengacara, pilih tombol Booking, lalu tentukan tanggal, jam, dan jenis konsultasi. Jadwal yang sudah dipesan akan muncul di Riwayat.',
                  ),
                  _HelpCard(
                    icon: Icons.manage_accounts_outlined,
                    title: 'Mengubah profil',
                    body: 'Buka menu Profile, ubah nama lengkap, lalu tekan Simpan Perubahan. Akun pengacara juga dapat mengubah spesialisasi, kota, tarif, dan deskripsi melalui Edit profil pengacara.',
                  ),
                  _HelpCard(
                    icon: Icons.lock_outline_rounded,
                    title: 'Keamanan akun',
                    body: 'Jangan bagikan kata sandi kepada siapa pun. HukumIn tidak meminta kode OTP atau kata sandi melalui chat atau telepon.',
                  ),
                  _HelpCard(
                    icon: Icons.gavel_rounded,
                    title: 'Disclaimer hukum',
                    body: 'Informasi dari AI bersifat umum dan bukan nasihat hukum resmi. Untuk keputusan hukum, konsultasikan langsung dengan pengacara berlisensi.',
                  ),
                  _HelpCard(
                    icon: Icons.mail_outline_rounded,
                    title: 'Hubungi kami',
                    body: 'Email: support@hukumin.id\nJam layanan: Senin–Jumat, 09.00–17.00 WIB',
                  ),
                ],
              ),
            ),
          ]),
        ),
      );
}

class _HelpCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String body;
  const _HelpCard({required this.icon, required this.title, required this.body});

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: C.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: C.line),
          boxShadow: const [
            BoxShadow(color: Color(0x080A0A0F), blurRadius: 10, offset: Offset(0, 4)),
          ],
        ),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(color: C.card, borderRadius: BorderRadius.circular(12)),
            child: Icon(icon, color: C.ink, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700, color: C.ink)),
              const SizedBox(height: 4),
              Text(body, style: const TextStyle(fontSize: 13, color: C.gray, height: 1.45)),
            ]),
          ),
        ]),
      );
}
