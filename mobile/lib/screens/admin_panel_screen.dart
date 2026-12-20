import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/curriculum_service.dart';
import 'login_screen.dart';

class AdminPanelScreen extends StatefulWidget {
  const AdminPanelScreen({super.key});

  @override
  State<AdminPanelScreen> createState() => _AdminPanelScreenState();
}

class _AdminPanelScreenState extends State<AdminPanelScreen> {
  final CurriculumService _curriculumService = CurriculumService();

  static const List<String> _subjects = [
    'Türkçe',
    'Matematik',
    'Geometri',
    'Fizik',
    'Kimya',
    'Biyoloji',
    'Tarih',
    'Coğrafya',
  ];

  List<dynamic> _topics = [];
  bool _isLoading = true;
  String? _filterType; // null, 'TYT', 'AYT'

  @override
  void initState() {
    super.initState();
    _fetchTopics();
  }

  Future<void> _fetchTopics() async {
    setState(() => _isLoading = true);
    final data = await _curriculumService.getTopics(examType: _filterType);
    if (!mounted) return;
    setState(() {
      _topics = data;
      _isLoading = false;
    });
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

  Future<void> _deleteTopic(int id) async {
    final ok = await _curriculumService.deleteTopic(id);
    if (ok) {
      _fetchTopics();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Müfredat konusu silindi.')),
      );
    }
  }

  void _showTopicModal({Map<String, dynamic>? topic}) {
    String selectedType = topic?['exam_type'] ?? 'TYT';
    String selectedSubject = topic?['subject_name'] ?? _subjects.first;
    if (!_subjects.contains(selectedSubject)) {
      selectedSubject = _subjects.first;
    }
    final topicController = TextEditingController(text: topic?['topic_name'] ?? '');
    final formKey = GlobalKey<FormState>();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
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
                  topic != null ? 'Kazanımı Düzenle' : 'Yeni Müfredat Konusu Ekle',
                  style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: ChoiceChip(
                        label: const Center(child: Text('TYT')),
                        selected: selectedType == 'TYT',
                        onSelected: (_) => setModalState(() => selectedType = 'TYT'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: ChoiceChip(
                        label: const Center(child: Text('AYT')),
                        selected: selectedType == 'AYT',
                        onSelected: (_) => setModalState(() => selectedType = 'AYT'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: selectedSubject,
                  decoration: const InputDecoration(
                    labelText: 'Ders',
                    border: OutlineInputBorder(),
                  ),
                  items: _subjects
                      .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                      .toList(),
                  onChanged: (val) {
                    if (val != null) setModalState(() => selectedSubject = val);
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: topicController,
                  decoration: const InputDecoration(
                    labelText: 'Konu / Kazanım Adı',
                    border: OutlineInputBorder(),
                  ),
                  validator: (val) => (val == null || val.trim().length < 2)
                      ? 'En az 2 karakter girin'
                      : null,
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () async {
                    if (!formKey.currentState!.validate()) return;
                    final ok = topic != null
                        ? await _curriculumService.updateTopic(
                            id: topic['id'],
                            examType: selectedType,
                            subjectName: selectedSubject,
                            topicName: topicController.text.trim(),
                          )
                        : await _curriculumService.addTopic(
                            examType: selectedType,
                            subjectName: selectedSubject,
                            topicName: topicController.text.trim(),
                          );
                    if (ok && ctx.mounted) {
                      Navigator.pop(ctx);
                      _fetchTopics();
                    }
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Text(topic != null ? 'Güncelle' : 'Kaydet'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Yönetici Paneli • Müfredat'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Çıkış Yap',
            onPressed: _logout,
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
            child: Row(
              children: [
                ChoiceChip(
                  label: const Text('Tümü'),
                  selected: _filterType == null,
                  onSelected: (_) {
                    setState(() => _filterType = null);
                    _fetchTopics();
                  },
                ),
                const SizedBox(width: 8),
                ChoiceChip(
                  label: const Text('TYT'),
                  selected: _filterType == 'TYT',
                  onSelected: (_) {
                    setState(() => _filterType = 'TYT');
                    _fetchTopics();
                  },
                ),
                const SizedBox(width: 8),
                ChoiceChip(
                  label: const Text('AYT'),
                  selected: _filterType == 'AYT',
                  onSelected: (_) {
                    setState(() => _filterType = 'AYT');
                    _fetchTopics();
                  },
                ),
                const Spacer(),
                Text(
                  '${_topics.length} Konu',
                  style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.indigo),
                ),
              ],
            ),
          ),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _topics.isEmpty
                    ? const Center(
                        child: Text('Henüz müfredat konusu yok. + ile ekleyin.'),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(12),
                        itemCount: _topics.length,
                        itemBuilder: (context, index) {
                          final t = _topics[index];
                          final isTyt = t['exam_type'] == 'TYT';
                          return Card(
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor: isTyt
                                    ? Colors.blue.shade100
                                    : Colors.orange.shade100,
                                child: Text(
                                  t['exam_type'],
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: isTyt
                                        ? Colors.blue.shade900
                                        : Colors.orange.shade900,
                                  ),
                                ),
                              ),
                              title: Text(
                                t['topic_name'],
                                style: const TextStyle(fontWeight: FontWeight.w600),
                              ),
                              subtitle: Text(t['subject_name']),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.edit_outlined, color: Colors.blue),
                                    onPressed: () => _showTopicModal(topic: t),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete_outline, color: Colors.red),
                                    onPressed: () => _deleteTopic(t['id']),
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
        onPressed: () => _showTopicModal(),
        child: const Icon(Icons.add),
      ),
    );
  }
}