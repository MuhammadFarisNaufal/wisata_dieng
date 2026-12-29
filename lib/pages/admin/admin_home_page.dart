import 'package:flutter/material.dart';
import '../../core/models/user_model.dart';
import 'kelola_pemandu_page.dart';
import 'kelola_wisata_page.dart';
import 'scan_qr_page.dart';

class AdminHomePage extends StatelessWidget {
  final UserModel user;
  const AdminHomePage({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: Text('Admin • ${user.nama}'),
          backgroundColor: const Color(0xFF1B4332),
          foregroundColor: Colors.white,
          bottom: const TabBar(
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            indicatorColor: Colors.amber,
            tabs: [
              Tab(icon: Icon(Icons.landscape), text: 'Wisata'),
              Tab(icon: Icon(Icons.person_pin), text: 'Pemandu'),
              Tab(icon: Icon(Icons.qr_code_scanner), text: 'Check-in'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            KelolaWisataPage(),
            KelolaPemanduPage(),
            ScanQrPage(),
          ],
        ),
      ),
    );
  }
}