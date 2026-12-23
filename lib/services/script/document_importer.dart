import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:syncfusion_flutter_pdf/pdf.dart';

/// Result of importing a document into Script Studio.
class ImportResult {
  ImportResult({
    required this.text,
    required this.fileName,
    this.originalCopyPath,
    this.error,
  });

  final String text;
  final String fileName;
  final String? originalCopyPath;
  final String? error;

  bool get ok => error == null && text.trim().isNotEmpty;
}

/// Imports TXT, Markdown, PDF and DOCX documents. The original file is copied
/// into app storage and never modified.
class DocumentImporter {
  static const List<String> supportedExtensions = ['txt', 'md', 'markdown', 'pdf', 'docx'];

  Future<ImportResult> importBytes({
    required Uint8List bytes,
    required String fileName,
  }) async {
    String? originalCopyPath;
    try {
      originalCopyPath = await _preserveOriginal(bytes, fileName);
    } catch (_) {
      originalCopyPath = null;
    }

    final ext = p.extension(fileName).replaceFirst('.', '').toLowerCase();
    try {
      final String text;
      switch (ext) {
        case 'txt':
        case 'md':
        case 'markdown':
          text = _decodeText(bytes);
        case 'pdf':
          text = _extractPdf(bytes);
        case 'docx':
          text = _extractDocx(bytes);
        default:
          return ImportResult(
            text: '',
            fileName: fileName,
            originalCopyPath: originalCopyPath,
            error: 'Unsupported format .$ext',
          );
      }
      if (text.trim().isEmpty) {
        return ImportResult(
          text: '',
          fileName: fileName,
          originalCopyPath: originalCopyPath,
          error: 'The document contains no readable text.',
        );
      }
      return ImportResult(text: _clean(text), fileName: fileName, originalCopyPath: originalCopyPath);
    } catch (e) {
      return ImportResult(
        text: '',
        fileName: fileName,
        originalCopyPath: originalCopyPath,
        error: e.toString(),
      );
    }
  }

  Future<ImportResult> importFile(File file) async {
    final bytes = await file.readAsBytes();
    return importBytes(bytes: bytes, fileName: p.basename(file.path));
  }

  Future<String?> _preserveOriginal(Uint8List bytes, String fileName) async {
    final dir = await getApplicationDocumentsDirectory();
    final imports = Directory(p.join(dir.path, 'imported_originals'));
    if (!await imports.exists()) await imports.create(recursive: true);
    final safe = fileName.replaceAll(RegExp(r'[^\w.\- ]'), '_');
    final target = File(p.join(imports.path, '${DateTime.now().millisecondsSinceEpoch}_$safe'));
    await target.writeAsBytes(bytes, flush: true);
    return target.path;
  }

  String _decodeText(Uint8List bytes) {
    try {
      return utf8.decode(bytes);
    } catch (_) {
      return utf8.decode(bytes, allowMalformed: true);
    }
  }

  String _extractPdf(Uint8List bytes) {
    final document = PdfDocument(inputBytes: bytes);
    try {
      final buffer = StringBuffer();
      final extractor = PdfTextExtractor(document);
      for (int i = 0; i < document.pages.count; i++) {
        final pageText = extractor.extractText(startPageIndex: i, endPageIndex: i);
        if (pageText.trim().isNotEmpty) {
          buffer.writeln(pageText);
          buffer.writeln();
        }
      }
      return buffer.toString();
    } finally {
      document.dispose();
    }
  }

  String _extractDocx(Uint8List bytes) {
    final archive = ZipDecoder().decodeBytes(bytes);
    ArchiveFile? entry;
    for (final f in archive.files) {
      if (f.name == 'word/document.xml') {
        entry = f;
        break;
      }
    }
    if (entry == null) {
      throw const FormatException('word/document.xml not found in DOCX');
    }
    final xml = utf8.decode(entry.content as List<int>, allowMalformed: true);
    // Rebuild paragraphs from WordprocessingML text runs.
    final paragraphs = <String>[];
    for (final para in xml.split('</w:p>')) {
      var paraXml = para
          .replaceAll(RegExp(r'<w:tab[^>]*/>'), '\t')
          .replaceAll(RegExp(r'<w:br[^>]*/>'), '\n');
      final runs = RegExp(r'<w:t[^>]*>([\s\S]*?)</w:t>')
          .allMatches(paraXml)
          .map((m) => m.group(1) ?? '')
          .join();
      final line = _unescapeXml(runs).trim();
      if (line.isNotEmpty) paragraphs.add(line);
    }
    return paragraphs.join('\n');
  }

  String _unescapeXml(String input) {
    return input
        .replaceAll('&amp;', '&')
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>')
        .replaceAll('&quot;', '"')
        .replaceAll('&apos;', "'")
        .replaceAll('&nbsp;', ' ');
  }

  String _clean(String input) {
    final lines = input
        .replaceAll('\r\n', '\n')
        .replaceAll('\r', '\n')
        .split('\n')
        .map((l) => l.trimRight())
        .toList();
    // Collapse excessive blank lines.
    final cleaned = <String>[];
    int blanks = 0;
    for (final l in lines) {
      if (l.trim().isEmpty) {
        blanks++;
        if (blanks <= 1 && cleaned.isNotEmpty) cleaned.add('');
      } else {
        blanks = 0;
        cleaned.add(l);
      }
    }
    return cleaned.join('\n').trim();
  }
}
