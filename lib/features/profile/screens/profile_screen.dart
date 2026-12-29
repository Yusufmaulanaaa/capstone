import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/colors.dart';
import '../../../core/providers.dart';
import '../../../data/models/user_model.dart';
import '../../../shared/widgets/widgets.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider);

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
                    onTap: () {},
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
                const SizedBox(height: 16),
                _EditField(
                  label: 'Nama lengkap',
                  hint: 'Nama Anda',
                  initialValue: user.name,
                  onSaved: (v) => ref.read(authProvider.notifier).updateProfile(name: v.trim()),
                ),
                const SizedBox(height: 14),
                _EditField(
                  label: 'Email',
                  hint: 'nama@email.com',
                  initialValue: user.email,
                  enabled: false,
                  onSaved: (_) {},
                ),
                const SizedBox(height: 16),
                if (user.role == 'lawyer') ...[
                  const Text('Profil Pengacara', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: C.ink)),
                  const SizedBox(height: 12),
                  _Tile(
                    icon: Icons.edit_rounded,
                    label: 'Edit profil pengacara',
                    onTap: () => context.pushNamed('lawyerProfileEdit'),
                  ),
                  const SizedBox(height: 16),
                ],
                if (user.role == 'admin') ...[
                  const Text('Admin Sistem', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: C.ink)),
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
                  const SizedBox(height: 16),
                ],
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
                  onTap: () {},
                ),
                _Tile(
                  icon: Icons.privacy_tip_outlined,
                  label: 'Privasi & keamanan',
                  onTap: () {},
                ),
                _Tile(
                  icon: Icons.help_outline_rounded,
                  label: 'Bantuan',
                  onTap: () {},
                ),
                const SizedBox(height: 16),
                _Tile(
                  icon: Icons.logout_rounded,
                  label: 'Keluar',
                  onTap: () {
                    ref.read(authProvider.notifier).logout();
                    context.goNamed('login');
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

class _EditField extends StatelessWidget {
  final String label;
  final String hint;
  final String initialValue;
  final bool enabled;
  final ValueChanged<String> onSaved;
  const _EditField({
    required this.label,
    required this.hint,
    required this.initialValue,
    this.enabled = true,
    required this.onSaved,
  });

  @override
  Widget build(BuildContext context) {
    final controller = TextEditingController(text: initialValue);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: C.ink)),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          enabled: enabled,
          style: const TextStyle(fontSize: 14.5, color: C.ink),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: C.gray, fontSize: 14),
            filled: true,
            fillColor: enabled ? C.card : C.line.withAlpha(60),
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: C.line)),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: C.line)),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: C.ink, width: 1.2)),
          ),
          onFieldSubmitted: (_) => onSaved(controller.text),
        ),
      ],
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
