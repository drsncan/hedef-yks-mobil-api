import 'dart:async';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/app_theme.dart';
import '../services/study_service.dart';
import '../services/notification_service.dart';

class PomodoroScreen extends StatefulWidget {
  const PomodoroScreen({super.key});

  @override
  State<PomodoroScreen> createState() => _PomodoroScreenState();
}

class _PomodoroScreenState extends State<PomodoroScreen> {
  final StudyService _studyService = StudyService();

  static const Color _breakColor = Color(0xFF10B981);

  final List<String> _subjects = [
    'TYT Matematik',
    'AYT Matematik',
    'Geometri',
    'Fizik',
    'Kimya',
    'Biyoloji',
    'Türkçe',
  ];

  String _selectedSubject = 'TYT Matematik';
  int _totalSeconds = 25 * 60;
  int _remainingSeconds = 25 * 60;
  int _selectedMinutes = 25;
  bool _isBreak = false;
  bool _isTestMode = false;
  bool _isRunning = false;
  Timer? _timer;

  void _selectPreset({required int minutes, bool isBreak = false, bool isTest = false}) {
    _stopTimer();
    setState(() {
      _isBreak = isBreak;
      _isTestMode = isTest;
      _selectedMinutes = minutes;
      _totalSeconds = isTest ? 5 : minutes * 60;
      _remainingSeconds = _totalSeconds;
    });
  }

