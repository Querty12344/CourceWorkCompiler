import 'dart:io';
import 'dart:convert';
import 'package:archive/archive.dart';
import 'models.dart';
import 'styles.dart';
import 'document_generator.dart';

/// Main compiler class that parses markup and generates Word documents
class MarkupCompiler {
  late CourseDocument document;
  int currentPageNumber = 1;
  
  /// Compiles markup text into a Word document
  Future<void> compile(List<String> lines, String outputPath) async {
    document = CourseDocument();
    
    // Parse the markup
    await _parseMarkup(lines);
    
    // Validate the document (only check for consistency, no required sections)
    document.validate();
    
    // Generate the Word document
    await _generateWordDocument(outputPath);
  }
  
  /// Parses the markup lines into document structure
  Future<void> _parseMarkup(List<String> lines) async {
    String currentSection = '';
    Map<String, String> currentData = {};
    List<String> currentContent = [];

    for (int i = 0; i < lines.length; i++) {
      String line = lines[i].trim();

      // Skip comments and empty lines
      if (line.startsWith('//') || line.isEmpty) continue;

      // Check for section tags
      if (line.startsWith('[') && line.endsWith(']')) {
        // Process previous section
        await _processPreviousSection(currentSection, currentData, currentContent);

        // Start new section
        currentSection = line.substring(1, line.length - 1);
        currentData.clear();
        currentContent.clear();

        continue;
      }
      
      // Parse content based on current section
      if (currentSection == 'TITLE_PAGE' || currentSection == 'TASK_SHEET') {
        // Parse key-value pairs
        if (line.contains(':')) {
          final parts = line.split(':');
          if (parts.length >= 2) {
            final key = parts[0].trim();
            final value = parts.sublist(1).join(':').trim();
            currentData[key] = value;
          }
        }
      } else {
        // Add to content
        currentContent.add(line);
      }
    }
    
    // Process the last section
    await _processPreviousSection(currentSection, currentData, currentContent);
  }
  
  /// Processes a completed section
  Future<void> _processPreviousSection(String section, Map<String, String> data, List<String> content) async {
    switch (section) {
      case 'TITLE_PAGE':
        document.titlePage = TitlePage.fromMap(data);
        break;
      case 'TASK_SHEET':
        document.taskSheet = TaskSheet.fromMap(data);
        break;
      case 'SYMBOLS':
        _parseSymbols(content);
        break;
      case 'INTRODUCTION':
        document.introduction = List.from(content);
        break;
      case 'CONCLUSION':
        document.conclusion = List.from(content);
        break;
      case 'REFERENCES':
        _parseReferences(content);
        break;
      default:
        if (section.startsWith('CHAPTER ')) {
          _parseChapter(section, content);
        } else if (section.startsWith('APPENDIX ')) {
          _parseAppendix(section, content);
        } else if (section.startsWith('LIST ')) {
          _parseList(section, content);
        } else if (section.startsWith('TABLE ')) {
          _parseTable(section, content);
        } else if (section.startsWith('FIGURE ')) {
          _parseFigure(section, content);
        } else if (section.startsWith('FORMULA ')) {
          _parseFormula(section, content);
        }
        break;
    }
  }
  
  /// Parses symbols section
  void _parseSymbols(List<String> content) {
    for (String line in content) {
      if (line.contains(':')) {
        final parts = line.split(':');
        if (parts.length >= 2) {
          final symbol = parts[0].trim();
          final description = parts[1].trim();
          document.symbols.add(Symbol(symbol: symbol, description: description));
        }
      }
    }
  }
  
  /// Parses references section
  void _parseReferences(List<String> content) {
    for (int i = 0; i < content.length; i++) {
      String line = content[i];
      if (line.isNotEmpty) {
        // Extract reference number if present
        final match = RegExp(r'^(\d+)\.\s*(.+)').firstMatch(line);
        if (match != null) {
          final number = int.parse(match.group(1)!);
          final text = match.group(2)!;
          document.references.add(Reference(number: number, text: text));
        } else {
          // Add as reference with sequential numbering
          document.references.add(Reference(number: i + 1, text: line));
        }
      }
    }
  }
  
