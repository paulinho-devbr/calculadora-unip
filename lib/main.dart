import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(const MyApp());
}

enum FilterType { todas, aprovadas, exame, pendentes }

class Subject {
  String name;
  double? np1;
  double? np2;
  double? pim;

  Subject({required this.name, this.np1, this.np2, this.pim});

  double? get average {
    if (np1 == null || np2 == null || pim == null) return null;
    return ((np1! * 4) + (np2! * 4) + (pim! * 2)) / 10;
  }

  double get estimatedAverage {
    return (((np1 ?? 0) * 4) + ((np2 ?? 0) * 4) + ((pim ?? 0) * 2)) / 10;
  }

  bool get approved => average != null && average! >= 7;

  bool get pending => average == null;

  bool get exam => average != null && average! < 7;

  double? get examNeeded {
    if (average == null) return null;
    return (10 - average!).clamp(0, 10);
  }

  double? get neededNp2 {
    if (np1 == null || np2 != null) return null;
    return ((70 - (np1! * 4) - ((pim ?? 0) * 2)) / 4);
  }

  double? get neededPim {
    if (np1 == null || np2 == null || pim != null) return null;
    return ((70 - (np1! * 4) - (np2! * 4)) / 2);
  }

  double get progress {
    final value = average ?? estimatedAverage;
    return (value / 7).clamp(0, 1);
  }

  Color get color {
    if (approved) return Colors.greenAccent;
    if (exam) return Colors.orangeAccent;
    if ((neededNp2 ?? 0) > 10 || (neededPim ?? 0) > 10) return Colors.redAccent;
    return Colors.blueAccent;
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        'np1': np1,
        'np2': np2,
        'pim': pim,
      };

