import 'package:ermp/core/brand.dart';

import 'package:flutter/material.dart';
import '../../core/design_system/enterprise_tokens.dart';
import '../../core/localization.dart';
import '../../core/ui.dart';
import '../../models/domain.dart';
import '../../store/demo_store.dart';
import 'shared/journey_tracker.dart';

class OfferNegotiationWorkspace extends StatelessWidget {
  const OfferNegotiationWorkspace({super.key, required this.store});
  final DemoStore store;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    
    // In a real app we'd filter for candidates in the offer stage
    final pendingOffers = store.candidates.where((c) => c.stage == ApplicationStage.offer).toList();

    return Scaffold(
      backgroundColor: t.canvas,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            PageHeader(
              eyebrow: tx(context, 'Talent Acquisition', 'استقطاب المواهب'),
              contextLabel: tx(context, 'Offer Management', 'إدارة العروض'),
              title: tx(context, 'Pending Offers', 'العروض المعلقة'),
              subtitle: tx(
                context,
                'Generate, negotiate, and track employment offers.',
                'إنشاء التفاوض وتتبع عروض العمل.',
              ),
              trailing: const DemoBadge(),
            ),
            const SizedBox(height: 24),
            JourneyTracker(
              stages: const [
                'Draft Offer',
                'Compensation Approval',
                'Sent to Candidate',
                'Negotiation',
                'Accepted',
              ],
              currentStageIndex: 2, // Example
              entityName: 'Standard Offer Process',
            ),
            const SizedBox(height: 32),
            if (pendingOffers.isEmpty)
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(32.0),
                  child: Text(
                    tx(context, 'No pending offers.', 'لا توجد عروض معلقة.'),
                    style: TextStyle(color: t.textSecondary),
                  ),
                ),
              )
            else
              ...pendingOffers.map((candidate) => _buildOfferCard(context, candidate)),
          ],
        ),
      ),
    );
  }

  Widget _buildOfferCard(BuildContext context, Candidate candidate) {
    final t = context.tokens;
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 0,
      shape: RoundedRectangleBorder(
        side: BorderSide(color: t.borderSubtle),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: Brand.teal.withValues(alpha: 0.1),
                      child: Text(candidate.name[0], style: TextStyle(color: Brand.teal, fontWeight: FontWeight.bold)),
                    ),
                    const SizedBox(width: 16),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(candidate.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                        Text(candidate.department, style: TextStyle(color: t.textSecondary)),
                      ],
                    ),
                  ],
                ),
                Chip(
                  label: Text(tx(context, 'Sent to Candidate', 'تم الإرسال للمرشح')),
                  backgroundColor: t.warning.withValues(alpha: 0.1),
                  labelStyle: TextStyle(color: t.warning, fontWeight: FontWeight.bold),
                  side: BorderSide.none,
                )
              ],
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                _buildOfferDetail(context, Icons.attach_money, 'Base Salary', '180,000 EGP / year'),
                const SizedBox(width: 32),
                _buildOfferDetail(context, Icons.medical_services, 'Benefits', 'Standard Medical + Family'),
                const SizedBox(width: 32),
                _buildOfferDetail(context, Icons.calendar_today, 'Target Start', '1 Oct 2026'),
              ],
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                OutlinedButton(
                  onPressed: () {},
                  child: Text(tx(context, 'View Document', 'عرض المستند')),
                ),
                const SizedBox(width: 12),
                FilledButton(
                  onPressed: () {},
                  style: FilledButton.styleFrom(backgroundColor: Brand.teal),
                  child: Text(tx(context, 'Log Negotiation', 'تسجيل التفاوض')),
                ),
              ],
            )
          ],
        ),
      ),
    );
  }

  Widget _buildOfferDetail(BuildContext context, IconData icon, String label, String value) {
    final t = context.tokens;
    return Row(
      children: [
        Icon(icon, size: 16, color: t.textTertiary),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: TextStyle(color: t.textTertiary, fontSize: 12)),
            Text(value, style: TextStyle(color: t.textPrimary, fontWeight: FontWeight.bold)),
          ],
        ),
      ],
    );
  }
}