  /// Parses a chapter section
  void _parseChapter(String section, List<String> content) {
    final chapterNumber = int.tryParse(section.split(' ')[1]) ?? 0;
    String chapterTitle = '';
    List<String> chapterContent = [];

    // Parse embedded special elements
    _parseEmbeddedElements(content);

    for (String line in content) {
      if (line.startsWith('# ')) {
        chapterTitle = line.substring(2).trim();
      } else {
        chapterContent.add(line);

        // Parse special elements
        _parseSpecialElements(line);
      }
    }

    document.chapters.add(Chapter(
      number: chapterNumber,
      title: chapterTitle,
      content: chapterContent,
    ));
  }

  /// Parses embedded special elements within content
  void _parseEmbeddedElements(List<String> content) {
    for (int i = 0; i < content.length; i++) {
      String line = content[i].trim();

      // Check for embedded special tags
      if (line.startsWith('[TABLE ')) {
        _parseEmbeddedTable(line, content, i);
      } else if (line.startsWith('[FIGURE ')) {
        _parseEmbeddedFigure(line, content, i);
      } else if (line.startsWith('[FORMULA ')) {
        _parseEmbeddedFormula(line, content, i);
      } else if (line.startsWith('[LIST ')) {
        _parseEmbeddedList(line, content, i);
      }
    }
  }

  /// Parses an embedded table
  void _parseEmbeddedTable(String tagLine, List<String> content, int startIndex) {
    // Extract table number from tag
    final numberMatch = RegExp(r'TABLE ([\d.]+)').firstMatch(tagLine);
    final tableNumber = numberMatch?.group(1) ?? '1.1';

    String? caption;
    List<String> headers = [];
    List<List<String>> rows = [];

    // Look for table content after the tag
    for (int i = startIndex + 1; i < content.length; i++) {
      String line = content[i].trim();
      if (line.isEmpty) continue;

      // Stop if we hit another tag or section
      if (line.startsWith('[') || line.startsWith('#')) break;

      // Check for caption (can be on same line as tag or separate)
      if (line.startsWith('Подпись:') || line.startsWith('Caption:')) {
        caption = line.substring(line.indexOf(':') + 1).trim();
        continue;
      }

      // Parse table rows - look for any line that could be a table row
      if (line.contains('|') || _isTableRow(line)) {
        final cells = _parseTableRow(line);
        if (cells.isNotEmpty) {
          if (headers.isEmpty && !line.contains('---')) {
            headers = cells;
          } else if (!line.contains('---')) {
            rows.add(cells);
          }
        }
      }
    }

    // If no pipe-separated format found, try to parse space-separated format
    if (headers.isEmpty && rows.isEmpty) {
      _parseSpaceSeparatedTable(content, startIndex, headers, rows);
    }

    document.tables.add(DocumentTable(
      number: tableNumber,
      caption: caption,
      headers: headers,
      rows: rows,
    ));
  }

  /// Checks if a line could be a table row
  bool _isTableRow(String line) {
    // Check if line has multiple words that could be table cells
    final words = line.trim().split(RegExp(r'\s+'));
    return words.length >= 2 && !line.startsWith('[') && !line.startsWith('#');
  }

  /// Parses a table row from various formats
  List<String> _parseTableRow(String line) {
    if (line.contains('|')) {
      // Pipe-separated format
      return line.split('|').map((cell) => cell.trim()).where((cell) => cell.isNotEmpty).toList();
    } else {
      // Space-separated format - split by multiple spaces
      return line.trim().split(RegExp(r'\s{2,}')).where((cell) => cell.isNotEmpty).toList();
    }
  }

