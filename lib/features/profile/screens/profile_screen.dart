import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/colors.dart';
import '../../../core/providers.dart';
import '../../../data/models/user_model.dart';
import '../../../data/services/api_client.dart';
import '../../../shared/widgets/widgets.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  final _nameCtrl = TextEditingController();
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final user = ref.read(authProvider);
    _nameCtrl.text = user?.name ?? '';
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  Future<void> _saveName() async {
    final name = _nameCtrl.text.trim();
    if (name.length < 2) {
      _showSnack('Nama minimal 2 karakter', error: true);
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() => _saving = true);
    try {
      await ref.read(authProvider.notifier).updateProfile(name: name);
      _nameCtrl.text = ref.read(authProvider)?.name ?? name;
      _showSnack('Profil berhasil disimpan', error: false);
    } on ApiException catch (e) {
      _showSnack(e.message, error: true);
    } catch (e) {
      _showSnack('Gagal menyimpan profil: $e', error: true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _showSnack(String message, {required bool error}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: error ? C.red : C.ink,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authProvider);
    ref.listen<AppUser?>(authProvider, (prev, next) {
      if (next == null) {
        _nameCtrl.clear();
      } else if (!_saving && _nameCtrl.text.trim() != next.name) {
        _nameCtrl.text = next.name;
      }
    });

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
          child: Column(
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Profile',
                      style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: C.ink),
                    ),
                  ),
                  CircleBtn(
                    icon: Icons.settings_outlined,
                    onTap: () => context.pushNamed('settings'),
                    semanticsLabel: 'Settings',
                  ),
                ],
              ),
              const SizedBox(height: 20),
              if (user == null) ...[
                const SizedBox(height: 14),
                BlackButton(
                  label: 'Masuk / Daftar',
                  onTap: () => context.pushNamed('login'),
                ),
              ] else ...[
                _ProfileHeader(user: user),
                const SizedBox(height: 18),
                _RoleBadge(role: user.role),
                const SizedBox(height: 18),
                _FieldLabel('Nama lengkap'),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _nameCtrl,
                  enabled: !_saving,
                  textInputAction: TextInputAction.done,
                  onFieldSubmitted: (_) => _saving ? null : _saveName(),
                  style: const TextStyle(fontSize: 14.5, color: C.ink),
                  decoration: _inputDecoration('Nama Anda'),
                ),
                const SizedBox(height: 14),
                _FieldLabel('Email'),
                const SizedBox(height: 8),
                TextFormField(
                  key: ValueKey(user.email),
                  initialValue: user.email,
                  enabled: false,
                  style: const TextStyle(fontSize: 14.5, color: C.gray),
                  decoration: _inputDecoration('nama@email.com', readOnlyFill: true),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: BlackButton(
                    label: 'Simpan Perubahan',
                    loading: _saving,
                    onTap: _saveName,
                  ),
                ),
                const SizedBox(height: 20),
                if (user.role == 'lawyer') ...[
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Text('Profil Pengacara', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: C.ink)),
                  ),
                  const SizedBox(height: 12),
                  _Tile(
                    icon: Icons.edit_rounded,
                    label: 'Edit profil pengacara',
                    onTap: () => context.pushNamed('lawyerProfileEdit'),
                  ),
                  const SizedBox(height: 6),
                ],
                if (user.role == 'admin') ...[
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Text('Admin Sistem', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: C.ink)),
                  ),
                  const SizedBox(height: 12),
                  _Tile(
                    icon: Icons.people_rounded,
                    label: 'Kelola Pengguna',
                    onTap: () => context.pushNamed('adminUserManagement'),
                  ),
                  const SizedBox(height: 8),
                  _Tile(
                    icon: Icons.verified_rounded,
                    label: 'Verifikasi Pengacara',
                    onTap: () => context.pushNamed('adminLawyerVerification'),
                  ),
                  const SizedBox(height: 6),
                ],
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text('Menu', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: C.ink)),
                ),
                const SizedBox(height: 12),
                _Tile(
                  icon: Icons.bookmark_outline_rounded,
                  label: 'Tersimpan',
                  onTap: () => context.pushNamed('saved'),
                ),
                _Tile(
                  icon: Icons.notifications_none_rounded,
                  label: 'Notifikasi',
                  onTap: () => context.pushNamed('notifications'),
                ),
                _Tile(
                  icon: Icons.description_outlined,
                  label: 'Dokumen saya',
                  onTap: () => context.pushNamed('document', extra: {'topicTitle': 'Dokumen Saya'}),
                ),
                _Tile(
                  icon: Icons.privacy_tip_outlined,
                  label: 'Privasi & keamanan',
                  onTap: () => context.pushNamed('settings'),
                ),
                _Tile(
                  icon: Icons.help_outline_rounded,
                  label: 'Bantuan',
                  onTap: () => context.pushNamed('help'),
                ),
                const SizedBox(height: 8),
                _Tile(
                  icon: Icons.logout_rounded,
                  label: 'Keluar',
                  onTap: () async {
                    await ref.read(authProvider.notifier).logout();
                    if (context.mounted) context.goNamed('login');
                  },
                  isDestructive: true,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String hint, {bool readOnlyFill = false}) => InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: C.gray, fontSize: 14),
        filled: true,
        fillColor: readOnlyFill ? C.line.withAlpha(60) : C.card,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: C.line)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: C.line)),
        disabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: C.line)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: C.ink, width: 1.2)),
      );
}

class _FieldLabel extends StatelessWidget {
  final String label;
  const _FieldLabel(this.label);

  @override
  Widget build(BuildContext context) => Align(
        alignment: Alignment.centerLeft,
        child: Text(label, style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: C.ink)),
      );
}

class _ProfileHeader extends StatelessWidget {
  final AppUser user;
  const _ProfileHeader({required this.user});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      gradient: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [C.ink, Color(0xFF262632)],
      ),
      borderRadius: BorderRadius.circular(24),
      boxShadow: const [
        BoxShadow(
          color: Color(0x290A0A0F),
          blurRadius: 20,
          offset: Offset(0, 10),
        ),
      ],
    ),
    child: Row(
      children: [
        Container(
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: C.gold, width: 2),
          ),
          child: Avatar(name: user.name, url: user.photoUrl ?? '', size: 58),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                user.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800, color: C.white),
              ),
              const SizedBox(height: 3),
              Text(
                user.email,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 13, color: Color(0xCCFFFFFF)),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _RoleBadge extends StatelessWidget {
  final String role;
  const _RoleBadge({required this.role});

  @override
  Widget build(BuildContext context) {
    final label = role == 'admin' ? 'Administrator' : role == 'lawyer' ? 'Pengacara' : 'Klien';
    final color = role == 'admin' ? Colors.purple : role == 'lawyer' ? C.gold : C.ink;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withAlpha(45),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withAlpha(120)),
      ),
      child: Text(
        label,
        style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: C.ink),
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool isDestructive;
  const _Tile({required this.icon, required this.label, required this.onTap, this.isDestructive = false});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Material(
          color: C.white,
          borderRadius: BorderRadius.circular(18),
          child: InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: onTap,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: C.line),
              ),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: C.card,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(icon, color: isDestructive ? C.red : C.ink, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      label,
                      style: const TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w600,
                        color: C.ink,
                      ),
                    ),
                  ),
                  const Icon(Icons.chevron_right_rounded, color: C.gray),
                ],
              ),
            ),
          ),
        ),
      );
}
