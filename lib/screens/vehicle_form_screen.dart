import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../data/app_services.dart';
import '../format.dart';
import '../models/vehicle.dart';
import '../services/date_utils.dart';
import '../services/tax_calculator.dart';
import '../theme.dart';
import '../widgets/photo_picker_row.dart';

/// Layar 03: tambah atau ubah kendaraan, dengan pratinjau hitung langsung.
class VehicleFormScreen extends StatefulWidget {
  const VehicleFormScreen({super.key, this.edit});
  final Vehicle? edit;

  @override
  State<VehicleFormScreen> createState() => _VehicleFormScreenState();
}

class _VehicleFormScreenState extends State<VehicleFormScreen> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _plate;
  late final TextEditingController _njkb;
  late VehicleType _type;
  late int _ownership;
  DateTime? _due;
  String? _dueError;
  XFile? _newPhoto;
  bool _removePhoto = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final e = widget.edit;
    _plate = TextEditingController(text: e?.plateNumber ?? '');
    _njkb = TextEditingController(text: e == null ? '' : thousands(e.njkb));
    _type = e?.type ?? VehicleType.motor;
    _ownership = e?.ownershipOrder ?? 1;
    _due = e?.dueDate;
    PhotoPickerRow.recoverLost().then((f) {
      if (f != null && mounted) setState(() => _newPhoto = f);
    });
  }

  @override
  void dispose() {
    _plate.dispose();
    _njkb.dispose();
    super.dispose();
  }

  /// Batas atas NJKB supaya hitungan tidak meluap (overflow) dan input masuk akal.
  static const int maxNjkb = 100000000000; // Rp100 miliar

  int get _njkbValue => int.tryParse(_njkb.text.replaceAll('.', '')) ?? 0;

  String? _validatePlate(String? raw) {
    final p = normalizePlate(raw ?? '');
    if (p.isEmpty) return 'Nomor polisi wajib diisi';
    if (!plateRegExp.hasMatch(p)) return 'Format nomor polisi belum benar, contoh B 4721 KJT';
    if (AppServices.instance.vehicles.plateExists(p, exceptId: widget.edit?.id)) return '$p sudah terdaftar';
    return null;
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    var first = DateTime(now.year - 5);
    var last = DateTime(now.year + 6);
    // Jatuh tempo lama (mis. data lama) tetap bisa dibuka tanpa assert.
    if (_due != null && _due!.isBefore(first)) first = _due!;
    if (_due != null && _due!.isAfter(last)) last = _due!;
    final d = await showDatePicker(
      context: context,
      initialDate: _due ?? now,
      firstDate: first,
      lastDate: last,
      helpText: 'Tanggal jatuh tempo',
    );
    if (d != null) {
      setState(() {
        _due = dateOnly(d);
        _dueError = null;
      });
    }
  }

  Future<void> _save() async {
    final okForm = _form.currentState!.validate();
    if (_due == null) {
      setState(() => _dueError = 'Tanggal jatuh tempo wajib diisi');
    }
    if (!okForm || _due == null) return;
    setState(() => _saving = true);
    final e = widget.edit;
    try {
      await _persist(e);
    } catch (err) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Gagal menyimpan kendaraan. Coba lagi.')));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _persist(Vehicle? e) async {
    final s = AppServices.instance;
    final id = e?.id ?? DateTime.now().microsecondsSinceEpoch.toString();
    var photo = e?.stnkPhotoRef;
    if (_removePhoto || _newPhoto != null) {
      await s.photos.delete(photo);
      photo = null;
    }
    if (_newPhoto != null) photo = await s.photos.save(id, _newPhoto!);
    final v = Vehicle(
      id: id,
      plateNumber: normalizePlate(_plate.text),
      type: _type,
      njkb: _njkbValue,
      ownershipOrder: _ownership,
      dueDate: _due!,
      stnkPhotoRef: photo,
      notificationId: e?.notificationId ?? await s.vehicles.nextNotificationId(),
      createdAt: e?.createdAt ?? DateTime.now(),
      // Tanggal tidak diubah: pertahankan tanggal asli; diubah: pakai tanggal pilihan baru.
      dueDay: e != null && e.dueDate == _due ? e.dueDay : _due!.day,
    );
    await s.saveVehicle(v);
    if (!mounted) return;
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text('${v.plateNumber} ${e == null ? 'ditambahkan' : 'diperbarui'}.')));
  }

  @override
  Widget build(BuildContext context) {
    final editing = widget.edit != null;
    final existingPhoto = _removePhoto ? null : widget.edit?.stnkPhotoRef;
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Tutup',
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(editing ? 'Ubah kendaraan' : 'Tambah kendaraan', style: const TextStyle(fontSize: 20)),
        centerTitle: true,
      ),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const _Label('Nomor polisi'),
            TextFormField(
              key: const Key('fieldPlate'),
              controller: _plate,
              textCapitalization: TextCapitalization.characters,
              inputFormatters: [_UpperCase()],
              decoration: const InputDecoration(hintText: 'B 4721 KJT'),
              validator: _validatePlate,
              onEditingComplete: () {
                _plate.text = normalizePlate(_plate.text);
                FocusScope.of(context).nextFocus();
              },
            ),
            const _Hint('Huruf besar dan spasi dirapikan otomatis.'),
            const SizedBox(height: 16),
            const _Label('Jenis'),
            SegmentedButton<VehicleType>(
              showSelectedIcon: false,
              segments: const [
                ButtonSegment(value: VehicleType.motor, label: Text('Motor'), icon: Icon(Icons.two_wheeler_outlined)),
                ButtonSegment(
                  value: VehicleType.mobil,
                  label: Text('Mobil'),
                  icon: Icon(Icons.directions_car_outlined),
                ),
              ],
              selected: {_type},
              onSelectionChanged: (s) => setState(() => _type = s.first),
            ),
            const SizedBox(height: 16),
            const _Label('NJKB'),
            TextFormField(
              key: const Key('fieldNjkb'),
              controller: _njkb,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly, _ThousandsFormatter()],
              decoration: const InputDecoration(prefixText: 'Rp  ', hintText: '20.000.000'),
              validator: (_) => validateNjkb(_njkbValue),
              onChanged: (_) => setState(() {}),
            ),
            const _Hint('Lihat di lembar STNK atau notice pajak tahun lalu.'),
            const SizedBox(height: 16),
            const _Label('Kepemilikan ke-'),
            SegmentedButton<int>(
              showSelectedIcon: false,
              segments: const [
                ButtonSegment(value: 1, label: Text('1 · 1,5%')),
                ButtonSegment(value: 2, label: Text('2 · 2%')),
                ButtonSegment(value: 3, label: Text('3+ · 2,5%')),
              ],
              selected: {_ownership >= 3 ? 3 : _ownership},
              onSelectionChanged: (s) => setState(() => _ownership = s.first),
            ),
            const SizedBox(height: 16),
            const _Label('Tanggal jatuh tempo'),
            InkWell(
              key: const Key('fieldDue'),
              onTap: _pickDate,
              borderRadius: BorderRadius.circular(6),
              child: InputDecorator(
                decoration: InputDecoration(
                  errorText: _dueError,
                  suffixIcon: const Icon(Icons.calendar_month_outlined),
                ),
                child: Text(
                  _due == null ? 'Pilih tanggal' : shortDate(_due!),
                  style: TextStyle(fontSize: 16, color: _due == null ? AppColors.ink3 : AppColors.ink),
                ),
              ),
            ),
            const SizedBox(height: 16),
            const _Label('Foto STNK (opsional)'),
            PhotoPickerRow(
              newPhoto: _newPhoto,
              existingRef: existingPhoto,
              onPicked: (f) => setState(() {
                _newPhoto = f;
                _removePhoto = false;
              }),
              onRemove: () => setState(() {
                _newPhoto = null;
                _removePhoto = true;
              }),
            ),
            const SizedBox(height: 16),
            _Preview(njkb: _njkbValue, ownership: _ownership, type: _type),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: FilledButton(
            key: const Key('btnSimpanKendaraan'),
            onPressed: _saving ? null : _save,
            child: Text(editing ? 'Simpan perubahan' : 'Simpan kendaraan'),
          ),
        ),
      ),
    );
  }
}

