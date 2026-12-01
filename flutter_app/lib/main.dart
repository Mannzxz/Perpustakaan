import 'package:flutter/material.dart';

void main() => runApp(const MyApp());

// ====== Warna tema (dipakai konsisten di seluruh UI) ======
const kPrimary = Color(0xFF3F51B5);
const kAccent = Color(0xFF7C4DFF);
const kBg = Color(0xFFF5F6FA);
const kBorder = Color(0xFFE0E3EF);

// ====== Model & data dummy ======
class Book {
  final int id;
  final String title;
  final String author;
  final String category;
  final String cover; // path asset gambar
  final double rating;
  final bool available;

  const Book({
    required this.id,
    required this.title,
    required this.author,
    required this.category,
    required this.cover,
    required this.rating,
    required this.available,
  });
}

const List<Book> kBooks = [
  Book(id: 1, title: 'Laskar Pelangi', author: 'Andrea Hirata', category: 'Novel', cover: 'assets/covers/cover_1.png', rating: 4.8, available: true),
  Book(id: 2, title: 'Bumi Manusia', author: 'Pramoedya A. Toer', category: 'Novel', cover: 'assets/covers/cover_2.png', rating: 4.9, available: false),
  Book(id: 3, title: 'Atomic Habits', author: 'James Clear', category: 'Pengembangan Diri', cover: 'assets/covers/cover_3.png', rating: 4.7, available: true),
  Book(id: 4, title: 'Filosofi Teras', author: 'Henry Manampiring', category: 'Pengembangan Diri', cover: 'assets/covers/cover_4.png', rating: 4.6, available: true),
  Book(id: 5, title: 'Clean Code', author: 'Robert C. Martin', category: 'Teknologi', cover: 'assets/covers/cover_5.png', rating: 4.5, available: true),
  Book(id: 6, title: 'Dasar Pemrograman Web', author: 'Tim Penulis', category: 'Teknologi', cover: 'assets/covers/cover_6.png', rating: 4.2, available: false),
  Book(id: 7, title: 'Sapiens', author: 'Yuval Noah Harari', category: 'Sejarah', cover: 'assets/covers/cover_7.png', rating: 4.7, available: true),
  Book(id: 8, title: 'Basis Data untuk Pemula', author: 'Tim Penulis', category: 'Teknologi', cover: 'assets/covers/cover_8.png', rating: 4.3, available: true),
];

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Katalog Perpustakaan',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: kPrimary),
        scaffoldBackgroundColor: kBg,
      ),
      home: const HomeScreen(),
    );
  }
}

