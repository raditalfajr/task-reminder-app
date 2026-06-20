import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/task.dart';
import '../services/notification_service.dart';

class EditTaskPage extends StatefulWidget {
  final String docId;
  final Map<String, dynamic> taskData;

  const EditTaskPage({super.key, required this.docId, required this.taskData});

  @override
  State<EditTaskPage> createState() => _EditTaskPageState();
}

class _EditTaskPageState extends State<EditTaskPage> {
  late TextEditingController mataKuliahController;
  late TextEditingController judulController;
  late TextEditingController deskripsiController;
  late String selectedStatus;
  late String selectedPriority;

  DateTime? selectedDeadline;
  TimeOfDay? selectedTime;

  bool _isSaving = false;

  // ─── Design Tokens — disamakan persis dengan AddTaskPage ─────────────────
  static const Color kDeepIndigo = Color(0xFF1E1B4B);
  static const Color kViolet = Color(0xFF7C3AED);
  static const Color kVioletLight = Color(0xFFA78BFA);
  static const Color kLavender = Color(0xFFEDE9FE);
  static const Color kCanvas = Color(0xFFF8F7FF);
  static const Color kCoral = Color(0xFFEF4444);
  static const Color kSurface = Color(0xFFFFFFFF);
  // ──────────────────────────────────────────────────────────────────────────

  @override
  void initState() {
    super.initState();

    mataKuliahController = TextEditingController(
      text: widget.taskData['mataKuliah'] ?? '',
    );
    judulController = TextEditingController(
      text: widget.taskData['judul'] ?? '',
    );
    deskripsiController = TextEditingController(
      text: widget.taskData['deskripsi'] ?? '',
    );
    selectedStatus = widget.taskData['status'] ?? 'Belum Dikerjakan';
    selectedPriority = widget.taskData['prioritas'] ?? 'Sedang';

    // Parse deadline
    final rawDeadline = widget.taskData['deadline'];
    if (rawDeadline is Timestamp) {
      selectedDeadline = rawDeadline.toDate();
    } else if (rawDeadline is String && rawDeadline.isNotEmpty) {
      try {
        selectedDeadline = DateTime.tryParse(rawDeadline);
        if (selectedDeadline == null) {
          final parts = rawDeadline.split('/');
          if (parts.length == 3) {
            selectedDeadline = DateTime(
              int.parse(parts[2]),
              int.parse(parts[1]),
              int.parse(parts[0]),
            );
          }
        }
      } catch (_) {}
    }

    // Parse jam
    final rawJam = widget.taskData['jam'];
    if (rawJam is String && rawJam.isNotEmpty) {
      final parts = rawJam.split(':');
      if (parts.length >= 2) {
        selectedTime = TimeOfDay(
          hour: int.tryParse(parts[0]) ?? 0,
          minute: int.tryParse(parts[1]) ?? 0,
        );
      }
    }
  }

  @override
  void dispose() {
    mataKuliahController.dispose();
    judulController.dispose();
    deskripsiController.dispose();
    super.dispose();
  }

