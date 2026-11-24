import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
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

  final List<String> _subjects = [
    'TYT Matematik',
    'AYT Matematik',
    'Geometri',
    'Fizik',
    'Kimya',
    'Biyoloji',
    'Türkçe',
  ];

  @override
  void initState() {
    super.initState();
    _fetchStudies();
  }

  Future<void> _fetchStudies() async {
    setState(() => _isLoading = true);
    final data = await _studyService.getStudies();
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
        const SnackBar(content: Text('Kayıt silindi.')),
      );
    }
  }

  Future<void> _logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
    );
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

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom + 20,
            left: 20,
            right: 20,
            top: 20,
          ),
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  isEditing ? 'Çalışmayı Düzenle' : 'Yeni Çalışma Ekle',
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: selectedSubject,
                  decoration: const InputDecoration(
                    labelText: 'Ders',
                    border: OutlineInputBorder(),
                  ),
                  items: _subjects.map((subject) {
                    return DropdownMenuItem(value: subject, child: Text(subject));
                  }).toList(),
                  onChanged: (val) => selectedSubject = val!,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: durationController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Süre (Dakika)',
                    border: OutlineInputBorder(),
                  ),
                  validator: (val) =>
                      (val == null || val.isEmpty || int.tryParse(val) == null)
                          ? 'Geçerli bir süre girin'
                          : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: questionController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Çözülen Soru Sayısı',
                    border: OutlineInputBorder(),
                  ),
                  validator: (val) =>
                      (val == null || val.isEmpty || int.tryParse(val) == null)
                          ? 'Geçerli bir soru sayısı girin'
                          : null,
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () async {
                    if (formKey.currentState!.validate()) {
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
                      if (success && context.mounted) {
                        Navigator.pop(context);
                        _fetchStudies();
                      }
                    }
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Text(isEditing ? 'Güncelle' : 'Kaydet'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    int totalMinutes = _studies.fold(0, (sum, item) => sum + (item['duration_minutes'] as int));
    int totalQuestions = _studies.fold(0, (sum, item) => sum + (item['question_count'] as int));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Hedef YKS - Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: _logout,
            tooltip: 'Çıkış Yap',
          ),
        ],
      ),
      body: Column(
        children: [
          // Özet Kartları
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                Expanded(
                  child: Card(
                    color: Colors.blue.shade50,
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        children: [
                          const Text('Toplam Süre', style: TextStyle(fontWeight: FontWeight.w500)),
                          const SizedBox(height: 8),
                          Text('$totalMinutes dk',
                              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.blue)),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Card(
                    color: Colors.green.shade50,
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        children: [
                          const Text('Toplam Soru', style: TextStyle(fontWeight: FontWeight.w500)),
                          const SizedBox(height: 8),
                          Text('$totalQuestions soru',
                              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.green)),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Çalışma Listesi
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _studies.isEmpty
                    ? const Center(child: Text('Henüz çalışma kaydı yok. + butonuna basarak ekle!'))
                    : ListView.builder(
                        itemCount: _studies.length,
                        itemBuilder: (context, index) {
                          final study = _studies[index];
                          return Card(
                            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                            child: ListTile(
                              leading: const CircleAvatar(
                                child: Icon(Icons.menu_book),
                              ),
                              title: Text(study['subject'], style: const TextStyle(fontWeight: FontWeight.bold)),
                              subtitle: Text('${study['duration_minutes']} dk  •  ${study['question_count']} soru'),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.edit_outlined, color: Colors.blue),
                                    onPressed: () => _showStudyModal(study: study),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete_outline, color: Colors.red),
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
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showStudyModal(),
        child: const Icon(Icons.add),
      ),
    );
  }
}