import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/colors.dart';
import '../../../core/providers.dart';
import '../../../data/models/lawyer_model.dart';
import '../../../shared/widgets/widgets.dart';

class LawyerProfileEditScreen extends ConsumerStatefulWidget {
  final LawyerModel lawyer;
  const LawyerProfileEditScreen({super.key, required this.lawyer});

  @override
  ConsumerState<LawyerProfileEditScreen> createState() => _LawyerProfileEditScreenState();
}

class _LawyerProfileEditScreenState extends ConsumerState<LawyerProfileEditScreen> {
  late TextEditingController _nameCtrl;
  late TextEditingController _specialtyCtrl;
  late TextEditingController _cityCtrl;
  late TextEditingController _priceCtrl;
  late TextEditingController _aboutCtrl;
  late TextEditingController _photoCtrl;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.lawyer.name);
    _specialtyCtrl = TextEditingController(text: widget.lawyer.role);
    _cityCtrl = TextEditingController(text: widget.lawyer.city);
    _priceCtrl = TextEditingController(text: widget.lawyer.priceNum.toString());
    _aboutCtrl = TextEditingController(text: widget.lawyer.about);
    _photoCtrl = TextEditingController(text: widget.lawyer.photo);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _specialtyCtrl.dispose();
    _cityCtrl.dispose();
    _priceCtrl.dispose();
    _aboutCtrl.dispose();
    _photoCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _loading = true);
    try {
      await ref.read(lawyersApiProvider).updateProfile(
        name: _nameCtrl.text.trim(),
        specialty: _specialtyCtrl.text.trim(),
        city: _cityCtrl.text.trim(),
        pricePerHour: int.tryParse(_priceCtrl.text.trim()),
        about: _aboutCtrl.text.trim(),
        photoUrl: _photoCtrl.text.trim(),
      );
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
          child: SingleChildScrollView(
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
