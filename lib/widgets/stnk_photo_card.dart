import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../data/app_services.dart';
import '../models/vehicle.dart';
import '../theme.dart';
import 'photo_picker_row.dart';

/// Kartu foto STNK di Detail. Tap = layar penuh dengan pinch-zoom.
class StnkPhotoCard extends StatelessWidget {
  const StnkPhotoCard({super.key, required this.vehicle});
  final Vehicle vehicle;

  Future<void> _replace(BuildContext context, ImageSource src) async {
    final f = await PhotoPickerRow.pick(context, src);
    if (f == null) return;
    final s = AppServices.instance;
    await s.photos.delete(vehicle.stnkPhotoRef);
    final ref = await s.photos.save(vehicle.id, f);
    await s.saveVehicle(vehicle.copyWith(stnkPhotoRef: ref));
  }

  Future<void> _remove() async {
    final s = AppServices.instance;
    await s.photos.delete(vehicle.stnkPhotoRef);
    final v = vehicle;
    await s.saveVehicle(
      Vehicle(
        id: v.id,
        plateNumber: v.plateNumber,
        type: v.type,
        njkb: v.njkb,
        ownershipOrder: v.ownershipOrder,
        dueDate: v.dueDate,
        notificationId: v.notificationId,
        createdAt: v.createdAt,
      ),
    );
  }

  Future<void> _menu(BuildContext context) async {
    final has = vehicle.stnkPhotoRef != null;
    final choice = await showModalBottomSheet<String>(
      context: context,
      builder: (c) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: const Text('Ambil foto'),
              onTap: () => Navigator.pop(c, 'camera'),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Pilih galeri'),
              onTap: () => Navigator.pop(c, 'gallery'),
            ),
            if (has)
              ListTile(
                leading: const Icon(Icons.delete_outline, color: AppColors.late),
                title: const Text('Hapus foto', style: TextStyle(color: AppColors.late)),
                onTap: () => Navigator.pop(c, 'delete'),
              ),
          ],
        ),
      ),
    );
    if (!context.mounted) return;
    switch (choice) {
      case 'camera':
        await _replace(context, ImageSource.camera);
      case 'gallery':
        await _replace(context, ImageSource.gallery);
      case 'delete':
        await _remove();
    }
  }

  @override
  Widget build(BuildContext context) {
    final ref = vehicle.stnkPhotoRef;
    final file = ref == null ? null : AppServices.instance.photos.resolve(ref);
    final exists = file?.existsSync() ?? false;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Foto STNK',
                    style: TextStyle(fontFamily: kCondensed, fontSize: 20, fontWeight: FontWeight.w700),
                  ),
                ),
                TextButton(
                  key: const Key('btnGantiFoto'),
                  onPressed: () => _menu(context),
                  child: Text(ref == null ? 'Tambah' : 'Ganti'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (ref == null)
              const Text(
                'Belum ada foto. Foto STNK membantu saat bayar di Samsat.',
                style: TextStyle(color: AppColors.ink3),
              )
            else if (file == null || !exists)
              const Text('Foto tidak bisa dibuka. Ganti foto?', style: TextStyle(color: AppColors.late))
            else
              InkWell(
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => Scaffold(
                      backgroundColor: Colors.black,
                      appBar: AppBar(backgroundColor: Colors.black, foregroundColor: Colors.white),
                      body: Center(child: InteractiveViewer(maxScale: 5, child: Image.file(file))),
                    ),
                  ),
                ),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: Image.file(file, width: 112, height: 72, fit: BoxFit.cover),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Text('Ketuk untuk memperbesar', style: TextStyle(color: AppColors.ink2)),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
