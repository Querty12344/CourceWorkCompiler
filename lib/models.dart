// Data models for course paper markup elements
// These classes represent the structure of a course paper document
library;

/// Represents the title page information
class TitlePage {
  final String university;
  final String department;
  final String course;
  final String title;
  final String student;
  final String group;
  final String supervisor;
  final String? consultant;
  final String city;
  final String year;

  TitlePage({
    required this.university,
    required this.department,
    required this.course,
    required this.title,
    required this.student,
    required this.group,
    required this.supervisor,
    this.consultant,
    required this.city,
    required this.year,
  });

  factory TitlePage.fromMap(Map<String, String> data) {
    return TitlePage(
      university: data['University'] ?? data['Университет'] ?? '',
      department: data['Department'] ?? data['Кафедра'] ?? '',
      course: data['Course'] ?? data['Курс'] ?? '',
      title: data['Title'] ?? data['Название'] ?? '',
      student: data['Student'] ?? data['Студент'] ?? '',
      group: data['Group'] ?? data['Группа'] ?? '',
      supervisor: data['Supervisor'] ?? data['Руководитель'] ?? '',
      consultant: data['Consultant'] ?? data['Консультант'],
      city: data['City'] ?? data['Город'] ?? '',
      year: data['Year'] ?? data['Год'] ?? '',
    );
  }
}

/// Represents the task sheet information
class TaskSheet {
  final String description;
  final String graphicalMaterial;

  TaskSheet({
    required this.description,
    required this.graphicalMaterial,
  });

  factory TaskSheet.fromMap(Map<String, String> data) {
    return TaskSheet(
      description: data['Description'] ?? data['Описание'] ?? '',
      graphicalMaterial: data['GraphicalMaterial'] ?? data['ГрафическийМатериал'] ?? '',
    );
  }
}

/// Represents a table of contents entry
class TableOfContentsEntry {
  final String title;
  final int pageNumber;
  final int level; // 0 = main section, 1 = chapter, 2 = section, etc.

  TableOfContentsEntry({
    required this.title,
    required this.pageNumber,
    required this.level,
  });
}

/// Represents a symbol/abbreviation definition
class Symbol {
  final String symbol;
  final String description;
  final String? unit;

  Symbol({
    required this.symbol,
    required this.description,
    this.unit,
  });
}

/// Represents a chapter with its content
class Chapter {
  final int number;
  final String title;
  final List<Section> sections;
  final List<String> content;

  Chapter({
    required this.number,
    required this.title,
    this.sections = const [],
    this.content = const [],
  });
}

/// Represents a section within a chapter
class Section {
  final String number; // e.g., "1.1", "1.2"
  final String title;
  final List<Subsection> subsections;
  final List<String> content;

  Section({
    required this.number,
    required this.title,
    this.subsections = const [],
    this.content = const [],
  });
}

/// Represents a subsection within a section
class Subsection {
  final String number; // e.g., "1.1.1", "1.1.2"
  final String title;
  final List<String> content;

  Subsection({
    required this.number,
    required this.title,
    this.content = const [],
  });
}

/// Represents a list in the document
class DocumentList {
  final String type; // 'unordered', 'ordered', 'nested'
  final List<String> items;

  DocumentList({
    required this.type,
    required this.items,
  });
}

/// Represents a table in the document
class DocumentTable {
  final String number; // e.g., "1.1"
  final String? caption;
  final List<List<String>> rows;
  final List<String> headers;

  DocumentTable({
    required this.number,
    this.caption,
    required this.rows,
    required this.headers,
  });
}

/// Represents a figure in the document
class DocumentFigure {
  final String number; // e.g., "1.2"
  final String caption;
  final String fileName;

  DocumentFigure({
    required this.number,
    required this.caption,
    required this.fileName,
  });
}

/// Represents a formula in the document
class DocumentFormula {
  final String number; // e.g., "1.1"
  final String expression;
  final Map<String, String> variables; // variable -> description

  DocumentFormula({
    required this.number,
    required this.expression,
    required this.variables,
  });
}

/// Represents a citation in the document
class Citation {
  final int number;
  final String text;

  Citation({
    required this.number,
    required this.text,
  });
}

/// Represents a reference entry
class Reference {
  final int number;
  final String text;

  Reference({
    required this.number,
    required this.text,
  });
}

/// Represents an appendix
class Appendix {
  final int number;
  final String title;
  final List<String> content;

  Appendix({
    required this.number,
    required this.title,
    this.content = const [],
  });
}

/// Main document structure containing all elements
class CourseDocument {
  TitlePage? titlePage;
  TaskSheet? taskSheet;
  List<TableOfContentsEntry> tableOfContents = [];
  List<Symbol> symbols = [];
  List<String> introduction = [];
  List<Chapter> chapters = [];
  List<String> conclusion = [];
  List<Reference> references = [];
  List<Appendix> appendices = [];
  
  // Additional elements found throughout the document
  List<DocumentList> lists = [];
  List<DocumentTable> tables = [];
  List<DocumentFigure> figures = [];
  List<DocumentFormula> formulas = [];
  List<Citation> citations = [];

  CourseDocument();

  /// Validates that the document structure is consistent (optional validation)
  List<String> validate() {
    List<String> errors = [];

    // Only validate citations if there are references
    if (references.isNotEmpty) {
      for (var citation in citations) {
        if (!references.any((ref) => ref.number == citation.number)) {
          errors.add('Citation [${citation.number}] references non-existent reference');
        }
      }
    }

    return errors;
  }
}
