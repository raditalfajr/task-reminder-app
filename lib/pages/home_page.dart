import 'package:flutter/material.dart';
import 'add_task_page.dart';
import 'edit_task_page.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/notification_service.dart';

/// Tab "Home" — sebelumnya bernama HomePage dan memiliki Scaffold +
/// BottomNavigationBar sendiri. Sekarang murni konten (StreamBuilder,
/// search, filter, FAB, list tugas) yang ditampilkan di dalam
/// MainNavigationPage. Scaffold luar lama dan logic bottom nav dihapus
/// dari sini — seluruh logic Firestore/search/filter/notification TIDAK
/// diubah sama sekali, hanya dipindahkan apa adanya.
class HomeTab extends StatefulWidget {
  const HomeTab({super.key});

  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> with TickerProviderStateMixin {
  String _searchQuery = '';
  String _statusFilter = 'Semua';

  late AnimationController _fabController;
  late Animation<double> _fabAnimation;

  // ─── Design Tokens ────────────────────────────────────────────────────────
  static const Color kDeepIndigo = Color(0xFF1E1B4B);
  static const Color kViolet = Color(0xFF7C3AED);
  static const Color kLavender = Color(0xFFEDE9FE);
  static const Color kCanvas = Color(0xFFF8F7FF);
  static const Color kCoral = Color(0xFFEF4444);
  static const Color kAmber = Color(0xFFF59E0B);
  static const Color kSurface = Color(0xFFFFFFFF);
  // ──────────────────────────────────────────────────────────────────────────

  @override
  void initState() {
    super.initState();

    _fabController = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );

    _fabAnimation = CurvedAnimation(
      parent: _fabController,
      curve: Curves.easeOutBack,
    );

    _fabController.forward();
  }

  @override
  void dispose() {
    _fabController.dispose();
    super.dispose();
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return "Selamat Pagi";
    if (hour < 17) return "Selamat Siang";
    if (hour < 20) return "Selamat Sore";
    return "Selamat Malam";
  }

