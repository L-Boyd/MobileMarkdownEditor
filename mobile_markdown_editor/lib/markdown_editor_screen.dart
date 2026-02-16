import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'markdown_editor_provider.dart';
import 'markdown_toolbar.dart';

class _DocumentListDialog extends StatelessWidget {
  final List<String> documents;
  final bool isDarkMode;

  const _DocumentListDialog({
    required this.documents,
    required this.isDarkMode,
  });

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Open Document'),
      content: SizedBox(
        width: double.maxFinite,
        height: 300,
        child: ListView.builder(
          itemCount: documents.length,
          itemBuilder: (context, index) {
            final document = documents[index];
            return ListTile(
              leading: Icon(
                Icons.description,
                color: isDarkMode ? Colors.white70 : Colors.black54,
              ),
              title: Text(
                document,
                style: TextStyle(
                  color: isDarkMode ? Colors.white : Colors.black87,
                ),
              ),
              onTap: () => Navigator.of(context).pop(document),
              trailing: IconButton(
                icon: Icon(
                  Icons.delete,
                  color: isDarkMode ? Colors.red[300] : Colors.red[700],
                ),
                onPressed: () => _deleteDocument(context, document),
              ),
            );
          },
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
      ],
    );
  }

  void _deleteDocument(BuildContext context, String document) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Document'),
        content: Text('Are you sure you want to delete "$document"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (shouldDelete == true && context.mounted) {
      try {
        final provider = Provider.of<MarkdownEditorProvider>(context, listen: false);
        await provider.deleteDocument(document);
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Deleted "$document"')),
        );
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error deleting document: $e')),
          );
        }
      }
    }
  }
}

class MarkdownEditorScreen extends StatefulWidget {
  const MarkdownEditorScreen({super.key});

  @override
  State<MarkdownEditorScreen> createState() => _MarkdownEditorScreenState();
}

class _MarkdownEditorScreenState extends State<MarkdownEditorScreen> {
  late TextEditingController _textController;
  late ScrollController _scrollController;
  final FocusNode _editorFocusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _textController = TextEditingController();
    _scrollController = ScrollController();

