import 'models.dart';

/// Helper class for generating Word document XML content
class DocumentGenerator {
  
  /// Adds a page break
  static void addPageBreak(StringBuffer buffer) {
    buffer.write('''
    <w:p>
      <w:r>
        <w:br w:type="page"/>
      </w:r>
    </w:p>''');
  }
  
  /// Adds a title page
  static void addTitlePage(StringBuffer buffer, TitlePage titlePage) {
    buffer.write('''
    <w:p w:rsidR="00000000" w:rsidRDefault="00000000">
      <w:pPr>
        <w:pStyle w:val="TitlePageCenter"/>
      </w:pPr>
      <w:r>
        <w:t>${_escapeXml(titlePage.university)}</w:t>
      </w:r>
    </w:p>
    <w:p w:rsidR="00000000" w:rsidRDefault="00000000">
      <w:pPr>
        <w:pStyle w:val="TitlePageCenter"/>
      </w:pPr>
      <w:r>
        <w:t>${_escapeXml(titlePage.department)}</w:t>
      </w:r>
    </w:p>
    <w:p w:rsidR="00000000" w:rsidRDefault="00000000">
      <w:pPr>
        <w:pStyle w:val="TitlePageCenter"/>
        <w:spacing w:before="1440"/>
      </w:pPr>
      <w:r>
        <w:t>КУРСОВАЯ РАБОТА</w:t>
      </w:r>
    </w:p>
    <w:p w:rsidR="00000000" w:rsidRDefault="00000000">
      <w:pPr>
        <w:pStyle w:val="TitlePageCenter"/>
      </w:pPr>
      <w:r>
        <w:t>по дисциплине "${_escapeXml(titlePage.course)}"</w:t>
      </w:r>
    </w:p>
    <w:p w:rsidR="00000000" w:rsidRDefault="00000000">
      <w:pPr>
        <w:pStyle w:val="TitlePageCenter"/>
        <w:spacing w:before="720"/>
      </w:pPr>
      <w:r>
        <w:rPr>
          <w:b/>
        </w:rPr>
        <w:t>${_escapeXml(titlePage.title)}</w:t>
      </w:r>
    </w:p>''');
    
    // Add student and supervisor info
    buffer.write('''
    <w:p w:rsidR="00000000" w:rsidRDefault="00000000">
      <w:pPr>
        <w:pStyle w:val="TitlePageRight"/>
        <w:spacing w:before="1440"/>
      </w:pPr>
      <w:r>
        <w:t>Выполнил студент группы ${_escapeXml(titlePage.group)}</w:t>
      </w:r>
    </w:p>
    <w:p w:rsidR="00000000" w:rsidRDefault="00000000">
      <w:pPr>
        <w:pStyle w:val="TitlePageRight"/>
      </w:pPr>
      <w:r>
        <w:t>${_escapeXml(titlePage.student)}</w:t>
      </w:r>
    </w:p>
    <w:p w:rsidR="00000000" w:rsidRDefault="00000000">
      <w:pPr>
        <w:pStyle w:val="TitlePageRight"/>
        <w:spacing w:before="360"/>
      </w:pPr>
      <w:r>
        <w:t>Руководитель</w:t>
      </w:r>
    </w:p>
    <w:p w:rsidR="00000000" w:rsidRDefault="00000000">
      <w:pPr>
        <w:pStyle w:val="TitlePageRight"/>
      </w:pPr>
      <w:r>
        <w:t>${_escapeXml(titlePage.supervisor)}</w:t>
      </w:r>
    </w:p>''');
    
    if (titlePage.consultant != null && titlePage.consultant!.isNotEmpty) {
      buffer.write('''
    <w:p w:rsidR="00000000" w:rsidRDefault="00000000">
      <w:pPr>
        <w:pStyle w:val="TitlePageRight"/>
        <w:spacing w:before="360"/>
      </w:pPr>
      <w:r>
        <w:t>Консультант</w:t>
      </w:r>
    </w:p>
    <w:p w:rsidR="00000000" w:rsidRDefault="00000000">
      <w:pPr>
        <w:pStyle w:val="TitlePageRight"/>
      </w:pPr>
      <w:r>
        <w:t>${_escapeXml(titlePage.consultant!)}</w:t>
      </w:r>
    </w:p>''');
    }
    
    // Add city and year
    buffer.write('''
    <w:p w:rsidR="00000000" w:rsidRDefault="00000000">
      <w:pPr>
        <w:pStyle w:val="TitlePageCenter"/>
        <w:spacing w:before="1440"/>
      </w:pPr>
      <w:r>
        <w:t>${_escapeXml(titlePage.city)} ${_escapeXml(titlePage.year)}</w:t>
      </w:r>
    </w:p>''');
  }
  
