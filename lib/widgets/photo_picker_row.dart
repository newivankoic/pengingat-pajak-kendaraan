import 'dart:io';

import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../data/app_services.dart';
import '../theme.dart';

/// Tombol "Ambil foto" / "Pilih galeri" + pratinjau kecil foto STNK.
class PhotoPickerRow extends StatelessWidget {
  const PhotoPickerRow({
    super.key,
    required this.newPhoto,
    required this.existingRef,
    required this.onPicked,
    required this.onRemove,
  });
  final XFile? newPhoto;
  final String? existingRef;
  final ValueChanged<XFile> onPicked;
  final VoidCallback onRemove;

  static Future<XFile?> pick(BuildContext context, ImageSource source) async {
    try {
      return await ImagePicker().pickImage(source: source, maxWidth: 1280, imageQuality: 70);
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(pickErrorMessage(e, source))));
      }
      return null;
    }
  }

  /// Pesan error yang sesuai penyebabnya, bukan selalu "izin ditolak".
  static String pickErrorMessage(Object e, ImageSource source) {
    final code = e is PlatformException ? e.code : '';
    if (code == 'camera_access_denied') return 'Izin kamera ditolak. Pakai galeri atau nyalakan di Setelan.';
    if (code == 'photo_access_denied') return 'Izin galeri ditolak. Nyalakan di Setelan HP.';
    if (code == 'no_available_camera') return 'Kamera tidak tersedia. Pakai galeri.';
    return source == ImageSource.camera ? 'Gagal mengambil foto. Coba lagi.' : 'Gagal memilih foto. Coba lagi.';
  }

  /// Android bisa menutup app saat kamera terbuka; ambil foto yang tertinggal.
  static Future<XFile?> recoverLost() async {
    try {
      final r = await ImagePicker().retrieveLostData();
      if (r.isEmpty) return null;
      return r.file ?? (r.files?.isNotEmpty == true ? r.files!.first : null);
    } catch (_) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    File? file;
    if (newPhoto != null) {
      file = File(newPhoto!.path);
    } else if (existingRef != null) {
      file = AppServices.instance.photos.resolve(existingRef!);
    }
    Future<void> doPick(ImageSource src) async {
      final f = await pick(context, src);
      if (f != null) onPicked(f);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (file != null) ...[
          Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: Image.file(
                  file,
                  width: 96,
                  height: 64,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => Container(
                    width: 96,
                    height: 64,
                    color: AppColors.line2,
                    child: const Icon(Icons.broken_image_outlined),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Text('Foto STNK terpilih', style: TextStyle(color: AppColors.ink2)),
              ),
              TextButton(
                onPressed: onRemove,
                style: TextButton.styleFrom(foregroundColor: AppColors.late),
                child: const Text('Hapus'),
              ),
            ],
          ),
          const SizedBox(height: 8),
        ],
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                key: const Key('btnKamera'),
                onPressed: () => doPick(ImageSource.camera),
                icon: const Icon(Icons.photo_camera_outlined),
                label: const Text('Ambil foto'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton.icon(
                key: const Key('btnGaleri'),
                onPressed: () => doPick(ImageSource.gallery),
                icon: const Icon(Icons.photo_library_outlined),
                label: const Text('Pilih galeri'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
