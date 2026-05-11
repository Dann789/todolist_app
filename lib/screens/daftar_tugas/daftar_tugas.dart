import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:todolist_app/core/color/colors.dart';
import 'package:todolist_app/db/database_instance.dart';
import 'package:todolist_app/models/tugas_model.dart';

class DaftarTugas extends StatefulWidget {
  const DaftarTugas({super.key});

  @override
  State<DaftarTugas> createState() => _DaftarTugasState();
}

class _DaftarTugasState extends State<DaftarTugas> {
  List<TugasModel> tugasList = [];
  bool statusChanged = false;

  @override
  void initState() {
    super.initState();
    _fetchTugas();
  }

  Future<void> _fetchTugas() async {
    final db = DatabaseInstance();
    final data = await db.getAllTugas();
    setState(() {
      tugasList = data;
    });
  }

  @override
  Widget build(BuildContext context) {
    // ignore: deprecated_member_use
    return WillPopScope(
    onWillPop: () async {
      Navigator.pop(context, statusChanged);
      return false;
    },
      child: Scaffold(
        appBar: AppBar(
          centerTitle: false,
          elevation: 0,
          title: const Text(
            'Daftar Tugas',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          backgroundColor: greyBlue,
          iconTheme: const IconThemeData(color: Colors.white),
        ),
        body: tugasList.isEmpty
            ? const Center(
                child: Text(
                  'Tidak ada data tugas',
                  style: TextStyle(fontSize: 16, color: Colors.black54),
                  textAlign: TextAlign.center,
                ),
              )
            : ListView.separated(
                padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
                itemCount: tugasList.length,
                separatorBuilder: (context, i) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final tugas = tugasList[index];
                  return Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey.shade200, width: 1.5),
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                      leading: Checkbox(
                        value: tugas.status ?? false,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                        activeColor: greyBlue,
                        onChanged: (val) async {
                          setState(() {
                            tugasList[index].status = val ?? false;
                            statusChanged = true;
                          });
                          final db = DatabaseInstance();
                          await db.updateStatusTugas(tugas.id!, val ?? false);
                        },
                      ),
                      title: Text(
                        tugas.judul ?? '-',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: (tugas.status ?? false) ? Colors.grey : Colors.black87,
                          decoration: (tugas.status ?? false) ? TextDecoration.lineThrough : null,
                          decorationColor: (tugas.status ?? false) ? Colors.grey : null,
                          decorationThickness: (tugas.status ?? false) ? 2 : null,
                          decorationStyle: TextDecorationStyle.solid,
                        ),
                      ),
                      subtitle: Row(
                        children: [
                          Text(
                            tugas.tanggalJatuhTempo != null && tugas.tanggalJatuhTempo!.isNotEmpty
                                ? DateFormat('dd MMMM yyyy', 'id_ID').format(DateTime.parse(tugas.tanggalJatuhTempo!))
                                : '-',
                            style: const TextStyle(fontSize: 13, color: Colors.black54),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            tugas.kategori ?? '-',
                            style: TextStyle(
                              fontSize: 12,
                              color: tugas.kategori == 'Penting' ? Colors.red : Colors.green,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      trailing: Icon(
                        Icons.play_arrow_rounded,
                        color: tugas.kategori == 'Penting' ? Colors.red : Colors.green,
                        size: 28,
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }
}