  void _startTimer() {
    if (_isRunning) return;
    setState(() => _isRunning = true);

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingSeconds > 1) {
        setState(() => _remainingSeconds--);
      } else {
        setState(() => _remainingSeconds = 0);
        _onTimerComplete();
      }
    });
  }

  void _stopTimer() {
    _timer?.cancel();
    setState(() => _isRunning = false);
  }

  void _resetTimer() {
    _stopTimer();
    setState(() => _remainingSeconds = _totalSeconds);
  }

  Future<void> _onTimerComplete() async {
    _stopTimer();
    HapticFeedback.heavyImpact();

    if (_isBreak) {
      await NotificationService().showNotification(
        title: 'Mola Bitti!',
        body: 'Yeni bir odaklanma oturumuna hazırsın.',
      );
      if (!mounted) return;
      _showCompletionDialog(
        title: 'Mola Bitti!',
        message: 'Yeni bir odaklanma oturumuna hazırsın.',
        isSuccess: true,
      );
      return;
    }

    final durationToSave = _isTestMode ? 1 : _selectedMinutes;
    final success = await _studyService.addStudy(_selectedSubject, durationToSave, 0);

    await NotificationService().showNotification(
      title: 'Etüt Tamamlandı!',
      body: success
          ? '$_selectedSubject ($durationToSave dk) veritabanına otomatik kaydedildi.'
          : 'Süre doldu ancak API kaydı sırasında bir hata oluştu.',
    );

    if (!mounted) return;
    _showCompletionDialog(
      title: 'Etüt Tamamlandı!',
      message: success
          ? '$_selectedSubject ($durationToSave dk) kaydı veritabanına otomatik olarak işlendi.'
          : 'Süre doldu ancak API kaydı sırasında bir hata oluştu.',
      isSuccess: success,
    );
  }

  void _showCompletionDialog({
    required String title,
    required String message,
    required bool isSuccess,
  }) {
    final accentColor = _isBreak ? _breakColor : AppTheme.primary;
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        contentPadding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: accentColor.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(
                isSuccess ? Icons.check_circle_rounded : Icons.warning_amber_rounded,
                color: isSuccess ? accentColor : Colors.orange,
                size: 32,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              style: const TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w700,
                color: AppTheme.textDark,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 14, color: AppTheme.textMuted),
            ),
          ],
        ),
        actions: [
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                _resetTimer();
              },
              child: const Text('Tamam'),
            ),
          ),
        ],
      ),
    );
  }

  String _formatTime(int seconds) {
    final mins = (seconds ~/ 60).toString().padLeft(2, '0');
    final secs = (seconds % 60).toString().padLeft(2, '0');
    return '$mins:$secs';
  }

  String _statusLabel() {
    if (_isRunning) {
      return _isBreak ? 'Mola Devam Ediyor' : 'Odaklanılıyor';
    }
    if (_remainingSeconds < _totalSeconds && _remainingSeconds > 0) {
      return 'Duraklatıldı';
    }
    return _isBreak ? 'Mola Hazır' : 'Oturuma Hazır';
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final progress = _totalSeconds > 0 ? _remainingSeconds / _totalSeconds : 0.0;
    final accentColor = _isBreak ? _breakColor : AppTheme.primary;

    return Scaffold(
      appBar: AppBar(title: const Text('Odaklanma Zamanlayıcısı')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Üst Ayar Kartı: Ders + Süre Modları
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    DropdownButtonFormField<String>(
                      value: _selectedSubject,
                      decoration: const InputDecoration(
                        labelText: 'Çalışılacak Ders',
                        prefixIcon: Icon(Icons.menu_book_rounded, size: 20),
                      ),
                      items: _subjects
                          .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                          .toList(),
                      onChanged: _isRunning
                          ? null
                          : (val) => setState(() => _selectedSubject = val!),
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'Süre Seçimi',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textMuted,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _buildPresetChip(
                          label: '25 dk',
                          selected: !_isBreak && !_isTestMode && _selectedMinutes == 25,
                          onTap: () => _selectPreset(minutes: 25),
                          accent: AppTheme.primary,
                        ),
                        _buildPresetChip(
                          label: '50 dk',
                          selected: !_isBreak && !_isTestMode && _selectedMinutes == 50,
                          onTap: () => _selectPreset(minutes: 50),
                          accent: AppTheme.primary,
                        ),
                        _buildPresetChip(
                          label: '5 dk Mola',
                          selected: _isBreak,
                          onTap: () => _selectPreset(minutes: 5, isBreak: true),
                          accent: _breakColor,
                        ),
                        _buildPresetChip(
                          label: '5 sn (Test)',
                          selected: _isTestMode,
                          onTap: () => _selectPreset(minutes: 1, isTest: true),
                          accent: AppTheme.secondary,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Ana Sayaç Kartı
            Card(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
                child: Column(
                  children: [
                    // Canlı Durum Rozeti
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                      decoration: BoxDecoration(
                        color: accentColor.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: accentColor,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            _statusLabel(),
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: accentColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 28),

                    // Dairesel Sayaç
                    Container(
                      width: 244,
                      height: 244,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: accentColor.withValues(alpha: 0.04),
                      ),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          SizedBox(
                            width: 226,
                            height: 226,
                            child: CircularProgressIndicator(
                              value: progress,
                              strokeWidth: 13,
                              strokeCap: StrokeCap.round,
                              backgroundColor: AppTheme.border,
                              color: accentColor,
                            ),
                          ),
                          Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                _formatTime(_remainingSeconds),
                                style: const TextStyle(
                                  fontSize: 48,
                                  fontWeight: FontWeight.w800,
                                  color: AppTheme.textDark,
                                  letterSpacing: -1,
                                  fontFeatures: [FontFeature.tabularFigures()],
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                _isBreak ? 'Kısa Mola' : _selectedSubject,
                                style: const TextStyle(
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w500,
                                  color: AppTheme.textMuted,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 30),

                    // Kontrol Butonları
                    Row(
                      children: [
                        Expanded(
                          flex: 3,
                          child: SizedBox(
                            height: 52,
                            child: ElevatedButton.icon(
                              onPressed: _isRunning ? _stopTimer : _startTimer,
                              icon: Icon(
                                _isRunning
                                    ? Icons.pause_rounded
                                    : Icons.play_arrow_rounded,
                                size: 24,
                              ),
                              label: Text(_isRunning ? 'Duraklat' : 'Başlat'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: accentColor,
                                foregroundColor: Colors.white,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          flex: 2,
                          child: SizedBox(
                            height: 52,
                            child: OutlinedButton.icon(
                              onPressed: _resetTimer,
                              icon: const Icon(Icons.refresh_rounded, size: 20),
                              label: const Text('Sıfırla'),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPresetChip({
    required String label,
    required bool selected,
    required VoidCallback onTap,
    required Color accent,
  }) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      showCheckmark: false,
      selectedColor: accent.withValues(alpha: 0.14),
      side: BorderSide(
        color: selected ? accent : AppTheme.border,
        width: selected ? 1.4 : 1,
      ),
      labelStyle: TextStyle(
        fontSize: 13,
        fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
        color: selected ? accent : AppTheme.textDark,
      ),
      onSelected: (_) => onTap(),
    );
  }
}