  /// Adds a task sheet
  static void addTaskSheet(StringBuffer buffer, TaskSheet taskSheet) {
    buffer.write('''
    <w:p w:rsidR="00000000" w:rsidRDefault="00000000">
      <w:pPr>
        <w:pStyle w:val="Heading1"/>
      </w:pPr>
      <w:r>
        <w:t>ЗАДАНИЕ</w:t>
      </w:r>
    </w:p>
    <w:p w:rsidR="00000000" w:rsidRDefault="00000000">
      <w:pPr>
        <w:pStyle w:val="Normal"/>
      </w:pPr>
      <w:r>
        <w:t>${_escapeXml(taskSheet.description)}</w:t>
      </w:r>
    </w:p>
    <w:p w:rsidR="00000000" w:rsidRDefault="00000000">
      <w:pPr>
        <w:pStyle w:val="Normal"/>
        <w:spacing w:before="360"/>
      </w:pPr>
      <w:r>
        <w:t>Графический материал: ${_escapeXml(taskSheet.graphicalMaterial)}</w:t>
      </w:r>
    </w:p>''');
  }
  
  /// Adds table of contents
  static void addTableOfContents(StringBuffer buffer) {
    buffer.write('''
    <w:p w:rsidR="00000000" w:rsidRDefault="00000000">
      <w:pPr>
        <w:pStyle w:val="Heading1"/>
      </w:pPr>
      <w:r>
        <w:t>СОДЕРЖАНИЕ</w:t>
      </w:r>
    </w:p>
    <w:p w:rsidR="00000000" w:rsidRDefault="00000000">
      <w:pPr>
        <w:pStyle w:val="Normal"/>
      </w:pPr>
      <w:r>
        <w:t>ВВЕДЕНИЕ</w:t>
        <w:tab/>
        <w:t>3</w:t>
      </w:r>
    </w:p>''');
    
    // Add chapters (placeholder page numbers)
    for (int i = 1; i <= 3; i++) {
      buffer.write('''
    <w:p w:rsidR="00000000" w:rsidRDefault="00000000">
      <w:pPr>
        <w:pStyle w:val="Normal"/>
      </w:pPr>
      <w:r>
        <w:t>ГЛАВА $i</w:t>
        <w:tab/>
        <w:t>${4 + (i - 1) * 3}</w:t>
      </w:r>
    </w:p>''');
    }
    
    buffer.write('''
    <w:p w:rsidR="00000000" w:rsidRDefault="00000000">
      <w:pPr>
        <w:pStyle w:val="Normal"/>
      </w:pPr>
      <w:r>
        <w:t>ЗАКЛЮЧЕНИЕ</w:t>
        <w:tab/>
        <w:t>12</w:t>
      </w:r>
    </w:p>
    <w:p w:rsidR="00000000" w:rsidRDefault="00000000">
      <w:pPr>
        <w:pStyle w:val="Normal"/>
      </w:pPr>
      <w:r>
        <w:t>СПИСОК ИСПОЛЬЗОВАННЫХ ИСТОЧНИКОВ</w:t>
        <w:tab/>
        <w:t>13</w:t>
      </w:r>
    </w:p>''');
  }
  
  /// Adds symbols section
  static void addSymbols(StringBuffer buffer, List<Symbol> symbols) {
    buffer.write('''
    <w:p w:rsidR="00000000" w:rsidRDefault="00000000">
      <w:pPr>
        <w:pStyle w:val="Heading1"/>
      </w:pPr>
      <w:r>
        <w:t>ПЕРЕЧЕНЬ УСЛОВНЫХ ОБОЗНАЧЕНИЙ</w:t>
      </w:r>
    </w:p>''');
    
    for (final symbol in symbols) {
      buffer.write('''
    <w:p w:rsidR="00000000" w:rsidRDefault="00000000">
      <w:pPr>
        <w:pStyle w:val="Normal"/>
      </w:pPr>
      <w:r>
        <w:t>${_escapeXml(symbol.symbol)} – ${_escapeXml(symbol.description)}</w:t>
      </w:r>
    </w:p>''');
    }
  }
  