  /// Parses space-separated table format
  void _parseSpaceSeparatedTable(List<String> content, int startIndex, List<String> headers, List<List<String>> rows) {
    bool foundTableContent = false;

    for (int i = startIndex + 1; i < content.length; i++) {
      String line = content[i].trim();
      if (line.isEmpty) continue;

      // Stop if we hit another tag or section
      if (line.startsWith('[') || line.startsWith('#')) break;

      // Skip caption lines
      if (line.startsWith('Подпись:') || line.startsWith('Caption:')) continue;

      // Try to parse as table row
      final cells = _parseTableRow(line);
      if (cells.length >= 2) {
        foundTableContent = true;
        if (headers.isEmpty) {
          headers.addAll(cells);
        } else {
          rows.add(cells);
        }
      } else if (foundTableContent) {
        // If we found table content before but this line doesn't look like a table row, stop
        break;
      }
    }
  }

  /// Parses an embedded figure
  void _parseEmbeddedFigure(String tagLine, List<String> content, int startIndex) {
    // Extract figure number from tag
    final numberMatch = RegExp(r'FIGURE ([\d.]+)').firstMatch(tagLine);
    final figureNumber = numberMatch?.group(1) ?? '1.1';

    String caption = '';
    String fileName = '';

    // Check if caption and file are on the same line as the tag
    if (tagLine.contains('Подпись:') || tagLine.contains('Caption:')) {
      final captionMatch = RegExp(r'(?:Подпись|Caption):\s*(.+?)(?:\s+(?:Файл|File):|$)').firstMatch(tagLine);
      if (captionMatch != null) {
        caption = captionMatch.group(1)?.trim() ?? '';
      }
    }

    if (tagLine.contains('Файл:') || tagLine.contains('File:')) {
      final fileMatch = RegExp(r'(?:Файл|File):\s*(.+)$').firstMatch(tagLine);
      if (fileMatch != null) {
        fileName = fileMatch.group(1)?.trim() ?? '';
      }
    }

    // Look for figure content after the tag if not found on same line
    for (int i = startIndex + 1; i < content.length; i++) {
      String line = content[i].trim();
      if (line.isEmpty) continue;

      // Stop if we hit another tag or section
      if (line.startsWith('[') || line.startsWith('#')) break;

      if (caption.isEmpty && (line.startsWith('Подпись:') || line.startsWith('Caption:'))) {
        caption = line.substring(line.indexOf(':') + 1).trim();
      } else if (fileName.isEmpty && (line.startsWith('Файл:') || line.startsWith('File:'))) {
        fileName = line.substring(line.indexOf(':') + 1).trim();
      }
    }

    document.figures.add(DocumentFigure(
      number: figureNumber,
      caption: caption,
      fileName: fileName,
    ));
  }

  /// Parses an embedded formula
  void _parseEmbeddedFormula(String tagLine, List<String> content, int startIndex) {
    // Extract formula number from tag
    final numberMatch = RegExp(r'FORMULA ([\d.]+)').firstMatch(tagLine);
    final formulaNumber = numberMatch?.group(1) ?? '1.1';

    String expression = '';
    Map<String, String> variables = {};
    bool inVariables = false;

    // Check if formula is on the same line as the tag
    final formulaOnSameLine = tagLine.substring(tagLine.indexOf(']') + 1).trim();
    if (formulaOnSameLine.isNotEmpty) {
      // Parse formula and variables from the same line
      final parts = formulaOnSameLine.split(RegExp(r'\s+где\s+|\s+where\s+'));
      if (parts.isNotEmpty) {
        expression = parts[0].trim();

        if (parts.length > 1) {
          // Parse variables from the same line
          final variablesPart = parts[1];
          final variableLines = variablesPart.split(RegExp(r'\s+(?=[a-zA-Z_][a-zA-Z0-9_]*:)'));

          for (final varLine in variableLines) {
            if (varLine.contains(':')) {
              final colonIndex = varLine.indexOf(':');
              final variable = varLine.substring(0, colonIndex).trim();
              final description = varLine.substring(colonIndex + 1).trim();
              if (variable.isNotEmpty && description.isNotEmpty) {
                variables[variable] = description;
              }
            }
          }
        }
      }
    }

    // Look for formula content after the tag if not found on same line
    if (expression.isEmpty) {
      for (int i = startIndex + 1; i < content.length; i++) {
        String line = content[i].trim();
        if (line.isEmpty) continue;

        // Stop if we hit another tag or section
        if (line.startsWith('[') || line.startsWith('#')) break;

        if (line == 'где' || line == 'where') {
          inVariables = true;
          continue;
        }

        if (inVariables) {
          if (line.contains(':')) {
            final parts = line.split(':');
            if (parts.length >= 2) {
              final variable = parts[0].trim();
              final description = parts.sublist(1).join(':').trim();
              variables[variable] = description;
            }
          }
        } else if (expression.isEmpty && line.isNotEmpty) {
          expression = line;
        }
      }
    }

    document.formulas.add(DocumentFormula(
      number: formulaNumber,
      expression: expression,
      variables: variables,
    ));
  }

