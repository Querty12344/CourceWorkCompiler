import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'compiler.dart';

void main() {
  runApp(const CoursePaperCompilerApp());
}

class CoursePaperCompilerApp extends StatelessWidget {
  const CoursePaperCompilerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Course Paper Compiler',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: const CompilerScreen(),
    );
  }
}

class CompilerScreen extends StatefulWidget {
  const CompilerScreen({super.key});

  @override
  State<CompilerScreen> createState() => _CompilerScreenState();
}

class _CompilerScreenState extends State<CompilerScreen> {
  String outputFileName = 'course_paper.docx';
  String status = 'Ready to compile';
  bool isCompiling = false;
  final TextEditingController _outputController = TextEditingController();
  final TextEditingController _markupController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _outputController.text = outputFileName;
    _loadSampleMarkup();
  }

  @override
  void dispose() {
    _outputController.dispose();
    _markupController.dispose();
    super.dispose();
  }

  /// Loads sample markup into the text field
  void _loadSampleMarkup() {
    _markupController.text = '''[CHAPTER 1]
# Свойства полупроводников

Полупроводники занимают особое место среди материалов благодаря их уникальным электрическим свойствам, которые делают их основой современной электроники [CITE 1].

## Энергетический спектр полупроводников

Энергетический спектр полупроводников является основой для понимания их электрических свойств. Ширина запрещенной зоны варьируется в зависимости от типа полупроводника:

[LIST type=unordered]
- Кремний (Si): E_g = 1.12 эВ
- Германий (Ge): E_g = 0.67 эВ
- Арсенид галлия (GaAs): E_g = 1.43 эВ
- Карбид кремния (SiC): E_g = 3.26 эВ

Эти различия определяют области применения материалов. Основные характеристики приведены в таблице:

[TABLE 1.1]
| Материал       | Ширина запрещенной зоны (эВ) | Подвижность (см²/В·с) |
|----------------|-----------------------------|----------------------|
| Кремний        | 1.12                        | 1350                 |
| Германий       | 0.67                        | 3900                 |
| Арсенид галлия | 1.43                        | 8500                 |

[FIGURE 1.1]
Подпись: Энергетическая диаграмма полупроводника
Файл: energy_diagram.png

Концентрация носителей заряда описывается уравнением:

[FORMULA 1.1]
n_i = sqrt(N_c * N_v) * exp(-E_g / (2 * k * T))
где
n_i: собственная концентрация носителей, см⁻³
N_c: эффективная плотность состояний в зоне проводимости, см⁻³
N_v: эффективная плотность состояний в валентной зоне, см⁻³
E_g: ширина запрещенной зоны, эВ
k: постоянная Больцмана, эВ/К
T: температура, К

Эта формула показывает экспоненциальную зависимость концентрации от температуры [CITE 2].

[REFERENCES]
1. Зи С. Физика полупроводниковых приборов. М.: Мир, 1984. 456 с.
2. Ашкрофт Н., Мермин Н. Физика твердого тела. М.: Мир, 1979. 399 с.''';
  }

  /// Clears the markup text field
  void _clearMarkup() {
    setState(() {
      _markupController.clear();
      status = 'Markup cleared';
    });
  }

  /// Loads sample markup
  void _loadSample() {
    _loadSampleMarkup();
    setState(() {
      status = 'Sample markup loaded';
    });
  }

  /// Compiles the markup text to Word document
  Future<void> _compile() async {
    if (_markupController.text.trim().isEmpty) {
      setState(() {
        status = 'Error: No markup text entered';
      });
      return;
    }

    if (_outputController.text.trim().isEmpty) {
      setState(() {
        status = 'Error: Output filename cannot be empty';
      });
      return;
    }

    setState(() {
      isCompiling = true;
      status = 'Compiling...';
    });

    try {
      // Split markup text into lines
      final lines = _markupController.text.split('\n');

      // Get output path
      final outputPath = await _getOutputPath();

      // Compile the document
      final compiler = MarkupCompiler();
      await compiler.compile(lines, outputPath);

      setState(() {
        status = 'Compilation successful!\nOutput saved to: $outputPath';
        isCompiling = false;
      });
    } catch (e) {
      setState(() {
        status = 'Compilation failed: $e';
        isCompiling = false;
      });
    }
  }

  /// Gets the full output file path
  Future<String> _getOutputPath() async {
    try {
      // Try to get the Documents directory
      final directory = await getApplicationDocumentsDirectory();
      return '${directory.path}/${_outputController.text}';
    } catch (e) {
      // Fallback to temporary directory
      final directory = await getTemporaryDirectory();
      return '${directory.path}/${_outputController.text}';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Course Paper Compiler'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    Icon(
                      Icons.description,
                      size: 48,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'BSUIR Course Paper Compiler',
                      style: Theme.of(context).textTheme.headlineSmall,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Enter markup text and generate properly formatted Word documents',
                      style: Theme.of(context).textTheme.bodyMedium,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Markup input
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Markup Text',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        Row(
                          children: [
                            TextButton.icon(
                              onPressed: isCompiling ? null : _loadSample,
                              icon: const Icon(Icons.refresh, size: 16),
                              label: const Text('Sample'),
                            ),
                            const SizedBox(width: 8),
                            TextButton.icon(
                              onPressed: isCompiling ? null : _clearMarkup,
                              icon: const Icon(Icons.clear, size: 16),
                              label: const Text('Clear'),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Container(
                      height: 300,
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey.shade300),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: TextField(
                        controller: _markupController,
                        enabled: !isCompiling,
                        maxLines: null,
                        expands: true,
                        textAlignVertical: TextAlignVertical.top,
                        style: const TextStyle(
                          fontFamily: 'monospace',
                          fontSize: 12,
                        ),
                        decoration: const InputDecoration(
                          hintText: 'Enter your course paper markup here...\n\nExample:\n[DOCUMENT]\n\n[TITLE_PAGE]\nUniversity: BSUIR\n...',
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.all(12),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Output file name
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Output File',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _outputController,
                      enabled: !isCompiling,
                      decoration: const InputDecoration(
                        labelText: 'Output filename',
                        hintText: 'course_paper.docx',
                        border: OutlineInputBorder(),
                        suffixText: '.docx',
                      ),
                      onChanged: (value) {
                        outputFileName = value.isEmpty ? 'course_paper.docx' :
                                       value.endsWith('.docx') ? value : '$value.docx';
                      },
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Compile button
            SizedBox(
              height: 56,
              child: ElevatedButton.icon(
                onPressed: (isCompiling || _markupController.text.trim().isEmpty) ? null : _compile,
                icon: isCompiling
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.build),
                label: Text(isCompiling ? 'Compiling...' : 'Compile Document'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.primary,
                  foregroundColor: Theme.of(context).colorScheme.onPrimary,
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Status area
            Expanded(
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Status',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      Expanded(
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade50,
                            border: Border.all(color: Colors.grey.shade300),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: SingleChildScrollView(
                            child: Text(
                              status,
                              style: TextStyle(
                                fontFamily: 'monospace',
                                color: status.startsWith('Error')
                                    ? Colors.red
                                    : status.contains('successful')
                                        ? Colors.green
                                        : Colors.black,
                              ),
                            ),
                          ),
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
    );
  }
}
