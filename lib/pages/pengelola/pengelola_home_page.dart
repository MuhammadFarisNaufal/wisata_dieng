import 'package:flutter/material.dart';
import '../../core/models/user_model.dart';
import 'analisis_bulanan_page.dart';
import 'dashboard_mingguan_page.dart';
import 'laporan_page.dart';

class PengelolaHomePage extends StatelessWidget {
  final UserModel user;
  const PengelolaHomePage({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: Text('Pengelola • ${user.nama}'),
          backgroundColor: const Color(0xFF1B4332),
          foregroundColor: Colors.white,
          bottom: const TabBar(
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            indicatorColor: Colors.amber,
            tabs: [
              Tab(icon: Icon(Icons.analytics), text: 'Bulanan/DSS'),
              Tab(icon: Icon(Icons.bar_chart), text: 'Mingguan'),
              Tab(icon: Icon(Icons.description), text: 'Laporan'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            AnalisisBulananPage(),
            DashboardMingguanPage(),
            LaporanPage(),
          ],
        ),
      ),
    );
  }
}