  factory Subject.fromJson(Map<String, dynamic> json) {
    return Subject(
      name: json['name'],
      np1: json['np1']?.toDouble(),
      np2: json['np2']?.toDouble(),
      pim: json['pim']?.toDouble(),
    );
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Calculadora UNIP',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0F1117),
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blueAccent,
          brightness: Brightness.dark,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF0F1117),
          centerTitle: true,
          elevation: 0,
        ),
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final List<Subject> subjects = [];
  FilterType filter = FilterType.todas;

  @override
  void initState() {
    super.initState();
    loadSubjects();
  }

  double? parseGrade(String text) {
    if (text.trim().isEmpty) return null;
    final value = double.tryParse(text.replaceAll(',', '.'));
    if (value == null || value < 0 || value > 10) return null;
    return value;
  }

  Future<void> saveSubjects() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      'subjects_unip',
      jsonEncode(subjects.map((s) => s.toJson()).toList()),
    );
  }

  Future<void> loadSubjects() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString('subjects_unip');
    if (saved == null) return;

    final List list = jsonDecode(saved);
    setState(() {
      subjects.clear();
      subjects.addAll(list.map((item) => Subject.fromJson(item)));
    });
  }

  List<Subject> get filteredSubjects {
    switch (filter) {
      case FilterType.aprovadas:
        return subjects.where((s) => s.approved).toList();
      case FilterType.exame:
        return subjects.where((s) => s.exam).toList();
      case FilterType.pendentes:
        return subjects.where((s) => s.pending).toList();
      case FilterType.todas:
        return subjects;
    }
  }

  void openSubjectDialog({Subject? subject, int? index}) {
    final nameController = TextEditingController(text: subject?.name ?? '');
    final np1Controller = TextEditingController(text: subject?.np1?.toString() ?? '');
    final np2Controller = TextEditingController(text: subject?.np2?.toString() ?? '');
    final pimController = TextEditingController(text: subject?.pim?.toString() ?? '');

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF1A1D26),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text(subject == null ? 'Adicionar matéria' : 'Editar matéria'),
        content: SingleChildScrollView(
          child: Column(
            children: [
              inputField(nameController, 'Nome da matéria', Icons.menu_book),
              inputField(np1Controller, 'NP1', Icons.looks_one, number: true),
              inputField(np2Controller, 'NP2', Icons.looks_two, number: true),
              inputField(pimController, 'PIM / APS', Icons.assignment, number: true),
              const SizedBox(height: 8),
              const Text(
                'Notas aceitas: 0 até 10',
                style: TextStyle(color: Colors.white54),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () async {
              final name = nameController.text.trim();
              if (name.isEmpty) return;

              final newSubject = Subject(
                name: name,
                np1: parseGrade(np1Controller.text),
                np2: parseGrade(np2Controller.text),
                pim: parseGrade(pimController.text),
              );

              setState(() {
                if (index == null) {
                  subjects.add(newSubject);
                } else {
                  subjects[index] = newSubject;
                }
              });

              await saveSubjects();
              if (mounted) Navigator.pop(context);
            },
            child: const Text('Salvar'),
          ),
        ],
      ),
    );
  }

  Widget inputField(
    TextEditingController controller,
    String label,
    IconData icon, {
    bool number = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: controller,
        keyboardType: number
            ? const TextInputType.numberWithOptions(decimal: true)
            : TextInputType.text,
        decoration: InputDecoration(
          prefixIcon: Icon(icon),
          labelText: label,
          filled: true,
          fillColor: const Color(0xFF0F1117),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
        ),
      ),
    );
  }

  Future<void> deleteSubject(int index) async {
    setState(() => subjects.removeAt(index));
    await saveSubjects();
  }

  void openSimulator(Subject subject) {
    final np1Controller = TextEditingController(text: subject.np1?.toString() ?? '');
    final np2Controller = TextEditingController(text: subject.np2?.toString() ?? '');
    final pimController = TextEditingController(text: subject.pim?.toString() ?? '');

    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (context, setModalState) {
          double? np1 = parseGrade(np1Controller.text);
          double? np2 = parseGrade(np2Controller.text);
          double? pim = parseGrade(pimController.text);

          double? simulatedAverage;
          if (np1 != null && np2 != null && pim != null) {
            simulatedAverage = ((np1 * 4) + (np2 * 4) + (pim * 2)) / 10;
          }

          return AlertDialog(
            backgroundColor: const Color(0xFF1A1D26),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
            title: const Text('Simular nota'),
            content: SingleChildScrollView(
              child: Column(
                children: [
                  inputField(np1Controller, 'NP1 simulada', Icons.looks_one, number: true),
                  inputField(np2Controller, 'NP2 simulada', Icons.looks_two, number: true),
                  inputField(pimController, 'PIM simulado', Icons.assignment, number: true),
                  ElevatedButton(
                    onPressed: () => setModalState(() {}),
                    child: const Text('Calcular simulação'),
                  ),
                  const SizedBox(height: 16),
                  if (simulatedAverage != null)
                    resultContainer(
                      simulatedAverage >= 7 ? 'Aprovado na simulação' : 'Exame na simulação',
                      simulatedAverage >= 7
                          ? 'Média simulada: ${simulatedAverage.toStringAsFixed(2)}'
                          : 'Média simulada: ${simulatedAverage.toStringAsFixed(2)}. Precisaria tirar ${(10 - simulatedAverage).clamp(0, 10).toStringAsFixed(2)} no exame.',
                      simulatedAverage >= 7 ? Colors.greenAccent : Colors.orangeAccent,
                    )
                  else
                    resultContainer(
                      'Simulação incompleta',
                      'Preencha NP1, NP2 e PIM para calcular.',
                      Colors.blueAccent,
                    ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Fechar'),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget buildSummary() {
    final total = subjects.length;
    final approved = subjects.where((s) => s.approved).length;
    final exam = subjects.where((s) => s.exam).length;
    final pending = subjects.where((s) => s.pending).length;

    final progress = total == 0
        ? 0.0
        : subjects.map((s) => s.progress).reduce((a, b) => a + b) / total;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1D26),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Resumo do semestre',
              style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          LinearProgressIndicator(
            value: progress,
            minHeight: 12,
            borderRadius: BorderRadius.circular(20),
            color: Colors.blueAccent,
            backgroundColor: Colors.white12,
          ),
          const SizedBox(height: 10),
          Text('${(progress * 100).toStringAsFixed(0)}% do caminho'),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              chip('Total: $total', Colors.blueAccent),
              chip('Aprovadas: $approved', Colors.greenAccent),
              chip('Exame: $exam', Colors.orangeAccent),
              chip('Pendentes: $pending', Colors.white54),
            ],
          ),
        ],
      ),
    );
  }

  Widget chip(String text, Color color) {
    return Chip(
      label: Text(text),
      backgroundColor: color.withOpacity(0.15),
      side: BorderSide(color: color.withOpacity(0.4)),
    );
  }

  Widget filterBar() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          filterButton('Todas', FilterType.todas),
          filterButton('Aprovadas', FilterType.aprovadas),
          filterButton('Exame', FilterType.exame),
          filterButton('Pendentes', FilterType.pendentes),
        ],
      ),
    );
  }

  Widget filterButton(String label, FilterType type) {
    final selected = filter == type;

    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => setState(() => filter = type),
      ),
    );
  }

  Widget buildCard(Subject subject, int originalIndex) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1D26),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: subject.color.withOpacity(0.35)),
        boxShadow: [
          BoxShadow(
            color: subject.color.withOpacity(0.08),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                backgroundColor: subject.color.withOpacity(0.15),
                child: Icon(Icons.school, color: subject.color),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  subject.name,
                  style: const TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
                ),
              ),
              PopupMenuButton<String>(
                icon: const Icon(Icons.more_vert),
                onSelected: (value) {
                  if (value == 'edit') openSubjectDialog(subject: subject, index: originalIndex);
                  if (value == 'simulate') openSimulator(subject);
                  if (value == 'delete') deleteSubject(originalIndex);
                },
                itemBuilder: (_) => const [
                  PopupMenuItem(value: 'edit', child: Text('Editar')),
                  PopupMenuItem(value: 'simulate', child: Text('Simular')),
                  PopupMenuItem(value: 'delete', child: Text('Excluir')),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text('NP1: ${subject.np1?.toStringAsFixed(2) ?? "Não lançada"}'),
          Text('NP2: ${subject.np2?.toStringAsFixed(2) ?? "Não lançada"}'),
          Text('PIM/APS: ${subject.pim?.toStringAsFixed(2) ?? "Não lançado"}'),
          const SizedBox(height: 16),
          LinearProgressIndicator(
            value: subject.progress,
            minHeight: 10,
            borderRadius: BorderRadius.circular(20),
            color: subject.color,
            backgroundColor: Colors.white12,
          ),
          const SizedBox(height: 8),
          Text('Progresso: ${(subject.progress * 100).toStringAsFixed(0)}%'),
          const SizedBox(height: 16),
          resultBox(subject),
        ],
      ),
    );
  }

  Widget resultBox(Subject subject) {
    String title;
    String message;

    if (subject.average == null) {
      if (subject.neededPim != null) {
        title = 'PIM precisa ser lançado';
        if (subject.neededPim! <= 0) {
          message = 'Com NP1 e NP2, você já está bem. Lance o PIM para confirmar.';
        } else if (subject.neededPim! <= 10) {
          message = 'Para passar direto, precisa tirar ${subject.neededPim!.toStringAsFixed(2)} no PIM.';
        } else {
          message = 'Mesmo com PIM 10, vai precisar de exame.';
        }
      } else if (subject.neededNp2 != null) {
        title = subject.neededNp2! > 10 ? 'Não dá para passar direto' : 'Ainda dá para passar direto';
        message = subject.neededNp2! > 10
            ? 'Mesmo tirando 10 na NP2, provavelmente vai precisar de exame.'
            : 'Precisa tirar ${subject.neededNp2!.clamp(0, 10).toStringAsFixed(2)} na NP2.';
      } else {
        title = 'Em andamento';
        message = 'Lance a NP1 para calcular quanto precisa na NP2.';
      }
    } else if (subject.approved) {
      title = 'Aprovado direto';
      message = 'Média final: ${subject.average!.toStringAsFixed(2)}.';
    } else {
      title = 'Vai para exame';
      message =
          'Média final: ${subject.average!.toStringAsFixed(2)}. Precisa tirar ${subject.examNeeded!.toStringAsFixed(2)} no exame.';
    }

    return resultContainer(title, message, subject.color);
  }

  Widget resultContainer(String title, String message, Color color) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF0F1117),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: color.withOpacity(0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 6),
          Text(message, style: const TextStyle(color: Colors.white70)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final shown = filteredSubjects;

    return Scaffold(
      appBar: AppBar(title: const Text('Calculadora UNIP')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => openSubjectDialog(),
        icon: const Icon(Icons.add),
        label: const Text('Matéria'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: subjects.isEmpty
            ? const Center(
                child: Text('Nenhuma matéria adicionada',
                    style: TextStyle(color: Colors.white70)),
              )
            : Column(
                children: [
                  buildSummary(),
                  const SizedBox(height: 12),
                  filterBar(),
                  const SizedBox(height: 12),
                  Expanded(
                    child: ListView.builder(
                      itemCount: shown.length,
                      itemBuilder: (_, index) {
                        final subject = shown[index];
                        final originalIndex = subjects.indexOf(subject);
                        return buildCard(subject, originalIndex);
                      },
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}