    // Initialize with provider content
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = Provider.of<MarkdownEditorProvider>(context, listen: false);
      _textController.text = provider.content;
    });
  }

  @override
  void dispose() {
    _textController.dispose();
    _scrollController.dispose();
    _editorFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isTablet = MediaQuery.of(context).size.width > 600;

    return Consumer<MarkdownEditorProvider>(
      builder: (context, provider, child) {
        return Scaffold(
          backgroundColor: provider.isDarkMode ? Colors.grey[900] : Colors.white,
          appBar: AppBar(
            backgroundColor: provider.isDarkMode ? Colors.grey[850] : Colors.grey[50],
            elevation: 0,
            title: Row(
              children: [
                Expanded(
                  child: Text(
                    provider.currentFileName,
                    style: TextStyle(
                      color: provider.isDarkMode ? Colors.white : Colors.black87,
                      fontSize: isTablet ? 18 : 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                if (isTablet) ...[
                  IconButton(
                    icon: Icon(
                      provider.isPreviewMode ? Icons.edit : Icons.preview,
                      color: provider.isDarkMode ? Colors.white70 : Colors.black54,
                    ),
                    onPressed: provider.togglePreviewMode,
                    tooltip: provider.isPreviewMode ? 'Edit Mode' : 'Preview Mode',
                  ),
                  IconButton(
                    icon: Icon(
                      provider.isDarkMode ? Icons.light_mode : Icons.dark_mode,
                      color: provider.isDarkMode ? Colors.white70 : Colors.black54,
                    ),
                    onPressed: provider.toggleDarkMode,
                    tooltip: 'Toggle Theme',
                  ),
                ],
                PopupMenuButton<String>(
                  icon: Icon(
                    Icons.more_vert,
                    color: provider.isDarkMode ? Colors.white70 : Colors.black54,
                  ),
                  onSelected: (value) => _handleMenuAction(context, value, provider),
                  itemBuilder: (context) => [
                    const PopupMenuItem(
                      value: 'new',
                      child: Row(
                        children: [
                          Icon(Icons.create_new_folder),
                          SizedBox(width: 8),
                          Text('New'),
                        ],
                      ),
                    ),
                    const PopupMenuItem(
                      value: 'open',
                      child: Row(
                        children: [
                          Icon(Icons.folder_open),
                          SizedBox(width: 8),
                          Text('Open'),
                        ],
                      ),
                    ),
                    const PopupMenuItem(
                      value: 'save',
                      child: Row(
                        children: [
                          Icon(Icons.save),
                          SizedBox(width: 8),
                          Text('Save'),
                        ],
                      ),
                    ),
                    const PopupMenuItem(
                      value: 'save_as',
                      child: Row(
                        children: [
                          Icon(Icons.save_as),
                          SizedBox(width: 8),
                          Text('Save As'),
                        ],
                      ),
                    ),
                    const PopupMenuItem(
                      value: 'import',
                      child: Row(
                        children: [
                          Icon(Icons.file_upload),
                          SizedBox(width: 8),
                          Text('Import'),
                        ],
                      ),
                    ),
                    const PopupMenuItem(
                      value: 'export',
                      child: Row(
                        children: [
                          Icon(Icons.file_download),
                          SizedBox(width: 8),
                          Text('Export'),
                        ],
                      ),
                    ),
                    const PopupMenuDivider(),
                    PopupMenuItem(
                      value: 'preview',
                      child: Row(
                        children: [
                          Icon(provider.isPreviewMode ? Icons.edit : Icons.preview),
                          const SizedBox(width: 8),
                          Text(provider.isPreviewMode ? 'Edit Mode' : 'Preview Mode'),
                        ],
                      ),
                    ),
                    PopupMenuItem(
                      value: 'theme',
                      child: Row(
                        children: [
                          Icon(provider.isDarkMode ? Icons.light_mode : Icons.dark_mode),
                          const SizedBox(width: 8),
                          Text(provider.isDarkMode ? 'Light Mode' : 'Dark Mode'),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          body: Column(
            children: [
              if (!provider.isPreviewMode)
                LayoutBuilder(
                  builder: (context, constraints) {
                    final isTablet = constraints.maxWidth > 600;
                    return MarkdownToolbar(
                      onInsertMarkdown: (markdown) {
                        final currentPosition = _textController.selection.start;
                        final text = _textController.text;
                        final newText = text.substring(0, currentPosition) +
                            markdown +
                            text.substring(currentPosition);
                        _textController.text = newText;
                        provider.updateContent(newText);
                      },
                      isCompact: !isTablet,
                    );
                  },
                ),
              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  child: provider.isPreviewMode
                      ? _buildPreviewMode(provider)
                      : _buildEditMode(provider),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildEditMode(MarkdownEditorProvider provider) {
    return Container(
      key: const ValueKey('edit'),
      padding: const EdgeInsets.all(16.0),
      child: TextField(
        controller: _textController,
        focusNode: _editorFocusNode,
        maxLines: null,
        expands: true,
        style: GoogleFonts.sourceCodePro(
          fontSize: provider.fontSize,
          color: provider.isDarkMode ? Colors.white : Colors.black87,
          height: 1.5,
        ),
        decoration: InputDecoration(
          border: InputBorder.none,
          hintText: 'Start typing your markdown...',
          hintStyle: TextStyle(
            color: provider.isDarkMode ? Colors.grey[400] : Colors.grey[600],
          ),
        ),
        onChanged: provider.updateContent,
        scrollController: _scrollController,
      ),
    );
  }

  Widget _buildPreviewMode(MarkdownEditorProvider provider) {
    return Container(
      key: const ValueKey('preview'),
      padding: const EdgeInsets.all(16.0),
      child: Markdown(
        data: provider.content,
        styleSheet: MarkdownStyleSheet(
          p: GoogleFonts.notoSerif(
            fontSize: provider.fontSize,
            color: provider.isDarkMode ? Colors.white : Colors.black87,
            height: 1.6,
          ),
          h1: GoogleFonts.notoSerif(
            fontSize: provider.fontSize + 8,
            color: provider.isDarkMode ? Colors.white : Colors.black87,
            fontWeight: FontWeight.bold,
          ),
          h2: GoogleFonts.notoSerif(
            fontSize: provider.fontSize + 6,
            color: provider.isDarkMode ? Colors.white : Colors.black87,
            fontWeight: FontWeight.bold,
          ),
          h3: GoogleFonts.notoSerif(
            fontSize: provider.fontSize + 4,
            color: provider.isDarkMode ? Colors.white : Colors.black87,
            fontWeight: FontWeight.bold,
          ),
          code: GoogleFonts.sourceCodePro(
            fontSize: provider.fontSize - 2,
            color: provider.isDarkMode ? Colors.green[300] : Colors.green[700],
            backgroundColor: provider.isDarkMode ? Colors.grey[800] : Colors.grey[100],
          ),
          codeblockDecoration: BoxDecoration(
            color: provider.isDarkMode ? Colors.grey[800] : Colors.grey[100],
            borderRadius: BorderRadius.circular(8),
          ),
        ),
      ),
    );
  }

  void _handleMenuAction(BuildContext context, String action, MarkdownEditorProvider provider) async {
    switch (action) {
      case 'new':
        if (provider.hasUnsavedChanges) {
          final shouldProceed = await _showUnsavedChangesDialog(context);
          if (!shouldProceed) return;
        }
        provider.newDocument();
        _textController.clear();
        _textController.text = provider.content;
        break;
      case 'save':
        await _saveDocument(context, provider);
        break;
      case 'save_as':
        await _saveDocumentAs(context, provider);
        break;
      case 'open':
        if (provider.hasUnsavedChanges) {
          final shouldProceed = await _showUnsavedChangesDialog(context);
          if (!shouldProceed) return;
        }
        await _openDocument(context, provider);
        break;
      case 'import':
        if (provider.hasUnsavedChanges) {
          final shouldProceed = await _showUnsavedChangesDialog(context);
          if (!shouldProceed) return;
        }
        await _importDocument(context, provider);
        break;
      case 'export':
        await _exportDocument(context, provider);
        break;
      case 'preview':
        provider.togglePreviewMode();
        break;
      case 'theme':
        provider.toggleDarkMode();
        break;
    }
  }

  Future<bool> _showUnsavedChangesDialog(BuildContext context) async {
    return await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Unsaved Changes'),
        content: const Text('You have unsaved changes. Do you want to continue without saving?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Continue'),
          ),
        ],
      ),
    ) ?? false;
  }

  Future<void> _saveDocument(BuildContext context, MarkdownEditorProvider provider) async {
    try {
      await provider.saveCurrentDocument();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Document saved successfully')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error saving document: $e')),
        );
      }
    }
  }

  Future<void> _saveDocumentAs(BuildContext context, MarkdownEditorProvider provider) async {
    final fileName = await _showFileNameDialog(context, provider.currentFileName);
    if (fileName != null && fileName.isNotEmpty) {
      try {
        await provider.saveDocumentAs(fileName.endsWith('.md') ? fileName : '$fileName.md');
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Document saved successfully')),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error saving document: $e')),
          );
        }
      }
    }
  }

  Future<void> _openDocument(BuildContext context, MarkdownEditorProvider provider) async {
    try {
      final documents = await provider.getAvailableDocuments();
      if (mounted) {
        if (documents.isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('No saved documents found')),
          );
          return;
        }

        final selectedFile = await showDialog<String>(
          context: context,
          builder: (context) => _DocumentListDialog(
            documents: documents,
            isDarkMode: provider.isDarkMode,
          ),
        );

        if (selectedFile != null) {
          await provider.loadDocument(selectedFile);
          _textController.text = provider.content;
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading document: $e')),
        );
      }
    }
  }

  Future<void> _importDocument(BuildContext context, MarkdownEditorProvider provider) async {
    try {
      await provider.loadFromExternalFile();
      _textController.text = provider.content;
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Document imported successfully')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error importing document: $e')),
        );
      }
    }
  }

  Future<void> _exportDocument(BuildContext context, MarkdownEditorProvider provider) async {
    try {
      final success = await provider.saveToExternalFile();
      if (mounted) {
        if (success) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Document exported successfully')),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Export cancelled')),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error exporting document: $e')),
        );
      }
    }
  }

  Future<String?> _showFileNameDialog(BuildContext context, String currentName) async {
    final controller = TextEditingController(text: currentName.replaceAll('.md', ''));
    return await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Save As'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            labelText: 'File Name',
            suffixText: '.md',
          ),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(controller.text),
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}