  /// Adds a generic section
  static void addSection(StringBuffer buffer, String title, List<String> content, String style) {
    buffer.write('''
    <w:p w:rsidR="00000000" w:rsidRDefault="00000000">
      <w:pPr>
        <w:pStyle w:val="$style"/>
      </w:pPr>
      <w:r>
        <w:t>${_escapeXml(title)}</w:t>
      </w:r>
    </w:p>''');
    
    for (final paragraph in content) {
      if (paragraph.trim().isNotEmpty) {
        buffer.write('''
    <w:p w:rsidR="00000000" w:rsidRDefault="00000000">
      <w:pPr>
        <w:pStyle w:val="Normal"/>
      </w:pPr>
      <w:r>
        <w:t>${_escapeXml(paragraph)}</w:t>
      </w:r>
    </w:p>''');
      }
    }
  }
  
  /// Adds a chapter with embedded elements in correct order
  static void addChapterWithEmbeddedElements(StringBuffer buffer, Chapter chapter,
      List<DocumentList> lists, List<DocumentTable> tables,
      List<DocumentFigure> figures, List<DocumentFormula> formulas) {

    buffer.write('''
    <w:p w:rsidR="00000000" w:rsidRDefault="00000000">
      <w:pPr>
        <w:pStyle w:val="Heading2"/>
      </w:pPr>
      <w:r>
        <w:t>ГЛАВА ${chapter.number}. ${_escapeXml(chapter.title.toUpperCase())}</w:t>
      </w:r>
    </w:p>''');

    for (int i = 0; i < chapter.content.length; i++) {
      final paragraph = chapter.content[i].trim();

      if (paragraph.isEmpty) continue;

      // Check for special tags and insert corresponding elements
      if (paragraph.startsWith('[LIST ')) {
        _insertListAtPosition(buffer, paragraph, lists);
      } else if (paragraph.startsWith('[TABLE ')) {
        _insertTableAtPosition(buffer, paragraph, tables);
      } else if (paragraph.startsWith('[FIGURE ')) {
        _insertFigureAtPosition(buffer, paragraph, figures);
      } else if (paragraph.startsWith('[FORMULA ')) {
        _insertFormulaAtPosition(buffer, paragraph, formulas);
      } else if (paragraph.startsWith('## ')) {
        // Section heading
        final sectionTitle = paragraph.substring(3).trim();
        buffer.write('''
    <w:p w:rsidR="00000000" w:rsidRDefault="00000000">
      <w:pPr>
        <w:pStyle w:val="Heading3"/>
      </w:pPr>
      <w:r>
        <w:t>${chapter.number}.1. ${_escapeXml(sectionTitle)}</w:t>
      </w:r>
    </w:p>''');
      } else if (paragraph.startsWith('### ')) {
        // Subsection heading
        final subsectionTitle = paragraph.substring(4).trim();
        buffer.write('''
    <w:p w:rsidR="00000000" w:rsidRDefault="00000000">
      <w:pPr>
        <w:pStyle w:val="Heading4"/>
      </w:pPr>
      <w:r>
        <w:t>${chapter.number}.1.1. ${_escapeXml(subsectionTitle)}</w:t>
      </w:r>
    </w:p>''');
      } else {
        // Regular paragraph
        buffer.write('''
    <w:p w:rsidR="00000000" w:rsidRDefault="00000000">
      <w:pPr>
        <w:pStyle w:val="Normal"/>
      </w:pPr>
      <w:r>
        <w:t>${_escapeXml(paragraph)}</w:t>
      </w:r>
    </w:p>''');
      }
    }
  }

  /// Inserts a list at the current position
  static void _insertListAtPosition(StringBuffer buffer, String tagLine, List<DocumentList> lists) {
    // Find the corresponding list
    for (final list in lists) {
      addList(buffer, list);
      break; // Add only the first matching list for now
    }
  }

  /// Inserts a table at the current position
  static void _insertTableAtPosition(StringBuffer buffer, String tagLine, List<DocumentTable> tables) {
    final numberMatch = RegExp(r'TABLE ([\d.]+)').firstMatch(tagLine);
    final tableNumber = numberMatch?.group(1);

    for (final table in tables) {
      if (table.number == tableNumber) {
        addTable(buffer, table);
        break;
      }
    }
  }

