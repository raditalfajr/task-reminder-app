import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  static const Color kDeepIndigo = Color(0xFF1E1B4B);
  static const Color kViolet = Color(0xFF7C3AED);
  static const Color kLavender = Color(0xFFEDE9FE);
  static const Color kCanvas = Color(0xFFF8F7FF);
  static const Color kSurface = Color(0xFFFFFFFF);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kCanvas,
      // Tombol back DIHAPUS — halaman ini sekarang adalah tab di dalam
      // MainNavigationPage, bukan route yang di-push, sehingga tidak ada
      // halaman sebelumnya untuk di-pop.
      appBar: AppBar(
        backgroundColor: kDeepIndigo,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: Text(
          "Tentang Aplikasi",
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontWeight: FontWeight.w600,
            fontSize: 18,
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // ─── Hero Banner ──────────────────────────────────────────────
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(24, 40, 24, 48),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF1E1B4B), Color(0xFF5B21B6)],
                ),
              ),
              child: Column(
                children: [
                  // App icon
                  Container(
                    width: 88,
                    height: 88,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: Colors.white.withOpacity(0.2), width: 1.5),
                    ),
                    child: const Icon(
                      Icons.assignment_rounded,
                      size: 44,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    "Task Reminder",
                    style: GoogleFonts.poppins(
                      color: Colors.white,
                      fontSize: 26,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      "v1.0.0",
                      style: GoogleFonts.inter(
                        color: Colors.white70,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    "Pengingat Tugas & Deadline\nMahasiswa",
                    textAlign: TextAlign.center,
                    style: GoogleFonts.inter(
                      color: Colors.white60,
                      fontSize: 13,
                      height: 1.6,
                    ),
                  ),
                ],
              ),
            ),