  /// Parses an embedded list
  void _parseEmbeddedList(String tagLine, List<String> content, int startIndex) {
    // Extract list type from tag
    final typeMatch = RegExp(r'LIST type=(\w+)').firstMatch(tagLine);
    final listType = typeMatch?.group(1) ?? 'unordered';

    final items = <String>[];

    // Look for list content after the tag
    for (int i = startIndex + 1; i < content.length; i++) {
      String line = content[i].trim();
      if (line.isEmpty) continue;

      // Stop if we hit another tag or section
      if (line.startsWith('[') || line.startsWith('#')) break;

      // Parse list items
      if (line.startsWith('- ') || RegExp(r'^\d+\.\s').hasMatch(line)) {
        String item = line;
        if (item.startsWith('- ')) {
          item = item.substring(2);
        } else if (RegExp(r'^\d+\.\s').hasMatch(item)) {
          item = item.replaceFirst(RegExp(r'^\d+\.\s'), '');
        }
        items.add(item);
      }
    }

    document.lists.add(DocumentList(type: listType, items: items));
  }



  /// Parses an appendix section
  void _parseAppendix(String section, List<String> content) {
    final appendixNumber = int.tryParse(section.split(' ')[1]) ?? 0;
    String appendixTitle = '';
    List<String> appendixContent = [];
    
    for (String line in content) {
      if (line.startsWith('# ')) {
        appendixTitle = line.substring(2).trim();
      } else {
        appendixContent.add(line);
      }
    }
    
    document.appendices.add(Appendix(
      number: appendixNumber,
      title: appendixTitle,
      content: appendixContent,
    ));
  }
  
  /// Parses special elements like lists, tables, figures, formulas, citations
  void _parseSpecialElements(String line) {
    // Parse citations
    final citationMatches = RegExp(r'\[CITE (\d+)\]').allMatches(line);
    for (final match in citationMatches) {
      final number = int.parse(match.group(1)!);
      document.citations.add(Citation(number: number, text: line));
    }
  }

  /// Parses a list section
  void _parseList(String section, List<String> content) {
    if (content.isEmpty) return;

    // Extract list type from section tag
    final typeMatch = RegExp(r'LIST type=(\w+)').firstMatch(section);
    final listType = typeMatch?.group(1) ?? 'unordered';

    final items = <String>[];
    for (String line in content) {
      if (line.trim().isNotEmpty) {
        // Remove list markers if present
        String item = line.trim();
        if (item.startsWith('- ')) {
          item = item.substring(2);
        } else if (RegExp(r'^\d+\.\s').hasMatch(item)) {
          item = item.replaceFirst(RegExp(r'^\d+\.\s'), '');
        }
        items.add(item);
      }
    }

    document.lists.add(DocumentList(type: listType, items: items));
  }

