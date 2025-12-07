import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:tugas_85_app/auth/auth_service.dart';
import 'package:tugas_85_app/auth/login_screen.dart';
// Import Halaman Lain
import 'package:tugas_85_app/dashboard_screen.dart';
import 'package:tugas_85_app/save_screen.dart';
import 'package:tugas_85_app/explore_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  // Data Utama
  String _name = 'User';
  String _email = '';
  String _npm = '-';
  String _prodi = '-';
  
  // Data Tambahan
  String _hobby = '-';
  String _pet = '-';
  String _university = '-';

  bool _isLoading = true;
  bool _isEditing = false;
  bool _isSaving = false;

  // Controllers
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _npmController = TextEditingController();
  final TextEditingController _prodiController = TextEditingController();
  final TextEditingController _hobbyController = TextEditingController();
  final TextEditingController _petController = TextEditingController();
  final TextEditingController _univController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  // --- LOGIC (Load, Save, Logout, Delete) ---
  Future<void> _loadUserData() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        _email = user.email ?? '';
        final doc = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
        final data = doc.data();
        
        setState(() {
          _name = data?['name'] ?? 'User';
          _npm = data?['npm'] ?? '-';
          _prodi = data?['prodi'] ?? '-';
          _hobby = data?['hobby'] ?? '-';
          _pet = data?['pet'] ?? '-';
          _university = data?['university'] ?? '-';

          // Set Controller
          _nameController.text = _name;
          _npmController.text = _npm;
          _prodiController.text = _prodi;
          _hobbyController.text = _hobby;
          _petController.text = _pet;
          _univController.text = _university;
          
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _saveProfile() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    
    setState(() => _isSaving = true);
    
    try {
      await FirebaseFirestore.instance.collection('users').doc(user.uid).update({
        'name': _nameController.text.trim(),
        'npm': _npmController.text.trim(),
        'prodi': _prodiController.text.trim(),
        'hobby': _hobbyController.text.trim(),
        'pet': _petController.text.trim(),
        'university': _univController.text.trim(),
      });

      await user.updateDisplayName(_nameController.text.trim());
      
      setState(() {
        _name = _nameController.text.trim();
        _npm = _npmController.text.trim();
        _prodi = _prodiController.text.trim();
        _hobby = _hobbyController.text.trim();
        _pet = _petController.text.trim();
        _university = _univController.text.trim();
        _isEditing = false;
        _isSaving = false;
      });

      if(mounted) _showCustomSnackBar(message: "Profil berhasil diperbarui!", isError: false);

    } catch (e) {
      if(mounted) _showCustomSnackBar(message: "Gagal memperbarui profil.", isError: true);
      setState(() => _isSaving = false);
    }
  }

  Future<void> _logout() async {
    await AuthService().logout();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const LoginScreen()), (route) => false);
  }

  Future<void> _deleteAccount() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Hapus Akun'),
        content: const Text('Data akan hilang permanen. Lanjutkan?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Batal')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Hapus', style: TextStyle(color: Colors.red))),
        ],
      ),
    );
    
    if (confirm != true) return;
    
    try {
      await FirebaseFirestore.instance.collection('users').doc(user.uid).delete();
      await user.delete();
      if(!mounted) return;
      Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const LoginScreen()), (route) => false);
    } catch (e) {
      if(mounted) _showCustomSnackBar(message: "Gagal hapus akun. Login ulang.", isError: true);
    }
  }

  void _showCustomSnackBar({required String message, required bool isError}) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(isError ? Icons.error_outline : Icons.check_circle_outline, color: Colors.white),
            const SizedBox(width: 12),
            Expanded(child: Text(message, style: const TextStyle(color: Colors.white))),
          ],
        ),
        backgroundColor: isError ? Colors.red : Colors.green,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  // --- UI BUILD ---
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5), // Abu-abu sangat muda
      body: _isLoading 
        ? const Center(child: CircularProgressIndicator()) 
        : Stack(
            children: [
              // 1. BACKGROUND HEADER
              Container(
                height: 280,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFFFF9A73), Color(0xFFFFD1B5)], // Warna Peach/Orange
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(40),
                    bottomRight: Radius.circular(40),
                  ),
                ),
              ),

              // 2. MAIN CONTENT
              SafeArea(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    children: [
                      // --- HEADER BAR ---
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            "My Profile",
                            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white),
                          ),
                          IconButton(
                            onPressed: _isSaving ? null : () => setState(() => _isEditing = !_isEditing),
                            icon: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Icon(
                                _isEditing ? Icons.close : Icons.edit,
                                color: Colors.white,
                              ),
                            ),
                          )
                        ],
                      ),
                      
                      const SizedBox(height: 20),

                      // --- AVATAR ---
                      Center(
                        child: Stack(
                          alignment: Alignment.bottomRight,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(4),
                              decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                              child: CircleAvatar(
                                radius: 50,
                                backgroundColor: const Color(0xFFFF9A73),
                                child: Text(
                                  _name.isNotEmpty ? _name[0].toUpperCase() : "U",
                                  style: const TextStyle(fontSize: 40, fontWeight: FontWeight.bold, color: Colors.white),
                                ),
                              ),
                            ),
                            if (_isEditing)
                              Container(
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  color: Colors.black,
                                  shape: BoxShape.circle,
                                  border: Border.all(color: Colors.white, width: 2),
                                ),
                                child: const Icon(Icons.camera_alt, size: 14, color: Colors.white),
                              ),
                          ],
                        ),
                      ),
                      
                      const SizedBox(height: 10),
                      Text(
                        _name,
                        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
                      ),
                      Text(
                        _email,
                        style: TextStyle(fontSize: 14, color: Colors.white.withOpacity(0.9)),
                      ),

                      const SizedBox(height: 30),

                      // --- FORM CARD ---
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 20, offset: const Offset(0, 5))
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text("Personal Information", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                            const SizedBox(height: 16),
                            _buildInputTile("Full Name", _name, _nameController, Icons.person_outline),
                            _buildInputTile("NPM", _npm, _npmController, Icons.badge_outlined),
                            _buildInputTile("Study Program", _prodi, _prodiController, Icons.school_outlined),
                            _buildInputTile("University", _university, _univController, Icons.account_balance_outlined),
                            
                            const SizedBox(height: 24),
                            const Text("Other Details", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                            const SizedBox(height: 16),
                            _buildInputTile("Hobby", _hobby, _hobbyController, Icons.sports_esports_outlined),
                            _buildInputTile("Pet Name", _pet, _petController, Icons.pets),
                          ],
                        ),
                      ),

                      const SizedBox(height: 24),

                      // --- ACTION BUTTONS ---
                      if (_isEditing)
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: _isSaving ? null : _saveProfile,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.black,
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                            ),
                            child: _isSaving
                                ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                                : const Text("Save Changes", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                          ),
                        )
                      else ...[
                        _buildMenuButton("Logout", Icons.logout, Colors.red, _logout),
                        const SizedBox(height: 12),
                        Center(
                          child: TextButton(
                            onPressed: _deleteAccount,
                            child: const Text("Delete Account", style: TextStyle(color: Colors.grey, fontSize: 12)),
                          ),
                        ),
                      ],
                      const SizedBox(height: 30),
                    ],
                  ),
                ),
              ),
            ],
          ),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  Widget _buildInputTile(String label, String value, TextEditingController controller, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: const Color(0xFFFFF5F2), borderRadius: BorderRadius.circular(12)),
            child: Icon(icon, color: const Color(0xFFFF9A73), size: 20),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
                const SizedBox(height: 4),
                _isEditing
                    ? SizedBox(
                        height: 40,
                        child: TextField(
                          controller: controller,
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                          decoration: InputDecoration(
                            isDense: true,
                            contentPadding: const EdgeInsets.symmetric(vertical: 8),
                            border: const UnderlineInputBorder(borderSide: BorderSide(color: Colors.grey)),
                            focusedBorder: const UnderlineInputBorder(borderSide: BorderSide(color: Color(0xFFFF9A73))),
                            suffixIcon: IconButton(
                              icon: const Icon(Icons.close, size: 16, color: Colors.grey),
                              onPressed: () => controller.clear(),
                            ),
                          ),
                        ),
                      )
                    : Text(value.isEmpty ? "-" : value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuButton(String title, IconData icon, Color color, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(width: 16),
            Text(title, style: TextStyle(fontWeight: FontWeight.bold, color: color)),
            const Spacer(),
            Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey.shade400),
          ],
        ),
      ),
    );
  }

  // --- BOTTOM NAV ---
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
          _navItem(Icons.explore_outlined, "Explore", false, 2),
          _navItem(Icons.person, "Profile", true, 3), // Aktif
        ],
      ),
    );
  }

  Widget _navItem(IconData icon, String label, bool isActive, int index) {
    return GestureDetector(
      onTap: () {
        if (index == 0) Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const DashboardScreen()));
        else if (index == 1) Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const SaveScreen()));
        else if (index == 2) Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const ExploreScreen()));
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: isActive ? Colors.red : Colors.grey, size: 26),
          const SizedBox(height: 4),
          Text(label, style: TextStyle(color: isActive ? Colors.red : Colors.grey, fontSize: 10, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}