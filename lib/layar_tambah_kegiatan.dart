import 'package:flutter/material.dart';
import 'model.dart';
import 'db_helper.dart';
import 'package:intl/intl.dart';

class LayarTambahKegiatan extends StatefulWidget {
  final Kegiatan? kegiatan;
  const LayarTambahKegiatan({this.kegiatan});

  @override
  _LayarTambahKegiatanState createState() => _LayarTambahKegiatanState();
}

class _LayarTambahKegiatanState extends State<LayarTambahKegiatan> {
  final _formKey = GlobalKey<FormState>();
  final _namaController = TextEditingController();
  final _deskripsiController = TextEditingController();
  DateTime? _selectedJadwal;

  @override
  void initState() {
    super.initState();
    if (widget.kegiatan != null) {
      _namaController.text = widget.kegiatan!.nama;
      _deskripsiController.text = widget.kegiatan!.deskripsi ?? '';
      _selectedJadwal = widget.kegiatan!.jadwal;
    }
  }

  Future<void> _pickDateTime() async {
    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: _selectedJadwal ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );

    if (pickedDate != null) {
      final TimeOfDay? pickedTime = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.fromDateTime(_selectedJadwal ?? DateTime.now()),
      );

      if (pickedTime != null) {
        setState(() {
          _selectedJadwal = DateTime(
            pickedDate.year,
            pickedDate.month,
            pickedDate.day,
            pickedTime.hour,
            pickedTime.minute,
          );
        });
      }
    }
  }

  Future<void> _simpanKegiatan() async {
    if (_formKey.currentState!.validate()) {
      final kegiatan = Kegiatan(
        id: widget.kegiatan?.id,
        nama: _namaController.text,
        deskripsi: _deskripsiController.text,
        createdAt: widget.kegiatan?.createdAt ?? DateTime.now(),
        jadwal: _selectedJadwal,
      );

      if (widget.kegiatan == null) {
        await DBHelper().insertKegiatan(kegiatan);
      } else {
        await DBHelper().updateKegiatan(kegiatan);
      }

      Navigator.pop(context);
    }
  }

  @override
  void dispose() {
    _namaController.dispose();
    _deskripsiController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.kegiatan != null;

    return Scaffold(
      appBar: AppBar(title: Text(isEdit ? 'Edit Kegiatan' : 'Tambah Kegiatan')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _namaController,
                decoration: InputDecoration(labelText: 'Nama Kegiatan'),
                validator: (value) =>
                    value!.isEmpty ? 'Nama tidak boleh kosong' : null,
              ),
              SizedBox(height: 12),
              TextFormField(
                controller: _deskripsiController,
                decoration: InputDecoration(labelText: 'Deskripsi (opsional)'),
                maxLines: 3,
              ),
              SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      _selectedJadwal == null
                          ? 'Pilih Waktu Pelaksanaan'
                          : 'Jadwal: ${DateFormat('dd MMM yyyy – HH:mm').format(_selectedJadwal!)}',
                    ),
                  ),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      padding: EdgeInsets.symmetric(horizontal: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    onPressed: _pickDateTime,
                    child: Text('Pilih Waktu'),
                  ),
                ],
              ),
              Spacer(),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  padding: EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                onPressed: _simpanKegiatan,
                child: Center(child: Text(isEdit ? 'Perbarui' : 'Simpan')),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