  /// Parses a table section
  void _parseTable(String section, List<String> content) {
    if (content.isEmpty) return;

    // Extract table number from section tag
    final numberMatch = RegExp(r'TABLE ([\d.]+)').firstMatch(section);
    final tableNumber = numberMatch?.group(1) ?? '1.1';

    String? caption;
    List<String> headers = [];
    List<List<String>> rows = [];

    for (String line in content) {
      if (line.trim().isEmpty) continue;

      if (line.startsWith('Caption:')) {
        caption = line.substring(8).trim();
      } else if (line.contains('|')) {
        // Parse table row
        final cells = line.split('|').map((cell) => cell.trim()).where((cell) => cell.isNotEmpty).toList();
        if (cells.isNotEmpty) {
          if (headers.isEmpty) {
            headers = cells;
          } else if (!line.contains('---')) { // Skip separator lines
            rows.add(cells);
          }
        }
      }
    }

    document.tables.add(DocumentTable(
      number: tableNumber,
      caption: caption,
      headers: headers,
      rows: rows,
    ));
  }

  /// Parses a figure section
  void _parseFigure(String section, List<String> content) {
    if (content.isEmpty) return;

    // Extract figure number from section tag
    final numberMatch = RegExp(r'FIGURE ([\d.]+)').firstMatch(section);
    final figureNumber = numberMatch?.group(1) ?? '1.1';

    String caption = '';
    String fileName = '';

    for (String line in content) {
      if (line.startsWith('Caption:')) {
        caption = line.substring(8).trim();
      } else if (line.startsWith('File:')) {
        fileName = line.substring(5).trim();
      }
    }

    document.figures.add(DocumentFigure(
      number: figureNumber,
      caption: caption,
      fileName: fileName,
    ));
  }

  /// Parses a formula section
  void _parseFormula(String section, List<String> content) {
    if (content.isEmpty) return;

    // Extract formula number from section tag
    final numberMatch = RegExp(r'FORMULA ([\d.]+)').firstMatch(section);
    final formulaNumber = numberMatch?.group(1) ?? '1.1';

    String expression = '';
    Map<String, String> variables = {};
    bool inVariables = false;

    for (String line in content) {
      if (line.trim() == 'where') {
        inVariables = true;
        continue;
      }

      if (inVariables) {
        if (line.contains(':')) {
          final parts = line.split(':');
          if (parts.length >= 2) {
            final variable = parts[0].trim();
            final description = parts.sublist(1).join(':').trim();
            variables[variable] = description;
          }
        }
      } else if (line.trim().isNotEmpty) {
        expression = line.trim();
      }
    }

    document.formulas.add(DocumentFormula(
      number: formulaNumber,
      expression: expression,
      variables: variables,
    ));
  }
  
  /// Generates the Word document
  Future<void> _generateWordDocument(String outputPath) async {
    final archive = Archive();
    
    // Add required Word document files
    _addContentTypes(archive);
    _addRels(archive);
    _addApp(archive);
    _addCore(archive);
    _addStyles(archive);
    _addSettings(archive);
    _addDocument(archive);
    _addHeader(archive);
    _addDocumentRels(archive);
    
    // Create the ZIP file
    final zipData = ZipEncoder().encode(archive);
    final file = File(outputPath);
    await file.writeAsBytes(zipData!);
  }
  
  /// Adds [Content_Types].xml
  void _addContentTypes(Archive archive) {
    final xml = '''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">
  <Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>
  <Default Extension="xml" ContentType="application/xml"/>
  <Override PartName="/word/document.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.document.main+xml"/>
  <Override PartName="/word/styles.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.styles+xml"/>
  <Override PartName="/word/settings.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.settings+xml"/>
  <Override PartName="/word/header1.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.header+xml"/>
  <Override PartName="/docProps/core.xml" ContentType="application/vnd.openxmlformats-package.core-properties+xml"/>
  <Override PartName="/docProps/app.xml" ContentType="application/vnd.openxmlformats-officedocument.extended-properties+xml"/>
</Types>''';
    
    final bytes = utf8.encode(xml);
    archive.addFile(ArchiveFile('[Content_Types].xml', bytes.length, bytes));
  }
  
