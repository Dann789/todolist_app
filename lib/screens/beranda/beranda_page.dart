import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:todolist_app/core/color/colors.dart';
import 'package:todolist_app/db/database_instance.dart';
import 'package:todolist_app/screens/daftar_tugas/daftar_tugas.dart';
import 'package:todolist_app/screens/pengaturan/pengaturan_page.dart';
import 'package:todolist_app/screens/tambah_tugas/tambah_tugas_biasa.dart';
import 'package:todolist_app/screens/tambah_tugas/tambah_tugas_penting.dart';
import 'package:todolist_app/widgets/button_menu.dart';
import 'package:todolist_app/widgets/chart_card.dart';
import 'package:todolist_app/widgets/overview_card.dart';
import 'package:todolist_app/widgets/welcome_card.dart';

class BerandaPage extends StatefulWidget {
  const BerandaPage({super.key});

  @override
  State<BerandaPage> createState() => _BerandaPageState();
}

class _BerandaPageState extends State<BerandaPage> {
  int totalSelesai = 0;
  int totalBelumSelesai = 0;
  List<int> dataTugasSelesaiPerHari = List.filled(7, 0);

  @override
  void initState() {
    super.initState();
    _fetchTugasCount();
  }

  Future<void> _fetchTugasCount() async {
    final db = DatabaseInstance();
    final allTugas = await db.getAllTugas();
    final perHari = await db.getTugasSelesaiPerHari7HariTerakhir();
    setState(() {
      totalSelesai = allTugas.where((t) => t.status == true).length;
      totalBelumSelesai = allTugas.where((t) => t.status != true).length;
      dataTugasSelesaiPerHari = perHari;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Beranda', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        systemOverlayStyle: const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.dark,
          statusBarBrightness: Brightness.light,
        ),
      ),
      backgroundColor: const Color(0xFFF5F7FA),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const WelcomeCard(),
                const SizedBox(height: 20),
                Text(
                  DateFormat(
                    'EEEE, d MMMM yyyy',
                    'id_ID',
                  ).format(DateTime.now()),
                  style: const TextStyle(
                    fontSize: 18,
                    color: Colors.black,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    OverviewCard(
                      count: totalSelesai,
                      text: "Tugas Selesai",
                      icon: const Icon(
                        Icons.assignment_turned_in,
                        color: Colors.green,
                        size: 40,
                      ),
                      color: softGreen,
                    ),
                    OverviewCard(
                      count: totalBelumSelesai,
                      text: "Belum Selesai",
                      icon: const Icon(
                        Icons.assignment_returned,
                        color: Colors.red,
                        size: 40,
                      ),
                      color: softOrange,
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                ChartCard(dataPerHari: dataTugasSelesaiPerHari),
                const SizedBox(height: 15),
                const Text(
                  'Menu Utama',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ButtonMenu(
                      label: "Tambah Tugas\nPenting",
                      color: lightCyan,
                      icon: Icons.add_task,
                      onPressed: () async {
                        final result = await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const TambahTugasPenting(),
                          ),
                        );
                        if (result == true) {
                          _fetchTugasCount();
                        }
                      },
                    ),
                    ButtonMenu(
                      label: "Tambah Tugas\nBiasa",
                      color: brightCyan,
                      icon: Icons.add_task,
                      onPressed: () async {
                        final result = await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const TambahTugasBiasa(),
                          ),
                        );
                        if (result == true) {
                          _fetchTugasCount();
                        }
                      },
                    ),
                    ButtonMenu(
                      label: "Daftar Tugas",
                      color: lightCyan,
                      icon: Icons.list,
                      onPressed: () async {
                        final result = await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const DaftarTugas(),
                          ),
                        );
                        if (result == true) {
                          _fetchTugasCount();
                        }
                      },
                    ),
                    ButtonMenu(
                      label: "Pengaturan",
                      color: brightCyan,
                      icon: Icons.settings,
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const PengaturanPage(),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
