import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:tugas_85_app/profile_screen.dart';
import 'package:tugas_85_app/save_screen.dart';
import 'package:tugas_85_app/explore_screen.dart';
import 'package:tugas_85_app/news_detail_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  String _userName = 'Reader';
  bool _isLoading = true;

  // ========= TAMBAHAN: TANGGAL & GREETING REALTIME =========
  String get _formattedDateId {
    final now = DateTime.now();
    const dayNames = [
      '', // index 0 tidak dipakai
      'Senin',
      'Selasa',
      'Rabu',
      'Kamis',
      'Jumat',
      'Sabtu',
      'Minggu',
    ];
    const monthNames = [
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember',
    ];

    final dayName = dayNames[now.weekday];
    final monthName = monthNames[now.month - 1];
    return '$dayName, ${now.day} $monthName ${now.year}';
  }

  String get _greetingText {
    final hour = DateTime.now().hour;
    if (hour >= 4 && hour < 11) {
      return 'Selamat Pagi';
    } else if (hour >= 11 && hour < 15) {
      return 'Selamat Siang';
    } else if (hour >= 15 && hour < 18) {
      return 'Selamat Sore';
    } else {
      return 'Selamat Malam';
    }
  }
  // =========================================================

  // --- KATEGORI ---
  final List<String> _categories = ["All", "Politics", "Technology", "Sports", "Business"];
  int _selectedCategoryIndex = 0;

  // --- DATA BERITA LENGKAP ---
  final List<Map<String, String>> _newsList = [
    // POLITIK
    {
      "title": "Banjir Bandang Terjang Wilayah Sumatra, Ribuan Warga Mengungsi",
      "category": "Politics",
      "date": "1 hour ago",
      "image": "assets/images/banjir_sumatra.png",
    },
    {
      "title": "Debat Calon Pemimpin Daerah Berlangsung Panas",
      "category": "Politics",
      "date": "2 hours ago",
      "image": "assets/images/debat.png",
    },
    {
      "title": "Pemerintah Sahkan Undang-Undang Perlindungan Data Baru",
      "category": "Politics",
      "date": "4 hours ago",
      "image": "assets/images/sah_uud.png",
    },
    {
      "title": "KTT ASEAN 2025 Fokus pada Stabilitas Ekonomi Kawasan",
      "category": "Politics",
      "date": "5 hours ago",
      "image": "assets/images/ktt.png",
    },
    {
      "title": "Proyek Pembangunan Ibu Kota Baru Capai 80%",
      "category": "Politics",
      "date": "1 day ago",
      "image": "assets/images/ikn.png",
    },

    // TEKNOLOGI
    {
      "title": "Smartphone Lipat Terbaru Resmi Dirilis dengan Fitur AI",
      "category": "Technology",
      "date": "30 min ago",
      "image": "assets/images/hp_lipat.png",
    },
    {
      "title": "Inovasi Mobil Listrik Jarak Jauh Mulai Masuk Pasar Indonesia",
      "category": "Technology",
      "date": "3 hours ago",
      "image": "assets/images/mobil_listrik.png",
    },
    {
      "title": "Google Umumkan Algoritma Pencarian Baru Berbasis Konteks",
      "category": "Technology",
      "date": "6 hours ago",
      "image": "assets/images/google.png",
    },
    {
      "title": "Ancaman Cyber Attack Meningkat, Perusahaan Perketat Keamanan",
      "category": "Technology",
      "date": "1 day ago",
      "image": "assets/images/hacker.png",
    },

    // SPORTS
    {
      "title": "Timnas Indonesia Lolos ke Final Piala Asia 2025",
      "category": "Sports",
      "date": "2 hours ago",
      "image": "assets/images/timnas.png",
    },
    {
      "title": "Juara Dunia MotoGP Ditentukan di Sirkuit Mandalika",
      "category": "Sports",
      "date": "4 hours ago",
      "image": "assets/images/gp.png",
    },
    {
      "title": "Turnamen Bulutangkis Indonesia Open Segera Digelar",
      "category": "Sports",
      "date": "1 day ago",
      "image": "assets/images/bulutangkis.png",
    },

    // BISNIS
    {
      "title": "IHSG Menguat Tajam di Penutupan Perdagangan Akhir Pekan",
      "category": "Business",
      "date": "1 hour ago",
      "image": "assets/images/ihsg.png",
    },
    {
      "title": "Startup Unicorn Lokal Mulai Ekspansi ke Pasar Eropa",
      "category": "Business",
      "date": "3 hours ago",
      "image": "assets/images/kuda_poni.png",
    },
    {
      "title": "Harga Emas Antam Naik Imbas Ketidakpastian Global",
      "category": "Business",
      "date": "5 hours ago",
      "image": "assets/images/emas.png",
    },
    {
      "title": "Bank Indonesia Tahan Suku Bunga Acuan di 5.75%",
      "category": "Business",
      "date": "1 day ago",
      "image": "assets/images/bank_indonesia.png",
    },
    {
      "title": "Ekspor Komoditas Non-Migas Indonesia Catat Rekor Baru",
      "category": "Business",
      "date": "2 days ago",
      "image": "assets/images/ekspor.png",
    },
  ];

  // --- LOGIKA FILTER BERITA ---
  List<Map<String, String>> get _filteredNews {
    final selectedCategory = _categories[_selectedCategoryIndex];
    if (selectedCategory == "All") {
      return _newsList;
    }
    return _newsList.where((news) => news['category'] == selectedCategory).toList();
  }

  @override
  void initState() {
    super.initState();
    _loadUserName();
  }

  Future<void> _loadUserName() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        final doc = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
        final data = doc.data();
        if (mounted) {
          setState(() {
            _userName = data?['name'] ?? 'Reader';
            _isLoading = false;
          });
        }
      } else {
        if (mounted) setState(() => _isLoading = false);
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _onNavBarTapped(int index) {
    if (index == 1) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const SaveScreen()),
      );
    } else if (index == 2) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const ExploreScreen()),
      );
    } else if (index == 3) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const ProfileScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final displayNews = _filteredNews;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Row(
          children: const [
            Text("Daily", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 24)),
            Text("News", style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold, fontSize: 24)),
          ],
        ),
        actions: [
          IconButton(icon: const Icon(Icons.search, color: Colors.black), onPressed: () {}),
          IconButton(icon: const Icon(Icons.notifications_none, color: Colors.black), onPressed: () {}),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ====== BAGIAN YANG DIUBAH ======
            Text(
              _formattedDateId, // <-- realtime tanggal
              style: TextStyle(color: Colors.grey[600], fontSize: 14),
            ),
            const SizedBox(height: 4),
            Text(
              "${_greetingText}, $_userName 👋", // <-- greeting realtime
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.black87),
            ),
            // =================================
            
            const SizedBox(height: 20),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: const [
                Text("Breaking News", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                Text("See All", style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 12),
            _buildBreakingNewsCard(),

            const SizedBox(height: 24),

            SizedBox(
              height: 40,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: _categories.length,
                itemBuilder: (context, index) {
                  final isSelected = index == _selectedCategoryIndex;
                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        _selectedCategoryIndex = index;
                      });
                    },
                    child: Container(
                      margin: const EdgeInsets.only(right: 12),
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                      decoration: BoxDecoration(
                        color: isSelected ? Colors.red : Colors.grey[200],
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        _categories[index],
                        style: TextStyle(
                          color: isSelected ? Colors.white : Colors.black,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 24),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text("Recommendation", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                if (_selectedCategoryIndex != 0)
                  Text(
                    "Showing: ${_categories[_selectedCategoryIndex]}",
                    style: TextStyle(fontSize: 12, color: Colors.red[400]),
                  ),
              ],
            ),
            const SizedBox(height: 12),

            if (displayNews.isEmpty)
              const Padding(
                padding: EdgeInsets.all(20.0),
                child: Center(child: Text("Tidak ada berita di kategori ini")),
              )
            else
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: displayNews.length,
                itemBuilder: (context, index) {
                  final news = displayNews[index];
                  return _buildNewsTile(
                    title: news['title']!,
                    category: news['category']!,
                    date: news['date']!,
                    imagePath: news['image']!,
                  );
                },
              ),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  Widget _buildBreakingNewsCard() {
    return Container(
      width: double.infinity,
      height: 220,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        image: const DecorationImage(
          image: AssetImage("assets/images/dogs4.png"),
          fit: BoxFit.cover,
        ),
      ),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: LinearGradient(
            colors: [Colors.black.withOpacity(0.8), Colors.transparent],
            begin: Alignment.bottomCenter,
            end: Alignment.topCenter,
          ),
        ),
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.red,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Text("Trending", style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
            ),
            const SizedBox(height: 8),
            const Text(
              "Penemuan Spesies Anjing Langka di Hutan Amazon",
              style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Row(
              children: const [
                Text("Oleh Admin", style: TextStyle(color: Colors.white70, fontSize: 12)),
                SizedBox(width: 10),
                Icon(Icons.circle, size: 4, color: Colors.white70),
                SizedBox(width: 10),
                Text("25 Okt 2025", style: TextStyle(color: Colors.white70, fontSize: 12)),
              ],
            )
          ],
        ),
      ),
    );
  }

  Widget _buildNewsTile({required String title, required String category, required String date, required String imagePath}) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => NewsDetailScreen(
              title: title,
              category: category,
              date: date,
              imagePath: imagePath,
            ),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.asset(
                imagePath,
                width: 100,
                height: 100,
                fit: BoxFit.cover,
                errorBuilder: (ctx, err, _) => Container(width: 100, height: 100, color: Colors.grey[300]),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(category, style: const TextStyle(color: Colors.red, fontSize: 12, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text(title, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.access_time, size: 14, color: Colors.grey),
                      const SizedBox(width: 4),
                      Text(date, style: const TextStyle(color: Colors.grey, fontSize: 12)),
                      const Spacer(),
                      const Icon(Icons.bookmark_border, size: 20),
                    ],
                  )
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomNav() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, -5))],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _navItem(Icons.home_filled, "Home", true, 0),
          _navItem(Icons.bookmark_border, "Saved", false, 1),
          _navItem(Icons.explore_outlined, "Explore", false, 2),
          _navItem(Icons.person_outline, "Profile", false, 3),
        ],
      ),
    );
  }

  Widget _navItem(IconData icon, String label, bool isActive, int index) {
    return GestureDetector(
      onTap: () => _onNavBarTapped(index),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: isActive ? Colors.red : Colors.grey, size: 26),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              color: isActive ? Colors.red : Colors.grey,
              fontSize: 10,
              fontWeight: FontWeight.w600,
            ),
          )
        ],
      ),
    );
  }
}