  /// Adds _rels/.rels
  void _addRels(Archive archive) {
    final xml = '''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">
  <Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="word/document.xml"/>
  <Relationship Id="rId2" Type="http://schemas.openxmlformats.org/package/2006/relationships/metadata/core-properties" Target="docProps/core.xml"/>
  <Relationship Id="rId3" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/extended-properties" Target="docProps/app.xml"/>
</Relationships>''';

    final bytes = utf8.encode(xml);
    archive.addFile(ArchiveFile('_rels/.rels', bytes.length, bytes));
  }

  /// Adds docProps/app.xml
  void _addApp(Archive archive) {
    final xml = '''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Properties xmlns="http://schemas.openxmlformats.org/officeDocument/2006/extended-properties" xmlns:vt="http://schemas.openxmlformats.org/officeDocument/2006/docPropsVTypes">
  <Application>Course Paper Compiler</Application>
  <DocSecurity>0</DocSecurity>
  <ScaleCrop>false</ScaleCrop>
  <SharedDoc>false</SharedDoc>
  <HyperlinksChanged>false</HyperlinksChanged>
  <AppVersion>1.0.0</AppVersion>
</Properties>''';

    final bytes = utf8.encode(xml);
    archive.addFile(ArchiveFile('docProps/app.xml', bytes.length, bytes));
  }

  /// Adds docProps/core.xml
  void _addCore(Archive archive) {
    final now = DateTime.now().toIso8601String();
    final title = _cleanXmlString(document.titlePage?.title ?? 'Course Paper');
    final creator = _cleanXmlString(document.titlePage?.student ?? 'Unknown');

    final xml = '''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<cp:coreProperties xmlns:cp="http://schemas.openxmlformats.org/package/2006/metadata/core-properties" xmlns:dc="http://purl.org/dc/elements/1.1/" xmlns:dcterms="http://purl.org/dc/terms/" xmlns:dcmitype="http://purl.org/dc/dcmitype/" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance">
  <dc:title>$title</dc:title>
  <dc:creator>$creator</dc:creator>
  <dcterms:created xsi:type="dcterms:W3CDTF">$now</dcterms:created>
  <dcterms:modified xsi:type="dcterms:W3CDTF">$now</dcterms:modified>
</cp:coreProperties>''';

    final bytes = utf8.encode(xml);
    archive.addFile(ArchiveFile('docProps/core.xml', bytes.length, bytes));
  }

  /// Cleans and escapes XML strings
  String _cleanXmlString(String text) {
    // Remove invalid XML characters and escape special characters
    final buffer = StringBuffer();

    for (int i = 0; i < text.length; i++) {
      final char = text.codeUnitAt(i);

      // Valid XML 1.0 characters
      if (char == 0x09 ||  // Tab
          char == 0x0A ||  // Line feed
          char == 0x0D ||  // Carriage return
          (char >= 0x20 && char <= 0xD7FF) ||
          (char >= 0xE000 && char <= 0xFFFD)) {

        // Escape XML special characters
        switch (char) {
          case 0x26: // &
            buffer.write('&amp;');
            break;
          case 0x3C: // <
            buffer.write('&lt;');
            break;
          case 0x3E: // >
            buffer.write('&gt;');
            break;
          case 0x22: // "
            buffer.write('&quot;');
            break;
          case 0x27: // '
            buffer.write('&apos;');
            break;
          default:
            buffer.writeCharCode(char);
        }
      } else {
        // Replace invalid control characters with space
        if (char < 0x20 && char != 0x09 && char != 0x0A && char != 0x0D) {
          buffer.write(' ');
        }
        // Skip other invalid characters
      }
    }

    return buffer.toString();
  }

  /// Adds word/styles.xml
  void _addStyles(Archive archive) {
    final xml = '''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
${DocumentStyles.getDocumentStyles()}''';

    final bytes = utf8.encode(xml);
    archive.addFile(ArchiveFile('word/styles.xml', bytes.length, bytes));
  }

