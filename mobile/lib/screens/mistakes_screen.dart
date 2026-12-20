import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../services/curriculum_service.dart';
import '../services/mistake_service.dart';

class MistakesScreen extends StatefulWidget {
  const MistakesScreen({super.key});

  @override
  State<MistakesScreen> createState() => _MistakesScreenState();
}

class _MistakesScreenState extends State<MistakesScreen> {
  final MistakeService _mistakeService = MistakeService();
  final CurriculumService _curriculumService = CurriculumService();

  static const List<String> _rootCauses = [
    'Bilgi Eksikliği',
    'Dikkat Hatası',
    'İşlem Hatası',
    'Süre Yetişmedi',
    'Yanlış Okuma',
  ];

  List<dynamic> _mistakes = [];
  List<dynamic> _curriculumTopics = [];
  bool _isLoading = true;
  String? _selectedCause;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    final results = await Future.wait([
      _mistakeService.getMistakes(rootCause: _selectedCause),
      _curriculumService.getTopics(),
    ]);
    if (!mounted) return;
    setState(() {
      _mistakes = results[0];
      _curriculumTopics = results[1];
      _isLoading = false;
    });
  }

  Future<void> _deleteMistake(int id) async {
    final ok = await _mistakeService.deleteMistake(id);
    if (ok) {
      _loadData();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Hata kaydı silindi.')),
      );
    }
  }

  void _showImageDialog(String fullUrl) {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        child: InteractiveViewer(
          child: Image.network(
            fullUrl,
            fit: BoxFit.contain,
            errorBuilder: (_, __, ___) => const Padding(
              padding: EdgeInsets.all(24),
              child: Text('Fotoğraf yüklenemedi.'),
            ),
          ),
        ),
      ),
    );
  }

  void _showAddModal() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _MistakeFormModal(
        rootCauses: _rootCauses,
        curriculumTopics: _curriculumTopics,
        onSubmit: ({
          required String subject,
          required String topic,
          required String rootCause,
          String? note,
          String? imagePath,
        }) async {
          final ok = await _mistakeService.addMistake(
            subject: subject,
            topic: topic,
            rootCause: rootCause,
            note: note,
            imagePath: imagePath,
          );
          if (ok) _loadData();
          return ok;
        },
      ),
    );
  }

  Color _causeColor(String cause) {
    switch (cause) {
      case 'Bilgi Eksikliği':
        return Colors.red;
      case 'Dikkat Hatası':
        return Colors.orange;
      case 'İşlem Hatası':
        return Colors.purple;
      case 'Süre Yetişmedi':
        return Colors.blue;
      default:
        return Colors.teal;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Kara Kutu (Hata Defteri)')),
      body: Column(
        children: [
          // Hata Kök Nedeni Filtre Çipleri
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
            child: Row(
              children: [
                ChoiceChip(
                  label: const Text('Tümü'),
                  selected: _selectedCause == null,
                  onSelected: (_) {
                    setState(() => _selectedCause = null);
                    _loadData();
                  },
                ),
                ..._rootCauses.map((cause) => Padding(
                      padding: const EdgeInsets.only(left: 8),
                      child: ChoiceChip(
                        label: Text(cause),
                        selected: _selectedCause == cause,
                        onSelected: (_) {
                          setState(() => _selectedCause = cause);
                          _loadData();
                        },
                      ),
                    )),
              ],
            ),
          ),

          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _mistakes.isEmpty
                    ? const Center(
                        child: Text('Kayıtlı yanlış soru yok. + ile ekleyebilirsin!'),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(12),
                        itemCount: _mistakes.length,
                        itemBuilder: (context, index) {
                          final item = _mistakes[index];
                          final imagePath = item['image_url'] as String?;
                          final fullUrl = imagePath != null
                              ? '${_mistakeService.baseUrl}$imagePath'
                              : null;
                          final cause = item['root_cause'] ?? '';
                          final badgeColor = _causeColor(cause);

                          return Card(
                            margin: const EdgeInsets.only(bottom: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(12),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          '${item['subject']} • ${item['topic']}',
                                          style: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                      IconButton(
                                        icon: const Icon(Icons.delete_outline, color: Colors.red),
                                        onPressed: () => _deleteMistake(item['id']),
                                      ),
                                    ],
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: badgeColor.withOpacity(0.12),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      cause,
                                      style: TextStyle(
                                        color: badgeColor,
                                        fontWeight: FontWeight.w600,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ),
                                  if (item['note'] != null &&
                                      item['note'].toString().isNotEmpty) ...[
                                    const SizedBox(height: 8),
                                    Text(
                                      item['note'],
                                      style: TextStyle(color: Colors.grey.shade800),
                                    ),
                                  ],
                                  if (fullUrl != null) ...[
                                    const SizedBox(height: 10),
                                    GestureDetector(
                                      onTap: () => _showImageDialog(fullUrl),
                                      child: ClipRRect(
                                        borderRadius: BorderRadius.circular(8),
                                        child: Image.network(
                                          fullUrl,
                                          height: 170,
                                          width: double.infinity,
                                          fit: BoxFit.cover,
                                          errorBuilder: (_, __, ___) => const SizedBox(
                                            height: 60,
                                            child: Center(
                                              child: Text('Görsel yüklenemedi'),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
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
        onPressed: _showAddModal,
        child: const Icon(Icons.add_a_photo),
      ),
    );
  }
}

class _MistakeFormModal extends StatefulWidget {
  final List<String> rootCauses;
  final List<dynamic> curriculumTopics;
  final Future<bool> Function({
    required String subject,
    required String topic,
    required String rootCause,
    String? note,
    String? imagePath,
  }) onSubmit;

  const _MistakeFormModal({
    required this.rootCauses,
    required this.curriculumTopics,
    required this.onSubmit,
  });

  @override
  State<_MistakeFormModal> createState() => _MistakeFormModalState();
}

class _MistakeFormModalState extends State<_MistakeFormModal> {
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

  final _formKey = GlobalKey<FormState>();
  final ImagePicker _picker = ImagePicker();

  String _selectedSubject = 'Matematik';
  late String _selectedCause;
  final TextEditingController _topicController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();
  File? _pickedImage;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _selectedCause = widget.rootCauses.first;
  }

  Future<void> _pickImage(ImageSource source) async {
    final XFile? file = await _picker.pickImage(
      source: source,
      imageQuality: 80,
      maxWidth: 1280,
    );
    if (file != null) {
      setState(() => _pickedImage = File(file.path));
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);

    final ok = await widget.onSubmit(
      subject: _selectedSubject,
      topic: _topicController.text.trim(),
      rootCause: _selectedCause,
      note: _noteController.text.trim(),
      imagePath: _pickedImage?.path,
    );

    if (!mounted) return;
    setState(() => _isSaving = false);

    if (ok) {
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Kayıt sırasında hata oluştu.')),
      );
    }
  }

  @override
  void dispose() {
    _topicController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final matchingTopics = widget.curriculumTopics
        .where((t) => t['subject_name'] == _selectedSubject)
        .toList();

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
              const Text(
                'Kara Kutuya Soru Ekle',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 14),
              DropdownButtonFormField<String>(
                value: _selectedSubject,
                decoration: const InputDecoration(
                  labelText: 'Ders',
                  border: OutlineInputBorder(),
                ),
                items: _subjects
                    .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                    .toList(),
                onChanged: (val) {
                  if (val != null) setState(() => _selectedSubject = val);
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _topicController,
                decoration: const InputDecoration(
                  labelText: 'Konu / Kazanım (Örn: Türev, Paragraf)',
                  border: OutlineInputBorder(),
                ),
                validator: (val) => (val == null || val.trim().length < 2)
                    ? 'Konu adı girin'
                    : null,
              ),
              if (matchingTopics.isNotEmpty) ...[
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: matchingTopics.map((t) {
                    return ActionChip(
                      label: Text(
                        '${t['exam_type']} • ${t['topic_name']}',
                        style: const TextStyle(fontSize: 12),
                      ),
                      onPressed: () {
                        _topicController.text = t['topic_name'];
                      },
                    );
                  }).toList(),
                ),
              ],
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: _selectedCause,
                decoration: const InputDecoration(
                  labelText: 'Hata Kök Nedeni',
                  border: OutlineInputBorder(),
                ),
                items: widget.rootCauses
                    .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                    .toList(),
                onChanged: (val) {
                  if (val != null) setState(() => _selectedCause = val);
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _noteController,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Çözüm Notu (Opsiyonel)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _pickImage(ImageSource.gallery),
                      icon: const Icon(Icons.photo_library),
                      label: const Text('Galeri'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _pickImage(ImageSource.camera),
                      icon: const Icon(Icons.camera_alt),
                      label: const Text('Kamera'),
                    ),
                  ),
                ],
              ),
              if (_pickedImage != null) ...[
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.file(
                    _pickedImage!,
                    height: 140,
                    fit: BoxFit.cover,
                  ),
                ),
              ],
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _isSaving ? null : _save,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: _isSaving
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Kaydet'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}