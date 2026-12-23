import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/app_theme.dart';
import '../services/study_service.dart';
import 'login_screen.dart';

class StudentDashboardScreen extends StatefulWidget {
  const StudentDashboardScreen({super.key});

  @override
  State<StudentDashboardScreen> createState() => _StudentDashboardScreenState();
}

class _StudentDashboardScreenState extends State<StudentDashboardScreen> {
  final StudyService _studyService = StudyService();
  List<dynamic> _studies = [];
  bool _isLoading = true;
  DateTime _selectedDate = _dateOnly(DateTime.now());

  static const List<String> _monthsTr = [
    'Ocak',
    'Şubat',
    'Mart',
    'Nisan',
    'Mayıs',
    'Haziran',
    'Temmuz',
    'Ağustos',
    'Eylül',
    'Ekim',
    'Kasım',
    'Aralık',
  ];

  static const List<String> _weekdaysTr = [
    'Pzt',
    'Sal',
    'Çar',
    'Per',
    'Cum',
    'Cmt',
    'Paz',
  ];

  final List<String> _subjects = [
    'TYT Matematik',
    'AYT Matematik',
    'Geometri',
    'Fizik',
    'Kimya',
    'Biyoloji',
    'Türkçe',
  ];

  static DateTime _dateOnly(DateTime dt) => DateTime(dt.year, dt.month, dt.day);

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  bool get _isViewingToday => _isSameDay(_selectedDate, _dateOnly(DateTime.now()));

  DateTime? _parseStudyDate(dynamic study) {
    final raw = study['study_date'] ?? study['created_at'] ?? study['date'];
    if (raw == null) return null;
    final parsed = DateTime.tryParse(raw.toString());
    if (parsed == null) return null;
    return parsed.isUtc ? parsed.toLocal() : parsed;
  }

  List<dynamic> get _dailyStudies {
    return _studies.where((study) {
      final dt = _parseStudyDate(study);
      if (dt == null) return false;
      return _isSameDay(dt, _selectedDate);
    }).toList();
  }

  String _formatDateLabel(DateTime date) {
    final today = _dateOnly(DateTime.now());
    final yesterday = today.subtract(const Duration(days: 1));
    final dayMonth = '${date.day} ${_monthsTr[date.month - 1]}';

    if (_isSameDay(date, today)) return 'Bugün • $dayMonth';
    if (_isSameDay(date, yesterday)) return 'Dün • $dayMonth';
    return '$dayMonth ${date.year} • ${_weekdaysTr[date.weekday - 1]}';
  }

  String _summaryTitle(DateTime date) {
    final today = _dateOnly(DateTime.now());
    final yesterday = today.subtract(const Duration(days: 1));
    if (_isSameDay(date, today)) return 'Bugünkü Çalışma Özeti';
    if (_isSameDay(date, yesterday)) return 'Dünkü Çalışma Özeti';
    return '${date.day} ${_monthsTr[date.month - 1]} Özeti';
  }

