# Katalog Perpustakaan (Flutter – Single Screen, Data Dummy)

## Cara menjalankan
1. Pastikan Flutter sudah terpasang (`flutter doctor`).
2. Buka terminal di folder ini, lalu jalankan:
   ```
   flutter create .
   flutter pub get
   flutter run
   ```
   (`flutter create .` hanya melengkapi folder android/ios/web; file `lib/main.dart` dan `pubspec.yaml` tidak ditimpa.)
3. Hapus folder `test/` jika muncul error dari `widget_test.dart`.

## Widget yang dipakai
| Syarat tugas | Dipakai di |
|---|---|
| Container, Row, Column, Stack | Header (Stack + Container gradient), statistik (Row), kartu buku (Column, Stack) |
| Expanded / Flexible | Statistik (Expanded), gambar kartu (Expanded), kategori kartu (Flexible), daftar chip (Expanded) |
| ListView / GridView | `ListView.separated` (chip kategori horizontal), `GridView.builder` (daftar buku) |
| Image, Card, Text | `Image.asset` cover, `Card` buku, `Text` di semua komponen |
| Komponen interaktif | Pencarian, filter kategori, filter favorit, tombol love + SnackBar, tombol Reset |
