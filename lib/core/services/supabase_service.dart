import 'dart:async' as async;
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/booking_model.dart';
import '../models/pemandu_model.dart';
import '../models/user_model.dart';
import '../models/wisata_model.dart';

typedef BarisData = Map<String, dynamic>;

class SupabaseService {
  final SupabaseClient _client = Supabase.instance.client;

  // ===========================================================================
  // UC-02: AUTENTIKASI (LOGIN & REGISTER)
  // ===========================================================================
  async.Future<UserModel?> login(String email, String password) async {
    final res = await _client
        .from('users')
        .select()
        .eq('email', email.trim())
        .eq('password', password)
        .maybeSingle();

    if (res == null) return null;
    return UserModel.fromJson(res);
  }

  async.Future<UserModel> registerWisatawan({
    required String nama,
    required String email,
    required String password,
  }) async {
    final res = await _client
        .from('users')
        .insert({
          'nama': nama.trim(),
          'email': email.trim(),
          'password': password,
          'role': 'wisatawan',
        })
        .select()
        .single();

    return UserModel.fromJson(res);
  }

  // ===========================================================================
  // UC-01 & UC-06: WISATA & PEMANDU (KATALOG + CRUD ADMIN)
  // ===========================================================================
  async.Future<List<WisataModel>> getWisata({String? kategori}) async {
    var query = _client.from('wisata').select();
    if (kategori != null && kategori != 'Semua') {
      query = query.eq('kategori', kategori);
    }
    final res = await query.order('id');
    return (res as List).map((e) => WisataModel.fromJson(e)).toList();
  }

  async.Future<void> tambahWisata(WisataModel wisata) async {
    await _client.from('wisata').insert(wisata.toJson());
  }

  async.Future<void> updateWisata(int id, WisataModel wisata) async {
    await _client.from('wisata').update(wisata.toJson()).eq('id', id);
  }

  async.Future<void> hapusWisata(int id) async {
    await _client.from('wisata').delete().eq('id', id);
  }

  async.Future<List<PemanduModel>> getSemuaPemandu() async {
    final res = await _client.from('pemandu').select().order('id');
    return (res as List).map((e) => PemanduModel.fromJson(e)).toList();
  }

  async.Future<void> tambahPemandu(PemanduModel pemandu) async {
    await _client.from('pemandu').insert(pemandu.toJson());
  }

  async.Future<void> updatePemandu(int id, PemanduModel pemandu) async {
    await _client.from('pemandu').update(pemandu.toJson()).eq('id', id);
  }

  async.Future<void> hapusPemandu(int id) async {
    await _client.from('pemandu').delete().eq('id', id);
  }

  // ===========================================================================
  // UC-03: VALIDASI PEMANDU ANTI-BENTROK & PEMESANAN
  // ===========================================================================
  async.Future<List<PemanduModel>> getPemanduTersedia({
    required String tanggal, // YYYY-MM-DD
    required String jam,     // HH:mm:ss
  }) async {
    final bookedRes = await _client
        .from('booking')
        .select('pemandu_id')
        .eq('tanggal_kunjungan', tanggal)
        .eq('jam_kunjungan', jam)
        .inFilter('status', ['Menunggu Pembayaran', 'Lunas', 'Check-in'])
        .not('pemandu_id', 'is', null);

    final bookedIds = (bookedRes as List)
        .map((e) => e['pemandu_id'] as int)
        .toSet();

    final allRes = await _client
        .from('pemandu')
        .select()
        .eq('status', 'Tersedia');

    return (allRes as List)
        .map((e) => PemanduModel.fromJson(e))
        .where((p) => !bookedIds.contains(p.id))
        .toList();
  }

  // ===========================================================================
  // UC-04 & UC-05: BOOKING, E-TICKET QR, RIWAYAT & BATAL TIKET
  // ===========================================================================
  async.Future<BookingModel> buatBooking({
    required int userId,
    required int pemanduId,
    required String namaPemesan,
    required String namaPemandu,
    required String daftarWisata,
    required String tanggalKunjungan,
    required String jamKunjungan,
    required int jumlahOrang,
    required int totalHarga,
    required String metodePembayaran,
  }) async {
    final kodeQr = 'DIENG-${DateTime.now().millisecondsSinceEpoch}';

    final res = await _client
        .from('booking')
        .insert({
          'user_id': userId,
          'pemandu_id': pemanduId,
          'kode_qr': kodeQr,
          'nama_pemesan': namaPemesan,
          'nama_pemandu': namaPemandu,
          'daftar_wisata': daftarWisata,
          'tanggal_kunjungan': tanggalKunjungan,
          'jam_kunjungan': jamKunjungan,
          'jumlah_orang': jumlahOrang,
          'total_harga': totalHarga,
          'metode_pembayaran': metodePembayaran,
          'status': 'Lunas',
        })
        .select()
        .single();

    return BookingModel.fromJson(res);
  }

  async.Future<List<BookingModel>> getRiwayatUser(int userId) async {
    final res = await _client
        .from('booking')
        .select()
        .eq('user_id', userId)
        .order('created_at', ascending: false);
    return (res as List).map((e) => BookingModel.fromJson(e)).toList();
  }

  async.Future<void> batalkanBooking(int bookingId) async {
    await _client
        .from('booking')
        .update({'status': 'Dibatalkan'})
        .eq('id', bookingId)
        .neq('status', 'Check-in');
  }

  // ===========================================================================
  // UC-07: SCAN QR CHECK-IN (ADMIN POKDARWIS)
  // ===========================================================================
  async.Future<BookingModel?> validasiDanCheckInQr(String kodeQr) async {
    final res = await _client
        .from('booking')
        .select()
        .eq('kode_qr', kodeQr.trim())
        .maybeSingle();

    if (res == null) return null;
    if (res['status'] != 'Lunas') return BookingModel.fromJson(res);

    final updated = await _client
        .from('booking')
        .update({'status': 'Check-in'})
        .eq('id', res['id'])
        .select()
        .single();

    return BookingModel.fromJson(updated);
  }

  // ===========================================================================
  // UC-08, UC-09 & UC-10: DASHBOARD & ANALISIS (PENGELOLA USAHA)
  // ===========================================================================
  async.Future<List<BarisData>> getDashboardHarian({
    required String startDate, // YYYY-MM-DD
    required String endDate,   // YYYY-MM-DD
  }) async {
    final res = await _client
        .from('view_dashboard_harian')
        .select()
        .gte('tanggal_kunjungan', startDate)
        .lte('tanggal_kunjungan', endDate)
        .order('tanggal_kunjungan');
    return List<BarisData>.from(res as List);
  }

  async.Future<List<BarisData>> getAnalisisBulanan() async {
    final res = await _client
        .from('view_analisis_bulanan')
        .select()
        .order('bulan');
    return List<BarisData>.from(res as List);
  }
}