  /// Adds word/settings.xml
  void _addSettings(Archive archive) {
    final xml = '''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
${DocumentStyles.getDocumentSettings()}''';

    final bytes = utf8.encode(xml);
    archive.addFile(ArchiveFile('word/settings.xml', bytes.length, bytes));
  }

  /// Adds word/header1.xml
  void _addHeader(Archive archive) {
    final xml = '''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
${DocumentStyles.getHeaderXml()}''';

    final bytes = utf8.encode(xml);
    archive.addFile(ArchiveFile('word/header1.xml', bytes.length, bytes));
  }

  /// Adds word/_rels/document.xml.rels
  void _addDocumentRels(Archive archive) {
    final xml = '''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">
  <Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/styles" Target="styles.xml"/>
  <Relationship Id="rId2" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/settings" Target="settings.xml"/>
  <Relationship Id="rId3" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/header" Target="header1.xml"/>
</Relationships>''';

    final bytes = utf8.encode(xml);
    archive.addFile(ArchiveFile('word/_rels/document.xml.rels', bytes.length, bytes));
  }

  /// Adds word/document.xml - the main document content
  void _addDocument(Archive archive) {
    final buffer = StringBuffer();

    buffer.write('''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<w:document xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main" xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships">
  <w:body>''');

    // Add title page
    if (document.titlePage != null) {
      DocumentGenerator.addTitlePage(buffer, document.titlePage!);
      DocumentGenerator.addPageBreak(buffer);
    }

    // Add task sheet
    if (document.taskSheet != null) {
      DocumentGenerator.addTaskSheet(buffer, document.taskSheet!);
      DocumentGenerator.addPageBreak(buffer);
    }

    // Add table of contents
    DocumentGenerator.addTableOfContents(buffer);
    DocumentGenerator.addPageBreak(buffer);

    // Add symbols if present
    if (document.symbols.isNotEmpty) {
      DocumentGenerator.addSymbols(buffer, document.symbols);
      DocumentGenerator.addPageBreak(buffer);
    }

    // Add introduction
    if (document.introduction.isNotEmpty) {
      DocumentGenerator.addSection(buffer, 'ВВЕДЕНИЕ', document.introduction, 'Heading1');
      DocumentGenerator.addPageBreak(buffer);
    }

    // Add chapters with embedded elements in correct order
    for (final chapter in document.chapters) {
      DocumentGenerator.addChapterWithEmbeddedElements(
        buffer,
        chapter,
        document.lists,
        document.tables,
        document.figures,
        document.formulas
      );

      DocumentGenerator.addPageBreak(buffer);
    }

    // Add conclusion
    if (document.conclusion.isNotEmpty) {
      DocumentGenerator.addSection(buffer, 'ЗАКЛЮЧЕНИЕ', document.conclusion, 'Heading1');
      DocumentGenerator.addPageBreak(buffer);
    }

    // Add references
    if (document.references.isNotEmpty) {
      DocumentGenerator.addReferences(buffer, document.references);
      DocumentGenerator.addPageBreak(buffer);
    }

    // Add appendices
    for (final appendix in document.appendices) {
      DocumentGenerator.addAppendix(buffer, appendix);
      DocumentGenerator.addPageBreak(buffer);
    }

    // Add section properties with header reference
    buffer.write('''
    <w:sectPr>
      <w:headerReference w:type="default" r:id="rId3"/>
      <w:pgSz w:w="${DocumentStyles.pageWidth}" w:h="${DocumentStyles.pageHeight}"/>
      <w:pgMar w:top="${DocumentStyles.marginTop}" w:right="${DocumentStyles.marginRight}"
               w:bottom="${DocumentStyles.marginBottom}" w:left="${DocumentStyles.marginLeft}"/>
      <w:pgNumType w:start="1"/>
    </w:sectPr>
  </w:body>
</w:document>''');

    final xml = buffer.toString();
    final bytes = utf8.encode(xml);
    archive.addFile(ArchiveFile('word/document.xml', bytes.length, bytes));
  }
}
