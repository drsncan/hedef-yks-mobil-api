import 'package:flutter/material.dart';
import '../services/exam_service.dart';

class ExamsScreen extends StatefulWidget {
  const ExamsScreen({super.key});

  @override
  State<ExamsScreen> createState() => _ExamsScreenState();
}

class _ExamsScreenState extends State<ExamsScreen> {
  final ExamService _examService = ExamService();
  List<dynamic> _exams = [];
  bool _isLoading = true;
  String? _selectedFilter; // null = Tümü, 'TYT', 'AYT'

  @override
  void initState() {
    super.initState();
    _fetchExams();
  }

  Future<void> _fetchExams() async {
    setState(() => _isLoading = true);
    final data = await _examService.getExams(examType: _selectedFilter);
    if (!mounted) return;
    setState(() {
      _exams = data;
      _isLoading = false;
    });
  }

  Future<void> _deleteExam(int id) async {
    final success = await _examService.deleteExam(id);
    if (success) {
      _fetchExams();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Deneme kaydı silindi.')),
      );
    }
  }

  void _showExamModal({Map<String, dynamic>? exam}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _ExamFormModal(
        exam: exam,
        onSubmit: (name, type, subjects) async {
          final success = exam != null
              ? await _examService.updateExam(
                  id: exam['id'],
                  examName: name,
                  examType: type,
                  subjects: subjects,
                )
              : await _examService.addExam(
                  examName: name,
                  examType: type,
                  subjects: subjects,
                );
          if (success) {
            _fetchExams();
          }
          return success;
        },
      ),
    );
  }

  String _formatDate(String isoDate) {
    final dt = DateTime.tryParse(isoDate);
    if (dt == null) return '';
    return '${dt.day.toString().padLeft(2, '0')}.${dt.month.toString().padLeft(2, '0')}.${dt.year}';
  }

  @override
  Widget build(BuildContext context) {
    final double avgNet = _exams.isEmpty
        ? 0.0
        : _exams.fold<double>(0.0, (sum, e) => sum + (e['total_net'] as num).toDouble()) /
            _exams.length;

    return Scaffold(
      appBar: AppBar(title: const Text('Deneme Sınavları')),
      body: Column(
        children: [
          // Filtre Çipleri
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Row(
              children: [
                ChoiceChip(
                  label: const Text('Tümü'),
                  selected: _selectedFilter == null,
                  onSelected: (_) {
                    setState(() => _selectedFilter = null);
                    _fetchExams();
                  },
                ),
                const SizedBox(width: 8),
                ChoiceChip(
                  label: const Text('TYT'),
                  selected: _selectedFilter == 'TYT',
                  onSelected: (_) {
                    setState(() => _selectedFilter = 'TYT');
                    _fetchExams();
                  },
                ),
                const SizedBox(width: 8),
                ChoiceChip(
                  label: const Text('AYT'),
                  selected: _selectedFilter == 'AYT',
                  onSelected: (_) {
                    setState(() => _selectedFilter = 'AYT');
                    _fetchExams();
                  },
                ),
              ],
            ),
          ),

          // Özet Kartı
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                Expanded(
                  child: Card(
                    color: Colors.indigo.shade50,
                    child: Padding(
                      padding: const EdgeInsets.all(14.0),
                      child: Column(
                        children: [
                          const Text('Deneme Sayısı', style: TextStyle(fontWeight: FontWeight.w500)),
                          const SizedBox(height: 6),
                          Text(
                            '${_exams.length}',
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: Colors.indigo,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Card(
                    color: Colors.teal.shade50,
                    child: Padding(
                      padding: const EdgeInsets.all(14.0),
                      child: Column(
                        children: [
                          const Text('Ortalama Net', style: TextStyle(fontWeight: FontWeight.w500)),
                          const SizedBox(height: 6),
                          Text(
                            avgNet.toStringAsFixed(2),
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: Colors.teal,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Deneme Listesi
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _exams.isEmpty
                    ? const Center(
                        child: Text('Henüz deneme kaydı yok. + butonuna basarak ekle!'),
                      )
                    : ListView.builder(
                        itemCount: _exams.length,
                        itemBuilder: (context, index) {
                          final exam = _exams[index];
                          final subjects = (exam['subjects'] as List<dynamic>? ?? []);
                          final isTyt = exam['exam_type'] == 'TYT';

                          return Card(
                            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                            child: ExpansionTile(
                              leading: CircleAvatar(
                                backgroundColor: isTyt ? Colors.blue.shade100 : Colors.orange.shade100,
                                child: Text(
                                  exam['exam_type'],
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: isTyt ? Colors.blue.shade900 : Colors.orange.shade900,
                                  ),
                                ),
                              ),
                              title: Text(
                                exam['exam_name'],
                                style: const TextStyle(fontWeight: FontWeight.bold),
                              ),
                              subtitle: Text(
                                'Toplam Net: ${(exam['total_net'] as num).toStringAsFixed(2)}  •  ${_formatDate(exam['exam_date'] ?? '')}',
                              ),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.edit_outlined, color: Colors.blue),
                                    onPressed: () => _showExamModal(exam: exam),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete_outline, color: Colors.red),
                                    onPressed: () => _deleteExam(exam['id']),
                                  ),
                                ],
                              ),
                              children: [
                                const Divider(height: 1),
                                Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                                  child: Column(
                                    children: subjects.map((s) {
                                      return Padding(
                                        padding: const EdgeInsets.symmetric(vertical: 4),
                                        child: Row(
                                          children: [
                                            Expanded(
                                              flex: 3,
                                              child: Text(
                                                s['subject_name'],
                                                style: const TextStyle(fontWeight: FontWeight.w500),
                                              ),
                                            ),
                                            Expanded(
                                              flex: 2,
                                              child: Text(
                                                '${s['correct_count']}D  ${s['wrong_count']}Y',
                                                style: TextStyle(color: Colors.grey.shade700),
                                              ),
                                            ),
                                            Expanded(
                                              flex: 2,
                                              child: Text(
                                                '${(s['net'] as num).toStringAsFixed(2)} Net',
                                                textAlign: TextAlign.right,
                                                style: const TextStyle(
                                                  fontWeight: FontWeight.bold,
                                                  color: Colors.indigo,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      );
                                    }).toList(),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showExamModal(),
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _ExamFormModal extends StatefulWidget {
  final Map<String, dynamic>? exam;
  final Future<bool> Function(
    String name,
    String type,
    List<dynamic> subjects,
  ) onSubmit;

  const _ExamFormModal({this.exam, required this.onSubmit});

  @override
  State<_ExamFormModal> createState() => _ExamFormModalState();
}

class _ExamFormModalState extends State<_ExamFormModal> {
  static const Map<String, Map<String, int>> _subjectLimits = {
    'TYT': {
      'Türkçe': 40,
      'Sosyal Bilimler': 20,
      'Matematik': 40,
      'Fen Bilimleri': 20,
    },
    'AYT': {
      'Matematik': 40,
      'Fizik': 14,
      'Kimya': 13,
      'Biyoloji': 13,
    },
  };

  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late String _examType;
  final Map<String, TextEditingController> _correctControllers = {};
  final Map<String, TextEditingController> _wrongControllers = {};
  bool _isSaving = false;
  String? _validationError;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.exam?['exam_name'] ?? '');
    _examType = widget.exam?['exam_type'] ?? 'TYT';
    _initSubjectControllers(existingSubjects: widget.exam?['subjects']);
  }

  void _initSubjectControllers({List<dynamic>? existingSubjects}) {
    for (final c in _correctControllers.values) {
      c.dispose();
    }
    for (final c in _wrongControllers.values) {
      c.dispose();
    }
    _correctControllers.clear();
    _wrongControllers.clear();

    final limits = _subjectLimits[_examType]!;
    for (final subject in limits.keys) {
      Map<String, dynamic>? match;
      if (existingSubjects != null) {
        for (final item in existingSubjects) {
          if (item['subject_name'] == subject) {
            match = item as Map<String, dynamic>;
            break;
          }
        }
      }
      _correctControllers[subject] = TextEditingController(
        text: match != null ? match['correct_count'].toString() : '0',
      );
      _wrongControllers[subject] = TextEditingController(
        text: match != null ? match['wrong_count'].toString() : '0',
      );
    }
  }

  double _calcSubjectNet(String subject) {
    final c = int.tryParse(_correctControllers[subject]?.text ?? '') ?? 0;
    final w = int.tryParse(_wrongControllers[subject]?.text ?? '') ?? 0;
    return c - (w / 4.0);
  }

  double _calcTotalNet() {
    double total = 0.0;
    for (final subject in _subjectLimits[_examType]!.keys) {
      total += _calcSubjectNet(subject);
    }
    return total;
  }

  Future<void> _handleSave() async {
    setState(() => _validationError = null);
    if (!_formKey.currentState!.validate()) return;

    final limits = _subjectLimits[_examType]!;
    final List<dynamic> payload = [];

    for (final entry in limits.entries) {
      final subject = entry.key;
      final maxQ = entry.value;
      final correct = int.tryParse(_correctControllers[subject]!.text.trim());
      final wrong = int.tryParse(_wrongControllers[subject]!.text.trim());

      if (correct == null || wrong == null || correct < 0 || wrong < 0) {
        setState(() => _validationError = '$subject için geçerli (0 veya pozitif) değer girin.');
        return;
      }
      if (correct + wrong > maxQ) {
        setState(() =>
            _validationError = '$subject için doğru + yanlış en fazla $maxQ olabilir.');
        return;
      }

      payload.add({
        'subject_name': subject,
        'correct_count': correct,
        'wrong_count': wrong,
      });
    }

    setState(() => _isSaving = true);
    final success = await widget.onSubmit(
      _nameController.text.trim(),
      _examType,
      payload,
    );
    if (!mounted) return;
    setState(() => _isSaving = false);

    if (success) {
      Navigator.pop(context);
    } else {
      setState(() => _validationError = 'Kaydedilirken bir hata oluştu. Bilgileri kontrol edin.');
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    for (final c in _correctControllers.values) {
      c.dispose();
    }
    for (final c in _wrongControllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.exam != null;
    final limits = _subjectLimits[_examType]!;

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
        left: 20,
        right: 20,
        top: 20,
      ),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                isEditing ? 'Denemeyi Düzenle' : 'Yeni Deneme Ekle',
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Deneme / Yayın Adı (Örn: 3D TYT-1)',
                  border: OutlineInputBorder(),
                ),
                validator: (val) => (val == null || val.trim().length < 2)
                    ? 'En az 2 karakter girin'
                    : null,
              ),
              const SizedBox(height: 12),

              // TYT / AYT Seçimi
              Row(
                children: [
                  Expanded(
                    child: ChoiceChip(
                      label: const Center(child: Text('TYT (120 Soru)')),
                      selected: _examType == 'TYT',
                      onSelected: (_) {
                        if (_examType != 'TYT') {
                          setState(() {
                            _examType = 'TYT';
                            _validationError = null;
                            _initSubjectControllers();
                          });
                        }
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ChoiceChip(
                      label: const Center(child: Text('AYT Sayısal (80 Soru)')),
                      selected: _examType == 'AYT',
                      onSelected: (_) {
                        if (_examType != 'AYT') {
                          setState(() {
                            _examType = 'AYT';
                            _validationError = null;
                            _initSubjectControllers();
                          });
                        }
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Ders Bazlı Doğru / Yanlış Satırları
              ...limits.entries.map((entry) {
                final subject = entry.key;
                final maxQ = entry.value;
                final net = _calcSubjectNet(subject);

                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(
                    children: [
                      Expanded(
                        flex: 3,
                        child: Text(
                          '$subject\n(Max $maxQ)',
                          style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 13),
                        ),
                      ),
                      Expanded(
                        flex: 2,
                        child: TextFormField(
                          controller: _correctControllers[subject],
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'D',
                            isDense: true,
                            border: OutlineInputBorder(),
                          ),
                          onChanged: (_) => setState(() {}),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        flex: 2,
                        child: TextFormField(
                          controller: _wrongControllers[subject],
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Y',
                            isDense: true,
                            border: OutlineInputBorder(),
                          ),
                          onChanged: (_) => setState(() {}),
                        ),
                      ),
                      const SizedBox(width: 8),
                      SizedBox(
                        width: 62,
                        child: Text(
                          '${net.toStringAsFixed(2)}\nNet',
                          textAlign: TextAlign.right,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                            color: Colors.indigo,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }),

              // Anlık Toplam Net Gösterimi
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.indigo.shade50,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Hesaplanan Toplam Net (4Y 1D):',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    Text(
                      _calcTotalNet().toStringAsFixed(2),
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.indigo,
                      ),
                    ),
                  ],
                ),
              ),

              if (_validationError != null) ...[
                const SizedBox(height: 10),
                Text(
                  _validationError!,
                  style: const TextStyle(color: Colors.red, fontWeight: FontWeight.w500),
                ),
              ],

              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _isSaving ? null : _handleSave,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: _isSaving
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(isEditing ? 'Güncelle' : 'Kaydet'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}