  DeadlineInfo _getDeadlineInfo(String deadline, String jam) {
    try {
      final dateParts = deadline.split('/');
      if (dateParts.length != 3) {
        return DeadlineInfo(deadline, DeadlineStatus.active);
      }

      final timeParts = jam.split(':');
      int hour = 0, minute = 0;
      if (timeParts.length >= 2) {
        hour = int.parse(timeParts[0]);
        minute = int.parse(timeParts[1]);
      }

      final dueDate = DateTime(
        int.parse(dateParts[2]),
        int.parse(dateParts[1]),
        int.parse(dateParts[0]),
        hour,
        minute,
      );

      final diff = dueDate.difference(DateTime.now());

      if (diff.inSeconds <= 0) {
        return DeadlineInfo("Deadline Lewat", DeadlineStatus.overdue);
      }
      if (diff.inHours < 1) {
        return DeadlineInfo("< 1 Jam Lagi", DeadlineStatus.urgent);
      }
      if (diff.inHours < 24) {
        return DeadlineInfo("${diff.inHours} Jam Lagi", DeadlineStatus.urgent);
      }
      if (diff.inDays == 1) return DeadlineInfo("Besok", DeadlineStatus.soon);
      if (diff.inDays <= 3) {
        return DeadlineInfo("${diff.inDays} Hari Lagi", DeadlineStatus.soon);
      }
      return DeadlineInfo("${diff.inDays} Hari Lagi", DeadlineStatus.active);
    } catch (_) {
      return DeadlineInfo(deadline, DeadlineStatus.active);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Catatan: Scaffold dipertahankan di sini (bukan dihapus total) supaya
    // SliverAppBar, FloatingActionButton, dan SnackBar tetap berfungsi
    // normal sebagai bagian dari tab ini. Yang DIHAPUS hanya
    // bottomNavigationBar, karena itu sekarang tunggal di MainNavigationPage.
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('tasks').snapshots(),
      builder: (context, snapshot) {
        List<QueryDocumentSnapshot> docs = snapshot.hasData
            ? List<QueryDocumentSnapshot>.from(snapshot.data!.docs)
            : [];
        if (_searchQuery.isNotEmpty || _statusFilter != 'Semua') {
          if (_statusFilter != 'Semua') {
            docs = docs.where((doc) {
              final data = doc.data() as Map<String, dynamic>;
              return data['status'] == _statusFilter;
            }).toList();
          }
          docs = docs.where((doc) {
            final data = doc.data() as Map<String, dynamic>;

            final mataKuliah = (data['mataKuliah'] ?? '')
                .toString()
                .toLowerCase();

            final judul = (data['judul'] ?? '').toString().toLowerCase();

            return mataKuliah.contains(_searchQuery) ||
                judul.contains(_searchQuery);
          }).toList();
        }

        final total = docs.length;
        int overdueCount = 0;
        for (var doc in docs) {
          final data = doc.data() as Map<String, dynamic>;
          final info = _getDeadlineInfo(
            data['deadline'] ?? '',
            data['jam'] ?? '00:00',
          );
          if (info.status == DeadlineStatus.overdue) overdueCount++;
        }
        final activeCount = total - overdueCount;

        return Scaffold(
          backgroundColor: kCanvas,
          body: CustomScrollView(
            slivers: [
              // ─── Hero Header ─────────────────────────────────────────
              SliverAppBar(
                expandedHeight: 200,
                pinned: true,
                backgroundColor: kDeepIndigo,
                elevation: 0,
                flexibleSpace: FlexibleSpaceBar(
                  background: LayoutBuilder(
                    builder: (context, constraints) {
                      double opacity =
                          ((constraints.maxHeight - kToolbarHeight - 80) /
                                  (200 - kToolbarHeight))
                              .clamp(0.0, 1.0);

                      return Opacity(
                        opacity: opacity,
                        child: _buildHeader(activeCount, total),
                      );
                    },
                  ),
                  collapseMode: CollapseMode.pin,
                ),
                title: Text(
                  "Daftar Tugas",
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 18,
                  ),
                ),
              ),

              // ─── Quick Stats Strip ────────────────────────────────────
              SliverToBoxAdapter(
                child: _buildQuickStats(total, activeCount, overdueCount),
              ),

              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.04),
                          blurRadius: 10,
                        ),
                      ],
                    ),
                    child: TextField(
                      onChanged: (value) {
                        setState(() {
                          _searchQuery = value.toLowerCase();
                        });
                      },
                      decoration: InputDecoration(
                        hintText: "Cari tugas...",
                        prefixIcon: const Icon(Icons.search_rounded),
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 14,
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _buildFilterChip('Semua'),
                        const SizedBox(width: 8),
                        _buildFilterChip('Belum Dikerjakan'),
                        const SizedBox(width: 8),
                        _buildFilterChip('Sedang Dikerjakan'),
                        const SizedBox(width: 8),
                        _buildFilterChip('Selesai'),
                      ],
                    ),
                  ),
                ),
              ),

              // ─── Section Label ─────────────────────────────────────────
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "Semua Tugas",
                        style: GoogleFonts.poppins(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: kDeepIndigo,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: kLavender,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          "$total tugas",
                          style: GoogleFonts.inter(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: kViolet,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // ─── Task List ──────────────────────────────────────────────
              if (!snapshot.hasData)
                const SliverFillRemaining(
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (docs.isEmpty)
                SliverFillRemaining(child: _buildEmptyState())
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate((context, index) {
                      final doc = docs[index];
                      final task = doc.data() as Map<String, dynamic>;
                      final docId = doc.id;
                      final deadlineInfo = _getDeadlineInfo(
                        task['deadline'] ?? '',
                        task['jam'] ?? '00:00',
                      );
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _buildTaskCard(task, docId, deadlineInfo),
                      );
                    }, childCount: docs.length),
                  ),
                ),
            ],
          ),
          floatingActionButton: ScaleTransition(
            scale: _fabAnimation,
            child: FloatingActionButton.extended(
              backgroundColor: kViolet,
              foregroundColor: Colors.white,
              elevation: 6,
              onPressed: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AddTaskPage()),
                );
                setState(() {});
              },
              icon: const Icon(Icons.add_rounded, size: 22),
              label: Text(
                "Tambah Tugas",
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
            ),
          ),
          // bottomNavigationBar DIHAPUS dari sini — kini hanya ada satu
          // BottomNavigationBar di MainNavigationPage yang membungkus
          // semua tab, sehingga selalu terlihat dan tidak ikut berpindah
          // saat tab berganti.
        );
      },
    );
  }

  Widget _buildHeader(int activeCount, int total) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1E1B4B), Color(0xFF4C1D95), Color(0xFF5B21B6)],
        ),
      ),
      child: Stack(
        children: [
          // Decorative circles
          Positioned(
            top: -30,
            right: -20,
            child: Container(
              width: 160,
              height: 160,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.05),
              ),
            ),
          ),
          Positioned(
            bottom: -40,
            left: 60,
            child: Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.04),
              ),
            ),
          ),
          // Content
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 56, 20, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.2),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.wb_sunny_rounded,
                            color: Color(0xFFFBBF24),
                            size: 14,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            _getGreeting(),
                            style: GoogleFonts.inter(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  "Dashboard Tugas",
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    height: 1.1,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  activeCount == 0
                      ? "Semua tugas selesai 🎉"
                      : "$activeCount tugas perlu perhatian",
                  style: GoogleFonts.inter(
                    color: Colors.white.withOpacity(0.75),
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickStats(int total, int active, int overdue) {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: kSurface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: kDeepIndigo.withOpacity(0.08),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          _statChip(
            Icons.layers_rounded,
            "Total",
            total.toString(),
            kDeepIndigo,
          ),
          _vertDivider(),
          _statChip(
            Icons.radio_button_checked_rounded,
            "Aktif",
            active.toString(),
            kAmber,
          ),
          _vertDivider(),
          _statChip(
            Icons.warning_amber_rounded,
            "Lewat",
            overdue.toString(),
            kCoral,
          ),
        ],
      ),
    );
  }

  Widget _statChip(IconData icon, String label, String value, Color color) {
    return Expanded(
      child: Column(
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
          const SizedBox(height: 6),
          Text(
            value,
            style: GoogleFonts.poppins(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: kDeepIndigo,
              height: 1,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 11,
              color: Colors.grey[500],
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _vertDivider() =>
      Container(width: 1, height: 48, color: Colors.grey[100]);

  Widget _buildTaskCard(
    Map<String, dynamic> task,
    String docId,
    DeadlineInfo info,
  ) {
    final Color statusColor;
    final Color statusBg;
    final IconData statusIcon;

    switch (info.status) {
      case DeadlineStatus.overdue:
        statusColor = kCoral;
        statusBg = kCoral.withOpacity(0.1);
        statusIcon = Icons.error_outline_rounded;
        break;
      case DeadlineStatus.urgent:
        statusColor = kAmber;
        statusBg = kAmber.withOpacity(0.1);
        statusIcon = Icons.timer_outlined;
        break;
      case DeadlineStatus.soon:
        statusColor = const Color(0xFF0EA5E9);
        statusBg = const Color(0xFF0EA5E9).withOpacity(0.1);
        statusIcon = Icons.schedule_rounded;
        break;
      default:
        statusColor = const Color(0xFF10B981);
        statusBg = const Color(0xFF10B981).withOpacity(0.1);
        statusIcon = Icons.check_circle_outline_rounded;
    }

    return Dismissible(
      key: Key(docId),
      direction: DismissDirection.endToStart,
      background: Container(
        decoration: BoxDecoration(
          color: kCoral,
          borderRadius: BorderRadius.circular(16),
        ),
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.delete_outline_rounded,
              color: Colors.white,
              size: 24,
            ),
            const SizedBox(height: 4),
            Text(
              "Hapus",
              style: GoogleFonts.inter(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
      onDismissed: (_) async {
        await NotificationService.cancelTaskNotifications(docId);

        await FirebaseFirestore.instance
            .collection('tasks')
            .doc(docId)
            .delete();

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Row(
                children: [
                  const Icon(
                    Icons.check_circle_rounded,
                    color: Colors.white,
                    size: 18,
                  ),
                  const SizedBox(width: 10),
                  Text(
                    "Tugas berhasil dihapus",
                    style: GoogleFonts.inter(fontWeight: FontWeight.w500),
                  ),
                ],
              ),
              backgroundColor: kDeepIndigo,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              margin: const EdgeInsets.all(16),
            ),
          );
        }
      },
      child: GestureDetector(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => EditTaskPage(docId: docId, taskData: task),
            ),
          );
        },
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: kSurface,
            borderRadius: BorderRadius.circular(16),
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
              // Left accent bar
              Container(
                width: 4,
                height: 52,
                decoration: BoxDecoration(
                  color: statusColor,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(width: 14),
              // Subject avatar
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: kLavender,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                  child: Text(
                    (task['mataKuliah'] ?? 'T').substring(0, 1).toUpperCase(),
                    style: GoogleFonts.poppins(
                      color: kViolet,
                      fontWeight: FontWeight.w700,
                      fontSize: 18,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              // Content
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task['mataKuliah'] ?? '',
                      style: GoogleFonts.poppins(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                        color: kDeepIndigo,
                      ),
                    ),

                    const SizedBox(height: 2),

                    Text(
                      task['judul'] ?? '',
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        color: Colors.grey[500],
                        fontWeight: FontWeight.w400,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),

                    const SizedBox(height: 8),

                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: task['status'] == 'Selesai'
                            ? Colors.green.withOpacity(0.1)
                            : task['status'] == 'Sedang Dikerjakan'
                            ? Colors.orange.withOpacity(0.1)
                            : Colors.red.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        task['status'] ?? 'Belum Dikerjakan',
                        style: GoogleFonts.inter(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: task['status'] == 'Selesai'
                              ? Colors.green
                              : task['status'] == 'Sedang Dikerjakan'
                              ? Colors.orange
                              : Colors.red,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              // Deadline badge
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: statusBg,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(statusIcon, size: 12, color: statusColor),
                    const SizedBox(width: 4),
                    Text(
                      info.label,
                      style: GoogleFonts.inter(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: statusColor,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(color: kLavender, shape: BoxShape.circle),
            child: const Icon(
              Icons.assignment_outlined,
              size: 48,
              color: kViolet,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            "Belum ada tugas",
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: kDeepIndigo,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            "Ketuk tombol di bawah untuk\nmenambah tugas pertamamu",
            textAlign: TextAlign.center,
            style: GoogleFonts.inter(fontSize: 13, color: Colors.grey[400]),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label) {
    final selected = _statusFilter == label;

    return GestureDetector(
      onTap: () {
        setState(() {
          _statusFilter = label;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? kViolet : Colors.white,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: GoogleFonts.inter(
            color: selected ? Colors.white : kDeepIndigo,
            fontWeight: FontWeight.w600,
            fontSize: 12,
          ),
        ),
      ),
    );
  }
}

// ─── Data Classes ──────────────────────────────────────────────────────────

enum DeadlineStatus { overdue, urgent, soon, active }

class DeadlineInfo {
  final String label;
  final DeadlineStatus status;
  const DeadlineInfo(this.label, this.status);
}