/// Validasi NJKB di form kendaraan. Null berarti valid.
String? validateNjkb(int njkb) {
  if (njkb <= 0) return 'NJKB harus lebih dari Rp0';
  if (njkb > _VehicleFormScreenState.maxNjkb) return 'NJKB maksimal ${rupiah(_VehicleFormScreenState.maxNjkb)}';
  return null;
}

class _Preview extends StatelessWidget {
  const _Preview({required this.njkb, required this.ownership, required this.type});
  final int njkb, ownership;
  final VehicleType type;

  @override
  Widget build(BuildContext context) {
    final sw = swdklljFor(type);
    final pkb = njkb > 0 ? calculatePkb(njkb: njkb, ownershipOrder: ownership) : 0;
    return Container(
      key: const Key('previewHitung'),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: AppColors.act.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(6)),
      child: Row(
        children: [
          Expanded(
            child: Text(
              'PKB ${rupiah(pkb)} + SWDKLLJ ${rupiah(sw)}',
              style: const TextStyle(fontSize: 13, color: AppColors.ink2, fontFeatures: kTabular),
            ),
          ),
          Text(
            rupiah(pkb + sw),
            style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.act, fontFeatures: kTabular),
          ),
        ],
      ),
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Text(
      text,
      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.ink2),
    ),
  );
}

class _Hint extends StatelessWidget {
  const _Hint(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 4),
    child: Text(text, style: const TextStyle(fontSize: 12, color: AppColors.ink3)),
  );
}

class _UpperCase extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue o, TextEditingValue n) => n.copyWith(text: n.text.toUpperCase());
}

class _ThousandsFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue o, TextEditingValue n) {
    final digits = n.text.replaceAll('.', '');
    if (digits.isEmpty) return n.copyWith(text: '');
    if (digits.length > 12) return o; // cegah angka raksasa
    final v = int.tryParse(digits);
    if (v == null) return o;
    final t = thousands(v);
    return TextEditingValue(
      text: t,
      selection: TextSelection.collapsed(offset: t.length),
    );
  }
}
