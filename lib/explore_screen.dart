import 'package:flutter/material.dart';
import 'package:tugas_85_app/dashboard_screen.dart';
import 'package:tugas_85_app/profile_screen.dart';
import 'package:tugas_85_app/save_screen.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  // Data Dummy Topik
  final List<String> _topics = ["#Viral", "#Politics", "#Crypto", "#Football", "#Celeb", "#Food"];
  int _selectedTopicIndex = 0;

  // Data Dummy Berita Explore
  final List<Map<String, String>> _exploreNews = [
    {
      "title": "Misteri Hutan Amazon yang Belum Terpecahkan",
      "category": "Nature",
      "image": "assets/images/dogs4.png", // Menggunakan aset yang ada
    },
    {
      "title": "Revolusi Mobil Listrik di Tahun 2025",
      "category": "Tech",
      "image": "assets/images/mobil_listrik.png",
    },
    {
      "title": "Resep Makanan Sehat untuk Diet",
      "category": "Food",
      "image": "assets/images/makan.png",
    },
    {
      "title": "Sejarah Kopi dan Budaya Nongkrong",
      "category": "Culture",
      "image": "assets/images/kopi.png",
    },
    {
      "title": "Olimpiade 2028: Persiapan Atlet",
      "category": "Sports",
      "image": "assets/images/timnas.png",
    },
    {
      "title": "Tips Fotografi Menggunakan Smartphone",
      "category": "Hobby",
      "image": "assets/images/foto.png",
    },
  ];

  void _onNavBarTapped(int index) {
    if (index == 0) {
      Navigator.pushReplacement(
        context, 
        MaterialPageRoute(builder: (_) => const DashboardScreen())
      );
    } else if (index == 1) {
      Navigator.pushReplacement(
        context, 
        MaterialPageRoute(builder: (_) => const SaveScreen())
      );
    } else if (index == 3) {
      Navigator.pushReplacement(
        context, 
        MaterialPageRoute(builder: (_) => const ProfileScreen())
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. HEADER & SEARCH
              const Text(
                "Explore",
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
              ),
              const Text(
                "Discover news from around the world",
                style: TextStyle(fontSize: 14, color: Colors.grey),
              ),
              const SizedBox(height: 20),
              
              // Search Bar
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const TextField(
                  decoration: InputDecoration(
                    icon: Icon(Icons.search, color: Colors.grey),
                    hintText: "Search topic, news...",
                    border: InputBorder.none,
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // 2. POPULAR TOPICS
              const Text(
                "Popular Topics",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 40,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: _topics.length,
                  itemBuilder: (context, index) {
                    final isSelected = index == _selectedTopicIndex;
                    return GestureDetector(
                      onTap: () => setState(() => _selectedTopicIndex = index),
                      child: Container(
                        margin: const EdgeInsets.only(right: 12),
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                        decoration: BoxDecoration(
                          color: isSelected ? Colors.black : Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: Colors.black),
                        ),
                        child: Text(
                          _topics[index],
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

              // 3. EXPLORE GRID
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: const [
                  Text("Must Read", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  Text("Show All", style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold)),
                ],
              ),
              const SizedBox(height: 12),

              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _exploreNews.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  childAspectRatio: 0.75, // Mengatur tinggi kartu
                ),
                itemBuilder: (context, index) {
                  final news = _exploreNews[index];
                  return _buildExploreCard(news);
                },
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  Widget _buildExploreCard(Map<String, String> news) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        image: DecorationImage(
          image: AssetImage(news['image']!),
          fit: BoxFit.cover,
        ),
      ),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            colors: [Colors.black.withOpacity(0.7), Colors.transparent],
            begin: Alignment.bottomCenter,
            end: Alignment.topCenter,
          ),
        ),
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.red,
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                news['category']!,
                style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              news['title']!,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
            ),
          ],
        ),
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
          _navItem(Icons.bookmark_border, "Saved", false, 1),
          _navItem(Icons.explore, "Explore", true, 2), // Aktif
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