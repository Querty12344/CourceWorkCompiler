// Document styles and formatting constants following BSUIR guidelines
// All measurements are in twips (1/20 of a point, 1440 twips = 1 inch)
library;

class DocumentStyles {
  // Page dimensions (A4: 210x297 mm)
  static const int pageWidth = 11906; // 210mm in twips
  static const int pageHeight = 16838; // 297mm in twips
  
  // Margins (BSUIR requirements)
  static const int marginLeft = 1701; // 30mm in twips
  static const int marginRight = 567; // 10mm in twips
  static const int marginTop = 850; // 15mm in twips
  static const int marginBottom = 1134; // 20mm in twips
  
  // Font settings
  static const String fontFamily = 'Times New Roman';
  static const int fontSize = 28; // 14pt in half-points
  static const int lineSpacing = 360; // 1.5 line spacing in twips
  
  // Paragraph indentation
  static const int paragraphIndent = 567; // 1cm in twips
  
  // Heading styles
  static const int heading1Size = 32; // 16pt for main sections
  static const int heading2Size = 30; // 15pt for chapters
  static const int heading3Size = 28; // 14pt for sections
  static const int heading4Size = 28; // 14pt for subsections
  
  // Table styles
  static const int tableBorderWidth = 4; // Border width in eighths of a point
  
  // Page numbering
  static const int pageNumberStartPage = 2; // Start numbering from page 2
  
  /// Generates XML for document settings
  static String getDocumentSettings() {
    return '''
    <w:settings xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main">
      <w:defaultTabStop w:val="708"/>
      <w:characterSpacingControl w:val="doNotCompress"/>
    </w:settings>
    ''';
  }
  
  /// Generates XML for document styles
  static String getDocumentStyles() {
    return '''
    <w:styles xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main">
      <!-- Normal style -->
      <w:style w:type="paragraph" w:styleId="Normal" w:default="1">
        <w:name w:val="Normal"/>
        <w:pPr>
          <w:jc w:val="both"/>
          <w:spacing w:line="$lineSpacing" w:lineRule="auto"/>
          <w:ind w:firstLine="$paragraphIndent"/>
        </w:pPr>
        <w:rPr>
          <w:rFonts w:ascii="$fontFamily" w:hAnsi="$fontFamily"/>
          <w:sz w:val="$fontSize"/>
          <w:szCs w:val="$fontSize"/>
        </w:rPr>
      </w:style>
      
      <!-- Heading 1 - Main sections (INTRODUCTION, CONCLUSION, etc.) -->
      <w:style w:type="paragraph" w:styleId="Heading1">
        <w:name w:val="Heading 1"/>
        <w:basedOn w:val="Normal"/>
        <w:pPr>
          <w:jc w:val="center"/>
          <w:spacing w:before="240" w:after="240"/>
          <w:ind w:firstLine="0"/>
        </w:pPr>
        <w:rPr>
          <w:b/>
          <w:caps/>
          <w:sz w:val="$heading1Size"/>
          <w:szCs w:val="$heading1Size"/>
        </w:rPr>
      </w:style>
      
      <!-- Heading 2 - Chapter titles -->
      <w:style w:type="paragraph" w:styleId="Heading2">
        <w:name w:val="Heading 2"/>
        <w:basedOn w:val="Normal"/>
        <w:pPr>
          <w:jc w:val="center"/>
          <w:spacing w:before="240" w:after="240"/>
          <w:ind w:firstLine="0"/>
        </w:pPr>
        <w:rPr>
          <w:b/>
          <w:sz w:val="$heading2Size"/>
          <w:szCs w:val="$heading2Size"/>
        </w:rPr>
      </w:style>
      
      <!-- Heading 3 - Section titles -->
      <w:style w:type="paragraph" w:styleId="Heading3">
        <w:name w:val="Heading 3"/>
        <w:basedOn w:val="Normal"/>
        <w:pPr>
          <w:jc w:val="center"/>
          <w:spacing w:before="240" w:after="120"/>
          <w:ind w:firstLine="0"/>
        </w:pPr>
        <w:rPr>
          <w:b/>
          <w:sz w:val="$heading3Size"/>
          <w:szCs w:val="$heading3Size"/>
        </w:rPr>
      </w:style>
      
      <!-- Heading 4 - Subsection titles -->
      <w:style w:type="paragraph" w:styleId="Heading4">
        <w:name w:val="Heading 4"/>
        <w:basedOn w:val="Normal"/>
        <w:pPr>
          <w:spacing w:before="240" w:after="120"/>
          <w:ind w:firstLine="$paragraphIndent"/>
        </w:pPr>
        <w:rPr>
          <w:b/>
          <w:sz w:val="$heading4Size"/>
          <w:szCs w:val="$heading4Size"/>
        </w:rPr>
      </w:style>
      
      <!-- Title page styles -->
      <w:style w:type="paragraph" w:styleId="TitlePageCenter">
        <w:name w:val="Title Page Center"/>
        <w:basedOn w:val="Normal"/>
        <w:pPr>
          <w:jc w:val="center"/>
          <w:ind w:firstLine="0"/>
        </w:pPr>
      </w:style>
      
      <w:style w:type="paragraph" w:styleId="TitlePageRight">
        <w:name w:val="Title Page Right"/>
        <w:basedOn w:val="Normal"/>
        <w:pPr>
          <w:jc w:val="right"/>
          <w:ind w:firstLine="0"/>
        </w:pPr>
      </w:style>
      
      <!-- List styles -->
      <w:style w:type="paragraph" w:styleId="ListParagraph">
        <w:name w:val="List Paragraph"/>
        <w:basedOn w:val="Normal"/>
        <w:pPr>
          <w:jc w:val="both"/>
          <w:ind w:left="720" w:firstLine="0"/>
        </w:pPr>
      </w:style>
      
      <!-- Table styles -->
      <w:style w:type="table" w:styleId="TableGrid">
        <w:name w:val="Table Grid"/>
        <w:tblPr>
          <w:tblBorders>
            <w:top w:val="single" w:sz="$tableBorderWidth"/>
            <w:left w:val="single" w:sz="$tableBorderWidth"/>
            <w:bottom w:val="single" w:sz="$tableBorderWidth"/>
            <w:right w:val="single" w:sz="$tableBorderWidth"/>
            <w:insideH w:val="single" w:sz="$tableBorderWidth"/>
            <w:insideV w:val="single" w:sz="$tableBorderWidth"/>
          </w:tblBorders>
        </w:tblPr>
      </w:style>
      
      <!-- Formula style -->
      <w:style w:type="paragraph" w:styleId="Formula">
        <w:name w:val="Formula"/>
        <w:basedOn w:val="Normal"/>
        <w:pPr>
          <w:jc w:val="center"/>
          <w:ind w:firstLine="0"/>
          <w:spacing w:before="120" w:after="120"/>
        </w:pPr>
      </w:style>
      
      <!-- Caption style -->
      <w:style w:type="paragraph" w:styleId="Caption">
        <w:name w:val="Caption"/>
        <w:basedOn w:val="Normal"/>
        <w:pPr>
          <w:jc w:val="center"/>
          <w:ind w:firstLine="0"/>
          <w:spacing w:before="60" w:after="120"/>
        </w:pPr>
        <w:rPr>
          <w:sz w:val="26"/>
          <w:szCs w:val="26"/>
        </w:rPr>
      </w:style>
    </w:styles>
    ''';
  }
  
