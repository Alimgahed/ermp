import 'package:flutter/material.dart';

import '../../../core/design_system/enterprise_tokens.dart';
import '../../../core/localization.dart';
import '../../../models/domain.dart';

class EnterpriseDataGrid extends StatelessWidget {
  const EnterpriseDataGrid({
    super.key,
    required this.items,
    required this.selected,
    required this.onSelect,
    required this.onSelectAll,
    required this.onOpen,
    required this.onQuickAction,
  });

  final List<Requisition> items;
  final Set<String> selected;
  final ValueChanged<String> onSelect;
  final ValueChanged<bool> onSelectAll;
  final ValueChanged<Requisition> onOpen;
  final void Function(String action, Requisition item) onQuickAction;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        border: Border.all(color: Theme.of(context).dividerColor),
        borderRadius: BorderRadius.circular(12),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _GridHeader(
            allSelected: items.isNotEmpty && selected.length == items.length,
            onSelectAll: onSelectAll,
          ),
          Divider(height: 1, color: Theme.of(context).dividerColor),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: items.length,
            separatorBuilder: (context, _) => Divider(height: 1, color: Theme.of(context).dividerColor.withValues(alpha: 0.5)),
            itemBuilder: (context, index) {
              final item = items[index];
              final isSelected = selected.contains(item.id);
              return _GridRow(
                item: item,
                isSelected: isSelected,
                onSelect: () => onSelect(item.id),
                onOpen: () => onOpen(item),
                onQuickAction: (action) => onQuickAction(action, item),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _GridHeader extends StatelessWidget {
  const _GridHeader({required this.allSelected, required this.onSelectAll});

  final bool allSelected;
  final ValueChanged<bool> onSelectAll;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.grey.withValues(alpha: 0.03),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Checkbox(
            value: allSelected,
            onChanged: (v) => onSelectAll(v ?? false),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
          ),
          const SizedBox(width: 16),
          Expanded(flex: 3, child: _HeaderCell(label: tx(context, 'Requisition', 'طلب التوظيف'))),
          Expanded(flex: 2, child: _HeaderCell(label: tx(context, 'Department', 'القسم'))),
          Expanded(flex: 2, child: _HeaderCell(label: tx(context, 'Location', 'الموقع'))),
          Expanded(flex: 1, child: _HeaderCell(label: tx(context, 'Status', 'الحالة'))),
          Expanded(flex: 1, child: _HeaderCell(label: tx(context, 'Budget', 'الميزانية'))),
          Expanded(flex: 1, child: _HeaderCell(label: tx(context, 'Expiry', 'تاريخ الانتهاء'))),
          SizedBox(
            width: 120, 
            child: Text(
              tx(context, 'Actions', 'الإجراءات'), 
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: context.tokens.textSecondary,
                letterSpacing: 0.5,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }
}

class _HeaderCell extends StatelessWidget {
  const _HeaderCell({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w700,
        color: context.tokens.textSecondary,
        letterSpacing: 0.5,
      ),
    );
  }
}

class _GridRow extends StatefulWidget {
  const _GridRow({
    required this.item,
    required this.isSelected,
    required this.onSelect,
    required this.onOpen,
    required this.onQuickAction,
  });

  final Requisition item;
  final bool isSelected;
  final VoidCallback onSelect;
  final VoidCallback onOpen;
  final ValueChanged<String> onQuickAction;

  @override
  State<_GridRow> createState() => _GridRowState();
}

class _GridRowState extends State<_GridRow> {
  bool _hovering = false;

  @override
  Widget build(BuildContext context) {
    final bgColor = widget.isSelected 
        ? Theme.of(context).colorScheme.primary.withValues(alpha: 0.05)
        : _hovering
            ? Colors.grey.withValues(alpha: 0.02)
            : Colors.transparent;

    return MouseRegion(
      onEnter: (_) => setState(() => _hovering = true),
      onExit: (_) => setState(() => _hovering = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: widget.onOpen,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          color: bgColor,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              Checkbox(
                value: widget.isSelected,
                onChanged: (_) => widget.onSelect(),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
              ),
              const SizedBox(width: 16),
              Expanded(
                flex: 3,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.item.title,
                      style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      widget.item.id,
                      style: TextStyle(fontSize: 12, color: context.tokens.textSecondary),
                    ),
                  ],
                ),
              ),
              Expanded(
                flex: 2,
                child: Text(
                  widget.item.department,
                  style: const TextStyle(fontSize: 13),
                ),
              ),
              Expanded(
                flex: 2,
                child: Row(
                  children: [
                    Icon(Icons.location_on_outlined, size: 14, color: context.tokens.textSecondary),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        widget.item.location,
                        style: TextStyle(fontSize: 13, color: context.tokens.textSecondary),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                flex: 1,
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: _StatusBadge(stage: widget.item.stage),
                ),
              ),
              Expanded(
                flex: 1,
                child: Text(
                  widget.item.budget,
                  style: const TextStyle(fontSize: 13, fontFamily: 'monospace'),
                ),
              ),
              Expanded(
                flex: 1,
                child: Text(
                  '${widget.item.expiry.day}/${widget.item.expiry.month}/${widget.item.expiry.year}',
                  style: TextStyle(
                    fontSize: 13,
                    color: widget.item.expiry.isBefore(DateTime.now().add(const Duration(days: 7)))
                        ? context.tokens.danger
                        : context.tokens.textPrimary,
                    fontWeight: widget.item.expiry.isBefore(DateTime.now().add(const Duration(days: 7)))
                        ? FontWeight.bold
                        : FontWeight.normal,
                  ),
                ),
              ),
              SizedBox(
                width: 120,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                      IconButton(
                        icon: const Icon(Icons.visibility_outlined, size: 18),
                        onPressed: widget.onOpen,
                        tooltip: tx(context, 'View Details', 'عرض التفاصيل'),
                      ),
                      IconButton(
                        icon: const Icon(Icons.edit_outlined, size: 18),
                        onPressed: () => widget.onQuickAction('edit'),
                        tooltip: tx(context, 'Edit', 'تعديل'),
                      ),
                      PopupMenuButton<String>(
                        icon: const Icon(Icons.more_vert_rounded, size: 18),
                        tooltip: tx(context, 'More Actions', 'المزيد'),
                        onSelected: (action) => widget.onQuickAction(action),
                        itemBuilder: (context) => [
                          PopupMenuItem(
                            value: 'open_workspace',
                            child: Row(children: [Icon(Icons.open_in_new_outlined, size: 18), const SizedBox(width: 8), Text(tx(context, 'Full Workspace', 'مساحة العمل الكاملة'))]),
                          ),
                          PopupMenuItem(
                            value: 'publish',
                            child: Row(children: [Icon(Icons.campaign_outlined, size: 18), const SizedBox(width: 8), Text(tx(context, 'Publish', 'نشر'))]),
                          ),
                          PopupMenuItem(
                            value: 'duplicate',
                            child: Row(children: [Icon(Icons.content_copy_outlined, size: 18), const SizedBox(width: 8), Text(tx(context, 'Duplicate', 'تكرار'))]),
                          ),
                          PopupMenuItem(
                            value: 'archive',
                            child: Row(children: [Icon(Icons.archive_outlined, size: 18), const SizedBox(width: 8), Text(tx(context, 'Archive', 'أرشفة'))]),
                          ),
                        ],
                      ),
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

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.stage});
  final RequisitionStage stage;

  @override
  Widget build(BuildContext context) {
    final String label;
    final Color color;
    
    switch (stage) {
      case RequisitionStage.published:
        label = tx(context, 'Published', 'منشور');
        color = context.tokens.success;
        break;
      case RequisitionStage.financeReview:
      case RequisitionStage.hrReview:
        label = tx(context, 'In Review', 'قيد المراجعة');
        color = context.tokens.warning;
        break;
      case RequisitionStage.pendingApproval:
      case RequisitionStage.directorReview:
        label = tx(context, 'Pending', 'معلق');
        color = context.tokens.info;
        break;
      case RequisitionStage.expired:
      case RequisitionStage.closed:
        label = tx(context, 'Closed', 'مغلق');
        color = context.tokens.textSecondary;
        break;
      case RequisitionStage.draft:
        label = tx(context, 'Draft', 'مسودة');
        color = context.tokens.textTertiary;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }
}

class FloatingBulkToolbar extends StatelessWidget {
  const FloatingBulkToolbar({
    super.key,
    required this.selectedCount,
    required this.onClear,
    required this.onPublish,
    required this.onExport,
    required this.onArchive,
  });

  final int selectedCount;
  final VoidCallback onClear;
  final VoidCallback onPublish;
  final VoidCallback onExport;
  final VoidCallback onArchive;

  @override
  Widget build(BuildContext context) {
    if (selectedCount == 0) return const SizedBox.shrink();

    return Center(
      child: Material(
        elevation: 12,
        shadowColor: Colors.black.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(32),
        color: Colors.black87,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(width: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '$selectedCount',
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                tx(context, 'selected', 'محدد'),
                style: const TextStyle(color: Colors.white70, fontSize: 13),
              ),
              const SizedBox(width: 16),
              Container(width: 1, height: 20, color: Colors.white24),
              const SizedBox(width: 8),
              TextButton.icon(
                onPressed: onPublish,
                icon: const Icon(Icons.campaign_outlined, color: Colors.white, size: 18),
                label: Text(tx(context, 'Publish', 'نشر'), style: const TextStyle(color: Colors.white)),
              ),
              TextButton.icon(
                onPressed: onExport,
                icon: const Icon(Icons.download_outlined, color: Colors.white, size: 18),
                label: Text(tx(context, 'Export', 'تصدير'), style: const TextStyle(color: Colors.white)),
              ),
              TextButton.icon(
                onPressed: onArchive,
                icon: const Icon(Icons.archive_outlined, color: Colors.white, size: 18),
                label: Text(tx(context, 'Archive', 'أرشفة'), style: const TextStyle(color: Colors.white)),
              ),
              const SizedBox(width: 8),
              IconButton(
                onPressed: onClear,
                icon: const Icon(Icons.close_rounded, color: Colors.white54, size: 20),
                tooltip: tx(context, 'Clear selection', 'إلغاء التحديد'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
