import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/task.dart';
import '../models/task_data.dart';
import '../services/firestore_service.dart';
import '../services/notification_service.dart';


class AddTaskPage extends StatefulWidget {
  const AddTaskPage({super.key});

  @override
  State<AddTaskPage> createState() => _AddTaskPageState();
}

class _AddTaskPageState extends State<AddTaskPage>
    with SingleTickerProviderStateMixin {
  DateTime? selectedDate;
  TimeOfDay? selectedTime;
  final mataKuliahController = TextEditingController();
  final judulController = TextEditingController();
  final deskripsiController = TextEditingController();
  final FirestoreService firestoreService = FirestoreService();

  bool _isSaving = false;
  bool _showValidation = false;

  String _priority = "Sedang";

  late AnimationController _entryController;
  late Animation<double> _fadeIn;
  late Animation<Offset> _slideUp;

  // ─── Design Tokens ────────────────────────────────────────────────────────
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
    _entryController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _fadeIn = CurvedAnimation(parent: _entryController, curve: Curves.easeOut);
    _slideUp = Tween<Offset>(begin: const Offset(0, 0.04), end: Offset.zero)
        .animate(
          CurvedAnimation(parent: _entryController, curve: Curves.easeOutCubic),
        );
    _entryController.forward();
  }

  @override
  void dispose() {
    _entryController.dispose();
    mataKuliahController.dispose();
    judulController.dispose();
    deskripsiController.dispose();
    super.dispose();
  }

  Future<void> pickDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: selectedDate ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2030),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: kViolet,
              onPrimary: Colors.white,
              onSurface: kDeepIndigo,
            ),
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(foregroundColor: kViolet),
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() => selectedDate = picked);
    }
  }

  Future<void> pickTime() async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: selectedTime ?? TimeOfDay.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: kViolet,
              onPrimary: Colors.white,
              onSurface: kDeepIndigo,
            ),
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(foregroundColor: kViolet),
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() => selectedTime = picked);
    }
  }

  String _weekday(int w) {
    const days = ["Sen", "Sel", "Rab", "Kam", "Jum", "Sab", "Min"];
    return days[w - 1];
  }

  String _month(int m) {
    const months = [
      "Jan",
      "Feb",
      "Mar",
      "Apr",
      "Mei",
      "Jun",
      "Jul",
      "Agu",
      "Sep",
      "Okt",
      "Nov",
      "Des",
    ];
    return months[m - 1];
  }

  bool get _isFormValid =>
      mataKuliahController.text.trim().isNotEmpty &&
      judulController.text.trim().isNotEmpty &&
      deskripsiController.text.trim().isNotEmpty &&
      selectedDate != null &&
      selectedTime != null;

  Future<void> _handleSave() async {
    setState(() => _showValidation = true);

    if (!_isFormValid) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(
                Icons.error_outline_rounded,
                color: Colors.white,
                size: 18,
              ),
              const SizedBox(width: 10),
              Text(
                "Lengkapi semua data terlebih dahulu",
                style: GoogleFonts.inter(fontWeight: FontWeight.w500),
              ),
            ],
          ),
          backgroundColor: kCoral,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          margin: const EdgeInsets.all(16),
        ),
      );
      return;
    }

    setState(() => _isSaving = true);

    try {
      final docId = await firestoreService.addTask(
        mataKuliah: mataKuliahController.text.trim(),
        judul: judulController.text.trim(),
        deskripsi: deskripsiController.text.trim(),
        deadline:
            "${selectedDate!.day}/${selectedDate!.month}/${selectedDate!.year}",
        jam:
            "${selectedTime!.hour.toString().padLeft(2, '0')}:${selectedTime!.minute.toString().padLeft(2, '0')}",
        status: 'Belum Dikerjakan',
        prioritas: _priority,
      );

      final deadlineDateTime = DateTime(
  selectedDate!.year,
  selectedDate!.month,
  selectedDate!.day,
  selectedTime!.hour,
  selectedTime!.minute,
);

await NotificationService.scheduleDeadlineNotifications(
  docId: docId,
  mataKuliah: mataKuliahController.text.trim(),
  judul: judulController.text.trim(),
  deadline: deadlineDateTime,
);


      if (!mounted) return;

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
                "Tugas berhasil disimpan",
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

      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSaving = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString(), style: GoogleFonts.inter()),
          backgroundColor: kCoral,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          margin: const EdgeInsets.all(16),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kCanvas,
      appBar: AppBar(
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
        title: Text(
          "Tugas Baru",
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontWeight: FontWeight.w600,
            fontSize: 18,
          ),
        ),
      ),
      body: FadeTransition(
        opacity: _fadeIn,
        child: SlideTransition(
          position: _slideUp,
          child: SingleChildScrollView(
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
                      hint: "Masukkan Mata Kuliah...",
                      icon: Icons.menu_book_rounded,
                      isValid:
                          !_showValidation ||
                          mataKuliahController.text.trim().isNotEmpty,
                    ),
                    _divider(),
                    _buildTextField(
                      controller: judulController,
                      label: "Judul Tugas",
                      hint: "Masukkan Judul Tugas...",
                      icon: Icons.assignment_outlined,
                      isValid:
                          !_showValidation ||
                          judulController.text.trim().isNotEmpty,
                    ),
                    _divider(),
                    _buildTextField(
                      controller: deskripsiController,
                      label: "Deskripsi",
                      hint: "Tulis detail instruksi tugas...",
                      icon: Icons.notes_rounded,
                      maxLines: 4,
                      isValid:
                          !_showValidation ||
                          deskripsiController.text.trim().isNotEmpty,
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
                        value: selectedDate == null
                            ? "Pilih tanggal"
                            : "${_weekday(selectedDate!.weekday)}, ${selectedDate!.day} ${_month(selectedDate!.month)}",
                        isSet: selectedDate != null,
                        isValid: !_showValidation || selectedDate != null,
                        onTap: pickDate,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildDateTimeCard(
                        icon: Icons.access_time_rounded,
                        label: "Jam",
                        value: selectedTime == null
                            ? "Pilih jam"
                            : selectedTime!.format(context),
                        isSet: selectedTime != null,
                        isValid: !_showValidation || selectedTime != null,
                        onTap: pickTime,
                      ),
                    ),
                  ],
                ),

              if (selectedDate != null && selectedTime != null) ...[
                const SizedBox(height: 14),
                _buildDeadlinePreview()
              ],

              const SizedBox(height: 24),

              _sectionLabel(
                "Prioritas Tugas",
                Icons.flag_rounded,
              ),

              const SizedBox(height: 12),

              _buildPrioritySelector(),

              const SizedBox(height: 20),

              _buildSaveButton(),
                
              ],
            ),
          ),
        ),
      ),
    );
  }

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
    required bool isValid,
  }) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      child: Row(
        crossAxisAlignment: maxLines > 1
            ? CrossAxisAlignment.start
            : CrossAxisAlignment.center,
        children: [
          Container(
            margin: EdgeInsets.only(top: maxLines > 1 ? 4 : 0),
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: isValid ? kLavender : kCoral.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 18, color: isValid ? kViolet : kCoral),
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
                    color: isValid ? const Color(0xFF6B7280) : kCoral,
                  ),
                ),

                const SizedBox(height: 4),
                TextField(
                  controller: controller,
                  maxLines: maxLines,
                  onChanged: (_) {
                    if (_showValidation) setState(() {});
                  },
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
    required bool isValid,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: kSurface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: !isValid
                ? kCoral.withOpacity(0.4)
                : (isSet ? kViolet.withOpacity(0.25) : Colors.transparent),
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
            const SizedBox(height: 12),
            Text(
              label,
              style: GoogleFonts.inter(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: !isValid ? kCoral : Colors.grey[400],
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
          colors: [Color(0xFF1E1B4B), Color(0xFF4C1D95)],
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
                  "${_weekday(selectedDate!.weekday)}, ${selectedDate!.day} ${_month(selectedDate!.month)} ${selectedDate!.year} • ${selectedTime!.format(context)}",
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

  Widget _buildPrioritySelector() {
    return Row(
      children: [
        Expanded(
          child: _priorityChip(
            "Rendah",
            Colors.green,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _priorityChip(
            "Sedang",
            Colors.orange,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _priorityChip(
            "Tinggi",
            Colors.red,
          ),
        ),
      ],
    );
  }

  Widget _priorityChip(
    String label,
    Color color,
  ) {
    final selected = _priority == label;

    return GestureDetector(
      onTap: () {
        setState(() {
          _priority = label;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(
          vertical: 12,
        ),
        decoration: BoxDecoration(
          color: selected
              ? color.withOpacity(0.15)
              : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected
                ? color
                : Colors.grey.shade300,
            width: 2,
          ),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              color: selected
                  ? color
                  : Colors.black87,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }



  Widget _buildSaveButton() {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: Material(
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: _isSaving ? null : _handleSave,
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
                      const Icon(
                        Icons.check_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        "Simpan Tugas",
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
}
