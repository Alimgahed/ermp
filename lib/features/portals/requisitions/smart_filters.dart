import 'package:flutter/material.dart';

import '../../../core/design_system/enterprise_tokens.dart';
import '../../../core/localization.dart';

class RequisitionSmartFilters extends StatelessWidget {
  const RequisitionSmartFilters({
    super.key,
    required this.savedView,
    required this.onSavedViewChanged,
    required this.searchController,
    required this.onQueryChanged,
    required this.onClearFilters,
    this.hasActiveFilters = false,
  });

  final String savedView;
  final ValueChanged<String> onSavedViewChanged;
  final TextEditingController searchController;
  final ValueChanged<String> onQueryChanged;
  final VoidCallback onClearFilters;
  final bool hasActiveFilters;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        border: Border.all(color: Theme.of(context).dividerColor),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 44,
                  child: TextField(
                    controller: searchController,
                    onChanged: onQueryChanged,
                    decoration: InputDecoration(
                      hintText: tx(context, 'Search requisition ID, title, department or candidate...', 'ابحث عن معرف الطلب أو المسمى أو القسم...'),
                      prefixIcon: Icon(Icons.search_rounded, color: context.tokens.textSecondary),
                      filled: true,
                      fillColor: Colors.grey.withValues(alpha: 0.05),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide.none,
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide.none,
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(color: Theme.of(context).colorScheme.primary, width: 2),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              OutlinedButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.filter_list_rounded),
                label: Text(tx(context, 'Advanced', 'متقدم')),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            child: Row(
              children: [
                _buildSavedViewChip(context, 'All Requisitions', 'كل الطلبات', Icons.layers_outlined),
                const SizedBox(width: 8),
                _buildSavedViewChip(context, 'My Requisitions', 'طلباتي', Icons.person_outline),
                const SizedBox(width: 8),
                _buildSavedViewChip(context, 'Needs Attention', 'بحاجة لانتباه', Icons.warning_amber_rounded),
                const SizedBox(width: 8),
                _buildSavedViewChip(context, 'Awaiting Approval', 'بانتظار الموافقة', Icons.fact_check_outlined),
                const SizedBox(width: 8),
                _buildSavedViewChip(context, 'Expiring Soon', 'تنتهي قريباً', Icons.timer_outlined),
                const SizedBox(width: 8),
                _buildSavedViewChip(context, 'Published', 'منشورة', Icons.campaign_outlined),
                if (hasActiveFilters) ...[
                  const SizedBox(width: 16),
                  Container(width: 1, height: 24, color: Theme.of(context).dividerColor),
                  const SizedBox(width: 16),
                  TextButton.icon(
                    onPressed: onClearFilters,
                    icon: const Icon(Icons.clear, size: 16),
                    label: Text(tx(context, 'Clear all', 'مسح الكل')),
                    style: TextButton.styleFrom(foregroundColor: context.tokens.danger),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSavedViewChip(BuildContext context, String en, String ar, IconData icon) {
    final isActive = savedView == en;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => onSavedViewChanged(en),
        borderRadius: BorderRadius.circular(16),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: isActive ? Theme.of(context).colorScheme.primary.withValues(alpha: 0.1) : Colors.transparent,
            border: Border.all(color: isActive ? Theme.of(context).colorScheme.primary.withValues(alpha: 0.5) : Theme.of(context).dividerColor),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 16,
                color: isActive ? Theme.of(context).colorScheme.primary : context.tokens.textSecondary,
              ),
              const SizedBox(width: 8),
              Text(
                tx(context, en, ar),
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: isActive ? FontWeight.bold : FontWeight.w600,
                  color: isActive ? Theme.of(context).colorScheme.primary : context.tokens.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
