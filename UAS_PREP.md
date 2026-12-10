# Persiapan UAS Live Code: Senada

Semua nomor baris diambil dari kode saat ini. Hafalkan **peta use case ke file** dulu, lalu pahami satu per satu.

## 0. Arsitektur dalam 60 detik

- `main.dart` menjalankan `MyApp` (`app/app.dart`).
- `MyApp` membuat 3 controller (`PlayerController`, `FavoritesController`, `HistoryController`). Ketiganya `ChangeNotifier`.
- Controller dibagikan ke semua layar lewat `AppScope` (`InheritedWidget`, `app/app_scope.dart`). Cara ambil: `AppScope.of(context).favorites`.
- Layar membaca state dengan `ListenableBuilder(listenable: controller, builder: ...)`. Saat controller memanggil `notifyListeners()`, builder dijalankan ulang.
- Navigasi: route bernama di `app_routes.dart`, dipetakan ke layar di `app_router.dart`.
- Pola utama yang harus bisa kamu jelaskan: **UI -> panggil method controller -> controller ubah data -> `notifyListeners()` -> `ListenableBuilder` rebuild**.

## 1. Peta use case ke file

| Use case | File utama | Pendukung |
|---|---|---|
| Melihat onboarding / mulai aplikasi | `features/onboarding/welcome_screen.dart` | `app_router.dart`, `pressable.dart` |
| Berpindah tab (Explore, Favorit, Riwayat) | `app/main_shell.dart` | `core/widgets/floating_bottom_bar.dart` |
| Melihat dashboard (Baru Diputar, Album Pilihan, Lagu Populer) | `features/explore/explore_screen.dart` (`_Dashboard`, baris 75) | `core/data/sample_songs.dart` |
| Mencari lagu / album / artis | `explore_controller.dart` + `explore_screen.dart` (`_SearchResults`, 157) | `core/widgets/search_field.dart`, `core/data/muzo_api.dart` |
| Melihat isi album / artis | `features/explore/collection_screen.dart` | `app_router.dart` |
| Memutar lagu | `features/player/player_controller.dart` (`play`, 71) | `core/widgets/song_tile.dart`, `core/data/stream_api.dart` |
| Kontrol mini player | `features/player/widgets/mini_player.dart` | `glass_surface.dart` |
| Kontrol pemutar penuh (play/pause, next, prev, seek) | `features/player/now_playing_screen.dart` | `player_controller.dart` |
| Melihat lirik | `features/player/widgets/lyrics_view.dart` | `core/data/lyrics_api.dart` |
| Menambah / menghapus favorit | `features/favorites/widgets/favorite_button.dart` | `favorites_controller.dart` |
| **Melihat lagu favorit** | `features/favorites/favorites_screen.dart` | `favorites_controller.dart`, `song_tile.dart` |
| Melihat riwayat putar | `features/history/history_screen.dart` | `history_controller.dart`, `core/utils/format.dart` |
| Menghapus riwayat | `history_screen.dart` (`_confirmClear`, 12) | `history_controller.dart` (`clear`, 18) |

## 2. Contoh: "Melihat lagu favorit"

File: `lib/features/favorites/favorites_screen.dart`

### Alur kode

1. `FavoritesScreen` adalah **StatelessWidget**. Tidak punya state sendiri, karena datanya hidup di `FavoritesController`.
2. `AppScope.of(context)` (baris 14) mengambil controller bersama.
3. `ListenableBuilder` (baris 18) dengan `Listenable.merge([favorites, player])` (baris 19) mendengarkan **dua** controller sekaligus. Favorites berubah: daftar berubah. Player berubah: penanda lagu aktif berubah.
4. `CustomScrollView` + `slivers`: header, lalu salah satu dari kosong atau daftar.
5. `if (songs.isEmpty)` pakai `SliverFillRemaining(hasScrollBody: false)` supaya `EmptyState` mengisi sisa layar. Selain itu `SliverList.builder` (baris 53) membangun item hanya yang terlihat (lazy).
6. Tiap item `SongTile` dengan `key: ValueKey(songs[i].id)` (supaya Flutter melacak item yang sama saat daftar berubah), `isActive` (lagu yang sedang diputar), `onTap`, dan `trailing: FavoriteButton`.

### Pertanyaan yang mungkin muncul