  String? _formatStudyTime(dynamic study) {
    final dt = _parseStudyDate(study);
    if (dt == null) return null;
    if (dt.hour == 0 && dt.minute == 0) return null;
    final h = dt.hour.toString().padLeft(2, '0');
    final m = dt.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  void _changeDay(int delta) {
    final next = _selectedDate.add(Duration(days: delta));
    final today = _dateOnly(DateTime.now());
    if (next.isAfter(today)) return;
    setState(() => _selectedDate = next);
  }

  Future<void> _pickDate() async {
    final today = _dateOnly(DateTime.now());
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2024, 1, 1),
      lastDate: today,
      helpText: 'Tarih Seç',
      cancelText: 'İptal',
      confirmText: 'Seç',
    );
    if (picked != null) {
      setState(() => _selectedDate = _dateOnly(picked));
    }
  }

  @override
  void initState() {
    super.initState();
    _fetchStudies();
  }

  Future<void> _fetchStudies() async {
    if (!mounted) return;
    setState(() => _isLoading = true);
    final data = await _studyService.getStudies();
    if (!mounted) return;
    setState(() {
      _studies = data;
      _isLoading = false;
    });
  }

  Future<void> _deleteStudy(int id) async {
    final success = await _studyService.deleteStudy(id);
    if (success) {
      _fetchStudies();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Çalışma kaydı silindi.')),
      );
    }
  }

  Future<void> _logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (_) => false,
    );
  }

  String _formatDuration(int totalMinutes) {
    if (totalMinutes < 60) return '$totalMinutes dk';
    final hours = totalMinutes ~/ 60;
    final mins = totalMinutes % 60;
    return mins == 0 ? '$hours sa' : '$hours sa $mins dk';
  }

  Color _subjectColor(String subject) {
    if (subject.contains('Matematik')) return AppTheme.primary;
    if (subject.contains('Geometri')) return const Color(0xFF7C3AED);
    if (subject.contains('Fizik')) return AppTheme.secondary;
    if (subject.contains('Kimya')) return const Color(0xFF10B981);
    if (subject.contains('Biyoloji')) return const Color(0xFF14B8A6);
    if (subject.contains('Türkçe')) return const Color(0xFFF59E0B);
    return AppTheme.primary;
  }

  IconData _subjectIcon(String subject) {
    if (subject.contains('Matematik')) return Icons.calculate_rounded;
    if (subject.contains('Geometri')) return Icons.architecture_rounded;
    if (subject.contains('Fizik')) return Icons.bolt_rounded;
    if (subject.contains('Kimya')) return Icons.science_rounded;
    if (subject.contains('Biyoloji')) return Icons.biotech_rounded;
    if (subject.contains('Türkçe')) return Icons.menu_book_rounded;
    return Icons.school_rounded;
  }

  void _showStudyModal({Map<String, dynamic>? study}) {
    final isEditing = study != null;
    String selectedSubject = isEditing && _subjects.contains(study['subject'])
        ? study['subject']
        : _subjects.first;
    final durationController = TextEditingController(
      text: isEditing ? study['duration_minutes'].toString() : '',
    );
    final questionController = TextEditingController(
      text: isEditing ? study['question_count'].toString() : '',
    );
    final formKey = GlobalKey<FormState>();
    bool isSaving = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (modalContext) {
        return StatefulBuilder(
          builder: (modalContext, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(modalContext).viewInsets.bottom + 24,
                left: 20,
                right: 20,
                top: 12,
              ),
              child: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Center(
                        child: Container(
                          width: 40,
                          height: 4,
                          margin: const EdgeInsets.only(bottom: 16),
                          decoration: BoxDecoration(
                            color: AppTheme.border,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ),
                      Text(
                        isEditing ? 'Çalışmayı Düzenle' : 'Yeni Çalışma Ekle',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.textDark,
                        ),
                      ),
                      const SizedBox(height: 18),
                      DropdownButtonFormField<String>(
                        value: selectedSubject,
                        decoration: const InputDecoration(
                          labelText: 'Ders',
                          prefixIcon: Icon(Icons.menu_book_rounded, size: 20),
                        ),
                        items: _subjects
                            .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                            .toList(),
                        onChanged: (val) {
                          if (val != null) {
                            setModalState(() => selectedSubject = val);
                          }
                        },
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: durationController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Süre (Dakika)',
                          prefixIcon: Icon(Icons.schedule_rounded, size: 20),
                        ),
                        validator: (val) {
                          final parsed = int.tryParse(val ?? '');
                          if (parsed == null || parsed < 0) {
                            return 'Geçerli bir süre girin';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: questionController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Çözülen Soru Sayısı',
                          prefixIcon: Icon(Icons.quiz_outlined, size: 20),
                        ),
                        validator: (val) {
                          final parsed = int.tryParse(val ?? '');
                          if (parsed == null || parsed < 0) {
                            return 'Geçerli bir soru sayısı girin';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 20),
                      SizedBox(
                        height: 50,
                        child: ElevatedButton(
                          onPressed: isSaving
                              ? null
                              : () async {
                                  if (!formKey.currentState!.validate()) return;
                                  setModalState(() => isSaving = true);

                                  final success = isEditing
                                      ? await _studyService.updateStudy(
                                          study['id'],
                                          selectedSubject,
                                          int.parse(durationController.text),
                                          int.parse(questionController.text),
                                        )
                                      : await _studyService.addStudy(
                                          selectedSubject,
                                          int.parse(durationController.text),
                                          int.parse(questionController.text),
                                        );

                                  if (!modalContext.mounted) return;
                                  setModalState(() => isSaving = false);

                                  if (success) {
                                    Navigator.pop(modalContext);
                                    if (!isEditing) {
                                      setState(() {
                                        _selectedDate = _dateOnly(DateTime.now());
                                      });
                                    }
                                    _fetchStudies();
                                  } else {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text('İşlem sırasında bir hata oluştu.'),
                                      ),
                                    );
                                  }
                                },
                          child: isSaving
                              ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.2,
                                    color: Colors.white,
                                  ),
                                )
                              : Text(isEditing ? 'Güncelle' : 'Kaydet'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final dayStudies = _dailyStudies;
    final int dayMinutes = dayStudies.fold(
      0,
      (sum, item) => sum + ((item['duration_minutes'] as int?) ?? 0),
    );
    final int dayQuestions = dayStudies.fold(
      0,
      (sum, item) => sum + ((item['question_count'] as int?) ?? 0),
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Hedef YKS'),
        actions: [
          if (!_isViewingToday)
            TextButton(
              onPressed: () => setState(() {
                _selectedDate = _dateOnly(DateTime.now());
              }),
              child: const Text(
                'Bugün',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: IconButton(
              onPressed: _logout,
              tooltip: 'Çıkış Yap',
              style: IconButton.styleFrom(
                backgroundColor: AppTheme.surface,
                side: const BorderSide(color: AppTheme.border),
              ),
              icon: const Icon(
                Icons.logout_rounded,
                size: 20,
                color: AppTheme.textDark,
              ),
            ),
          ),
        ],
      ),
      body: RefreshIndicator(
        color: AppTheme.primary,
        onRefresh: _fetchStudies,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            // Gün Seçici Çubuğu
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 12),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                    child: Row(
                      children: [
                        IconButton(
                          onPressed: () => _changeDay(-1),
                          tooltip: 'Önceki Gün',
                          icon: const Icon(
                            Icons.chevron_left_rounded,
                            color: AppTheme.textDark,
                          ),
                        ),
                        Expanded(
                          child: InkWell(
                            onTap: _pickDate,
                            borderRadius: BorderRadius.circular(12),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(
                                    Icons.calendar_today_rounded,
                                    size: 16,
                                    color: AppTheme.primary,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    _formatDateLabel(_selectedDate),
                                    style: const TextStyle(
                                      fontSize: 14.5,
                                      fontWeight: FontWeight.w700,
                                      color: AppTheme.textDark,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        IconButton(
                          onPressed: _isViewingToday ? null : () => _changeDay(1),
                          tooltip: 'Sonraki Gün',
                          icon: Icon(
                            Icons.chevron_right_rounded,
                            color: _isViewingToday
                                ? AppTheme.border
                                : AppTheme.textDark,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            // Seçili Güne Ait Degrade Özet Kartı
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppTheme.primary, AppTheme.secondary],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.primary.withValues(alpha: 0.25),
                        blurRadius: 18,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            _summaryTitle(_selectedDate),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              '${dayStudies.length} Oturum',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      Row(
                        children: [
                          Expanded(
                            child: _buildHeroMetric(
                              icon: Icons.schedule_rounded,
                              label: 'Günlük Süre',
                              value: _formatDuration(dayMinutes),
                            ),
                          ),
                          Container(
                            width: 1,
                            height: 44,
                            color: Colors.white.withValues(alpha: 0.25),
                            margin: const EdgeInsets.symmetric(horizontal: 12),
                          ),
                          Expanded(
                            child: _buildHeroMetric(
                              icon: Icons.task_alt_rounded,
                              label: 'Çözülen Soru',
                              value: '$dayQuestions soru',
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Bölüm Başlığı
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      _isViewingToday ? 'Bugünün Çalışmaları' : 'Günün Çalışmaları',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textDark,
                      ),
                    ),
                    if (dayStudies.isNotEmpty)
                      Text(
                        '$dayMinutes dk toplam',
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w500,
                          color: AppTheme.textMuted,
                        ),
                      ),
                  ],
                ),
              ),
            ),

            // Liste / Boş Durum / Yükleniyor
            if (_isLoading)
              const SliverFillRemaining(
                hasScrollBody: false,
                child: Center(child: CircularProgressIndicator()),
              )
            else if (dayStudies.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 68,
                          height: 68,
                          decoration: BoxDecoration(
                            color: AppTheme.primary.withValues(alpha: 0.1),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.event_note_rounded,
                            size: 32,
                            color: AppTheme.primary,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          _isViewingToday
                              ? 'Bugün henüz çalışma kaydın yok'
                              : '${_selectedDate.day} ${_monthsTr[_selectedDate.month - 1]} tarihinde kayıt yok',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.textDark,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          _isViewingToday
                              ? 'Yeni güne başla! Çalışma eklemek için sağ alttaki butona dokun veya Pomodoro başlat.'
                              : 'Üstteki okları veya takvimi kullanarak diğer günlerin kayıtlarını inceleyebilirsin.',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 13.5,
                            color: AppTheme.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 90),
                sliver: SliverList.separated(
                  itemCount: dayStudies.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final study = dayStudies[index];
                    final subject = (study['subject'] ?? '').toString();
                    final accent = _subjectColor(subject);
                    final timeText = _formatStudyTime(study);

                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color: accent.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(
                                _subjectIcon(subject),
                                color: accent,
                                size: 22,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    subject,
                                    style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                      color: AppTheme.textDark,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Wrap(
                                    spacing: 12,
                                    runSpacing: 4,
                                    children: [
                                      _buildMiniTag(
                                        icon: Icons.schedule_rounded,
                                        text: '${study['duration_minutes']} dk',
                                      ),
                                      _buildMiniTag(
                                        icon: Icons.quiz_outlined,
                                        text: '${study['question_count']} soru',
                                      ),
                                      if (timeText != null)
                                        _buildMiniTag(
                                          icon: Icons.access_time_rounded,
                                          text: timeText,
                                        ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              icon: const Icon(
                                Icons.edit_outlined,
                                size: 20,
                                color: AppTheme.primary,
                              ),
                              tooltip: 'Düzenle',
                              onPressed: () => _showStudyModal(study: study),
                            ),
                            IconButton(
                              icon: const Icon(
                                Icons.delete_outline_rounded,
                                size: 20,
                                color: Color(0xFFEF4444),
                              ),
                              tooltip: 'Sil',
                              onPressed: () => _deleteStudy(study['id']),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showStudyModal(),
        icon: const Icon(Icons.add_rounded),
        label: const Text(
          'Çalışma Ekle',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
    );
  }

  Widget _buildHeroMetric({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Row(
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.18),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: Colors.white, size: 20),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.85),
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMiniTag({required IconData icon, required String text}) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: AppTheme.textMuted),
        const SizedBox(width: 4),
        Text(
          text,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: AppTheme.textMuted,
          ),
        ),
      ],
    );
  }
}