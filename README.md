# Course Paper Compiler

A Flutter application that compiles course paper markup into properly formatted Microsoft Word documents following BSUIR (Belarusian State University of Informatics and Radioelectronics) guidelines.

## Features

- **Cross-platform**: Runs on Windows, macOS, Linux, Android, and iOS
- **BSUIR Compliant**: Generates documents following official BSUIR formatting requirements
- **Flexible Compilation**: Can compile complete documents or individual sections (chapters, introduction, etc.)
- **Markup Support**: Parses custom markup format for course papers
- **Professional Output**: Creates properly formatted .docx files with correct margins, fonts, and justified text alignment
- **User-friendly Interface**: Simple UI with text input field for markup and document generation

## Supported Markup Elements

The application supports a comprehensive markup format including:

- **Title Page**: University, department, course, student information
- **Task Sheet**: Project description and requirements
- **Table of Contents**: Auto-generated with page numbers
- **Symbols**: List of abbreviations and symbols
- **Introduction**: Course paper introduction section
- **Chapters**: Numbered chapters with sections and subsections
- **Lists**: Unordered, ordered, and nested lists
- **Tables**: Professional tables with headers and captions
- **Figures**: Image placeholders with captions
- **Formulas**: Mathematical expressions with variable explanations
- **Citations**: Reference citations linked to bibliography
- **Conclusion**: Summary and results
- **References**: Bibliography in GOST format
- **Appendices**: Additional materials

## Document Formatting

The generated Word documents follow BSUIR standards:

- **Page Size**: A4 (210×297 mm)
- **Margins**: Left 30mm, Right 10mm, Top 15mm, Bottom 20mm
- **Font**: Times New Roman, 14pt
- **Line Spacing**: 1.5
- **Text Alignment**: Justified (по ширине)
- **Page Numbering**: Arabic numerals, top right, starting from page 2

## Installation

1. Ensure you have Flutter installed on your system
2. Clone this repository
3. Run `flutter pub get` to install dependencies
4. Run `flutter run` to start the application

## Usage

1. **Enter Markup**: Type or paste your course paper markup directly into the text field
2. **Load Sample**: Click "Sample" to load example markup text
3. **Clear Text**: Click "Clear" to empty the text field
4. **Set Output Name**: Enter the desired output filename (will be saved as .docx)
5. **Compile**: Click "Compile Document" to generate the Word document
6. **View Results**: Check the status area for compilation results and output location

## Flexible Compilation

The application supports flexible compilation modes:

- **Complete Documents**: Include all sections (title page, introduction, chapters, conclusion, references)
- **Partial Documents**: Compile only specific sections you need:
  - Individual chapters only
  - Introduction and conclusion only
  - References section only
  - Any combination of sections

No sections are mandatory - you can compile whatever parts you have ready.

## Sample Markup

The application loads sample markup automatically when started. You can also click the "Sample" button to reload it. This demonstrates the proper markup format for creating course papers.

## Dependencies

- `path_provider`: For determining output file paths
- `archive`: For creating ZIP-based .docx files
- `xml`: For generating Word document XML structure

## Testing

Run tests with:
```bash
flutter test
```

## Building

To build for different platforms:

```bash
# Desktop
flutter build windows
flutter build macos
flutter build linux

# Mobile
flutter build apk
flutter build ios
```

## License

This project is created for educational purposes as part of coursework at BSUIR.
