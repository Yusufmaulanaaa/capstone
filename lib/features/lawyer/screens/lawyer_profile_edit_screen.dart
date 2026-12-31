import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/colors.dart';
import '../../../core/providers.dart';
import '../../../data/models/lawyer_model.dart';
import '../../../shared/widgets/widgets.dart';

class LawyerProfileEditScreen extends ConsumerStatefulWidget {
  final LawyerModel? lawyer;
  const LawyerProfileEditScreen({super.key, this.lawyer});

  @override
  ConsumerState<LawyerProfileEditScreen> createState() => _LawyerProfileEditScreenState();
}

class _LawyerProfileEditScreenState extends ConsumerState<LawyerProfileEditScreen> {
  final _nameCtrl = TextEditingController();
  final _specialtyCtrl = TextEditingController();
  final _cityCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();
  final _aboutCtrl = TextEditingController();
  final _photoCtrl = TextEditingController();
  final _educationCtrl = TextEditingController();
  final _certificationCtrl = TextEditingController();
  final _languagesCtrl = TextEditingController();
  final _consultationModesCtrl = TextEditingController();
  bool _loading = false;
  bool _loadingProfile = true;
  String? _loadError;

  @override
  void initState() {
    super.initState();
    final initial = widget.lawyer;
    if (initial != null) {
      _fill(initial);
      _loadingProfile = false;
    } else {
      _load();
    }
  }

  void _fill(LawyerModel lawyer) {
    _nameCtrl.text = lawyer.name;
    _specialtyCtrl.text = lawyer.specialty.isNotEmpty ? lawyer.specialty : lawyer.role;
    _cityCtrl.text = lawyer.city == '-' ? '' : lawyer.city;
    _priceCtrl.text = (lawyer.pricePerHour > 0 ? lawyer.pricePerHour : lawyer.priceNum * 1000).toString();
    _aboutCtrl.text = lawyer.about;
    _photoCtrl.text = lawyer.photo;
    _educationCtrl.text = lawyer.education ?? '';
    _certificationCtrl.text = lawyer.certification ?? '';
    _languagesCtrl.text = lawyer.languages.join(', ');
    _consultationModesCtrl.text = lawyer.consultationModes.join(', ');
  }

  Future<void> _load() async {
    setState(() {
      _loadingProfile = true;
      _loadError = null;
    });
    try {
      final lawyer = await ref.read(lawyersApiProvider).me();
      if (!mounted) return;
      _fill(lawyer);
      setState(() => _loadingProfile = false);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loadingProfile = false;
        _loadError = '$e';
      });
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _specialtyCtrl.dispose();
    _cityCtrl.dispose();
    _priceCtrl.dispose();
    _aboutCtrl.dispose();
    _photoCtrl.dispose();
    _educationCtrl.dispose();
    _certificationCtrl.dispose();
    _languagesCtrl.dispose();
    _consultationModesCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _nameCtrl.text.trim();
    if (name.length < 2) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nama minimal 2 karakter'), backgroundColor: C.red),
      );
      return;
    }
    setState(() => _loading = true);
    try {
      await ref.read(lawyersApiProvider).updateProfile(
            name: name,
            specialty: _specialtyCtrl.text.trim(),
            city: _cityCtrl.text.trim(),
            pricePerHour: int.tryParse(_priceCtrl.text.trim()),
            about: _aboutCtrl.text.trim(),
            photoUrl: _photoCtrl.text.trim(),
            education: _educationCtrl.text.trim(),
            certification: _certificationCtrl.text.trim(),
            languages: _languagesCtrl.text.trim(),
            consultationModes: _consultationModesCtrl.text.trim(),
          );
      if (name != (ref.read(authProvider)?.name ?? '')) {
        await ref.read(authProvider.notifier).updateProfile(name: name);
      }
      ref.invalidate(lawyersProvider);
      ref.invalidate(myLawyerProfileProvider);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profil berhasil diperbarui'), backgroundColor: C.green),
        );
        context.pop(true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal menyimpan: $e'), backgroundColor: C.red),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 8),
          child: Row(children: [
            CircleBtn(icon: Icons.arrow_back_ios_new_rounded, onTap: () => context.pop(), semanticsLabel: 'Kembali'),
            const SizedBox(width: 12),
            const Expanded(child: Text('Edit Profil Pengacara', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: C.ink))),
          ]),
        ),
        const SizedBox(height: 16),
        Expanded(
          child: _loadingProfile
              ? const Center(child: CircularProgressIndicator(color: C.ink))
              : _loadError != null
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.cloud_off_outlined, size: 48, color: C.line),
                            const SizedBox(height: 12),
                            Text(_loadError!, textAlign: TextAlign.center, maxLines: 4, overflow: TextOverflow.ellipsis, style: const TextStyle(color: C.gray)),
                            const SizedBox(height: 16),
                            SizedBox(width: 180, child: BlackButton(label: 'Coba lagi', onTap: _load)),
                          ],
                        ),
                      ),
                    )
                  : SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        _Field(controller: _nameCtrl, label: 'Nama lengkap', hint: 'Nama Anda'),
                        const SizedBox(height: 14),
                        _Field(controller: _specialtyCtrl, label: 'Spesialisasi', hint: 'Contoh: Hukum Pidana'),
                        const SizedBox(height: 14),
                        _Field(controller: _cityCtrl, label: 'Kota', hint: 'Contoh: Jakarta'),
                        const SizedBox(height: 14),
                        _Field(controller: _priceCtrl, label: 'Tarif per jam (Rp)', hint: 'Contoh: 500000', keyboardType: TextInputType.number),
                        const SizedBox(height: 14),
                        _Field(controller: _photoCtrl, label: 'Foto profil (URL)', hint: 'Link gambar profil'),
                        const SizedBox(height: 14),
                        _Field(controller: _aboutCtrl, label: 'Tentang Anda', hint: 'Ceritakan pengalaman dan keahlian Anda', maxLines: 4),
                        const SizedBox(height: 14),
                        _Field(controller: _educationCtrl, label: 'Pendidikan', hint: 'Contoh: Universitas Indonesia, S.H.'),
                        const SizedBox(height: 14),
                        _Field(controller: _certificationCtrl, label: 'Sertifikasi', hint: 'Contoh: Lembaga Bantuan Hukum'),
                        const SizedBox(height: 14),
                        _Field(controller: _languagesCtrl, label: 'Bahasa yang dikuasai', hint: 'Contoh: Indonesia, Inggris, Jawa'),
                        const SizedBox(height: 14),
                        _Field(controller: _consultationModesCtrl, label: 'Metode konsultasi', hint: 'Contoh: Offline, Online'),
                        const SizedBox(height: 24),
                        SizedBox(width: double.infinity, height: 54, child: BlackButton(
                          label: 'Simpan Perubahan',
                          loading: _loading,
                          onTap: _save,
                        )),
                        const SizedBox(height: 16),
                      ]),
                    ),
        ),
      ]),
    ),
  );
}

class _Field extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String hint;
  final int maxLines;
  final TextInputType? keyboardType;
  const _Field({required this.controller, required this.label, required this.hint, this.maxLines = 1, this.keyboardType});
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label, style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: C.ink)),
      const SizedBox(height: 8),
      TextFormField(
        controller: controller,
        maxLines: maxLines,
        keyboardType: keyboardType,
        style: const TextStyle(fontSize: 14.5, color: C.ink),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(color: C.gray, fontSize: 14),
          filled: true,
          fillColor: C.card,
          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: C.line)),
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: C.line)),
          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: C.ink, width: 1.2)),
        ),
      ),
    ],
  );
}
