import 'package:flutter/material.dart';
import 'package:tugas_85_app/dashboard_screen.dart';
import 'package:tugas_85_app/profile_screen.dart';
import 'package:tugas_85_app/explore_screen.dart';

class SaveScreen extends StatefulWidget {
  const SaveScreen({super.key});

  @override
  State<SaveScreen> createState() => _SaveScreenState();
}

class _SaveScreenState extends State<SaveScreen> {
  // Data Dummy Berita yang Disimpan
  final List<Map<String, String>> _savedNews = [
    {
      "title": "Tips Menjaga Kesehatan Mental dengan Memelihara Kucing",
      "category": "Health",
      "date": "25 Oct 2025",
      "image": "assets/images/cats.png",
    },
    {
      "title": "Inovasi Mobil Listrik Jarak Jauh Mulai Masuk Pasar Indonesia",
      "category": "Technology",
      "date": "24 Oct 2025",
      "image": "assets/images/mobil_listrik.png", // Menggunakan gambar yang ada
    },
    {
      "title": "Timnas Indonesia Lolos ke Final Piala Asia 2025",
      "category": "Sports",
      "date": "23 Oct 2025",
      "image": "assets/images/timnas.png",
    },
    {
      "title": "Harga Emas Antam Naik Imbas Ketidakpastian Global",
      "category": "Business",
      "date": "22 Oct 2025",
      "image": "assets/images/emas.png",
    },
  ];

void _onNavBarTapped(int index) {
    if (index == 0) {
      // Ke Dashboard (Home)
      Navigator.pushReplacement(
        context, 
        MaterialPageRoute(builder: (_) => const DashboardScreen())
      );
    } else if (index == 2) {
      // Ke Explore Screen (Baru ditambahkan)
      Navigator.pushReplacement(
        context, 
        MaterialPageRoute(builder: (_) => const ExploreScreen())
      );
    } else if (index == 3) {
      // Ke Profile Screen
      Navigator.pushReplacement(
        context, 
        MaterialPageRoute(builder: (_) => const ProfileScreen())
      );
    }
  }

  void _removeNews(int index) {
    setState(() {
      _savedNews.removeAt(index);
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Berita dihapus dari simpanan"),
        duration: Duration(seconds: 1),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        automaticallyImplyLeading: false, // Hilangkan tombol back default
        title: const Text(
          "Saved Articles",
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 24),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.search, color: Colors.black),
            onPressed: () {},
          ),
        ],
      ),
      body: _savedNews.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [
                  Icon(Icons.bookmark_border, size: 64, color: Colors.grey),
                  SizedBox(height: 16),
                  Text("Belum ada berita yang disimpan", style: TextStyle(color: Colors.grey)),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _savedNews.length,
              itemBuilder: (context, index) {
                final news = _savedNews[index];
                return _buildSavedNewsTile(news, index);
              },
            ),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  Widget _buildSavedNewsTile(Map<String, String> news, int index) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Row(
        children: [
          // Gambar Thumbnail
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.asset(
              news['image']!,
              width: 90,
              height: 90,
              fit: BoxFit.cover,
              errorBuilder: (ctx, err, _) => Container(
                width: 90, height: 90, color: Colors.grey[300],
                child: const Icon(Icons.broken_image, color: Colors.grey),
              ),
            ),
          ),
          const SizedBox(width: 16),
          // Info Berita
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      news['category']!,
                      style: const TextStyle(color: Colors.red, fontSize: 12, fontWeight: FontWeight.bold),
                    ),
                    GestureDetector(
                      onTap: () => _removeNews(index),
                      child: const Icon(Icons.bookmark, color: Colors.red, size: 22),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  news['title']!,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.calendar_today, size: 14, color: Colors.grey),
                    const SizedBox(width: 4),
                    Text(news['date']!, style: const TextStyle(color: Colors.grey, fontSize: 12)),
                  ],
                )
              ],
            ),
          ),
        ],
      ),
    );
  }

  // --- BOTTOM NAVIGATION ---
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
          _navItem(Icons.home_outlined, "Home", false, 0),
          _navItem(Icons.bookmark, "Saved", true, 1), // Aktif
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