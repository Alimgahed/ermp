import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class CommandPalette extends StatefulWidget {
  const CommandPalette({super.key, required this.child});
  final Widget child;

  @override
  State<CommandPalette> createState() => _CommandPaletteState();
}

class _CommandPaletteState extends State<CommandPalette> {
  final FocusNode _focusNode = FocusNode();
  bool _isOpen = false;

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  void _togglePalette() {
    setState(() {
      _isOpen = !_isOpen;
    });
    if (_isOpen) {
      showDialog(
        context: context,
        barrierDismissible: true,
        barrierColor: Colors.black45,
        builder: (context) => const _CommandPaletteDialog(),
      ).then((_) {
        setState(() => _isOpen = false);
      });
    } else {
      Navigator.of(context, rootNavigator: true).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.keyK, control: true): _togglePalette,
        const SingleActivator(LogicalKeyboardKey.keyK, meta: true): _togglePalette,
      },
      child: Focus(
        focusNode: _focusNode,
        autofocus: true,
        child: widget.child,
      ),
    );
  }
}

class _CommandPaletteDialog extends StatelessWidget {
  const _CommandPaletteDialog();

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 48),
      child: Align(
        alignment: Alignment.topCenter,
        child: Container(
          width: 720,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.15),
                blurRadius: 40,
                offset: const Offset(0, 16),
              )
            ],
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                child: Row(
                  children: [
                    Icon(Icons.search, size: 24, color: Colors.blueGrey.shade300),
                    const SizedBox(width: 16),
                    Expanded(
                      child: TextField(
                        autofocus: true,
                        decoration: InputDecoration(
                          hintText: 'Search for candidates, requisitions, or actions...',
                          hintStyle: TextStyle(color: Colors.blueGrey.shade300, fontSize: 18),
                          border: InputBorder.none,
                          isDense: true,
                          contentPadding: EdgeInsets.zero,
                        ),
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w500, color: Color(0xFF0A2540)),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: Colors.grey.shade300),
                      ),
                      child: const Text('ESC', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.blueGrey)),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1, thickness: 1),
              Container(
                constraints: const BoxConstraints(maxHeight: 400),
                child: ListView(
                  shrinkWrap: true,
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  children: [
                    _SectionHeader('Suggestions'),
                    _CommandItem(icon: Icons.person_add_outlined, label: 'Add Candidate', shortcut: 'C', color: Colors.blue),
                    _CommandItem(icon: Icons.assignment_add, label: 'Create Requisition', shortcut: 'R', color: Colors.purple),
                    _CommandItem(icon: Icons.edit_calendar_outlined, label: 'Schedule Interview', shortcut: 'S', color: Colors.orange),
                    _SectionHeader('Recent Requisitions'),
                    _CommandItem(icon: Icons.work_outline, label: 'Senior Oncology Nurse (REQ-042)', tag: 'Active', isSelected: true),
                    _CommandItem(icon: Icons.work_outline, label: 'Clinical Data Analyst (REQ-031)', tag: 'Draft'),
                    _SectionHeader('Navigation'),
                    _CommandItem(icon: Icons.bar_chart, label: 'Go to Reporting & Analytics'),
                    _CommandItem(icon: Icons.settings_outlined, label: 'Go to Settings', shortcut: '⌘,'),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader(this.title);
  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 24, right: 24, top: 16, bottom: 8),
      child: Text(
        title.toUpperCase(),
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.5,
          color: Colors.blueGrey.shade400,
        ),
      ),
    );
  }
}

class _CommandItem extends StatefulWidget {
  const _CommandItem({
    required this.icon,
    required this.label,
    this.shortcut,
    this.tag,
    this.color,
    this.isSelected = false,
  });

  final IconData icon;
  final String label;
  final String? shortcut;
  final String? tag;
  final Color? color;
  final bool isSelected;

  @override
  State<_CommandItem> createState() => _CommandItemState();
}

class _CommandItemState extends State<_CommandItem> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final active = widget.isSelected || _hovered;
    final primaryColor = widget.color ?? Colors.blueGrey.shade700;

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
        decoration: BoxDecoration(
          color: active ? Colors.blue.withValues(alpha: 0.08) : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () {},
            borderRadius: BorderRadius.circular(8),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              child: Row(
                children: [
                  Icon(widget.icon, size: 20, color: active ? Colors.blue.shade700 : primaryColor),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      widget.label,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: active ? FontWeight.w600 : FontWeight.w500,
                        color: active ? Colors.blue.shade900 : const Color(0xFF0A2540),
                      ),
                    ),
                  ),
                  if (widget.tag != null) ...[
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: active ? Colors.blue.withValues(alpha: 0.1) : Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        widget.tag!,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: active ? Colors.blue.shade700 : Colors.blueGrey.shade600,
                        ),
                      ),
                    ),
                  ],
                  if (widget.shortcut != null) ...[
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: active ? Colors.blue.withValues(alpha: 0.1) : Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(color: active ? Colors.blue.withValues(alpha: 0.2) : Colors.grey.shade300),
                      ),
                      child: Text(
                        widget.shortcut!,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: active ? Colors.blue.shade700 : Colors.blueGrey.shade500,
                        ),
                      ),
                    ),
                  ]
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