// ====== Satu-satunya halaman (single screen) ======
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchCtrl = TextEditingController();
  String _query = '';
  String _category = 'Semua';
  bool _onlyFav = false;
  final Set<int> _favs = {1, 4}; // favorit awal (dummy)

  final List<String> _categories = ['Semua', ...{for (final b in kBooks) b.category}];

  // Logika filter: pencarian + kategori + favorit
  List<Book> get _filtered {
    final q = _query.toLowerCase();
    return kBooks.where((b) {
      final matchQuery = b.title.toLowerCase().contains(q) || b.author.toLowerCase().contains(q);
      final matchCategory = _category == 'Semua' || b.category == _category;
      final matchFav = !_onlyFav || _favs.contains(b.id);
      return matchQuery && matchCategory && matchFav;
    }).toList();
  }

  bool get _filterActive => _query.isNotEmpty || _category != 'Semua' || _onlyFav;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _toggleFav(Book b) {
    final added = !_favs.contains(b.id);
    setState(() => added ? _favs.add(b.id) : _favs.remove(b.id));
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(added ? '“${b.title}” ditambahkan ke favorit' : '“${b.title}” dihapus dari favorit'),
        duration: const Duration(milliseconds: 1200),
        behavior: SnackBarBehavior.floating,
      ));
  }

  void _resetFilter() {
    setState(() {
      _searchCtrl.clear();
      _query = '';
      _category = 'Semua';
      _onlyFav = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final books = _filtered;
    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: Column(
        children: [
          _buildHeader(),
          const SizedBox(height: 38), // ruang untuk search bar yang menumpuk header
          _buildFilters(),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 12, 0),
            child: Row(
              children: [
                Text('${books.length} buku ditemukan',
                    style: const TextStyle(fontWeight: FontWeight.w600, color: Colors.black54)),
                const Spacer(),
                if (_filterActive) TextButton(onPressed: _resetFilter, child: const Text('Reset')),
              ],
            ),
          ),
          Expanded(child: books.isEmpty ? _buildEmpty() : _buildGrid(books)),
        ],
      ),
    );
  }

  // ---------- Header: Stack (gradient + search bar menumpuk) ----------
  Widget _buildHeader() {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 44),
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [kPrimary, kAccent],
            ),
            borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
          ),
          child: SafeArea(
            bottom: false,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Halo, Mahasiswa 👋', style: TextStyle(color: Colors.white70, fontSize: 14)),
                          SizedBox(height: 4),
                          Text('Mau baca apa hari ini?',
                              style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: const BoxDecoration(color: Color(0x33FFFFFF), shape: BoxShape.circle),
                      child: const Icon(Icons.local_library_rounded, color: Colors.white),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    _StatTile(value: '${kBooks.length}', label: 'Total Buku'),
                    const SizedBox(width: 10),
                    _StatTile(value: '${kBooks.where((b) => b.available).length}', label: 'Tersedia'),
                    const SizedBox(width: 10),
                    _StatTile(value: '${_favs.length}', label: 'Favorit'),
                  ],
                ),
              ],
            ),
          ),
        ),
        Positioned(
          left: 20,
          right: 20,
          bottom: -26,
          child: Material(
            elevation: 4,
            borderRadius: BorderRadius.circular(16),
            child: TextField(
              controller: _searchCtrl,
              onChanged: (v) => setState(() => _query = v),
              decoration: InputDecoration(
                hintText: 'Cari judul atau penulis...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _query.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () => setState(() {
                          _searchCtrl.clear();
                          _query = '';
                        }),
                      ),
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(vertical: 14),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ---------- Filter: chip favorit + chip kategori (ListView horizontal) ----------
  Widget _buildFilters() {
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Row(
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 20, right: 8),
            child: FilterChip(
              avatar: Icon(_onlyFav ? Icons.favorite : Icons.favorite_border, size: 18, color: Colors.red),
              label: const Text('Favorit'),
              selected: _onlyFav,
              showCheckmark: false,
              backgroundColor: Colors.white,
              selectedColor: const Color(0xFFFFE3E3),
              shape: const StadiumBorder(side: BorderSide(color: kBorder)),
              onSelected: (v) => setState(() => _onlyFav = v),
            ),
          ),
          Expanded(
            child: SizedBox(
              height: 44,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.only(right: 20),
                itemCount: _categories.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, i) {
                  final c = _categories[i];
                  final selected = c == _category;
                  return ChoiceChip(
                    label: Text(c),
                    selected: selected,
                    showCheckmark: false,
                    backgroundColor: Colors.white,
                    selectedColor: kPrimary,
                    labelStyle: TextStyle(color: selected ? Colors.white : Colors.black87, fontWeight: FontWeight.w500),
                    shape: const StadiumBorder(side: BorderSide(color: kBorder)),
                    onSelected: (_) => setState(() => _category = c),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ---------- Grid buku ----------
  Widget _buildGrid(List<Book> books) {
    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 210,
        mainAxisSpacing: 14,
        crossAxisSpacing: 14,
        childAspectRatio: 0.6,
      ),
      itemCount: books.length,
      itemBuilder: (context, i) {
        final b = books[i];
        return _BookCard(book: b, isFav: _favs.contains(b.id), onFav: () => _toggleFav(b));
      },
    );
  }

  Widget _buildEmpty() {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.search_off_rounded, size: 64, color: Colors.black26),
          SizedBox(height: 12),
          Text('Buku tidak ditemukan', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
          SizedBox(height: 4),
          Text('Coba kata kunci atau filter lain', style: TextStyle(color: Colors.black54)),
        ],
      ),
    );
  }
}

// ====== Komponen: kotak statistik di header ======
class _StatTile extends StatelessWidget {
  final String value;
  final String label;
  const _StatTile({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(color: const Color(0x26FFFFFF), borderRadius: BorderRadius.circular(14)),
        child: Column(
          children: [
            Text(value, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
            Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12)),
          ],
        ),
      ),
    );
  }
}

// ====== Komponen: kartu buku ======
class _BookCard extends StatelessWidget {
  final Book book;
  final bool isFav;
  final VoidCallback onFav;
  const _BookCard({required this.book, required this.isFav, required this.onFav});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.asset(book.cover, fit: BoxFit.cover),
                Positioned(
                  top: 8,
                  right: 8,
                  child: Material(
                    color: Colors.white,
                    elevation: 2,
                    shape: const CircleBorder(),
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: onFav,
                      child: Padding(
                        padding: const EdgeInsets.all(6),
                        child: Icon(isFav ? Icons.favorite : Icons.favorite_border,
                            size: 20, color: isFav ? Colors.red : Colors.black45),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: 8,
                  bottom: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: book.available ? const Color(0xFF2E7D32) : const Color(0xFF757575),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(book.available ? 'Tersedia' : 'Dipinjam',
                        style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600)),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(book.title,
                    maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                const SizedBox(height: 2),
                Text(book.author,
                    maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.black54, fontSize: 12)),
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Icon(Icons.star_rounded, color: Color(0xFFFFB300), size: 16),
                    const SizedBox(width: 2),
                    Text(book.rating.toStringAsFixed(1), style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12)),
                    const Spacer(),
                    Flexible(
                      child: Text(book.category,
                          maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: kPrimary, fontSize: 11)),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
