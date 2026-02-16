import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'markdown_editor_provider.dart';

class MarkdownToolbar extends StatelessWidget {
  final Function(String) onInsertMarkdown;
  final bool isCompact;

  const MarkdownToolbar({
    super.key,
    required this.onInsertMarkdown,
    this.isCompact = false,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<MarkdownEditorProvider>(
      builder: (context, provider, child) {
        return Container(
          height: isCompact ? 45 : 50,
          decoration: BoxDecoration(
            color: provider.isDarkMode ? Colors.grey[800] : Colors.grey[100],
            border: Border(
              bottom: BorderSide(
                color: provider.isDarkMode ? Colors.grey[700]! : Colors.grey[300]!,
                width: 1,
              ),
            ),
          ),
          child: isCompact ? _buildCompactToolbar(provider) : _buildFullToolbar(provider),
        );
      },
    );
  }

  Widget _buildCompactToolbar(MarkdownEditorProvider provider) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Row(
        children: [
          _CompactToolbarButton(
            icon: Icons.format_bold,
            onPressed: () => onInsertMarkdown('**bold text**'),
            isDarkMode: provider.isDarkMode,
          ),
          _CompactToolbarButton(
            icon: Icons.format_italic,
            onPressed: () => onInsertMarkdown('*italic text*'),
            isDarkMode: provider.isDarkMode,
          ),
          _CompactToolbarButton(
            icon: Icons.title,
            onPressed: () => onInsertMarkdown('\n## Heading\n'),
            isDarkMode: provider.isDarkMode,
          ),
          _CompactToolbarButton(
            icon: Icons.format_list_bulleted,
            onPressed: () => onInsertMarkdown('\n- List item\n'),
            isDarkMode: provider.isDarkMode,
          ),
          _CompactToolbarButton(
            icon: Icons.link,
            onPressed: () => onInsertMarkdown('[Link text](URL)'),
            isDarkMode: provider.isDarkMode,
          ),
          _CompactToolbarButton(
            icon: Icons.code,
            onPressed: () => onInsertMarkdown('`code`'),
            isDarkMode: provider.isDarkMode,
          ),
          PopupMenuButton<String>(
            icon: Icon(
              Icons.more_horiz,
              size: 18,
              color: provider.isDarkMode ? Colors.white70 : Colors.black54,
            ),
            onSelected: (value) {
              switch (value) {
                case 'strikethrough':
                  onInsertMarkdown('~~strikethrough~~');
                  break;
                case 'numbered_list':
                  onInsertMarkdown('\n1. List item\n');
                  break;
                case 'image':
                  onInsertMarkdown('![Alt text](image URL)');
                  break;
                case 'code_block':
                  onInsertMarkdown('\n```\ncode block\n```\n');
                  break;
                case 'quote':
                  onInsertMarkdown('\n> Quote\n');
                  break;
                case 'hr':
                  onInsertMarkdown('\n---\n');
                  break;
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(value: 'strikethrough', child: Text('Strikethrough')),
              const PopupMenuItem(value: 'numbered_list', child: Text('Numbered List')),
              const PopupMenuItem(value: 'image', child: Text('Image')),
              const PopupMenuItem(value: 'code_block', child: Text('Code Block')),
              const PopupMenuItem(value: 'quote', child: Text('Quote')),
              const PopupMenuItem(value: 'hr', child: Text('Horizontal Rule')),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFullToolbar(MarkdownEditorProvider provider) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Row(
        children: [
          _ToolbarButton(
            icon: Icons.format_bold,
            tooltip: 'Bold',
            onPressed: () => onInsertMarkdown('**bold text**'),
            isDarkMode: provider.isDarkMode,
          ),
          _ToolbarButton(
            icon: Icons.format_italic,
            tooltip: 'Italic',
            onPressed: () => onInsertMarkdown('*italic text*'),
            isDarkMode: provider.isDarkMode,
          ),
          _ToolbarButton(
            icon: Icons.format_strikethrough,
            tooltip: 'Strikethrough',
            onPressed: () => onInsertMarkdown('~~strikethrough~~'),
            isDarkMode: provider.isDarkMode,
          ),
          const VerticalDivider(width: 16),
          _ToolbarButton(
            icon: Icons.title,
            tooltip: 'Heading',
            onPressed: () => onInsertMarkdown('\n## Heading\n'),
            isDarkMode: provider.isDarkMode,
          ),
          _ToolbarButton(
            icon: Icons.format_list_bulleted,
            tooltip: 'Bullet List',
            onPressed: () => onInsertMarkdown('\n- List item\n'),
            isDarkMode: provider.isDarkMode,
          ),
          _ToolbarButton(
            icon: Icons.format_list_numbered,
            tooltip: 'Numbered List',
            onPressed: () => onInsertMarkdown('\n1. List item\n'),
            isDarkMode: provider.isDarkMode,
          ),
          const VerticalDivider(width: 16),
          _ToolbarButton(
            icon: Icons.link,
            tooltip: 'Link',
            onPressed: () => onInsertMarkdown('[Link text](URL)'),
            isDarkMode: provider.isDarkMode,
          ),
          _ToolbarButton(
            icon: Icons.image,
            tooltip: 'Image',
            onPressed: () => onInsertMarkdown('![Alt text](image URL)'),
            isDarkMode: provider.isDarkMode,
          ),
          _ToolbarButton(
            icon: Icons.code,
            tooltip: 'Inline Code',
            onPressed: () => onInsertMarkdown('`code`'),
            isDarkMode: provider.isDarkMode,
          ),
          _ToolbarButton(
            icon: Icons.code_off,
            tooltip: 'Code Block',
            onPressed: () => onInsertMarkdown('\n```\ncode block\n```\n'),
            isDarkMode: provider.isDarkMode,
          ),
          const VerticalDivider(width: 16),
          _ToolbarButton(
            icon: Icons.format_quote,
            tooltip: 'Quote',
            onPressed: () => onInsertMarkdown('\n> Quote\n'),
            isDarkMode: provider.isDarkMode,
          ),
          _ToolbarButton(
            icon: Icons.horizontal_rule,
            tooltip: 'Horizontal Rule',
            onPressed: () => onInsertMarkdown('\n---\n'),
            isDarkMode: provider.isDarkMode,
          ),
          const VerticalDivider(width: 16),
          PopupMenuButton<double>(
            icon: Icon(
              Icons.text_fields,
              color: provider.isDarkMode ? Colors.white70 : Colors.black54,
            ),
            tooltip: 'Font Size',
            onSelected: provider.updateFontSize,
            itemBuilder: (context) => [
              const PopupMenuItem(value: 12.0, child: Text('Small (12px)')),
              const PopupMenuItem(value: 14.0, child: Text('Medium (14px)')),
              const PopupMenuItem(value: 16.0, child: Text('Large (16px)')),
              const PopupMenuItem(value: 18.0, child: Text('Extra Large (18px)')),
              const PopupMenuItem(value: 20.0, child: Text('Huge (20px)')),
            ],
          ),
        ],
      ),
    );
  }
}

class _ToolbarButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;
  final bool isDarkMode;

  const _ToolbarButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    required this.isDarkMode,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: IconButton(
        icon: Icon(
          icon,
          size: 20,
          color: isDarkMode ? Colors.white70 : Colors.black54,
        ),
        onPressed: onPressed,
        splashRadius: 20,
      ),
    );
  }
}

class _CompactToolbarButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onPressed;
  final bool isDarkMode;

  const _CompactToolbarButton({
    required this.icon,
    required this.onPressed,
    required this.isDarkMode,
  });

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: Icon(
        icon,
        size: 18,
        color: isDarkMode ? Colors.white70 : Colors.black54,
      ),
      onPressed: onPressed,
      splashRadius: 16,
      constraints: const BoxConstraints(
        minWidth: 32,
        minHeight: 32,
      ),
    );
  }
}