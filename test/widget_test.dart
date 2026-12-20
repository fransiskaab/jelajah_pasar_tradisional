import 'package:flutter_test/flutter_test.dart';
import 'package:jelajah_pasar_tradisional/data/pasar_data.dart';
import 'package:jelajah_pasar_tradisional/providers/auth_provider.dart';
import 'package:jelajah_pasar_tradisional/providers/favorite_provider.dart';
import 'package:jelajah_pasar_tradisional/providers/kunjungan_provider.dart';
import 'package:jelajah_pasar_tradisional/providers/pasar_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('akun demo dapat masuk dan sesi dipulihkan', () async {
    final auth = AuthProvider();
    await auth.loadSession();

    expect(
      await auth.signIn(username: 'pengunjung', password: 'Pass123!'),
      isTrue,
    );
    expect(auth.fullName, 'Pengunjung Pasar');
    expect(auth.email, 'pengunjung@pasar.id');

    final restoredAuth = AuthProvider();
    await restoredAuth.loadSession();
    expect(restoredAuth.isSignedIn, isTrue);
    expect(restoredAuth.username, 'pengunjung');
  });

  test('akun baru disimpan dan dapat masuk kembali', () async {
    final auth = AuthProvider();
    await auth.loadSession();

    expect(
      await auth.signUp(
        fullName: 'Pengguna Baru',
        username: 'pengguna',
        email: 'pengguna@pasar.id',
        password: 'Sandi123',
      ),
      isTrue,
    );
    expect(
      await auth.signIn(username: 'pengguna', password: 'Sandi123'),
      isTrue,
    );
    expect(auth.fullName, 'Pengguna Baru');
  });

  test('minimal 15 pasar tersedia dan memiliki empat foto galeri', () {
    expect(daftarPasarAwal.length, greaterThanOrEqualTo(15));
    for (final pasar in daftarPasarAwal) {
      expect(pasar.galleryUrls, hasLength(4), reason: pasar.nama);
    }
  });

  test('filter pasar berdasarkan wilayah hanya mengembalikan wilayah terpilih',
      () {
    final results = PasarProvider().filterPasar(wilayah: 'Jawa');
    expect(results, isNotEmpty);
    expect(results.every((pasar) => pasar.wilayah == 'Jawa'), isTrue);
  });

  test(
      'filter pasar berdasarkan kategori hanya mengembalikan kategori terpilih',
      () {
    final results = PasarProvider().filterPasar(kategori: {'Hasil Laut'});
    expect(results, isNotEmpty);
    expect(results.every((pasar) => pasar.kategori == 'Hasil Laut'), isTrue);
  });

  test('filter pasar berdasarkan kata kunci tidak peka huruf besar-kecil', () {
    final results = PasarProvider().filterPasar(query: '  pAdAnG  ');
    expect(results, isNotEmpty);
    expect(
      results.every(
        (pasar) =>
            pasar.nama.toLowerCase().contains('padang') ||
            pasar.lokasi.toLowerCase().contains('padang'),
      ),
      isTrue,
    );
  });

  test('filter wilayah, kategori, dan kata kunci dapat digabung', () {
    final results = PasarProvider().filterPasar(
      wilayah: 'Sumatra',
      kategori: {'Pangan & Jajanan'},
      query: 'padang',
    );
    expect(results, hasLength(1));
    expect(results.single.id, 'pasar-raya-padang');
  });

  test('favorit dan catatan tersimpan terpisah untuk setiap akun', () async {
    final favorites = FavoriteProvider();
    await favorites.loadFavorites('akun-satu');
    await favorites.toggleFavorite('akun-satu', 'pasar-beringharjo');
    await favorites.loadFavorites('akun-dua');
    expect(favorites.favoriteIds, isEmpty);
    await favorites.loadFavorites('akun-satu');
    expect(favorites.favoriteIds, contains('pasar-beringharjo'));

    final visits = KunjunganProvider();
    await visits.addNote(
      'akun-satu',
      'pasar-beringharjo',
      'Catatan akun satu',
    );
    await visits.loadNotes('akun-dua', 'pasar-beringharjo');
    expect(visits.notesFor('pasar-beringharjo'), isEmpty);
    await visits.loadNotes('akun-satu', 'pasar-beringharjo');
    expect(visits.notesFor('pasar-beringharjo'), ['Catatan akun satu']);
  });
}
