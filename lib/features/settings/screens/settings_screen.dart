import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/colors.dart';
import '../../../core/providers.dart';
import '../../../shared/widgets/widgets.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  Future<void> _clearChats(BuildContext context, WidgetRef ref) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus riwayat chat?'),
        content: const Text('Semua riwayat percakapan chatbot Anda akan dihapus dari server.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Hapus')),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    try {
      final api = ref.read(chatApiProvider);
      final chats = await api.conversations();
      for (final chat in chats) {
        await api.remove(chat.id);
      }
      ref.read(chatProvider.notifier).newConversation();
      ref.invalidate(conversationsProvider);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Riwayat chat berhasil dihapus.'),
            backgroundColor: C.ink,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal menghapus riwayat: $e'),
            backgroundColor: C.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);

    return Scaffold(
      body: SafeArea(
          child: Column(children: [
        HukumAppBar(
            title: 'Pengaturan',
            onBack: () => Navigator.of(context).maybePop()),
        Expanded(
            child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                children: [
              _Card(
                  title: 'Bahasa',
                  child: DropdownButton<String>(
                      value: settings.locale.languageCode,
                      isExpanded: true,
                      underline: const SizedBox.shrink(),
                      items: const [
                        DropdownMenuItem(value: 'id', child: Text('Indonesia')),
                        DropdownMenuItem(value: 'en', child: Text('English'))
                      ],
                      onChanged: (v) => notifier.setLocale(Locale(v ?? 'id')))),
              _Card(
                  title: 'Ukuran teks (${settings.textScale.toStringAsFixed(1)}x)',
                  child: Slider(
                      value: settings.textScale,
                      min: 0.9,
                      max: 1.3,
                      divisions: 4,
                      activeColor: C.ink,
                      inactiveColor: C.line,
                      onChanged: (v) => notifier.setTextScale(v))),
              _Card(
                  title: 'Notifikasi',
                  child: Column(children: [
                    SwitchListTile.adaptive(
                        contentPadding: EdgeInsets.zero,
                        activeColor: C.ink,
                        value: settings.notifyChat,
                        onChanged: (v) => notifier.setNotifyChat(v),
                        title: const Text('Balasan chat')),
                    SwitchListTile.adaptive(
                        contentPadding: EdgeInsets.zero,
                        activeColor: C.ink,
                        value: settings.notifyBooking,
                        onChanged: (v) => notifier.setNotifyBooking(v),
                        title: const Text('Pengingat booking')),
                    SwitchListTile.adaptive(
                        contentPadding: EdgeInsets.zero,
                        activeColor: C.ink,
                        value: settings.notifyCase,
                        onChanged: (v) => notifier.setNotifyCase(v),
                        title: const Text('Update kasus')),
                  ])),
              _Card(
                title: 'Privasi',
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Hapus riwayat chat'),
                  subtitle: const Text('Menghapus semua percakapan chatbot'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => _clearChats(context, ref),
                ),
              ),
              _Card(
                title: 'Tentang & Disclaimer',
                child: const Text(
                    'HukumIn adalah aplikasi konsultasi hukum berbasis AI. AI memberikan informasi umum, bukan nasihat hukum. Keputusan hukum harus dikonsultasikan dengan pengacara berlisensi.',
                    style:
                        TextStyle(fontSize: 13.5, color: C.gray, height: 1.45)),
              ),
            ])),
      ])),
    );
  }
}

class _Card extends StatelessWidget {
  final String title;
  final Widget child;
  const _Card({required this.title, required this.child});
  @override
  Widget build(BuildContext context) => Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
          color: C.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: C.line),
          boxShadow: const [
            BoxShadow(
                color: Color(0x080A0A0F), blurRadius: 10, offset: Offset(0, 4))
          ]),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title,
            style: const TextStyle(
                fontSize: 14.5, fontWeight: FontWeight.w700, color: C.ink)),
        const SizedBox(height: 8),
        child
      ]));
}
