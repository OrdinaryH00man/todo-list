import 'package:flutter/material.dart';
import 'model.dart';
import 'db_helper.dart';
import 'layar_tambah_kegiatan.dart';
import 'package:intl/intl.dart';
import 'package:intl/date_symbol_data_local.dart';

class Beranda extends StatefulWidget {
  @override
  _BerandaState createState() => _BerandaState();
}

class _BerandaState extends State<Beranda> {
  List<Kegiatan> _daftarKegiatan = [];
  final DBHelper _dbHelper = DBHelper();

  @override
  void initState() {
    super.initState();
    initializeDateFormatting('id_ID', null).then((_) => _muatKegiatan());
  }

  Future<void> _muatKegiatan() async {
    final data = await _dbHelper.getKegiatan();
    data.sort((a, b) => a.jadwal?.compareTo(b.jadwal ?? DateTime.now()) ?? 0);
    setState(() => _daftarKegiatan = data);
  }

  Future<void> _hapusKegiatan(int id) async {
    await _dbHelper.deleteKegiatan(id);
    _muatKegiatan();
  }

  Future<void> _editKegiatan(Kegiatan kegiatan) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => LayarTambahKegiatan(kegiatan: kegiatan),
      ),
    );
    _muatKegiatan();
  }

  Map<String, List<Kegiatan>> _kelompokkanKegiatan() {
    final Map<String, List<Kegiatan>> map = {};
    for (var kegiatan in _daftarKegiatan) {
      if (kegiatan.jadwal != null) {
        final key = DateFormat('EEEE, dd MMMM', 'id_ID').format(kegiatan.jadwal!);
        map.putIfAbsent(key, () => []).add(kegiatan);
      } else {
        map.putIfAbsent('Tanpa Jadwal', () => []).add(kegiatan);
      }
    }
    return map;
  }

  @override
  Widget build(BuildContext context) {
    final kelompok = _kelompokkanKegiatan();

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text(
          'App To-Do List',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: _daftarKegiatan.isEmpty
            ? Center(child: Text('Belum ada kegiatan'))
            : ListView(
                children: [
                  const Text(
                    'Daftar Kegiatan',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 16),
                  ...kelompok.entries.map((entry) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          entry.key,
                          style: TextStyle(
                            color: Colors.indigo,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        ...entry.value.map((kegiatan) {
                          return Container(
                            margin: const EdgeInsets.symmetric(vertical: 6),
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                            decoration: BoxDecoration(
                              color: Colors.grey[100],
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        kegiatan.nama,
                                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                                      ),
                                    ),
                                    Row(
                                      children: [
                                        IconButton(
                                          icon: Icon(Icons.edit, size: 20, color: Colors.indigo),
                                          onPressed: () => _editKegiatan(kegiatan),
                                        ),
                                        IconButton(
                                          icon: Icon(Icons.delete, size: 20, color: Colors.red),
                                          onPressed: () => _hapusKegiatan(kegiatan.id!),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                                if (kegiatan.deskripsi != null && kegiatan.deskripsi!.isNotEmpty)
                                  Padding(
                                    padding: const EdgeInsets.only(top: 4.0),
                                    child: Text(
                                      kegiatan.deskripsi!,
                                      style: TextStyle(color: Colors.grey[700]),
                                    ),
                                  ),
                                if (kegiatan.jadwal != null)
                                  Padding(
                                    padding: const EdgeInsets.only(top: 4.0),
                                    child: Text(
                                      'Jam: ' + DateFormat('HH:mm', 'id_ID').format(kegiatan.jadwal!),
                                      style: TextStyle(color: Colors.grey[600], fontSize: 12),
                                    ),
                                  ),
                              ],
                            ),
                          );
                        }).toList(),
                        const SizedBox(height: 16),
                      ],
                    );
                  }).toList(),
                ],
              ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.indigo,
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => LayarTambahKegiatan()),
          );
          _muatKegiatan();
        },
        child: Icon(Icons.add, size: 32),
      ),
    );
  }
}
