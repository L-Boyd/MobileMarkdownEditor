import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:file_picker/file_picker.dart';

class FileService {
  static const String _documentsFolder = 'markdown_documents';

  static Future<String> get _localPath async {
    final directory = await getApplicationDocumentsDirectory();
    final documentsDir = Directory('${directory.path}/$_documentsFolder');
    if (!await documentsDir.exists()) {
      await documentsDir.create(recursive: true);
    }
    return documentsDir.path;
  }

  static Future<File> _localFile(String filename) async {
    final path = await _localPath;
    return File('$path/$filename');
  }

  static Future<void> saveDocument(String filename, String content) async {
    try {
      final file = await _localFile(filename);
      await file.writeAsString(content);
    } catch (e) {
      if (kDebugMode) {
        print('Error saving document: $e');
      }
      rethrow;
    }
  }

  static Future<String> loadDocument(String filename) async {
    try {
      final file = await _localFile(filename);
      if (await file.exists()) {
        return await file.readAsString();
      } else {
        throw Exception('File not found');
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error loading document: $e');
      }
      rethrow;
    }
  }

  static Future<List<String>> getDocumentList() async {
    try {
      final path = await _localPath;
      final directory = Directory(path);
      final files = await directory.list().toList();

      return files
          .where((file) => file is File && file.path.endsWith('.md'))
          .map((file) => file.path.split('/').last)
          .toList();
    } catch (e) {
      if (kDebugMode) {
        print('Error getting document list: $e');
      }
      return [];
    }
  }

  static Future<void> deleteDocument(String filename) async {
    try {
      final file = await _localFile(filename);
      if (await file.exists()) {
        await file.delete();
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error deleting document: $e');
      }
      rethrow;
    }
  }

  static Future<String?> pickAndLoadFile() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['md', 'markdown', 'txt'],
      );

      if (result != null && result.files.single.path != null) {
        File file = File(result.files.single.path!);
        return await file.readAsString();
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error picking file: $e');
      }
    }
    return null;
  }

  static Future<String?> saveFileAs(String content) async {
    try {
      String? outputFile = await FilePicker.platform.saveFile(
        dialogTitle: 'Save Markdown File',
        fileName: 'document.md',
        type: FileType.custom,
        allowedExtensions: ['md'],
      );

      if (outputFile != null) {
        File file = File(outputFile);
        await file.writeAsString(content);
        return outputFile;
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error saving file: $e');
      }
    }
    return null;
  }
}