// ─── Feature List ───
Padding(
  padding: const EdgeInsets.all(20),
  child: Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      // ─── Informasi Aplikasi ───────────────────────────────────────
      Text(
        "Informasi Aplikasi",
        style: GoogleFonts.poppins(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: kDeepIndigo,
        ),
      ),
      const SizedBox(height: 12),
      _buildAppInfoCard(),
      const SizedBox(height: 24),

      // ─── Teknologi yang Digunakan ──────────────────────────────────
      Text(
        "Teknologi yang Digunakan",
        style: GoogleFonts.poppins(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: kDeepIndigo,
        ),
      ),
      const SizedBox(height: 12),
      _buildTechStack(),
      const SizedBox(height: 24),

      Text(
        "Fitur Unggulan",
        style: GoogleFonts.poppins(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: kDeepIndigo,
        ),
      ),

      const SizedBox(height: 12),

      _buildFeatureCard(
        Icons.notifications_active_rounded,
        "Smart Deadline Reminder",
        "Notifikasi otomatis 24 jam, 12 jam, 6 jam sebelum deadline dan tepat saat deadline tiba.",
        const Color(0xFFEF4444),
      ),

      _buildFeatureCard(
        Icons.cloud_sync_rounded,
        "Cloud Synchronization",
        "Data tersimpan aman di Firebase Firestore dan tersinkronisasi secara real-time.",
        const Color(0xFF0EA5E9),
      ),

      _buildFeatureCard(
        Icons.bar_chart_rounded,
        "Statistik Produktivitas",
        "Pantau total tugas, tugas aktif, tugas selesai, dan deadline yang terlewat.",
        const Color(0xFF10B981),
      ),

      _buildFeatureCard(
        Icons.flag_rounded,
        "Manajemen Prioritas",
        "Kelompokkan tugas berdasarkan prioritas Rendah, Sedang, dan Tinggi.",
        const Color(0xFFF59E0B),
      ),

      _buildFeatureCard(
        Icons.search_rounded,
        "Pencarian Cepat",
        "Temukan tugas berdasarkan nama tugas atau mata kuliah dengan cepat.",
        kViolet,
      ),

      _buildFeatureCard(
        Icons.filter_alt_rounded,
        "Filter Status Tugas",
        "Filter tugas berdasarkan status Belum Dikerjakan, Sedang Dikerjakan, dan Selesai.",
        const Color(0xFF6366F1),
      ),

      _buildFeatureCard(
        Icons.event_available_rounded,
        "Deadline Management",
        "Atur tanggal dan jam deadline dengan sistem pengingat otomatis.",
        const Color(0xFF8B5CF6),
      ),

      _buildFeatureCard(
        Icons.delete_forever_rounded,
        "Smart Delete System",
        "Saat tugas dihapus, seluruh notifikasi terkait akan dibatalkan secara otomatis.",
        const Color(0xFFDC2626),
      ),

      _buildFeatureCard(
        Icons.palette_rounded,
        "Modern UI/UX",
        "Tampilan modern dengan Material Design, animasi halus, dan pengalaman pengguna yang nyaman.",
        const Color(0xFF7C3AED),
      ),

      const SizedBox(height: 20),

                  // ─── Developer Card ───────────────────────────────────────
                  Text(
                    "Developer",
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: kDeepIndigo,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: kSurface,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 10,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 56,
                          height: 56,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFF7C3AED), Color(0xFF4C1D95)],
                            ),
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: Text(
                              "R",
                              style: GoogleFonts.poppins(
                                color: Colors.white,
                                fontSize: 22,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Radit Alfajri",
                              style: GoogleFonts.poppins(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: kDeepIndigo,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              "24076063",
                              style: GoogleFonts.inter(
                                fontSize: 12,
                                color: Colors.grey[400],
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              "Pendidikan Teknik Informatika",
                              style: GoogleFonts.inter(
                                fontSize: 12,
                                color: Colors.grey[400],
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                              decoration: BoxDecoration(
                                color: kLavender,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                "Universitas Negeri Padang",
                                style: GoogleFonts.inter(
                                  fontSize: 11,
                                  color: kViolet,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),
                  Center(
                    child: Text(
                      "Dibuat dengan menggunakan Flutter & Firebase",
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        color: Colors.grey[400],
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAppInfoCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: kSurface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildInfoRow("Nama Aplikasi", "Task Reminder"),
          const Divider(height: 24),
          _buildInfoRow("Versi Aplikasi", "v1.0.0"),
          const Divider(height: 24),
          _buildInfoRow(
            "Deskripsi",
            "Aplikasi pengingat tugas dan deadline perkuliahan berbasis "
                "Flutter dan Firebase. Membantu mahasiswa mengelola tugas, "
                "memantau prioritas, dan tidak melewatkan deadline melalui "
                "notifikasi otomatis dan dashboard statistik.",
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: Colors.grey[400],
            letterSpacing: 0.3,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: GoogleFonts.inter(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: kDeepIndigo,
            height: 1.5,
          ),
        ),
      ],
    );
  }

  Widget _buildTechStack() {
    final techs = <(IconData, String)>[
      (Icons.flutter_dash_rounded, "Flutter"),
      (Icons.local_fire_department_rounded, "Firebase Firestore"),
      (Icons.notifications_active_rounded, "Flutter Local Notifications"),
      (Icons.public_rounded, "Timezone"),
      (Icons.font_download_rounded, "Google Fonts"),
      (Icons.design_services_rounded, "Material Design 3"),
    ];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: kSurface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Wrap(
        spacing: 10,
        runSpacing: 10,
        children: techs.map((tech) {
          final (icon, label) = tech;
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: kLavender,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 15, color: kViolet),
                const SizedBox(width: 6),
                Text(
                  label,
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: kDeepIndigo,
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildFeatureCard(
      IconData icon, String title, String desc, Color color) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: kSurface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: kDeepIndigo,
                  ),
                ),
                Text(
                  desc,
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    color: Colors.grey[400],
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
