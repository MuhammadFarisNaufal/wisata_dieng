import 'package:flutter/material.dart';
import '../../core/models/wisata_model.dart';
import '../../core/services/supabase_service.dart';

class KelolaWisataPage extends StatefulWidget {
  const KelolaWisataPage({super.key});

  @override
  State<KelolaWisataPage> createState() => _KelolaWisataPageState();
}

class _KelolaWisataPageState extends State<KelolaWisataPage> {
  final SupabaseService _service = SupabaseService();
  List<WisataModel> _list = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final data = await _service.getWisata();
      if (!mounted) return;
      setState(() => _list = data);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal memuat wisata: $e')),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _bukaForm({WisataModel? item}) async {
    final namaCtrl = TextEditingController(text: item?.namaWisata ?? '');
    final kategoriList = ['Alam', 'Sejarah', 'Edukasi', 'Kuliner'];
    String selectedKat = item?.kategori ?? 'Alam';
    if (!kategoriList.contains(selectedKat)) {
      selectedKat = 'Alam';
    }
    final hargaCtrl = TextEditingController(
      text: item != null ? item.harga.toString() : '',
    );
    final deskCtrl = TextEditingController(text: item?.deskripsi ?? '');
    final gambarCtrl = TextEditingController(text: item?.gambar ?? '');

    final simpan = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setStateDialog) => AlertDialog(
          title: Text(item == null ? 'Tambah Wisata' : 'Edit Wisata'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: namaCtrl,
                  decoration: const InputDecoration(labelText: 'Nama Wisata'),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  initialValue: selectedKat,
                  decoration: const InputDecoration(labelText: 'Kategori'),
                  items: kategoriList
                      .map((k) => DropdownMenuItem(value: k, child: Text(k)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setStateDialog(() => selectedKat = v);
                  },
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: hargaCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Harga Tiket (Rp)'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: deskCtrl,
                  maxLines: 3,
                  decoration: const InputDecoration(labelText: 'Deskripsi'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: gambarCtrl,
                  decoration: const InputDecoration(labelText: 'URL Gambar'),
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
      final harga = int.tryParse(hargaCtrl.text.trim()) ?? 0;
      if (nama.isEmpty || harga <= 0) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Nama dan harga valid wajib diisi')),
        );
        return;
      }

      final dataBaru = WisataModel(
        id: item?.id ?? 0,
        namaWisata: nama,
        kategori: selectedKat,
        harga: harga,
        deskripsi: deskCtrl.text.trim(),
        gambar: gambarCtrl.text.trim(),
      );

      try {
        if (item == null) {
          await _service.tambahWisata(dataBaru);
        } else {
          await _service.updateWisata(item.id, dataBaru);
        }
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              item == null
                  ? 'Wisata berhasil ditambahkan'
                  : 'Wisata berhasil diperbarui',
            ),
          ),
        );
        _loadData();
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal menyimpan wisata: $e')),
        );
      }
    }
  }

  Future<void> _hapus(WisataModel item) async {
    final yakin = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Wisata?'),
        content: Text('Yakin ingin menghapus "${item.namaWisata}"?'),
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
        await _service.hapusWisata(item.id);
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Wisata berhasil dihapus')),
        );
        _loadData();
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal menghapus wisata: $e')),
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
              ? const Center(child: Text('Belum ada data wisata.'))
              : RefreshIndicator(
                  onRefresh: _loadData,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(14),
                    itemCount: _list.length,
                    itemBuilder: (context, index) {
                      final w = _list[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 10),
                        child: ListTile(
                          leading: const CircleAvatar(
                            backgroundColor: Color(0xFFD8F3DC),
                            child: Icon(
                              Icons.landscape,
                              color: Color(0xFF1B4332),
                            ),
                          ),
                          title: Text(
                            w.namaWisata,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text('${w.kategori} • Rp ${w.harga}'),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.edit, color: Colors.blue),
                                onPressed: () => _bukaForm(item: w),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete, color: Colors.red),
                                onPressed: () => _hapus(w),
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
        label: const Text('Tambah Wisata'),
      ),
    );
  }
}