  /// Inserts a figure at the current position
  static void _insertFigureAtPosition(StringBuffer buffer, String tagLine, List<DocumentFigure> figures) {
    final numberMatch = RegExp(r'FIGURE ([\d.]+)').firstMatch(tagLine);
    final figureNumber = numberMatch?.group(1);

    for (final figure in figures) {
      if (figure.number == figureNumber) {
        addFigure(buffer, figure);
        break;
      }
    }
  }

  /// Inserts a formula at the current position
  static void _insertFormulaAtPosition(StringBuffer buffer, String tagLine, List<DocumentFormula> formulas) {
    final numberMatch = RegExp(r'FORMULA ([\d.]+)').firstMatch(tagLine);
    final formulaNumber = numberMatch?.group(1);

    for (final formula in formulas) {
      if (formula.number == formulaNumber) {
        addFormula(buffer, formula);
        break;
      }
    }
  }

  /// Adds references section
  static void addReferences(StringBuffer buffer, List<Reference> references) {
    buffer.write('''
    <w:p w:rsidR="00000000" w:rsidRDefault="00000000">
      <w:pPr>
        <w:pStyle w:val="Heading1"/>
      </w:pPr>
      <w:r>
        <w:t>СПИСОК ИСПОЛЬЗОВАННЫХ ИСТОЧНИКОВ</w:t>
      </w:r>
    </w:p>''');

    for (final reference in references) {
      buffer.write('''
    <w:p w:rsidR="00000000" w:rsidRDefault="00000000">
      <w:pPr>
        <w:pStyle w:val="Normal"/>
      </w:pPr>
      <w:r>
        <w:t>${reference.number}. ${_escapeXml(reference.text)}</w:t>
      </w:r>
    </w:p>''');
    }
  }

  /// Adds an appendix
  static void addAppendix(StringBuffer buffer, Appendix appendix) {
    buffer.write('''
    <w:p w:rsidR="00000000" w:rsidRDefault="00000000">
      <w:pPr>
        <w:pStyle w:val="Heading1"/>
      </w:pPr>
      <w:r>
        <w:t>ПРИЛОЖЕНИЕ ${appendix.number}</w:t>
      </w:r>
    </w:p>
    <w:p w:rsidR="00000000" w:rsidRDefault="00000000">
      <w:pPr>
        <w:pStyle w:val="Heading2"/>
      </w:pPr>
      <w:r>
        <w:t>${_escapeXml(appendix.title)}</w:t>
      </w:r>
    </w:p>''');

    for (final paragraph in appendix.content) {
      if (paragraph.trim().isNotEmpty) {
        buffer.write('''
    <w:p w:rsidR="00000000" w:rsidRDefault="00000000">
      <w:pPr>
        <w:pStyle w:val="Normal"/>
      </w:pPr>
      <w:r>
        <w:t>${_escapeXml(paragraph)}</w:t>
      </w:r>
    </w:p>''');
      }
    }
  }

  /// Adds a list
  static void addList(StringBuffer buffer, DocumentList list) {
    for (final item in list.items) {
      String marker = '';
      switch (list.type) {
        case 'ordered':
          marker = '${list.items.indexOf(item) + 1}. ';
          break;
        case 'unordered':
        default:
          marker = '• ';
          break;
      }

      buffer.write('''
    <w:p w:rsidR="00000000" w:rsidRDefault="00000000">
      <w:pPr>
        <w:pStyle w:val="ListParagraph"/>
      </w:pPr>
      <w:r>
        <w:t>$marker${_escapeXml(item)}</w:t>
      </w:r>
    </w:p>''');
    }
  }

  /// Adds a table
  static void addTable(StringBuffer buffer, DocumentTable table) {
    if (table.caption != null && table.caption!.isNotEmpty) {
      buffer.write('''
    <w:p w:rsidR="00000000" w:rsidRDefault="00000000">
      <w:pPr>
        <w:pStyle w:val="Caption"/>
      </w:pPr>
      <w:r>
        <w:t>Таблица ${table.number} – ${_escapeXml(table.caption!)}</w:t>
      </w:r>
    </w:p>''');
    }

    buffer.write('''
    <w:tbl>
      <w:tblPr>
        <w:tblStyle w:val="TableGrid"/>
        <w:tblW w:w="0" w:type="auto"/>
      </w:tblPr>''');

    // Add header row
    if (table.headers.isNotEmpty) {
      buffer.write('<w:tr>');
      for (final header in table.headers) {
        buffer.write('''
        <w:tc>
          <w:tcPr>
            <w:shd w:val="clear" w:color="auto" w:fill="D9D9D9"/>
          </w:tcPr>
          <w:p>
            <w:pPr>
              <w:jc w:val="center"/>
            </w:pPr>
            <w:r>
              <w:rPr>
                <w:b/>
              </w:rPr>
              <w:t>${_escapeXml(header)}</w:t>
            </w:r>
          </w:p>
        </w:tc>''');
      }
      buffer.write('</w:tr>');
    }

    // Add data rows
    for (final row in table.rows) {
      buffer.write('<w:tr>');
      for (final cell in row) {
        buffer.write('''
        <w:tc>
          <w:p>
            <w:r>
              <w:t>${_escapeXml(cell)}</w:t>
            </w:r>
          </w:p>
        </w:tc>''');
      }
      buffer.write('</w:tr>');
    }

    buffer.write('</w:tbl>');
  }