  // ─── Pickers — logika tidak diubah, hanya tema warna disamakan ───────────
  Future<void> _pickDeadline() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: selectedDeadline ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      builder: (ctx, child) => _themedPicker(ctx, child!),
    );
    if (picked != null) setState(() => selectedDeadline = picked);
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: selectedTime ?? TimeOfDay.now(),
      builder: (ctx, child) => _themedPicker(ctx, child!),
    );
    if (picked != null) setState(() => selectedTime = picked);
  }

  Widget _themedPicker(BuildContext ctx, Widget child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: const ColorScheme.light(
            primary: kViolet,
            onPrimary: Colors.white,
            onSurface: kDeepIndigo,
            surface: Colors.white,
          ),
          textButtonTheme: TextButtonThemeData(
            style: TextButton.styleFrom(foregroundColor: kViolet),
          ),
        ),
        child: child,
      );

  String _weekday(int w) {
    const days = ["Sen", "Sel", "Rab", "Kam", "Jum", "Sab", "Min"];
    return days[w - 1];
  }

  String _month(int m) {
    const months = [
      "Jan", "Feb", "Mar", "Apr", "Mei", "Jun",
      "Jul", "Agu", "Sep", "Okt", "Nov", "Des"
    ];
    return months[m - 1];
  }

  // ─── Firebase — TIDAK DIUBAH ───────────────────────────────────────────────
  Future<void> updateTask() async {
    if (judulController.text.trim().isEmpty) {
      _showSnack("Judul tugas tidak boleh kosong", isError: true);
      return;
    }

    setState(() => _isSaving = true);

    String? deadlineStr;
    if (selectedDeadline != null) {
      deadlineStr =
          "${selectedDeadline!.day.toString().padLeft(2, '0')}/"
          "${selectedDeadline!.month.toString().padLeft(2, '0')}/"
          "${selectedDeadline!.year}";
    }

    String? jamStr;
    if (selectedTime != null) {
      jamStr =
          "${selectedTime!.hour.toString().padLeft(2, '0')}:"
          "${selectedTime!.minute.toString().padLeft(2, '0')}";
    }

    try {
      await FirebaseFirestore.instance
          .collection('tasks')
          .doc(widget.docId)
          .update({
        'mataKuliah': mataKuliahController.text.trim(),
        'judul': judulController.text.trim(),
        'deskripsi': deskripsiController.text.trim(),
        'deadline': deadlineStr,
        'jam': jamStr,
        'status': selectedStatus,
        'prioritas': selectedPriority,
      });

      // ─── Sinkronisasi Notifikasi ──────────────────────────────────────
      // docId Firestore dipakai sebagai basis ID notifikasi (lihat
      // NotificationService), jadi docId yang sama dipakai di sini supaya
      // notifikasi lama bisa ditemukan & dibatalkan dengan tepat sebelum
      // dijadwalkan ulang dari nol (24 jam, 12 jam, 6 jam, saat deadline).
      await NotificationService.cancelTaskNotifications(widget.docId);

      if (selectedDeadline != null &&
          selectedTime != null &&
          selectedStatus != 'Selesai') {
        final deadlineDateTime = DateTime(
          selectedDeadline!.year,
          selectedDeadline!.month,
          selectedDeadline!.day,
          selectedTime!.hour,
          selectedTime!.minute,
        );

        await NotificationService.scheduleDeadlineNotifications(
          docId: widget.docId,
          mataKuliah: mataKuliahController.text.trim(),
          judul: judulController.text.trim(),
          deadline: deadlineDateTime,
        );
      }

      if (!mounted) return;
      _showSnack("Tugas berhasil diperbarui");
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      _showSnack("Gagal memperbarui tugas: $e", isError: true);
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  void _showSnack(String msg, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              isError ? Icons.error_outline_rounded : Icons.check_circle_rounded,
              color: Colors.white,
              size: 18,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                msg,
                style: GoogleFonts.inter(fontWeight: FontWeight.w500),
              ),
            ),
          ],
        ),
        backgroundColor: isError ? kCoral : kDeepIndigo,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  // ─── Build ──────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final deadlineLabel = selectedDeadline != null
        ? "${_weekday(selectedDeadline!.weekday)}, ${selectedDeadline!.day} ${_month(selectedDeadline!.month)}"
        : null;
    final timeLabel =
        selectedTime != null ? selectedTime!.format(context) : null;

    return Scaffold(
      backgroundColor: kCanvas,
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: CustomScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          slivers: [
            // ── Gradient Header — konsisten dengan AppBar AddTaskPage ──────
            SliverAppBar(
              expandedHeight: 130,
              collapsedHeight: 64,
              pinned: true,
              stretch: true,
              backgroundColor: kDeepIndigo,
              elevation: 0,
              leading: GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                  margin: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.close_rounded,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
              ),
              flexibleSpace: FlexibleSpaceBar(
                collapseMode: CollapseMode.parallax,
                background: Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [kDeepIndigo, Color(0xFF4C1D95)],
                    ),
                  ),
                  child: Stack(
                    children: [
                      Positioned(
                        top: -20,
                        right: -20,
                        child: Container(
                          width: 120,
                          height: 120,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white.withOpacity(0.05),
                          ),
                        ),
                      ),
                      Positioned(
                        bottom: 10,
                        right: 60,
                        child: Container(
                          width: 60,
                          height: 60,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white.withOpacity(0.04),
                          ),
                        ),
                      ),
                      Positioned(
                        left: 20,
                        bottom: 20,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              "Edit Tugas",
                              style: GoogleFonts.poppins(
                                color: Colors.white,
                                fontSize: 22,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              widget.taskData['mataKuliah'] ?? '',
                              style: GoogleFonts.inter(
                                color: Colors.white.withOpacity(0.7),
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // ── Content ────────────────────────────────────────────────────
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _sectionLabel("Detail Tugas", Icons.edit_note_rounded),
                    const SizedBox(height: 12),
                    _buildFormCard(
                      children: [
                        _buildTextField(
                          controller: mataKuliahController,
                          label: "Mata Kuliah",
                          hint: "contoh: Pemrograman Web",
                          icon: Icons.menu_book_rounded,
                          capitalization: TextCapitalization.words,
                        ),
                        _divider(),
                        _buildTextField(
                          controller: judulController,
                          label: "Judul Tugas",
                          hint: "contoh: Membuat ERD Sistem",
                          icon: Icons.assignment_outlined,
                          capitalization: TextCapitalization.sentences,
                        ),
                        _divider(),
                        _buildTextField(
                          controller: deskripsiController,
                          label: "Deskripsi",
                          hint: "Tulis detail instruksi tugas...",
                          icon: Icons.notes_rounded,
                          maxLines: 4,
                          capitalization: TextCapitalization.sentences,
                        ),
                      ],
                    ),

                    const SizedBox(height: 28),
                    _sectionLabel("Atur Deadline", Icons.event_available_rounded),
                    const SizedBox(height: 12),

                    Row(
                      children: [
                        Expanded(
                          child: _buildDateTimeCard(
                            icon: Icons.calendar_month_rounded,
                            label: "Tanggal",
                            value: deadlineLabel ?? "Pilih tanggal",
                            isSet: selectedDeadline != null,
                            onTap: _pickDeadline,
                            onClear: selectedDeadline != null
                                ? () => setState(() => selectedDeadline = null)
                                : null,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildDateTimeCard(
                            icon: Icons.access_time_rounded,
                            label: "Jam",
                            value: timeLabel ?? "Pilih jam",
                            isSet: selectedTime != null,
                            onTap: _pickTime,
                            onClear: selectedTime != null
                                ? () => setState(() => selectedTime = null)
                                : null,
                          ),
                        ),
                      ],
                    ),

                    if (selectedDeadline != null && selectedTime != null) ...[
                      const SizedBox(height: 14),
                      _buildDeadlinePreview(),
                    ],

                    const SizedBox(height: 28),
                    _sectionLabel("Status Tugas", Icons.flag_rounded),
                    const SizedBox(height: 12),
                    _buildStatusSelector(),

                    const SizedBox(height: 32),
                    _buildUpdateButton(),
                    const SizedBox(height: 12),
                    _buildCancelButton(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─── Shared building blocks — identik dengan AddTaskPage ──────────────────

  Widget _sectionLabel(String text, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 16, color: kViolet),
        const SizedBox(width: 8),
        Text(
          text,
          style: GoogleFonts.poppins(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: kDeepIndigo,
          ),
        ),
      ],
    );
  }

  Widget _buildFormCard({required List<Widget> children}) {
    return Container(
      decoration: BoxDecoration(
        color: kSurface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: kDeepIndigo.withOpacity(0.06),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(children: children),
    );
  }

  Widget _divider() => Container(
        height: 1,
        margin: const EdgeInsets.symmetric(horizontal: 16),
        color: Colors.grey[100],
      );

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    int maxLines = 1,
    TextCapitalization capitalization = TextCapitalization.none,
  }) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      child: Row(
        crossAxisAlignment:
            maxLines > 1 ? CrossAxisAlignment.start : CrossAxisAlignment.center,
        children: [
          Container(
            margin: EdgeInsets.only(top: maxLines > 1 ? 4 : 0),
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: kLavender,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 18, color: kViolet),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey[400],
                  ),
                ),
                const SizedBox(height: 4),
                TextField(
                  controller: controller,
                  maxLines: maxLines,
                  textCapitalization: capitalization,
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: kDeepIndigo,
                  ),
                  decoration: InputDecoration(
                    hintText: hint,
                    hintStyle: GoogleFonts.inter(
                      fontSize: 14,
                      color: Colors.grey[350],
                      fontWeight: FontWeight.w400,
                    ),
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDateTimeCard({
    required IconData icon,
    required String label,
    required String value,
    required bool isSet,
    required VoidCallback onTap,
    VoidCallback? onClear,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: kSurface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isSet ? kViolet.withOpacity(0.25) : Colors.transparent,
            width: 1.2,
          ),
          boxShadow: [
            BoxShadow(
              color: kDeepIndigo.withOpacity(0.05),
              blurRadius: 12,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: isSet ? kLavender : Colors.grey[100],
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    icon,
                    size: 18,
                    color: isSet ? kViolet : Colors.grey[400],
                  ),
                ),
                if (isSet && onClear != null)
                  GestureDetector(
                    onTap: onClear,
                    child: Container(
                      width: 22,
                      height: 22,
                      decoration: BoxDecoration(
                        color: kViolet.withOpacity(0.12),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.close_rounded,
                        size: 13,
                        color: kViolet,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              label,
              style: GoogleFonts.inter(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: Colors.grey[400],
              ),
            ),
            const SizedBox(height: 3),
            Text(
              value,
              style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: isSet ? kDeepIndigo : Colors.grey[350],
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDeadlinePreview() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [kDeepIndigo, Color(0xFF4C1D95)],
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.notifications_active_rounded,
              color: Colors.white,
              size: 18,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Deadline ditetapkan",
                  style: GoogleFonts.inter(
                    fontSize: 10,
                    color: Colors.white60,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  "${_weekday(selectedDeadline!.weekday)}, ${selectedDeadline!.day} ${_month(selectedDeadline!.month)} ${selectedDeadline!.year} • ${selectedTime!.format(context)}",
                  style: GoogleFonts.poppins(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ─── Status selector — logic & data sumber (Task.statusOptions /
  // Task.statusColor) sepenuhnya dipertahankan, hanya visual chip diselaraskan
  Widget _buildStatusSelector() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: kSurface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: kDeepIndigo.withOpacity(0.06),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Wrap(
        spacing: 10,
        runSpacing: 10,
        children: Task.statusOptions.map((status) {
          final isSelected = selectedStatus == status;
          final color = Task.statusColor(status);
          return GestureDetector(
            onTap: () => setState(() => selectedStatus = status),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              curve: Curves.easeOut,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: isSelected ? color : color.withOpacity(0.08),
                borderRadius: BorderRadius.circular(30),
                border: Border.all(
                  color: isSelected ? color : color.withOpacity(0.4),
                  width: 1.5,
                ),
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: color.withOpacity(0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 3),
                        ),
                      ]
                    : [],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (isSelected) ...[
                    const Icon(Icons.check_circle_rounded,
                        color: Colors.white, size: 14),
                    const SizedBox(width: 6),
                  ],
                  Text(
                    status,
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: isSelected ? Colors.white : color,
                    ),
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildUpdateButton() {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: Material(
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: _isSaving ? null : updateTask,
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: _isSaving
                    ? [Colors.grey[300]!, Colors.grey[300]!]
                    : [kViolet, kDeepIndigo],
              ),
              borderRadius: BorderRadius.circular(16),
              boxShadow: _isSaving
                  ? []
                  : [
                      BoxShadow(
                        color: kViolet.withOpacity(0.35),
                        blurRadius: 16,
                        offset: const Offset(0, 6),
                      ),
                    ],
            ),
            alignment: Alignment.center,
            child: _isSaving
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2.5,
                    ),
                  )
                : Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.check_rounded, color: Colors.white, size: 20),
                      const SizedBox(width: 8),
                      Text(
                        "Simpan Perubahan",
                        style: GoogleFonts.poppins(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }

  Widget _buildCancelButton() {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: Material(
        color: kSurface,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: _isSaving ? null : () => Navigator.pop(context),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.grey[200]!, width: 1.2),
            ),
            alignment: Alignment.center,
            child: Text(
              "Batal",
              style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: _isSaving ? Colors.grey[400] : kDeepIndigo,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
