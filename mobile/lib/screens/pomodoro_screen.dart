import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/study_service.dart';
import '../services/notification_service.dart';

class PomodoroScreen extends StatefulWidget {
  const PomodoroScreen({super.key});

  @override
  State<PomodoroScreen> createState() => _PomodoroScreenState();
}

class _PomodoroScreenState extends State<PomodoroScreen> {
  final StudyService _studyService = StudyService();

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
      );
      return;
    }

    // Mola değilse tamamlanan etüdü otomatik olarak API'ye gönder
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
    );
  }

  void _showCompletionDialog({required String title, required String message}) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _resetTimer();
            },
            child: const Text('Tamam'),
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

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final progress = _totalSeconds > 0 ? _remainingSeconds / _totalSeconds : 0.0;

    return Scaffold(
      appBar: AppBar(title: const Text('Odaklanma Zamanlayıcısı')),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Ders Seçimi
            DropdownButtonFormField<String>(
              value: _selectedSubject,
              decoration: const InputDecoration(
                labelText: 'Çalışılacak Ders',
                border: OutlineInputBorder(),
              ),
              items: _subjects
                  .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                  .toList(),
              onChanged: _isRunning ? null : (val) => setState(() => _selectedSubject = val!),
            ),
            const SizedBox(height: 20),

            // Süre Seçenekleri
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: [
                ChoiceChip(
                  label: const Text('25 dk'),
                  selected: !_isBreak && !_isTestMode && _selectedMinutes == 25,
                  onSelected: (_) => _selectPreset(minutes: 25),
                ),
                ChoiceChip(
                  label: const Text('50 dk'),
                  selected: !_isBreak && !_isTestMode && _selectedMinutes == 50,
                  onSelected: (_) => _selectPreset(minutes: 50),
                ),
                ChoiceChip(
                  label: const Text('5 dk Mola'),
                  selected: _isBreak,
                  onSelected: (_) => _selectPreset(minutes: 5, isBreak: true),
                ),
                ChoiceChip(
                  label: const Text('5 sn (Test)'),
                  selected: _isTestMode,
                  onSelected: (_) => _selectPreset(minutes: 1, isTest: true),
                ),
              ],
            ),
            const SizedBox(height: 36),

            // Dairesel Sayaç
            Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 220,
                  height: 220,
                  child: CircularProgressIndicator(
                    value: progress,
                    strokeWidth: 12,
                    backgroundColor: Colors.grey.shade200,
                    color: _isBreak ? Colors.green : Colors.blue,
                  ),
                ),
                Column(
                  children: [
                    Text(
                      _formatTime(_remainingSeconds),
                      style: const TextStyle(fontSize: 44, fontWeight: FontWeight.bold),
                    ),
                    Text(
                      _isBreak ? 'Mola' : _selectedSubject,
                      style: TextStyle(fontSize: 16, color: Colors.grey.shade600),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 36),

            // Kontrol Butonları
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton.icon(
                  onPressed: _isRunning ? _stopTimer : _startTimer,
                  icon: Icon(_isRunning ? Icons.pause : Icons.play_arrow),
                  label: Text(_isRunning ? 'Duraklat' : 'Başlat'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                  ),
                ),
                const SizedBox(width: 16),
                OutlinedButton.icon(
                  onPressed: _resetTimer,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Sıfırla'),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}