import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:math' as math;

class StatisticsPage extends StatefulWidget {
  const StatisticsPage({super.key});

  @override
  State<StatisticsPage> createState() => _StatisticsPageState();
}

class _StatisticsPageState extends State<StatisticsPage>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  // ─── Design Tokens ────────────────────────────────────────────────────────
  static const Color kDeepIndigo = Color(0xFF1E1B4B);
  static const Color kViolet = Color(0xFF7C3AED);
  static const Color kLavender = Color(0xFFEDE9FE);
  static const Color kCanvas = Color(0xFFF8F7FF);
  static const Color kCoral = Color(0xFFEF4444);
  static const Color kAmber = Color(0xFFF59E0B);
  static const Color kSurface = Color(0xFFFFFFFF);
  static const Color kEmerald = Color(0xFF10B981);
  static const Color kSky = Color(0xFF0EA5E9);
  // ──────────────────────────────────────────────────────────────────────────

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );
    _animation =
        CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic);
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  bool _isOverdue(String deadline, String jam) {
    try {
      final dateParts = deadline.split('/');
      final timeParts = jam.split(':');
      final dueDate = DateTime(
        int.parse(dateParts[2]),
        int.parse(dateParts[1]),
        int.parse(dateParts[0]),
        int.parse(timeParts[0]),
        int.parse(timeParts[1]),
      );
      return dueDate.isBefore(DateTime.now());
    } catch (_) {
      return false;
    }
  }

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
          "Statistik",
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontWeight: FontWeight.w600,
            fontSize: 18,
          ),
        ),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('tasks').snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(color: kViolet),
            );
          }

          final docs = snapshot.data!.docs;
          final total = docs.length;

          int selesai = 0;
          int sedang = 0;
          int belum = 0;
          int overdue = 0;

          final Map<String, int> courseMap = {};
          final Map<String, int> priorityMap = {
            'Rendah': 0,
            'Sedang': 0,
            'Tinggi': 0,
          };

          for (var doc in docs) {
            final data = doc.data() as Map<String, dynamic>;
            final status = data['status'] ?? 'Belum Dikerjakan';
            final isLate = _isOverdue(
              data['deadline'] ?? '',
              data['jam'] ?? '00:00',
            );

            if (status == 'Selesai') {
              selesai++;
            } else if (status == 'Sedang Dikerjakan') {
              sedang++;
            } else {
              belum++;
            }

            // Tugas yang sudah "Selesai" tidak lagi dihitung sebagai
            // "Terlambat", walaupun deadline-nya sudah lewat.
            if (isLate && status != 'Selesai') {
              overdue++;
            }

            final course = data['mataKuliah'] ?? 'Lainnya';
            courseMap[course] = (courseMap[course] ?? 0) + 1;

            final prioritas = data['prioritas'] ?? 'Sedang';
            priorityMap[prioritas] = (priorityMap[prioritas] ?? 0) + 1;
          }

          // Aktif = tugas yang belum selesai DAN belum lewat deadline.
          final active = total - selesai - overdue;
          final completionRate = total == 0 ? 0.0 : (selesai / total);

          String? topCourse;
          int topCourseCount = 0;
          courseMap.forEach((course, count) {
            if (count > topCourseCount) {
              topCourse = course;
              topCourseCount = count;
            }
          });

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ─── A. Progress Keseluruhan ────────────────────────────────
                _buildProgressCard(total, selesai, completionRate),
                const SizedBox(height: 24),

                // ─── C. Ringkasan Status ─────────────────────────────────────
                Text(
                  "Ringkasan Status",
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: kDeepIndigo,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _buildStatCard(
                        "Total Tugas",
                        total.toString(),
                        Icons.layers_rounded,
                        kDeepIndigo,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildStatCard(
                        "Aktif",
                        active.toString(),
                        Icons.radio_button_checked_rounded,
                        kAmber,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _buildStatCard(
                        "Selesai",
                        selesai.toString(),
                        Icons.check_circle_rounded,
                        kEmerald,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildStatCard(
                        "Terlambat",
                        overdue.toString(),
                        Icons.warning_amber_rounded,
                        kCoral,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // ─── B. Distribusi Prioritas ─────────────────────────────────
                Text(
                  "Distribusi Prioritas",
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: kDeepIndigo,
                  ),
                ),
                const SizedBox(height: 12),
                _buildPriorityCard(priorityMap, total),
                const SizedBox(height: 24),

                // ─── D. Mata Kuliah Terbanyak + Distribusi ─────────────────────
                if (courseMap.isNotEmpty) ...[
                  Text(
                    "Distribusi Mata Kuliah",
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: kDeepIndigo,
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (topCourse != null) ...[
                    _buildTopCourseBanner(topCourse!, topCourseCount),
                    const SizedBox(height: 12),
                  ],
                  _buildCourseBreakdown(courseMap, total),
                  const SizedBox(height: 24),
                ],

                // ─── Health Score ───────────────────────────────────────────
                _buildHealthCard(completionRate, overdue),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildProgressCard(int total, int selesai, double rate) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF1E1B4B), Color(0xFF4C1D95)],
            ),
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: kDeepIndigo.withOpacity(0.3),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Row(
            children: [
              // Ring
              SizedBox(
                width: 110,
                height: 110,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    CustomPaint(
                      size: const Size(110, 110),
                      painter: _RingPainter(
                        progress: rate * _animation.value,
                        backgroundColor: Colors.white.withOpacity(0.1),
                        foregroundColor: const Color(0xFFA78BFA),
                      ),
                    ),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          "${(rate * 100 * _animation.value).toInt()}%",
                          style: GoogleFonts.poppins(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                            height: 1,
                          ),
                        ),
                        Text(
                          "selesai",
                          style: GoogleFonts.inter(
                            color: Colors.white60,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 24),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Progress Keseluruhan",
                      style: GoogleFonts.inter(
                        color: Colors.white60,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      "$selesai dari $total tugas selesai",
                      style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 14),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: rate * _animation.value,
                        backgroundColor: Colors.white.withOpacity(0.12),
                        valueColor:
                            const AlwaysStoppedAnimation(Color(0xFFA78BFA)),
                        minHeight: 6,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStatCard(
      String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 14),
      decoration: BoxDecoration(
        color: kSurface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: GoogleFonts.poppins(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: kDeepIndigo,
                  ),
                ),
                Text(
                  label,
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    color: Colors.grey[400],
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPriorityCard(Map<String, int> priorityMap, int total) {
    final priorities = [
      ('Tinggi', kCoral, Icons.priority_high_rounded),
      ('Sedang', kAmber, Icons.drag_handle_rounded),
      ('Rendah', kEmerald, Icons.south_rounded),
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
      child: Column(
        children: priorities.asMap().entries.map((e) {
          final isLast = e.key == priorities.length - 1;
          final (label, color, icon) = e.value;
          final count = priorityMap[label] ?? 0;
          final pct = total == 0 ? 0.0 : count / total;

          return Padding(
            padding: EdgeInsets.only(bottom: isLast ? 0 : 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(icon, size: 14, color: color),
                    const SizedBox(width: 8),
                    Text(
                      "Prioritas $label",
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: kDeepIndigo,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      "$count tugas",
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        color: Colors.grey[400],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                AnimatedBuilder(
                  animation: _animation,
                  builder: (_, __) => ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: pct * _animation.value,
                      backgroundColor: Colors.grey[100],
                      valueColor: AlwaysStoppedAnimation(color),
                      minHeight: 6,
                    ),
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildTopCourseBanner(String course, int count) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: kLavender,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: kViolet.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: kViolet.withOpacity(0.15),
              shape: BoxShape.circle,
            ),
            child:
                const Icon(Icons.emoji_events_rounded, color: kViolet, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Mata Kuliah Terbanyak",
                  style: GoogleFonts.inter(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: kViolet,
                    letterSpacing: 0.3,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  "$course ($count tugas)",
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: kDeepIndigo,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCourseBreakdown(Map<String, int> courseMap, int total) {
    final colors = [kViolet, kAmber, kCoral, kEmerald, kSky];
    final entries = courseMap.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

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
      child: Column(
        children: entries.asMap().entries.map((e) {
          final idx = e.key;
          final entry = e.value;
          final color = colors[idx % colors.length];
          final pct = total == 0 ? 0.0 : entry.value / total;
          final isLast = idx == entries.length - 1;

          return Padding(
            padding: EdgeInsets.only(bottom: isLast ? 0 : 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: color,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              entry.key,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.inter(
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                                color: kDeepIndigo,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      "${entry.value} tugas",
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        color: Colors.grey[400],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                AnimatedBuilder(
                  animation: _animation,
                  builder: (_, __) => ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: pct * _animation.value,
                      backgroundColor: Colors.grey[100],
                      valueColor: AlwaysStoppedAnimation(color),
                      minHeight: 6,
                    ),
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildHealthCard(double completionRate, int overdue) {
    String msg;
    Color color;
    IconData icon;

    if (overdue == 0 && completionRate > 0) {
      msg = "Luar biasa! Semua deadline terjaga.";
      color = kEmerald;
      icon = Icons.verified_rounded;
    } else if (overdue == 0) {
      msg = "Belum ada tugas yang terlambat. Pertahankan!";
      color = kEmerald;
      icon = Icons.verified_rounded;
    } else if (completionRate >= 0.7) {
      msg = "Bagus! Tetap jaga konsistensimu.";
      color = kAmber;
      icon = Icons.thumb_up_alt_rounded;
    } else {
      msg = "$overdue tugas melewati deadline. Yuk kejar!";
      color = kCoral;
      icon = Icons.local_fire_department_rounded;
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Status Akademik",
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: color,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  msg,
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: kDeepIndigo,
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

// ─── Custom Ring Painter ────────────────────────────────────────────────────

class _RingPainter extends CustomPainter {
  final double progress;
  final Color backgroundColor;
  final Color foregroundColor;

  _RingPainter({
    required this.progress,
    required this.backgroundColor,
    required this.foregroundColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 8;
    const strokeWidth = 10.0;

    final bgPaint = Paint()
      ..color = backgroundColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    final fgPaint = Paint()
      ..color = foregroundColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, bgPaint);

    final sweepAngle = 2 * math.pi * progress;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      sweepAngle,
      false,
      fgPaint,
    );
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.progress != progress;
}