- **Scaffold-nya mana?** Ada dua, bersarang. Luar: `MainShell` (`main_shell.dart:23`), `body` = `IndexedStack` berisi 3 tab, `bottomNavigationBar` = `Column` berisi `MiniPlayer` + `FloatingBottomBar`, `extendBody: true` membuat konten mengalir di belakang bar kaca. Dalam: `FavoritesScreen` punya Scaffold sendiri yang hanya berisi `body` (tanpa bar), supaya semua layar seragam. Bar bawah tetap hanya satu, di Scaffold luar.
- **Kenapa `IndexedStack`?** Semua tab tetap hidup, jadi state (scroll, teks pencarian) tidak hilang saat pindah tab. `index: _index` menentukan tab yang terlihat.
- **Kenapa `SafeArea(bottom: false)`?** Atas aman dari notch, bawah dibiarkan karena bar bawah ditangani Scaffold. Padding bawah dihitung manual dengan `MediaQuery.paddingOf(context).bottom + 16`.
- **Tombol "Putar" ngapain?** `scope.player.play(songs.first, queue: songs)`: putar lagu pertama, antrean = semua favorit, jadi next/previous berjalan di daftar favorit.
- **Kenapa `trailing` null saat kosong?** Tombol Putar tidak ada gunanya bila tidak ada lagu.
- **Kenapa `Listenable.merge`?** Satu builder untuk banyak sumber, tanpa `ListenableBuilder` bertingkat.
- **`songs` di controller kenapa `List.unmodifiable`?** (`favorites_controller.dart:9`) Supaya UI tidak bisa mengubah list langsung; semua perubahan harus lewat `toggle`, yang memanggil `notifyListeners()`.
- **`toggle` bekerja bagaimana?** Cek `isFavorite` (berdasarkan `id`): kalau ada `removeWhere`, kalau tidak `insert(0, song)` (terbaru di atas), lalu `notifyListeners()`.
- **Ikon hati berubah bagaimana?** `favorite_button.dart`: `ListenableBuilder` pada `favorites`; `AnimatedSwitcher` menganimasikan pergantian ikon; `key: ValueKey(isFavorite)` wajib supaya `AnimatedSwitcher` tahu widget-nya berganti.
- **Apa itu `AppScope.updateShouldNotify => false`?** Controller tidak pernah diganti instance-nya, jadi `AppScope` tidak perlu memberi tahu widget turunan. Yang berubah adalah isi controller, itu urusan `ListenableBuilder`.
- **Apakah favorit tersimpan permanen?** Tidak. Hanya di memori (`List<Song>`), hilang saat app ditutup. Jawab jujur; upgrade: `shared_preferences`.

### Live code yang mungkin diminta (siapkan jawabannya)

**a. Tampilkan jumlah favorit di header** (paling kecil, `ScreenHeader` sudah punya parameter `caption`):

```dart
ScreenHeader(
  title: 'Favorit',
  caption: songs.isEmpty ? null : '${songs.length} lagu',
  trailing: ...,
),
```

**b. Tombol hapus semua favorit.** Controller:

```dart
void clear() {
  _songs.clear();
  notifyListeners();
}
```

Screen (ganti `trailing` dengan `Row`, atau tambahkan `IconButton`):

```dart
trailing: songs.isEmpty
    ? null
    : Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            tooltip: 'Hapus semua',
            onPressed: scope.favorites.clear,
            icon: const Icon(Icons.delete_outline_rounded),
          ),
          FilledButton.icon(...tombol Putar yang lama...),
        ],
      ),
```

**c. Geser untuk menghapus** (bungkus `SongTile` di `itemBuilder`):

```dart
itemBuilder: (context, i) => Dismissible(
  key: ValueKey(songs[i].id),
  direction: DismissDirection.endToStart,
  onDismissed: (_) => scope.favorites.toggle(songs[i]),
  background: Container(
    color: Colors.red,
    alignment: Alignment.centerRight,
    padding: const EdgeInsets.only(right: 20),
    child: const Icon(Icons.delete, color: Colors.white),
  ),
  child: SongTile(...isi yang lama tanpa key...),
),
```

**d. Urutkan A-Z** (di `builder`, baris 21):

```dart
final songs = [...scope.favorites.songs]..sort((a, b) => a.title.compareTo(b.title));
```

## 3. Use case lain: ringkasan cepat + live code tebakan

