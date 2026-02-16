import 'package:flutter/material.dart';
import 'file_service.dart';

class MarkdownEditorProvider extends ChangeNotifier {
  String _content = '# Welcome to Markdown Editor\n\nStart typing your markdown here...\n\n## Features\n\n- **Bold text**\n- *Italic text*\n- [Links](https://flutter.dev)\n- Code blocks\n\n```dart\nvoid main() {\n  print("Hello, Markdown!");\n}\n```';

  bool _isPreviewMode = false;
  bool _isDarkMode = false;
  double _fontSize = 16.0;
  String _currentFileName = 'Untitled.md';
  bool _hasUnsavedChanges = false;
  List<String> _recentFiles = [];

  String get content => _content;
  bool get isPreviewMode => _isPreviewMode;
  bool get isDarkMode => _isDarkMode;
  double get fontSize => _fontSize;
  String get currentFileName => _currentFileName;
  bool get hasUnsavedChanges => _hasUnsavedChanges;
  List<String> get recentFiles => _recentFiles;

  void updateContent(String newContent) {
    _content = newContent;
    _hasUnsavedChanges = true;
    notifyListeners();
  }

  void togglePreviewMode() {
    _isPreviewMode = !_isPreviewMode;
    notifyListeners();
  }

  void toggleDarkMode() {
    _isDarkMode = !_isDarkMode;
    notifyListeners();
  }

  void updateFontSize(double newSize) {
    _fontSize = newSize;
    notifyListeners();
  }

  void updateFileName(String newFileName) {
    _currentFileName = newFileName;
    notifyListeners();
  }

  void newDocument() {
    _content = '# New Document\n\nStart writing...';
    _currentFileName = 'Untitled.md';
    _hasUnsavedChanges = false;
    notifyListeners();
  }

  void insertMarkdown(String markdown) {
    _content += '\n$markdown';
    _hasUnsavedChanges = true;
    notifyListeners();
  }

  Future<void> saveCurrentDocument() async {
    try {
      await FileService.saveDocument(_currentFileName, _content);
      _hasUnsavedChanges = false;
      _addToRecentFiles(_currentFileName);
      notifyListeners();
    } catch (e) {
      throw Exception('Failed to save document: $e');
    }
  }

  Future<void> saveDocumentAs(String fileName) async {
    try {
      await FileService.saveDocument(fileName, _content);
      _currentFileName = fileName;
      _hasUnsavedChanges = false;
      _addToRecentFiles(fileName);
      notifyListeners();
    } catch (e) {
      throw Exception('Failed to save document: $e');
    }
  }

  Future<void> loadDocument(String fileName) async {
    try {
      final content = await FileService.loadDocument(fileName);
      _content = content;
      _currentFileName = fileName;
      _hasUnsavedChanges = false;
      _addToRecentFiles(fileName);
      notifyListeners();
    } catch (e) {
      throw Exception('Failed to load document: $e');
    }
  }

  Future<void> loadFromExternalFile() async {
    try {
      final content = await FileService.pickAndLoadFile();
      if (content != null) {
        _content = content;
        _currentFileName = 'Imported.md';
        _hasUnsavedChanges = false;
        notifyListeners();
      }
    } catch (e) {
      throw Exception('Failed to load external file: $e');
    }
  }

  Future<bool> saveToExternalFile() async {
    try {
      final filePath = await FileService.saveFileAs(_content);
      if (filePath != null) {
        _hasUnsavedChanges = false;
        notifyListeners();
        return true;
      }
      return false;
    } catch (e) {
      throw Exception('Failed to save external file: $e');
    }
  }

  Future<List<String>> getAvailableDocuments() async {
    return await FileService.getDocumentList();
  }

  Future<void> deleteDocument(String fileName) async {
    try {
      await FileService.deleteDocument(fileName);
      _recentFiles.remove(fileName);
      notifyListeners();
    } catch (e) {
      throw Exception('Failed to delete document: $e');
    }
  }

  void _addToRecentFiles(String fileName) {
    _recentFiles.remove(fileName);
    _recentFiles.insert(0, fileName);
    if (_recentFiles.length > 10) {
      _recentFiles = _recentFiles.take(10).toList();
    }
  }

  void markAsSaved() {
    _hasUnsavedChanges = false;
    notifyListeners();
  }
}