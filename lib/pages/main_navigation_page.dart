import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'home_page.dart';
import 'statistics_page.dart';
import 'about_page.dart';

/// Host tunggal untuk navigasi tab utama aplikasi.
///
/// Home, Statistics, dan About sekarang adalah TAB di dalam satu
/// halaman ini (bukan route terpisah). Bottom navigation selalu
/// terlihat dan tidak pernah menampilkan tombol back saat pindah tab,
/// karena tidak ada Navigator.push yang terjadi — hanya pergantian
/// index pada IndexedStack.
class MainNavigationPage extends StatefulWidget {
  const MainNavigationPage({super.key});

  @override
  State<MainNavigationPage> createState() => _MainNavigationPageState();
}

class _MainNavigationPageState extends State<MainNavigationPage> {
  int _selectedIndex = 0;

  // ─── Design Tokens — identik dengan token di tab lain ────────────────────
  static const Color kDeepIndigo = Color(0xFF1E1B4B);
  static const Color kViolet = Color(0xFF7C3AED);
  static const Color kLavender = Color(0xFFEDE9FE);
  static const Color kSurface = Color(0xFFFFFFFF);
  // ──────────────────────────────────────────────────────────────────────────

  // IndexedStack menjaga semua tab tetap hidup di memori (state StreamBuilder,
  // scroll position, dll tidak hilang saat pindah tab) — beda dari
  // Navigator.push yang dulu membuat instance baru setiap kali dibuka.
  final List<Widget> _tabs = const [
    HomeTab(),
    StatisticsPage(),
    AboutPage(),
  ];

  void _onTabTapped(int index) {
    setState(() => _selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: _tabs,
      ),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  Widget _buildBottomNav() {
    return Container(
      decoration: BoxDecoration(
        color: kSurface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 20,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _navItem(0, Icons.home_rounded, Icons.home_outlined, "Home"),
              _navItem(
                1,
                Icons.bar_chart_rounded,
                Icons.bar_chart_outlined,
                "Statistik",
              ),
              _navItem(2, Icons.info_rounded, Icons.info_outlined, "Tentang"),
            ],
          ),
        ),
      ),
    );
  }

  Widget _navItem(
    int index,
    IconData activeIcon,
    IconData inactiveIcon,
    String label,
  ) {
    final isSelected = _selectedIndex == index;
    return GestureDetector(
      onTap: () => _onTabTapped(index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: EdgeInsets.symmetric(
          horizontal: isSelected ? 18 : 12,
          vertical: 8,
        ),
        decoration: BoxDecoration(
          color: isSelected ? kLavender : Colors.transparent,
          borderRadius: BorderRadius.circular(30),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isSelected ? activeIcon : inactiveIcon,
              color: isSelected ? kViolet : Colors.grey[400],
              size: 22,
            ),
            if (isSelected) ...[
              const SizedBox(width: 6),
              Text(
                label,
                style: GoogleFonts.inter(
                  color: kViolet,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