### Riwayat (`history_screen.dart`, `history_controller.dart`)
- `add(song)` dipanggil dari `PlayerController._start()` (baris 118). Hapus entri lama dengan `id` sama lalu `insert(0, ...)`: **satu entri per lagu, terbaru di atas**.
- `_confirmClear`: `showAdaptiveDialog` mengembalikan `bool?` (`true` bila "Hapus"); `ok ?? false` menangani dialog ditutup tanpa memilih.
- Subtitle: `timeAgo(entry.playedAt)` dari `core/utils/format.dart`.
- Live code: **batasi 50 entri** di `add()`: `if (_entries.length > 50) _entries.removeLast();`. **Hapus satu entri**: tambah `void remove(Song s) { _entries.removeWhere((e) => e.song.id == s.id); notifyListeners(); }` lalu pasang `Dismissible` seperti favorit.

### Pencarian (`explore_controller.dart`, `explore_screen.dart`)
- `SearchField.onChanged` -> `_explore.search`. Setiap ketikan dipanggil, tapi request baru dikirim 600 ms setelah berhenti mengetik (**debounce** dengan `Timer`, baris 43).
- `_fetch` menjalankan 3 pencarian paralel: `(a, b, c).wait` (record + `Future.wait`).
- `if (query != _query.trim()) return;` (baris 66) membuang hasil basi bila user sudah mengetik hal lain (**race condition guard**).
- `isSearching` menentukan tampilan: dashboard atau hasil.
- `ExploreScreen` itu **Stateful** karena memegang `ExploreController`, `TextEditingController`, dan `_tab`, serta harus `dispose` keduanya.
- Live code: ubah debounce jadi 300 ms; minimal 2 karakter (`isSearching => _query.trim().length >= 2`); tambah tab ke-4 (ubah `_labels` di `_SearchTabs` dan tambah cabang `switch (tab)`).

### Memutar lagu (`player_controller.dart`)
- `play(song, queue:)`: simpan antrean, cari `_index` lewat `id`, lalu `_start()`.
- `_start()` (baris 111): naikkan `_loadId`, reset posisi, catat riwayat, jeda audio lama, muat lirik di latar, lalu `setAudioSource(fetchAudioSource(id))`. `if (id != _loadId) return;` mencegah lagu lama yang terlambat menimpa lagu baru.
- `next()`: `(_index + 1) % _queue.length` (modulo = kembali ke awal setelah lagu terakhir).
- `previous()`: bila posisi > 3 detik, hanya mengulang lagu; kalau tidak, mundur satu lagu. `(_index - 1 + length) % length` supaya tidak negatif.
- `progress` = posisi / durasi (0..1), dipakai `Slider` dan `LinearProgressIndicator`.
- Live code: **tambah shuffle** (`bool _shuffle`, toggle + `notifyListeners()`, di `next()` pakai `Random().nextInt(_queue.length)`), **repeat satu lagu** (di listener `completed`: kalau repeat, `seek(Duration.zero)` lalu `_audio.play()`), **maju/mundur 10 detik** (`seek(position + const Duration(seconds: 10))`; `seek` sudah `clamp`).

### Pemutar penuh (`now_playing_screen.dart`)
- Scaffold: `appBar` berupa `PreferredSize(64)`, `bottomNavigationBar` berisi judul + progress + kontrol (disusun dengan `Table`), `body` = `Stack` (latar blur + konten). `extendBody` dan `extendBodyBehindAppBar` true supaya latar menutup seluruh layar.
- `_showLyrics` (state lokal) memilih `LyricsView` atau `_ArtworkView` lewat `AnimatedSwitcher` (butuh `ValueKey` berbeda).
- Geser ke bawah menutup: `onVerticalDragEnd` dengan `primaryVelocity > 400` -> `Navigator.pop`.
- `Hero(tag: nowPlayingArtworkTag)` ada di MiniPlayer dan di sini, tag harus sama.
- `Slider.onChanged: (v) => player.seek(song.duration * v)`.
- Live code: ganti warna/ukuran tombol play (`Container` 76x76), ubah ikon, tambah teks "judul - artis", tambah tombol di `_Controls`.

### Lirik (`lyrics_view.dart`)
- `player.lyrics` null = masih memuat; list kosong = tidak ada. `lyricIndex` = baris terakhir yang `time <= position`.
- Satu `GlobalKey` per baris; `Scrollable.ensureVisible` menggulir baris aktif ke tengah (`alignment: 0.35`), dipanggil di `addPostFrameCallback` karena baru bisa setelah frame selesai dibangun.
- Ketuk baris -> `player.seek(line.time)`. `ShaderMask` dengan gradient memudarkan tepi.

### Navigasi tab (`main_shell.dart`, `floating_bottom_bar.dart`)
- `_index` di `State`; `onTap: (i) => setState(() => _index = i)`.
- Live code **tambah tab ke-4**: tiga tempat harus diubah bersamaan: `children` di `IndexedStack`, `_items` di `FloatingBottomBar` (urutan harus sama), dan file layar barunya. Komentar di kode sudah menegaskan urutan harus sama.

