import 'package:flutter/material.dart';
import '../../core/models/pemandu_model.dart';
import '../../core/services/supabase_service.dart';

class KelolaPemanduPage extends StatefulWidget {
  const KelolaPemanduPage({super.key});

  @override
  State<KelolaPemanduPage> createState() => _KelolaPemanduPageState();
}

class _KelolaPemanduPageState extends State<KelolaPemanduPage> {
  final SupabaseService _service = SupabaseService();
  List<PemanduModel> _list = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final data = await _service.getSemuaPemandu();
      if (!mounted) return;
      setState(() => _list = data);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal memuat pemandu: $e')),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _bukaForm({PemanduModel? item}) async {
    final namaCtrl = TextEditingController(text: item?.namaPemandu ?? '');
    final noHpCtrl = TextEditingController(text: item?.noHp ?? '');
    final spesialisasiCtrl =
        TextEditingController(text: item?.spesialisasi ?? 'Umum / Sejarah');
    final statusList = ['Tersedia', 'Nonaktif'];
    String selectedStatus = item?.status ?? 'Tersedia';
    if (!statusList.contains(selectedStatus)) {
      selectedStatus = 'Tersedia';
    }

    final simpan = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setStateDialog) => AlertDialog(
          title: Text(item == null ? 'Tambah Pemandu' : 'Edit Pemandu'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: namaCtrl,
                  decoration: const InputDecoration(labelText: 'Nama Pemandu'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: noHpCtrl,
                  keyboardType: TextInputType.phone,
                  decoration:
                      const InputDecoration(labelText: 'No. HP / WhatsApp'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: spesialisasiCtrl,
                  decoration: const InputDecoration(labelText: 'Spesialisasi'),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  initialValue: selectedStatus,
                  decoration: const InputDecoration(labelText: 'Status'),
                  items: statusList
                      .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setStateDialog(() => selectedStatus = v);
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(ctx, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1B4332),
                foregroundColor: Colors.white,
              ),
              child: const Text('Simpan'),
            ),
          ],
        ),
      ),
    );

    if (simpan == true) {
      final nama = namaCtrl.text.trim();
      if (nama.isEmpty) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Nama pemandu wajib diisi')),
        );
        return;
      }

      final dataBaru = PemanduModel(
        id: item?.id ?? 0,
        namaPemandu: nama,
        noHp: noHpCtrl.text.trim(),
        spesialisasi: spesialisasiCtrl.text.trim(),
        status: selectedStatus,
      );

      try {
        if (item == null) {
          await _service.tambahPemandu(dataBaru);
        } else {
          await _service.updatePemandu(item.id, dataBaru);
        }
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              item == null
                  ? 'Pemandu berhasil ditambahkan'
                  : 'Pemandu berhasil diperbarui',
            ),
          ),
        );
        _loadData();
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal menyimpan pemandu: $e')),
        );
      }
    }
  }

  Future<void> _hapus(PemanduModel item) async {
    final yakin = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Pemandu?'),
        content: Text('Yakin ingin menghapus "${item.namaPemandu}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (yakin == true) {
      try {
        await _service.hapusPemandu(item.id);
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Pemandu berhasil dihapus')),
        );
        _loadData();
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal menghapus pemandu: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _list.isEmpty
              ? const Center(child: Text('Belum ada data pemandu.'))
              : RefreshIndicator(
                  onRefresh: _loadData,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(14),
                    itemCount: _list.length,
                    itemBuilder: (context, index) {
                      final p = _list[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 10),
                        child: ListTile(
                          leading: const CircleAvatar(
                            backgroundColor: Color(0xFFD8F3DC),
                            child: Icon(
                              Icons.person_pin,
                              color: Color(0xFF1B4332),
                            ),
                          ),
                          title: Text(
                            p.namaPemandu,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle:
                              Text('${p.noHp} • ${p.spesialisasi} • ${p.status}'),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.edit, color: Colors.blue),
                                onPressed: () => _bukaForm(item: p),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete, color: Colors.red),
                                onPressed: () => _hapus(p),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _bukaForm(),
        backgroundColor: const Color(0xFF1B4332),
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Tambah Pemandu'),
      ),
    );
  }
}