  /// Generates XML for page setup
  static String getPageSetup() {
    return '''
    <w:sectPr xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main">
      <w:pgSz w:w="$pageWidth" w:h="$pageHeight"/>
      <w:pgMar w:top="$marginTop" w:right="$marginRight" w:bottom="$marginBottom" w:left="$marginLeft"/>
      <w:pgNumType w:start="1"/>
    </w:sectPr>
    ''';
  }
  
  /// Generates XML for header with page numbering
  static String getHeaderXml() {
    return '''
    <w:hdr xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main">
      <w:p>
        <w:pPr>
          <w:jc w:val="right"/>
        </w:pPr>
        <w:r>
          <w:rPr>
            <w:rFonts w:ascii="$fontFamily" w:hAnsi="$fontFamily"/>
            <w:sz w:val="$fontSize"/>
            <w:szCs w:val="$fontSize"/>
          </w:rPr>
          <w:fldChar w:fldCharType="begin"/>
        </w:r>
        <w:r>
          <w:rPr>
            <w:rFonts w:ascii="$fontFamily" w:hAnsi="$fontFamily"/>
            <w:sz w:val="$fontSize"/>
            <w:szCs w:val="$fontSize"/>
          </w:rPr>
          <w:instrText> PAGE </w:instrText>
        </w:r>
        <w:r>
          <w:rPr>
            <w:rFonts w:ascii="$fontFamily" w:hAnsi="$fontFamily"/>
            <w:sz w:val="$fontSize"/>
            <w:szCs w:val="$fontSize"/>
          </w:rPr>
          <w:fldChar w:fldCharType="end"/>
        </w:r>
      </w:p>
    </w:hdr>
    ''';
  }
}