### Album/Artis (`collection_screen.dart`)
- `loadSongs` adalah fungsi (`Future<List<Song>> Function()`) yang dikirim dari `app_router.dart`, jadi satu layar dipakai untuk album dan artis (`circle: true` untuk foto bulat).
- `late final _songs = widget.loadSongs();` memastikan request hanya sekali, bukan setiap `build`.
- `FutureBuilder` + `snapshot.connectionState` / `hasError` / `songs.isEmpty` = 4 tampilan (loading, error, kosong, daftar).

### Welcome (`welcome_screen.dart`)
- `PageView.builder` + `PageController`; `onPageChanged` memperbarui `_page`; `_isLast` mengubah tombol jadi "Mulai" dan menyembunyikan "Lewati".
- `pushReplacementNamed` (baris 56): welcome diganti home, jadi tombol back tidak kembali ke onboarding.
- Live code: tambah halaman ke-4 = tambah satu `_OnboardingPage` di list `_pages` (3 ikon), tidak perlu ubah kode lain.

## 4. Konsep dasar yang pasti ditanya

| Konsep | Jawaban singkat | Contoh di proyek |
|---|---|---|
| StatelessWidget vs StatefulWidget | Stateful punya `State` yang bisa berubah via `setState`; stateless tidak. | `FavoritesScreen` stateless (state di controller); `MainShell`, `ExploreScreen` stateful |
| `setState` | Menandai widget kotor, `build` dijalankan ulang. | `main_shell.dart:39` |
| `ChangeNotifier` + `notifyListeners` | Pola observer untuk state bersama. | semua `*_controller.dart` |
| `ListenableBuilder` | Rebuild bagian UI saat `Listenable` memberi sinyal. | semua screen |
| `InheritedWidget` | Bagikan data ke pohon di bawahnya tanpa lempar parameter. | `AppScope` |
| `dispose` | Lepas controller, timer, subscription agar tidak bocor. | `app.dart:30`, `explore_screen.dart:32` |
| `key` | Identitas widget agar state/animasi tepat saat daftar berubah. | `ValueKey(songs[i].id)` |
| Sliver | Item scroll lazy di dalam `CustomScrollView`. | favorit, riwayat, explore |
| `Future` + `async/await` | Operasi tidak langsung; `FutureBuilder` menampilkan statusnya. | `collection_screen.dart` |
| `Navigator.pushNamed` / `pop` | Tumpukan halaman. | `main_shell.dart:35` |
| `Scaffold` slot | `appBar`, `body`, `bottomNavigationBar`, `extendBody`. | `main_shell.dart`, `now_playing_screen.dart` |
| `const` constructor | Widget tidak dibuat ulang, hemat rebuild. | di seluruh kode |

## 5. Bagian yang terlihat janggal (siap dijelaskan atau diakui jujur)

- `MiniPlayer` swipe: `primaryVelocity < 0` (geser **kiri**) memanggil `previous()`, geser kanan `next()`. Biasanya terbalik (kiri = berikutnya). Jangan terkejut kalau ditanya.
- `now_playing_screen.dart:404`: tombol Berikutnya dibungkus `GestureDetector(onHorizontalDragEnd: ... next())`, jadi geser ke arah mana pun memanggil `next()`. Terlihat tidak disengaja.
- `progress` membagi dengan `song.duration.inMilliseconds`; bila durasi 0 hasilnya NaN/infinity (di UI sudah di-`clamp`, tapi `clamp` pada NaN tidak aman).
- Favorit dan riwayat hanya di memori (tidak persisten).
- Pemutaran berhenti saat app ditutup (ada komentar `shortcut:` di `player_controller.dart`, tanpa `audio_service`).

## 6. Strategi hari ujian

1. Saat diberi use case, cari **screen-nya dulu** (cari teks judul di `lib/features`), lalu **controller-nya**.
2. Saat ditanya baris tertentu, jelaskan dengan pola: "Ini X, tujuannya Y, kalau dihapus akibatnya Z".
3. Saat live code: ubah **satu hal kecil dulu**, `hot reload`, lalu lanjut. Kalau menambah method di controller, **jangan lupa `notifyListeners()`**; itu kesalahan paling umum.
4. Kalau lupa sintaks, sebut idenya dulu dan tulis kerangkanya; dosen biasanya menilai pemahaman alur.
