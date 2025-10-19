import 'package:flutter_test/flutter_test.dart';
import 'package:couce_compiler/compiler.dart';
import 'dart:io';

void main() {
  group('MarkupCompiler Tests', () {
    test('should parse simple markup and create document structure', () async {
      final compiler = MarkupCompiler();
      
      final sampleMarkup = [
        '[DOCUMENT]',
        '',
        '[TITLE_PAGE]',
        'University: Test University',
        'Department: Test Department',
        'Course: Test Course',
        'Title: Test Title',
        'Student: Test Student',
        'Group: 12345',
        'Supervisor: Test Supervisor',
        'City: Test City',
        'Year: 2025',
        '',
        '[INTRODUCTION]',
        'This is a test introduction.',
        'It has multiple paragraphs.',
        '',
        '[CHAPTER 1]',
        '# Test Chapter',
        'This is chapter content.',
        '',
        '[CONCLUSION]',
        'This is the conclusion.',
        '',
        '[REFERENCES]',
        '1. Test Reference 1',
        '2. Test Reference 2',
      ];
      
      // Create a temporary output file
      final tempDir = Directory.systemTemp;
      final outputPath = '${tempDir.path}/test_output.docx';
      
      // Test compilation
      await compiler.compile(sampleMarkup, outputPath);
      
      // Check if file was created
      final outputFile = File(outputPath);
      expect(outputFile.existsSync(), isTrue);
      
      // Check file size (should be greater than 0)
      expect(outputFile.lengthSync(), greaterThan(0));
      
      // Clean up
      if (outputFile.existsSync()) {
        outputFile.deleteSync();
      }
    });
    
    test('should compile partial documents (only chapters)', () async {
      final compiler = MarkupCompiler();

      final partialMarkup = [
        '[DOCUMENT]',
        // Only chapters, no title page or other sections
        '[CHAPTER 1]',
        '# Test Chapter',
        'Some content for the chapter.',
        '',
        '[CHAPTER 2]',
        '# Another Chapter',
        'More content here.',
      ];

      final tempDir = Directory.systemTemp;
      final outputPath = '${tempDir.path}/test_partial.docx';

      // Should not throw an exception and create a valid file
      await compiler.compile(partialMarkup, outputPath);

      final outputFile = File(outputPath);
      expect(outputFile.existsSync(), isTrue);
      expect(outputFile.lengthSync(), greaterThan(0));

      // Clean up
      if (outputFile.existsSync()) {
        outputFile.deleteSync();
      }
    });

    test('should handle special characters and invalid XML characters', () async {
      final compiler = MarkupCompiler();

      final markupWithSpecialChars = [
        '[DOCUMENT]',
        '',
        '[TITLE_PAGE]',
        'University: Test & University <with> "special" \'chars\'',
        'Department: Test Department',
        'Course: Test Course',
        'Title: Test Title with control chars\x11\x17',
        'Student: Test Student',
        'Group: 12345',
        'Supervisor: Test Supervisor',
        'City: Test City',
        'Year: 2025',
        '',
        '[INTRODUCTION]',
        'This text contains special XML characters: < > & " \'',
        'And some control characters that should be cleaned.',
        '',
        '[CONCLUSION]',
        'This is the conclusion with émojis and unicode: 🎉 ñ ü',
        '',
        '[REFERENCES]',
        '1. Test Reference with & symbols',
      ];

      final tempDir = Directory.systemTemp;
      final outputPath = '${tempDir.path}/test_special_chars.docx';

      // Should not throw an exception and create a valid file
      await compiler.compile(markupWithSpecialChars, outputPath);

      final outputFile = File(outputPath);
      expect(outputFile.existsSync(), isTrue);
      expect(outputFile.lengthSync(), greaterThan(0));

      // Clean up
      if (outputFile.existsSync()) {
        outputFile.deleteSync();
      }
    });

    test('should handle all special markup tags', () async {
      final compiler = MarkupCompiler();

      final markupWithAllTags = [
        '[DOCUMENT]',
        '',
        '[CHAPTER 1]',
        '# Тестовая глава',
        'Текст главы с ссылкой [CITE 1].',
        '',
        '[LIST type=unordered]',
        '- Первый элемент списка',
        '- Второй элемент списка',
        '- Третий элемент списка',
        '',
        '[TABLE 1.1]',
        'Caption: Тестовая таблица',
        '| Колонка 1 | Колонка 2 | Колонка 3 |',
        '|-----------|-----------|-----------|',
        '| Данные 1  | Данные 2  | Данные 3  |',
        '| Данные 4  | Данные 5  | Данные 6  |',
        '',
        '[FIGURE 1.1]',
        'Caption: Тестовый рисунок',
        'File: test_image.png',
        '',
        '[FORMULA 1.1]',
        'E = m * c^2',
        'where',
        'E: энергия, Дж',
        'm: масса, кг',
        'c: скорость света, м/с',
        '',
        '[REFERENCES]',
        '1. Тестовая ссылка на источник',
      ];

      final tempDir = Directory.systemTemp;
      final outputPath = '${tempDir.path}/test_all_tags.docx';

      // Should not throw an exception and create a valid file
      await compiler.compile(markupWithAllTags, outputPath);

      final outputFile = File(outputPath);
      expect(outputFile.existsSync(), isTrue);
      expect(outputFile.lengthSync(), greaterThan(0));

      // Clean up
      if (outputFile.existsSync()) {
        outputFile.deleteSync();
      }
    });
  });
}