  /// Adds a figure placeholder
  static void addFigure(StringBuffer buffer, DocumentFigure figure) {
    buffer.write('''
    <w:p w:rsidR="00000000" w:rsidRDefault="00000000">
      <w:pPr>
        <w:pStyle w:val="Caption"/>
      </w:pPr>
      <w:r>
        <w:t>Рисунок ${figure.number} – ${_escapeXml(figure.caption)}</w:t>
      </w:r>
    </w:p>
    <w:p w:rsidR="00000000" w:rsidRDefault="00000000">
      <w:pPr>
        <w:jc w:val="center"/>
      </w:pPr>
      <w:r>
        <w:t>[Изображение: ${_escapeXml(figure.fileName)}]</w:t>
      </w:r>
    </w:p>''');
  }

  /// Adds a formula
  static void addFormula(StringBuffer buffer, DocumentFormula formula) {
    buffer.write('''
    <w:p w:rsidR="00000000" w:rsidRDefault="00000000">
      <w:pPr>
        <w:pStyle w:val="Formula"/>
      </w:pPr>
      <w:r>
        <w:t>${_escapeXml(formula.expression)}</w:t>
      </w:r>
      <w:r>
        <w:rPr>
          <w:tab/>
        </w:rPr>
        <w:t>(${formula.number})</w:t>
      </w:r>
    </w:p>''');

    // Add variable explanations
    if (formula.variables.isNotEmpty) {
      buffer.write('''
    <w:p w:rsidR="00000000" w:rsidRDefault="00000000">
      <w:pPr>
        <w:pStyle w:val="Normal"/>
      </w:pPr>
      <w:r>
        <w:t>где</w:t>
      </w:r>
    </w:p>''');

      for (final entry in formula.variables.entries) {
        buffer.write('''
    <w:p w:rsidR="00000000" w:rsidRDefault="00000000">
      <w:pPr>
        <w:pStyle w:val="Normal"/>
      </w:pPr>
      <w:r>
        <w:t>${_escapeXml(entry.key)} – ${_escapeXml(entry.value)}</w:t>
      </w:r>
    </w:p>''');
      }
    }
  }

  /// Escapes XML special characters and removes invalid XML characters
  static String _escapeXml(String text) {
    // First, remove or replace invalid XML characters
    String cleaned = _cleanXmlText(text);

    // Then escape XML special characters
    return cleaned
        .replaceAll('&', '&amp;')
        .replaceAll('<', '&lt;')
        .replaceAll('>', '&gt;')
        .replaceAll('"', '&quot;')
        .replaceAll("'", '&apos;');
  }

  /// Removes invalid XML characters according to XML 1.0 specification
  static String _cleanXmlText(String text) {
    final buffer = StringBuffer();

    for (int i = 0; i < text.length; i++) {
      final char = text.codeUnitAt(i);

      // Valid XML 1.0 characters:
      // #x9 | #xA | #xD | [#x20-#xD7FF] | [#xE000-#xFFFD] | [#x10000-#x10FFFF]
      if (char == 0x09 ||  // Tab
          char == 0x0A ||  // Line feed
          char == 0x0D ||  // Carriage return
          (char >= 0x20 && char <= 0xD7FF) ||
          (char >= 0xE000 && char <= 0xFFFD)) {
        buffer.writeCharCode(char);
      } else {
        // Replace invalid characters with space or remove them
        if (char < 0x20 && char != 0x09 && char != 0x0A && char != 0x0D) {
          buffer.write(' '); // Replace control characters with space
        }
        // Skip other invalid characters
      }
    }

    return buffer.toString();
  }
}
