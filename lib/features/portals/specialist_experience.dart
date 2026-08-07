import 'package:flutter/material.dart';

import '../../core/brand.dart';
import '../../core/design_system/enterprise_tokens.dart';
import '../../core/design_system/document_surface.dart';
import '../../core/localization.dart';
import '../../core/ui.dart';
import '../../models/domain.dart';
import '../../store/demo_store.dart';

/// Fixed platform mocks use this paper surface so their native light UI stays
/// legible when the host application switches to dark mode.
const _socialPreviewPaper = Color(0xfffffefe);

/// Copy that is deliberately local to this presentation-only file. The
/// product dictionary covers the common labels; these strings keep new visual
/// treatment genuinely bilingual without changing the global localization or
/// business layers.
String _sx(BuildContext context, String english, String arabic) =>
    tx(context, english, arabic);

Color _sxTone(BuildContext context, Color requested) {
  if (requested == Brand.danger) return context.tokens.danger;
  if (requested == Brand.warning || requested == Brand.gold) {
    return context.tokens.warning;
  }
  if (requested == Brand.success) return context.tokens.success;
  if (requested == Brand.blue || requested == Brand.teal) {
    return context.tokens.info;
  }
  return requested;
}

/// Shared, action-first frame for specialist workspaces. It keeps the screen
/// hierarchy consistent while leaving all canonical data and commands in
/// [DemoStore].
class _SpecialistHeader extends StatelessWidget {
  const _SpecialistHeader({
    required this.eyebrow,
    required this.path,
    required this.title,
    required this.subtitle,
    this.primaryLabel,
    this.primaryIcon,
    this.onPrimary,
    this.secondaryLabel,
    this.secondaryIcon,
    this.onSecondary,
  });

  final String eyebrow;
  final String path;
  final String title;
  final String subtitle;
  final String? primaryLabel;
  final IconData? primaryIcon;
  final VoidCallback? onPrimary;
  final String? secondaryLabel;
  final IconData? secondaryIcon;
  final VoidCallback? onSecondary;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 16),
    child: LayoutBuilder(
      builder: (context, box) {
        final compact = box.maxWidth < 720;
        final heading = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              enterpriseTx(context, path),
              style: TextStyle(
                fontSize: 12,
                color: context.tokens.textTertiary,
              ),
            ),
            const SizedBox(height: 13),
            Text(
              Directionality.of(context) == TextDirection.rtl
                  ? enterpriseTx(context, eyebrow)
                  : enterpriseTx(context, eyebrow).toUpperCase(),
              style: TextStyle(
                fontSize: 11,
                letterSpacing: Directionality.of(context) == TextDirection.rtl
                    ? 0
                    : .9,
                fontWeight: FontWeight.w800,
                color: context.tokens.info,
              ),
            ),
            const SizedBox(height: 6),
            Semantics(
              header: true,
              child: Text(
                enterpriseTx(context, title),
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  color: context.tokens.textPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(height: 5),
            Text(
              enterpriseTx(context, subtitle),
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: context.tokens.textSecondary,
              ),
            ),
          ],
        );
        final actions = Wrap(
          spacing: 8,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            const DemoBadge(),
            if (secondaryLabel != null)
              OutlinedButton.icon(
                onPressed: onSecondary,
                icon: Icon(
                  secondaryIcon ?? Icons.open_in_new_outlined,
                  size: 18,
                ),
                label: Text(enterpriseTx(context, secondaryLabel!)),
              ),
            if (primaryLabel != null)
              FilledButton.icon(
                onPressed: onPrimary,
                icon: Icon(primaryIcon ?? Icons.add_rounded, size: 18),
                label: Text(enterpriseTx(context, primaryLabel!)),
              ),
          ],
        );
        return compact
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [heading, const SizedBox(height: 14), actions],
              )
            : Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(child: heading),
                  const SizedBox(width: 18),
                  actions,
                ],
              );
      },
    ),
  );
}

/// A local panel with the tokenized surface and tighter enterprise density
/// required by data-dense operational workspaces.
class _SpecialistPanel extends StatelessWidget {
  const _SpecialistPanel({
    required this.title,
    required this.child,
    this.subtitle,
    this.action,
    this.padding = const EdgeInsets.all(16),
    this.semanticLabel,
  });

  final String title;
  final String? subtitle;
  final Widget child;
  final Widget? action;
  final EdgeInsets padding;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    label: semanticLabel ?? enterpriseTx(context, title),
    child: Container(
      decoration: BoxDecoration(
        color: context.tokens.surfaceBase,
        border: Border.all(color: context.tokens.borderSubtle),
        borderRadius: BorderRadius.circular(EnterpriseRadius.panel),
      ),
      child: Padding(
        padding: padding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Semantics(
                        header: true,
                        child: Text(
                          enterpriseTx(context, title),
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(
                                color: context.tokens.textPrimary,
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                      ),
                      if (subtitle != null) ...[
                        const SizedBox(height: 3),
                        Text(
                          enterpriseTx(context, subtitle!),
                          style: TextStyle(
                            fontSize: 13,
                            color: context.tokens.textSecondary,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                if (action != null) ...[const SizedBox(width: 12), action!],
              ],
            ),
            const SizedBox(height: 14),
            child,
          ],
        ),
      ),
    ),
  );
}

class _SpecialistMetric {
  const _SpecialistMetric({
    required this.label,
    required this.value,
    required this.detail,
    required this.icon,
    required this.color,
    this.onTap,
  });

  final String label;
  final String value;
  final String detail;
  final IconData icon;
  final Color color;
  final VoidCallback? onTap;
}

class _SpecialistMetricStrip extends StatelessWidget {
  const _SpecialistMetricStrip({required this.items});
  final List<_SpecialistMetric> items;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final connected = box.maxWidth >= 700;
      if (!connected) {
        return Wrap(
          spacing: 10,
          runSpacing: 10,
          children: items
              .map(
                (item) => SizedBox(width: 210, child: _MetricCell(item: item)),
              )
              .toList(growable: false),
        );
      }
      return Container(
        decoration: BoxDecoration(
          color: context.tokens.surfaceBase,
          border: Border.all(color: context.tokens.borderSubtle),
          borderRadius: BorderRadius.circular(EnterpriseRadius.panel),
        ),
        child: Row(
          children: [
            for (var index = 0; index < items.length; index++)
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    border: index == items.length - 1
                        ? null
                        : BorderDirectional(
                            end: BorderSide(color: context.tokens.borderSubtle),
                          ),
                  ),
                  child: _MetricCell(item: items[index], connected: true),
                ),
              ),
          ],
        ),
      );
    },
  );
}

class _MetricCell extends StatelessWidget {
  const _MetricCell({required this.item, this.connected = false});
  final _SpecialistMetric item;
  final bool connected;

  @override
  Widget build(BuildContext context) {
    final color = _sxTone(context, item.color);
    return Semantics(
      button: item.onTap != null,
      label:
          '${enterpriseTx(context, item.label)}: ${item.value}. ${enterpriseTx(context, item.detail)}',
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: item.onTap,
          borderRadius: BorderRadius.circular(EnterpriseRadius.control),
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(14, 13, 12, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Container(
                      width: 29,
                      height: 29,
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: .13),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(item.icon, color: color, size: 17),
                    ),
                    const Spacer(),
                    if (item.onTap != null)
                      Icon(
                        Icons.arrow_outward_rounded,
                        size: 16,
                        color: context.tokens.textTertiary,
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  item.value,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: context.tokens.textPrimary,
                    fontWeight: FontWeight.w700,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  enterpriseTx(context, item.label),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    color: context.tokens.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  enterpriseTx(context, item.detail),
                  maxLines: connected ? 1 : 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    color: context.tokens.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SpecialistDataDisclosure extends StatelessWidget {
  const _SpecialistDataDisclosure({this.label});
  final String? label;

  @override
  Widget build(BuildContext context) => Semantics(
    label: _sx(
      context,
      'Demonstration data disclosure',
      'إفصاح بيانات تجريبية',
    ),
    child: Padding(
      padding: const EdgeInsets.only(top: 14),
      child: Row(
        children: [
          Icon(
            Icons.info_outline_rounded,
            size: 15,
            color: context.tokens.textTertiary,
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              label ??
                  _sx(
                    context,
                    'This workspace uses in-memory demonstration data. External services are not contacted.',
                    'تستخدم هذه المساحة بيانات تجريبية داخل الذاكرة. لا يتم الاتصال بخدمات خارجية.',
                  ),
              style: TextStyle(
                fontSize: 12,
                color: context.tokens.textTertiary,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

/// Specialist HR and governance workspaces. These deliberately consume the
/// same in-memory [DemoStore] as the rest of the demo; they introduce no new
/// domain decisions or external integrations.

class EnterprisePublishingWorkspace extends StatefulWidget {
  const EnterprisePublishingWorkspace({super.key, required this.store});

  final DemoStore store;

  @override
  State<EnterprisePublishingWorkspace> createState() =>
      _EnterprisePublishingWorkspaceState();
}

class _EnterprisePublishingWorkspaceState
    extends State<EnterprisePublishingWorkspace> {
  String? requisitionId;
  String selectedChannel = 'Career Site';

  @override
  Widget build(BuildContext context) {
    final requisitions = widget.store.requisitions
        .where((item) => item.stage != RequisitionStage.closed)
        .toList();
    if (requisitions.isEmpty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _SpecialistHeader(
            eyebrow: 'Campaign publishing',
            path: 'HR & Recruitment / Publishing',
            title: 'Publishing studio',
            subtitle:
                'Prepare channel-native vacancy communications and monitor attributable demand.',
          ),
          _SpecialistPanel(
            title: _sx(
              context,
              'No active vacancy campaigns',
              'لا توجد حملات وظائف نشطة',
            ),
            child: EmptyState(
              title: _sx(
                context,
                'Nothing is ready to publish',
                'لا يوجد ما هو جاهز للنشر',
              ),
              message: _sx(
                context,
                'Create or approve a requisition to prepare a channel-native campaign preview.',
                'أنشئ أو اعتمد طلب توظيف لإعداد معاينة حملة متوافقة مع القنوات.',
              ),
            ),
          ),
          const _SpecialistDataDisclosure(),
        ],
      );
    }
    requisitionId ??= requisitions
        .firstWhere(
          (item) => item.stage == RequisitionStage.published,
          orElse: () => requisitions.first,
        )
        .id;
    final job = requisitions.firstWhere(
      (item) => item.id == requisitionId,
      orElse: () => requisitions.first,
    );
    final published = job.stage == RequisitionStage.published;
    final channels = widget.store.channels;
    final selectedMetric = channels.firstWhere(
      (metric) => metric.channel == selectedChannel,
      orElse: () => channels.first,
    );
    final views = channels.fold<int>(0, (sum, item) => sum + item.views);
    final clicks = channels.fold<int>(0, (sum, item) => sum + item.clicks);
    final applications = channels.fold<int>(
      0,
      (sum, item) => sum + item.applications,
    );
    final conversion = clicks == 0 ? 0 : applications / clicks;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SpecialistHeader(
          eyebrow: 'Campaign publishing',
          path: 'HR & Recruitment / Publishing',
          title: 'Publishing studio',
          subtitle:
              'Prepare channel-native vacancy communications and monitor attributable demand.',
          secondaryLabel: 'View journey',
          secondaryIcon: Icons.account_tree_outlined,
          onSecondary: () => _toast(
            context,
            _sx(
              context,
              '${selectedMetric.channel} source journey opened · DEMO / MOCK',
              'تم فتح رحلة مصدر ${selectedMetric.channel} · تجريبي',
            ),
          ),
          primaryLabel: published ? 'Campaign published' : 'Publish campaign',
          primaryIcon: Icons.publish_outlined,
          onPrimary: published
              ? null
              : () {
                  widget.store.approveAndPublish(job);
                  _toast(
                    context,
                    _sx(
                      context,
                      '${job.title} published to four mock channels',
                      'تم نشر ${job.title} على أربع قنوات تجريبية',
                    ),
                  );
                },
        ),
        _SpecialistMetricStrip(
          items: [
            _SpecialistMetric(
              label: _sx(context, 'Campaign reach', 'وصول الحملة'),
              value: MaterialLocalizations.of(context).formatDecimal(views),
              detail: _sx(
                context,
                'views across four channels',
                'مشاهدة عبر أربع قنوات',
              ),
              icon: Icons.visibility_outlined,
              color: Brand.blue,
            ),
            _SpecialistMetric(
              label: _sx(context, 'Intent signals', 'إشارات الاهتمام'),
              value: MaterialLocalizations.of(context).formatDecimal(clicks),
              detail: _sx(
                context,
                'tracked source clicks',
                'نقرات مصدر متتبعة',
              ),
              icon: Icons.ads_click_outlined,
              color: Brand.teal,
            ),
            _SpecialistMetric(
              label: _sx(context, 'Applications', 'الطلبات'),
              value: MaterialLocalizations.of(
                context,
              ).formatDecimal(applications),
              detail: _sx(
                context,
                'attributed to campaign activity',
                'منسوبة إلى نشاط الحملة',
              ),
              icon: Icons.description_outlined,
              color: Brand.success,
            ),
            _SpecialistMetric(
              label: _sx(context, 'Click conversion', 'تحويل النقرات'),
              value: '${(conversion * 100).toStringAsFixed(1)}%',
              detail: _sx(
                context,
                'application per source click',
                'طلب لكل نقرة مصدر',
              ),
              icon: Icons.trending_up_outlined,
              color: Brand.gold,
            ),
          ],
        ),
        const SizedBox(height: 16),
        LayoutBuilder(
          builder: (context, box) {
            final contextRail = _SpecialistPanel(
              title: 'Campaign context',
              subtitle: '${job.id} · ${job.department}',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  DropdownButtonFormField<String>(
                    key: ValueKey(requisitionId),
                    initialValue: requisitionId,
                    isExpanded: true,
                    decoration: InputDecoration(
                      isDense: true,
                      labelText: enterpriseTx(context, 'Vacancy campaign'),
                    ),
                    items: requisitions
                        .map(
                          (item) => DropdownMenuItem(
                            value: item.id,
                            child: Text(
                              '${item.id} · ${item.title}',
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (value) => setState(() => requisitionId = value),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    '${job.location} · ${job.salary}',
                    style: TextStyle(
                      fontSize: 13,
                      color: context.tokens.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  StatusPill(
                    published ? 'Published' : job.stage.label,
                    published ? Brand.success : Brand.warning,
                  ),
                  const Divider(height: 28),
                  _ReadinessRow(
                    'Approval route complete',
                    published || job.stage == RequisitionStage.hrReview,
                  ),
                  const _ReadinessRow('Role copy prepared', true),
                  const _ReadinessRow('Tracking source configured', true),
                  const _ReadinessRow('Campaign creative review', false),
                  const SizedBox(height: 6),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: published
                          ? null
                          : () {
                              widget.store.approveAndPublish(job);
                              _toast(
                                context,
                                _sx(
                                  context,
                                  '${job.title} published to four mock channels',
                                  'تم نشر ${job.title} على أربع قنوات تجريبية',
                                ),
                              );
                            },
                      icon: Icon(
                        published
                            ? Icons.check_circle_outline_rounded
                            : Icons.publish_outlined,
                      ),
                      label: Text(
                        enterpriseTx(
                          context,
                          published ? 'Campaign published' : 'Publish campaign',
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  _SpecialistDataDisclosure(
                    label: _sx(
                      context,
                      'Campaign delivery, social posting, and source tracking are DEMO / MOCK only.',
                      'تسليم الحملة والنشر الاجتماعي وتتبع المصدر تجريبية فقط.',
                    ),
                  ),
                ],
              ),
            );
            final previews = _SpecialistPanel(
              title: 'Channel previews',
              subtitle:
                  'Native-style mock previews · no external publishing occurs',
              child: DefaultTabController(
                length: 4,
                child: Column(
                  children: [
                    TabBar(
                      isScrollable: true,
                      tabAlignment: TabAlignment.start,
                      onTap: (index) => setState(() {
                        selectedChannel = const [
                          'Career Site',
                          'LinkedIn',
                          'Facebook',
                          'Instagram',
                        ][index];
                      }),
                      tabs: [
                        Tab(text: enterpriseTx(context, 'Career Site')),
                        Tab(text: enterpriseTx(context, 'LinkedIn')),
                        Tab(text: enterpriseTx(context, 'Facebook')),
                        Tab(text: enterpriseTx(context, 'Instagram')),
                      ],
                    ),
                    const SizedBox(height: 18),
                    SizedBox(
                      height: 372,
                      child: TabBarView(
                        children: [
                          _NativePost(channel: 'Career Site', job: job),
                          _NativePost(channel: 'LinkedIn', job: job),
                          _NativePost(channel: 'Facebook', job: job),
                          _NativePost(channel: 'Instagram', job: job),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );

            return box.maxWidth >= 960
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 4, child: contextRail),
                      const SizedBox(width: 16),
                      Expanded(flex: 8, child: previews),
                    ],
                  )
                : Column(
                    children: [
                      contextRail,
                      const SizedBox(height: 16),
                      previews,
                    ],
                  );
          },
        ),
        const SizedBox(height: 16),
        LayoutBuilder(
          builder: (context, box) {
            final performance = _PublishingPerformancePanel(
              metrics: channels,
              selectedChannel: selectedChannel,
              published: published,
              onSelected: (channel) =>
                  setState(() => selectedChannel = channel),
            );
            final journey = _PublishingJourneyPanel(metric: selectedMetric);
            return box.maxWidth >= 960
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 8, child: performance),
                      const SizedBox(width: 16),
                      Expanded(flex: 4, child: journey),
                    ],
                  )
                : Column(
                    children: [
                      performance,
                      const SizedBox(height: 16),
                      journey,
                    ],
                  );
          },
        ),
        const _SpecialistDataDisclosure(),
      ],
    );
  }
}

class _JourneyStep extends StatelessWidget {
  const _JourneyStep(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(value, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 3),
        Text(
          label,
          style: TextStyle(fontSize: 12, color: context.tokens.textSecondary),
        ),
      ],
    ),
  );
}

class _PublishingPerformancePanel extends StatelessWidget {
  const _PublishingPerformancePanel({
    required this.metrics,
    required this.selectedChannel,
    required this.published,
    required this.onSelected,
  });

  final List<ChannelMetric> metrics;
  final String selectedChannel;
  final bool published;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) => _SpecialistPanel(
    title: 'Channel performance',
    subtitle:
        'Last 30 days · views → clicks → applications · source: DEMO / MOCK',
    action: TextButton.icon(
      onPressed: () => _toast(
        context,
        _sx(
          context,
          'Publishing analytics are synchronized with the executive dashboard · DEMO / MOCK',
          'تحليلات النشر متزامنة مع لوحة الإدارة التنفيذية · تجريبي',
        ),
      ),
      icon: const Icon(Icons.open_in_new_rounded, size: 17),
      label: Text(_sx(context, 'Analytics', 'التحليلات')),
    ),
    child: LayoutBuilder(
      builder: (context, box) {
        if (metrics.isEmpty) {
          return EmptyState(
            title: _sx(
              context,
              'No channel measurements',
              'لا توجد قياسات للقنوات',
            ),
            message: _sx(
              context,
              'Publish a campaign to populate the mock source-performance feed.',
              'انشر حملة لملء مصدر أداء القنوات التجريبي.',
            ),
          );
        }
        return box.maxWidth >= 720
            ? SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  headingTextStyle: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: context.tokens.textTertiary,
                  ),
                  columns: [
                    DataColumn(label: Text(enterpriseTx(context, 'CHANNEL'))),
                    DataColumn(label: Text(enterpriseTx(context, 'STATUS'))),
                    DataColumn(label: Text(enterpriseTx(context, 'VIEWS'))),
                    DataColumn(label: Text(enterpriseTx(context, 'CLICKS'))),
                    DataColumn(
                      label: Text(enterpriseTx(context, 'APPLICATIONS')),
                    ),
                    DataColumn(
                      label: Text(enterpriseTx(context, 'CONVERSION')),
                    ),
                    DataColumn(label: Text(enterpriseTx(context, 'ACTION'))),
                  ],
                  rows: metrics
                      .map(
                        (metric) => DataRow(
                          selected: selectedChannel == metric.channel,
                          onSelectChanged: (_) => onSelected(metric.channel),
                          cells: [
                            DataCell(
                              Text(
                                enterpriseTx(context, metric.channel),
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            DataCell(
                              StatusPill(
                                published ? 'Published' : 'Pending',
                                published ? Brand.success : Brand.warning,
                              ),
                            ),
                            DataCell(_TabularText('${metric.views}')),
                            DataCell(_TabularText('${metric.clicks}')),
                            DataCell(_TabularText('${metric.applications}')),
                            DataCell(
                              _TabularText(
                                '${(metric.conversion * 100).toStringAsFixed(1)}%',
                              ),
                            ),
                            DataCell(
                              TextButton(
                                onPressed: () => onSelected(metric.channel),
                                child: Text(
                                  enterpriseTx(context, 'View journey'),
                                ),
                              ),
                            ),
                          ],
                        ),
                      )
                      .toList(growable: false),
                ),
              )
            : Column(
                children: metrics
                    .map(
                      (metric) => _PublishingPerformanceRow(
                        metric: metric,
                        selected: selectedChannel == metric.channel,
                        published: published,
                        onTap: () => onSelected(metric.channel),
                      ),
                    )
                    .toList(growable: false),
              );
      },
    ),
  );
}

class _PublishingPerformanceRow extends StatelessWidget {
  const _PublishingPerformanceRow({
    required this.metric,
    required this.selected,
    required this.published,
    required this.onTap,
  });

  final ChannelMetric metric;
  final bool selected;
  final bool published;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    label: _sx(
      context,
      '${metric.channel}: ${metric.views} views, ${metric.clicks} clicks, ${metric.applications} applications.',
      '${metric.channel}: ${metric.views} مشاهدة، ${metric.clicks} نقرة، ${metric.applications} طلب.',
    ),
    child: Material(
      color: selected
          ? context.tokens.info.withValues(alpha: .08)
          : context.tokens.surfaceSubtle,
      borderRadius: BorderRadius.circular(EnterpriseRadius.control),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(EnterpriseRadius.control),
        child: Container(
          margin: const EdgeInsets.only(bottom: 6),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            border: Border.all(
              color: selected
                  ? context.tokens.info
                  : context.tokens.borderSubtle,
            ),
            borderRadius: BorderRadius.circular(EnterpriseRadius.control),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      enterpriseTx(context, metric.channel),
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  StatusPill(
                    published ? 'Published' : 'Pending',
                    published ? Brand.success : Brand.warning,
                  ),
                ],
              ),
              const SizedBox(height: 9),
              Row(
                children: [
                  _JourneyStep(
                    enterpriseTx(context, 'VIEWS'),
                    MaterialLocalizations.of(
                      context,
                    ).formatDecimal(metric.views),
                  ),
                  _JourneyStep(
                    enterpriseTx(context, 'CLICKS'),
                    MaterialLocalizations.of(
                      context,
                    ).formatDecimal(metric.clicks),
                  ),
                  _JourneyStep(
                    enterpriseTx(context, 'APPLICATIONS'),
                    MaterialLocalizations.of(
                      context,
                    ).formatDecimal(metric.applications),
                  ),
                  _JourneyStep(
                    enterpriseTx(context, 'CONVERSION'),
                    '${(metric.conversion * 100).toStringAsFixed(1)}%',
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _PublishingJourneyPanel extends StatelessWidget {
  const _PublishingJourneyPanel({required this.metric});
  final ChannelMetric metric;

  @override
  Widget build(BuildContext context) {
    final interviewCount = (metric.applications * .25).round();
    final offerCount = (interviewCount * .31).round();
    final steps = <(String, String, int)>[
      ('Job view', 'مشاهدة الوظيفة', metric.views),
      ('Click', 'نقرة', metric.clicks),
      ('Application', 'طلب', metric.applications),
      ('Interview', 'مقابلة', interviewCount),
      ('Offer', 'عرض', offerCount),
    ];
    return _SpecialistPanel(
      title:
          '${enterpriseTx(context, metric.channel)} · ${enterpriseTx(context, 'source journey')}',
      subtitle:
          'Channel selection is shared with the analytics view · DEMO / MOCK',
      child: Column(
        children: [
          for (var index = 0; index < steps.length; index++)
            _PublishingJourneyRow(
              label: _sx(context, steps[index].$1, steps[index].$2),
              value: steps[index].$3,
              maximum: metric.views,
              terminal: index == steps.length - 1,
            ),
        ],
      ),
    );
  }
}

class _PublishingJourneyRow extends StatelessWidget {
  const _PublishingJourneyRow({
    required this.label,
    required this.value,
    required this.maximum,
    required this.terminal,
  });
  final String label;
  final int value;
  final int maximum;
  final bool terminal;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Column(
        children: [
          Container(
            width: 18,
            height: 18,
            decoration: BoxDecoration(
              color: context.tokens.info.withValues(alpha: .12),
              shape: BoxShape.circle,
              border: Border.all(color: context.tokens.info),
            ),
            child: Icon(
              Icons.check_rounded,
              size: 12,
              color: context.tokens.info,
            ),
          ),
          if (!terminal)
            Container(width: 1, height: 27, color: context.tokens.borderStrong),
        ],
      ),
      const SizedBox(width: 9),
      Expanded(
        child: Padding(
          padding: const EdgeInsets.only(top: 1),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      label,
                      style: TextStyle(
                        fontSize: 13,
                        color: context.tokens.textPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Text(
                    MaterialLocalizations.of(context).formatDecimal(value),
                    style: const TextStyle(
                      fontSize: 13,
                      fontFeatures: [FontFeature.tabularFigures()],
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 5),
              ClipRRect(
                borderRadius: BorderRadius.circular(99),
                child: LinearProgressIndicator(
                  value: maximum == 0 ? 0 : value / maximum,
                  minHeight: 4,
                  color: context.tokens.info,
                  backgroundColor: context.tokens.surfaceStrong,
                ),
              ),
            ],
          ),
        ),
      ),
    ],
  );
}

class _ReadinessRow extends StatelessWidget {
  const _ReadinessRow(this.label, this.complete);

  final String label;
  final bool complete;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Row(
      children: [
        Icon(
          complete ? Icons.check_circle : Icons.error_outline,
          color: complete ? Brand.success : Brand.warning,
          size: 18,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            enterpriseTx(context, label),
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
          ),
        ),
      ],
    ),
  );
}

class _NativePost extends StatelessWidget {
  const _NativePost({required this.channel, required this.job});

  final String channel;
  final Requisition job;

  @override
  Widget build(BuildContext context) {
    if (channel == 'Career Site') return _CareerSitePreview(job: job);
    if (channel == 'LinkedIn') return _LinkedInPreview(job: job);
    if (channel == 'Facebook') return _FacebookPreview(job: job);
    final color = {
      'Career Site': Brand.teal,
      'LinkedIn': const Color(0xff0a66c2),
      'Facebook': const Color(0xff1877f2),
      'Instagram': const Color(0xffc13584),
    }[channel]!;

    if (channel == 'Instagram') {
      return Center(
        child: AspectRatio(
          aspectRatio: .9,
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              border: Border.all(color: color.withValues(alpha: .35)),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 15,
                      backgroundColor: color,
                      child: const Icon(
                        Icons.health_and_safety,
                        color: Colors.white,
                        size: 17,
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      '57357',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const Spacer(),
                    const Icon(Icons.more_horiz),
                  ],
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: Container(
                    color: Brand.gold.withValues(alpha: .15),
                    child: Center(
                      child: Icon(
                        Icons.favorite_outline,
                        color: color,
                        size: 58,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  '${enterpriseTx(context, 'We are hiring:')} ${job.title}',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 4),
                Text(
                  '#57357 #Healthcare #Hiring',
                  style: TextStyle(fontSize: 12, color: color),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .04),
        border: Border.all(color: color.withValues(alpha: .25)),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: color,
                child: const Icon(
                  Icons.health_and_safety,
                  color: Colors.white,
                  size: 20,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      channel == 'Career Site'
                          ? '57357 Careers'
                          : 'Children’s Cancer Hospital Egypt 57357',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    Text(
                      channel == 'LinkedIn'
                          ? '12,450 followers · Sponsored'
                          : 'Healthcare careers · DEMO / MOCK',
                      style: const TextStyle(fontSize: 11, color: Brand.slate),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.more_horiz),
            ],
          ),
          const SizedBox(height: 18),
          Text(
            'Join our mission as a ${job.title}',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 7),
          Text('${job.department} · ${job.location} · ${job.salary}'),
          const SizedBox(height: 12),
          Text(
            'Help us create a better future for every child. Explore the role, qualifications, and application process.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const Spacer(),
          Wrap(
            spacing: 10,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              FilledButton(
                onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      tx(
                        context,
                        'Candidate destination preview opened · DEMO / MOCK',
                        'تم فتح معاينة وجهة المرشح · تجريبي / محاكاة',
                      ),
                    ),
                  ),
                ),
                style: FilledButton.styleFrom(backgroundColor: color),
                child: Text(tx(context, 'View opportunity', 'عرض الفرصة')),
              ),
              Text(
                '#57357 #Healthcare',
                style: TextStyle(
                  fontSize: 12,
                  color: color,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CareerSitePreview extends StatelessWidget {
  const _CareerSitePreview({required this.job});

  final Requisition job;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      border: Border.all(color: Brand.teal.withValues(alpha: .35)),
      borderRadius: BorderRadius.circular(8),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            BrandLogo(size: 30),
            SizedBox(width: 8),
            Text(
              _sx(context, '57357 CAREERS', 'وظائف 57357'),
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: Brand.navy,
              ),
            ),
            Spacer(),
            DemoBadge(),
          ],
        ),
        const Divider(height: 28),
        Text(job.title, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 8),
        Text(
          '${job.department} · ${job.location} · ${job.salary}',
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 14),
        const Text(
          'Make a difference every day through expert, compassionate care. Review the role profile and apply through the secure career experience.',
        ),
        const Spacer(),
        Row(
          children: [
            FilledButton(
              onPressed: () => _toast(
                context,
                'Career Site role detail opened · DEMO / MOCK',
              ),
              child: Text(enterpriseTx(context, 'View role details')),
            ),
            const SizedBox(width: 12),
            Text(
              enterpriseTx(context, 'Posted today · Source ID: CS-57357'),
              style: const TextStyle(fontSize: 11, color: Brand.slate),
            ),
          ],
        ),
      ],
    ),
  );
}

class _LinkedInPreview extends StatelessWidget {
  const _LinkedInPreview({required this.job});

  final Requisition job;

  @override
  Widget build(BuildContext context) => DefaultTextStyle.merge(
    style: const TextStyle(color: Brand.ink),
    child: IconTheme.merge(
      data: const IconThemeData(color: Brand.ink),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xfff7f9fb),
          border: Border.all(
            color: const Color(0xff0a66c2).withValues(alpha: .35),
          ),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const CircleAvatar(
                  radius: 19,
                  backgroundColor: Color(0xff0a66c2),
                  child: Icon(
                    Icons.health_and_safety,
                    color: Colors.white,
                    size: 21,
                  ),
                ),
                const SizedBox(width: 9),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Children’s Cancer Hospital Egypt 57357',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                      Text(
                        '12,450 followers · Promoted',
                        style: TextStyle(fontSize: 11, color: Brand.slate),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.more_horiz),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              'We’re growing our ${job.department} team. Join us as a ${job.title} and help create a better future for every child.',
            ),
            const SizedBox(height: 14),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              color: _socialPreviewPaper,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    job.title,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${job.location} · ${job.salary}',
                    style: const TextStyle(fontSize: 12),
                  ),
                  const SizedBox(height: 12),
                  FilledButton.tonal(
                    onPressed: () => _toast(
                      context,
                      'LinkedIn destination opened · DEMO / MOCK',
                    ),
                    child: Text(enterpriseTx(context, 'View job')),
                  ),
                ],
              ),
            ),
            const Spacer(),
            const Divider(),
            const Row(
              children: [
                Icon(Icons.thumb_up_alt_outlined, size: 16),
                SizedBox(width: 6),
                Text('124'),
                Spacer(),
                Text(
                  '18 comments · 9 reposts',
                  style: TextStyle(fontSize: 11, color: Brand.slate),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}

class _FacebookPreview extends StatelessWidget {
  const _FacebookPreview({required this.job});

  final Requisition job;

  @override
  Widget build(BuildContext context) => DefaultTextStyle.merge(
    style: const TextStyle(color: Brand.ink),
    child: IconTheme.merge(
      data: const IconThemeData(color: Brand.ink),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xfff0f2f5),
          border: Border.all(
            color: const Color(0xff1877f2).withValues(alpha: .35),
          ),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const CircleAvatar(
                  radius: 18,
                  backgroundColor: Color(0xff1877f2),
                  child: Icon(
                    Icons.health_and_safety,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 9),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '57357 Careers',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                      Text(
                        '2h · Public · DEMO / MOCK',
                        style: TextStyle(fontSize: 11, color: Brand.slate),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.more_horiz),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              'A career with purpose is waiting. We are hiring a ${job.title} in ${job.location}.',
            ),
            const SizedBox(height: 12),
            Expanded(
              child: Container(
                width: double.infinity,
                color: Brand.gold.withValues(alpha: .18),
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.favorite_outline,
                        size: 48,
                        color: Brand.teal,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        job.title,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          color: Brand.navy,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(11),
              color: _socialPreviewPaper,
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      '57357.org/careers',
                      style: const TextStyle(fontSize: 11, color: Brand.slate),
                    ),
                  ),
                  OutlinedButton(
                    onPressed: () => _toast(
                      context,
                      'Facebook destination opened · DEMO / MOCK',
                    ),
                    child: Text(enterpriseTx(context, 'Learn more')),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Text(
                  enterpriseTx(context, 'Like'),
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                Text(
                  enterpriseTx(context, 'Comment'),
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                Text(
                  enterpriseTx(context, 'Share'),
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}

class EnterpriseOffersWorkspace extends StatefulWidget {
  const EnterpriseOffersWorkspace({super.key, required this.store});

  final DemoStore store;

  @override
  State<EnterpriseOffersWorkspace> createState() =>
      _EnterpriseOffersWorkspaceState();
}

class _EnterpriseOffersWorkspaceState extends State<EnterpriseOffersWorkspace> {
  Candidate? selected;

  List<Candidate> get _queue {
    final sentOrHired = widget.store.candidates
        .where(
          (candidate) =>
              candidate.stage == ApplicationStage.offer ||
              candidate.stage == ApplicationStage.hired,
        )
        .take(3)
        .toList();
    final draft = widget.store.candidates.firstWhere(
      (candidate) => candidate.stage == ApplicationStage.shortlisted,
      orElse: () => widget.store.candidates.first,
    );
    if (!sentOrHired.any((candidate) => candidate.id == draft.id)) {
      sentOrHired.insert(0, draft);
    }
    return sentOrHired.take(4).toList();
  }

  @override
  Widget build(BuildContext context) {
    final queue = _queue;
    if (queue.isEmpty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _SpecialistHeader(
            eyebrow: 'Offer operations',
            path: 'HR & Recruitment / Offers',
            title: 'Offers and onboarding',
            subtitle:
                'Control offer approvals, response windows, and onboarding readiness.',
          ),
          _SpecialistPanel(
            title: _sx(
              context,
              'No offer records in scope',
              'لا توجد سجلات عروض ضمن النطاق',
            ),
            child: EmptyState(
              title: _sx(
                context,
                'The offer queue is clear',
                'قائمة العروض فارغة',
              ),
              message: _sx(
                context,
                'Shortlisted candidates will appear here when an offer control record is created.',
                'ستظهر المرشحات في القائمة المختصرة هنا عند إنشاء سجل ضبط عرض.',
              ),
            ),
          ),
          const _SpecialistDataDisclosure(),
        ],
      );
    }
    if (selected == null || !queue.contains(selected)) selected = queue.first;
    final candidate = selected!;
    final status = _offerStatus(candidate);
    final awaiting = queue
        .where(
          (item) => item.stage == ApplicationStage.offer && !item.offerAccepted,
        )
        .length;
    final handoff = queue
        .where(
          (item) => item.offerAccepted || item.stage == ApplicationStage.hired,
        )
        .length;
    final documentsComplete = candidate.documents.where((item) => item).length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SpecialistHeader(
          eyebrow: 'Offer operations',
          path: 'HR & Recruitment / Offers',
          title: 'Offers and onboarding',
          subtitle:
              'Control offer approvals, response windows, and onboarding readiness.',
          secondaryLabel: 'Review approvals',
          secondaryIcon: Icons.verified_outlined,
          onSecondary: () => _showOfferControlSheet(context, candidate),
          primaryLabel: candidate.stage == ApplicationStage.offer
              ? 'Offer awaiting response'
              : candidate.stage == ApplicationStage.hired
              ? 'Handoff in progress'
              : 'Send offer',
          primaryIcon: candidate.stage == ApplicationStage.offer
              ? Icons.schedule_outlined
              : Icons.send_outlined,
          onPrimary: candidate.stage == ApplicationStage.hired
              ? null
              : () {
                  if (candidate.stage == ApplicationStage.offer ||
                      candidate.offerAccepted) {
                    _toast(
                      context,
                      _sx(
                        context,
                        '${candidate.name} is already in an active offer state',
                        '${candidate.name} في حالة عرض نشطة بالفعل',
                      ),
                    );
                    return;
                  }
                  widget.store.sendOffer(candidate);
                  _toast(
                    context,
                    _sx(
                      context,
                      'Offer sent to ${candidate.name} · DEMO / MOCK',
                      'تم إرسال عرض إلى ${candidate.name} · تجريبي',
                    ),
                  );
                },
        ),
        _SpecialistMetricStrip(
          items: [
            _SpecialistMetric(
              label: _sx(context, 'Controlled offers', 'عروض خاضعة للضبط'),
              value: MaterialLocalizations.of(
                context,
              ).formatDecimal(queue.length),
              detail: _sx(
                context,
                'current offer work queue',
                'قائمة عمل العروض الحالية',
              ),
              icon: Icons.description_outlined,
              color: Brand.blue,
            ),
            _SpecialistMetric(
              label: _sx(context, 'Awaiting response', 'بانتظار الاستجابة'),
              value: MaterialLocalizations.of(context).formatDecimal(awaiting),
              detail: _sx(
                context,
                'candidate decisions inside SLA',
                'قرارات مرشحين ضمن SLA',
              ),
              icon: Icons.timer_outlined,
              color: Brand.warning,
            ),
            _SpecialistMetric(
              label: _sx(context, 'Handoff ready', 'جاهز للتسليم'),
              value: MaterialLocalizations.of(context).formatDecimal(handoff),
              detail: _sx(
                context,
                'Oracle Fusion HCM mock',
                'Oracle Fusion HCM تجريبي',
              ),
              icon: Icons.sync_alt_outlined,
              color: Brand.success,
            ),
            _SpecialistMetric(
              label: _sx(context, 'Selected onboarding', 'بدء عمل المحدد'),
              value: '$documentsComplete/4',
              detail: _sx(context, 'documents uploaded', 'مستندات تم رفعها'),
              icon: Icons.folder_open_outlined,
              color: Brand.teal,
            ),
          ],
        ),
        const SizedBox(height: 16),
        LayoutBuilder(
          builder: (context, box) {
            final queuePanel = _SpecialistPanel(
              title: 'Offer queue',
              subtitle:
                  'Select a record to review its controlled offer artifact',
              padding: const EdgeInsets.all(10),
              child: Column(
                children: queue
                    .map(
                      (item) => _OfferQueueRow(
                        candidate: item,
                        role: _offerRole(item),
                        selected: identical(selected, item),
                        onTap: () => setState(() => selected = item),
                      ),
                    )
                    .toList(),
              ),
            );
            final preview = _OfferDocumentPreview(
              candidate: candidate,
              status: status,
              onPrint: () =>
                  _toast(context, 'Print preview opened · DEMO / MOCK'),
              onAction: () {
                if (candidate.stage == ApplicationStage.offer ||
                    candidate.offerAccepted) {
                  _toast(
                    context,
                    '${candidate.name} is already in an active offer state',
                  );
                } else {
                  widget.store.sendOffer(candidate);
                  _toast(
                    context,
                    'Offer sent to ${candidate.name} · DEMO / MOCK',
                  );
                }
              },
              onApproval: () => _showOfferControlSheet(context, candidate),
            );
            final onboarding = _OnboardingWorkspace(candidate: candidate);
            final compactDetail = Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [preview, const SizedBox(height: 16), onboarding],
            );

            return box.maxWidth >= 960
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(flex: 4, child: queuePanel),
                          const SizedBox(width: 16),
                          Expanded(flex: 8, child: preview),
                        ],
                      ),
                      const SizedBox(height: 16),
                      onboarding,
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      queuePanel,
                      const SizedBox(height: 12),
                      _OpenSelectedDetailButton(
                        subject: '${candidate.name} offer',
                        onPressed: () => _showSelectedDetailSheet(
                          context,
                          title: 'Offer detail · ${candidate.name}',
                          detail: compactDetail,
                        ),
                      ),
                    ],
                  );
          },
        ),
        _SpecialistDataDisclosure(
          label: _sx(
            context,
            'Offer letters, print preview, document upload, and Oracle handoff remain DEMO / MOCK only.',
            'خطابات العروض ومعاينة الطباعة ورفع المستندات وتسليم Oracle تجريبية فقط.',
          ),
        ),
      ],
    );
  }

  void _showOfferControlSheet(BuildContext context, Candidate candidate) =>
      showModalBottomSheet(
        context: context,
        showDragHandle: true,
        builder: (_) => Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${candidate.name} · offer controls',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 14),
              const _DocumentFact(
                'Compensation validation',
                'Within requisition band',
              ),
              const _DocumentFact(
                'HR approval',
                'Approved · 14 Sep 2026, 09:42',
              ),
              const _DocumentFact(
                'Document version',
                'Offer letter v1.0 · DEMO / MOCK',
              ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: () => Navigator.pop(context),
                child: Text(enterpriseTx(context, 'Close control record')),
              ),
            ],
          ),
        ),
      );
}

class _OfferQueueRow extends StatelessWidget {
  const _OfferQueueRow({
    required this.candidate,
    required this.role,
    required this.selected,
    required this.onTap,
  });

  final Candidate candidate;
  final String role;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final status = _offerStatus(candidate);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(7),
      child: Container(
        margin: const EdgeInsets.only(bottom: 4),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: selected ? Brand.blue.withValues(alpha: .08) : null,
          borderRadius: BorderRadius.circular(7),
        ),
        child: Row(
          children: [
            CandidateAvatar(name: candidate.name),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    candidate.name,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    role,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 12),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    enterpriseTx(context, 'Owner · Sarah Mostafa'),
                    style: const TextStyle(fontSize: 11, color: Brand.slate),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            StatusPill(status.label, status.color),
          ],
        ),
      ),
    );
  }
}

class _OfferStatus {
  const _OfferStatus(this.label, this.color, this.response);

  final String label;
  final Color color;
  final String response;
}

_OfferStatus _offerStatus(Candidate candidate) {
  if (candidate.offerAccepted || candidate.stage == ApplicationStage.hired) {
    return const _OfferStatus(
      'Onboarding',
      Brand.success,
      'Accepted · handoff queued',
    );
  }
  if (candidate.stage == ApplicationStage.offer) {
    return const _OfferStatus(
      'Awaiting response',
      Brand.warning,
      'Response due in 71h',
    );
  }
  return const _OfferStatus(
    'Draft review',
    Brand.blue,
    'Internal approval pending',
  );
}

String _offerRole(Candidate candidate) {
  if (candidate.id == 'CAN-102') return 'Clinical Data Analyst';
  return '${candidate.department} opportunity';
}

class _OfferDocumentPreview extends StatelessWidget {
  const _OfferDocumentPreview({
    required this.candidate,
    required this.status,
    required this.onPrint,
    required this.onAction,
    required this.onApproval,
  });

  final Candidate candidate;
  final _OfferStatus status;
  final VoidCallback onPrint;
  final VoidCallback onAction;
  final VoidCallback onApproval;

  @override
  Widget build(BuildContext context) {
    return _SpecialistPanel(
      title: '${enterpriseTx(context, 'Offer record')} · ${candidate.name}',
      subtitle:
          '${enterpriseTx(context, status.response)} · ${enterpriseTx(context, 'controlled preview · DEMO / MOCK')}',
      action: OutlinedButton.icon(
        onPressed: onPrint,
        icon: const Icon(Icons.print_outlined),
        label: Text(enterpriseTx(context, 'Print preview')),
      ),
      child: DocumentSurface(
        padding: const EdgeInsets.all(28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const BrandLogo(size: 42),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'CHILDREN’S CANCER HOSPITAL EGYPT 57357',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: Brand.navy,
                        ),
                      ),
                      Text(
                        enterpriseTx(
                          context,
                          'Confidential employment offer · v1.0 · DEMO / MOCK',
                        ),
                        style: const TextStyle(
                          fontSize: 11,
                          color: Brand.slate,
                        ),
                      ),
                    ],
                  ),
                ),
                StatusPill(status.label, status.color),
              ],
            ),
            const Divider(height: 32),
            Text(
              enterpriseTx(context, 'Employment Offer'),
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w700,
                color: Brand.navy,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              '${enterpriseTx(context, 'Prepared for')} ${candidate.name}',
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 10),
            Text(
              '${enterpriseTx(context, 'Role')} · ${_offerRole(candidate)} · ${candidate.department}',
            ),
            const SizedBox(height: 18),
            const _DocumentFact('Monthly salary', 'EGP 52,000'),
            const _DocumentFact(
              'Compensation band',
              'EGP 48,000 – 55,000 · validated',
            ),
            const _DocumentFact('Proposed start date', '01 October 2026'),
            const _DocumentFact('Response deadline', '21 September 2026'),
            const _DocumentFact('Approved by', 'Sarah Mostafa · HR Operations'),
            const Divider(height: 32),
            Text(
              enterpriseTx(
                context,
                'This controlled preview is a mock document for the enterprise demonstration.',
              ),
              style: TextStyle(fontSize: 12, color: Brand.slate),
            ),
            const SizedBox(height: 18),
            LayoutBuilder(
              builder: (context, box) {
                final primary = FilledButton.icon(
                  onPressed: candidate.stage == ApplicationStage.hired
                      ? null
                      : onAction,
                  icon: Icon(
                    candidate.stage == ApplicationStage.offer
                        ? Icons.schedule_outlined
                        : Icons.send_outlined,
                  ),
                  label: Text(
                    candidate.stage == ApplicationStage.offer
                        ? enterpriseTx(context, 'Offer awaiting response')
                        : candidate.stage == ApplicationStage.hired
                        ? enterpriseTx(context, 'Handoff in progress')
                        : enterpriseTx(context, 'Send offer'),
                  ),
                );
                final approval = OutlinedButton.icon(
                  onPressed: onApproval,
                  icon: const Icon(Icons.verified_outlined),
                  label: Text(enterpriseTx(context, 'Review approvals')),
                );
                return box.maxWidth < 560
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          primary,
                          const SizedBox(height: 8),
                          approval,
                        ],
                      )
                    : Row(
                        children: [
                          primary,
                          const SizedBox(width: 10),
                          approval,
                        ],
                      );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _OnboardingWorkspace extends StatelessWidget {
  const _OnboardingWorkspace({required this.candidate});

  final Candidate candidate;

  @override
  Widget build(BuildContext context) {
    const labels = [
      'National ID',
      'Certificates',
      'Professional license',
      'Other document',
    ];
    final complete = candidate.documents.where((item) => item).length;
    final entries = labels.asMap().entries.toList();
    return _SpecialistPanel(
      title: 'Onboarding requirements · ${candidate.name}',
      subtitle:
          '$complete of 4 uploaded · Oracle Fusion HCM handoff is DEMO / MOCK',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            label: _sx(
              context,
              '$complete of 4 onboarding documents uploaded',
              'تم رفع $complete من 4 مستندات لبدء العمل',
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(99),
              child: LinearProgressIndicator(
                value: complete / labels.length,
                minHeight: 6,
                color: context.tokens.success,
                backgroundColor: context.tokens.surfaceStrong,
              ),
            ),
          ),
          const SizedBox(height: 14),
          LayoutBuilder(
            builder: (context, box) => box.maxWidth < 760
                ? Column(
                    children: entries
                        .map(
                          (entry) => _OnboardingListRow(
                            candidate: candidate,
                            index: entry.key,
                            label: entry.value,
                          ),
                        )
                        .toList(),
                  )
                : SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: DataTable(
                      headingTextStyle: TextStyle(
                        fontSize: 11,
                        color: context.tokens.textTertiary,
                        fontWeight: FontWeight.w800,
                      ),
                      columns: [
                        DataColumn(
                          label: Text(enterpriseTx(context, 'REQUIREMENT')),
                        ),
                        DataColumn(
                          label: Text(enterpriseTx(context, 'STATUS')),
                        ),
                        DataColumn(
                          label: Text(
                            enterpriseTx(context, 'FILE / SUBMITTED'),
                          ),
                        ),
                        DataColumn(
                          label: Text(enterpriseTx(context, 'VERIFICATION')),
                        ),
                        DataColumn(label: Text(enterpriseTx(context, 'OWNER'))),
                        DataColumn(
                          label: Text(enterpriseTx(context, 'ACTION')),
                        ),
                      ],
                      rows: entries.map((entry) {
                        final uploaded = candidate.documents[entry.key];
                        return DataRow(
                          cells: [
                            DataCell(
                              Text(
                                enterpriseTx(context, entry.value),
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            DataCell(
                              StatusPill(
                                uploaded ? 'Uploaded' : 'Not started',
                                uploaded ? Brand.success : Brand.warning,
                              ),
                            ),
                            DataCell(
                              Text(
                                uploaded
                                    ? 'candidate_document_${entry.key + 1}.pdf · 14 Sep'
                                    : '—',
                              ),
                            ),
                            DataCell(
                              Text(
                                enterpriseTx(
                                  context,
                                  uploaded
                                      ? 'Pending HR verification'
                                      : 'Not submitted',
                                ),
                              ),
                            ),
                            DataCell(
                              Text(enterpriseTx(context, 'HR Operations')),
                            ),
                            DataCell(
                              TextButton(
                                onPressed: () => _toast(
                                  context,
                                  _sx(
                                    context,
                                    'Document record opened · DEMO / MOCK',
                                    'تم فتح سجل المستند · تجريبي',
                                  ),
                                ),
                                child: Text(
                                  enterpriseTx(context, 'Open record'),
                                ),
                              ),
                            ),
                          ],
                        );
                      }).toList(),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _OnboardingListRow extends StatelessWidget {
  const _OnboardingListRow({
    required this.candidate,
    required this.index,
    required this.label,
  });

  final Candidate candidate;
  final int index;
  final String label;

  @override
  Widget build(BuildContext context) {
    final uploaded = candidate.documents[index];
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: context.tokens.borderSubtle)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            uploaded ? Icons.check_circle_outline : Icons.pending_outlined,
            color: uploaded ? Brand.success : Brand.warning,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  enterpriseTx(context, label),
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 3),
                Text(
                  enterpriseTx(
                    context,
                    uploaded
                        ? 'Uploaded · HR verification pending'
                        : 'Not submitted · candidate action required',
                  ),
                  style: const TextStyle(fontSize: 12),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: () => _toast(
              context,
              _sx(
                context,
                'Document record opened · DEMO / MOCK',
                'تم فتح سجل المستند · تجريبي',
              ),
            ),
            child: Text(enterpriseTx(context, 'Open')),
          ),
        ],
      ),
    );
  }
}

class _DocumentFact extends StatelessWidget {
  const _DocumentFact(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Row(
      children: [
        SizedBox(
          width: 150,
          child: Text(
            enterpriseTx(context, label),
            style: const TextStyle(fontSize: 12, color: Brand.slate),
          ),
        ),
        Text(
          enterpriseTx(context, value),
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ],
    ),
  );
}

class EnterpriseTalentWorkspace extends StatefulWidget {
  const EnterpriseTalentWorkspace({super.key, required this.store});

  final DemoStore store;

  @override
  State<EnterpriseTalentWorkspace> createState() =>
      _EnterpriseTalentWorkspaceState();
}

class _EnterpriseTalentWorkspaceState extends State<EnterpriseTalentWorkspace> {
  String query = '';
  String? requisitionId;
  Candidate? selected;

  @override
  Widget build(BuildContext context) {
    final requisitions = widget.store.requisitions
        .where((item) => item.stage != RequisitionStage.closed)
        .toList();
    if (requisitions.isEmpty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _SpecialistHeader(
            eyebrow: 'Talent rediscovery',
            path: 'HR & Recruitment / Talent Rediscovery',
            title: 'Rediscover qualified talent',
            subtitle:
                'Ranked candidates from the retained Talent Pool for a selected requisition.',
          ),
          _SpecialistPanel(
            title: _sx(
              context,
              'No requisitions available',
              'لا تتوفر طلبات توظيف',
            ),
            child: EmptyState(
              title: _sx(
                context,
                'Rediscovery needs a vacancy context',
                'إعادة الاكتشاف تحتاج سياق وظيفة',
              ),
              message: _sx(
                context,
                'Create a requisition before searching retained candidate evidence.',
                'أنشئ طلب توظيف قبل البحث في أدلة المرشحين المحتفَظ بهم.',
              ),
            ),
          ),
        ],
      );
    }
    requisitionId ??= requisitions.first.id;
    final requisition = requisitions.firstWhere(
      (item) => item.id == requisitionId,
      orElse: () => requisitions.first,
    );
    final people = widget.store.candidates.where((candidate) {
      final source =
          '${candidate.name} ${candidate.skills.join(' ')} ${candidate.department}'
              .toLowerCase();
      return candidate.talentPool &&
          (query.isEmpty || source.contains(query.toLowerCase()));
    }).toList()..sort((a, b) => b.matchScore.compareTo(a.matchScore));
    if (selected == null || !people.contains(selected)) {
      selected = people.isEmpty ? null : people.first;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SpecialistHeader(
          eyebrow: 'Talent rediscovery',
          path: 'HR & Recruitment / Talent Rediscovery',
          title: 'Rediscover qualified talent',
          subtitle:
              'Ranked candidates from the retained Talent Pool for a selected requisition.',
          primaryLabel: 'Compare selected',
          primaryIcon: Icons.compare_arrows_outlined,
          onPrimary: selected == null
              ? null
              : () => _showTalentComparison(context, requisition, selected!),
        ),
        _SpecialistMetricStrip(
          items: [
            _SpecialistMetric(
              label: _sx(context, 'Retained talent', 'مواهب محتفَظ بها'),
              value: MaterialLocalizations.of(
                context,
              ).formatDecimal(widget.store.talentPoolCount),
              detail: _sx(
                context,
                'consented Talent Pool profiles',
                'ملفات بنك مواهب بموافقة',
              ),
              icon: Icons.groups_outlined,
              color: Brand.teal,
            ),
            _SpecialistMetric(
              label: _sx(context, 'Ranked matches', 'مطابقات مرتبة'),
              value: MaterialLocalizations.of(
                context,
              ).formatDecimal(people.length),
              detail: _sx(
                context,
                'for the selected requisition',
                'لطلب التوظيف المحدد',
              ),
              icon: Icons.auto_awesome_outlined,
              color: Brand.blue,
            ),
            _SpecialistMetric(
              label: _sx(context, 'High confidence', 'ثقة عالية'),
              value: MaterialLocalizations.of(context).formatDecimal(
                people.where((item) => item.matchScore >= 80).length,
              ),
              detail: _sx(context, '80% match or higher', 'مطابقة 80٪ أو أكثر'),
              icon: Icons.verified_outlined,
              color: Brand.success,
            ),
            _SpecialistMetric(
              label: _sx(context, 'Selected profile', 'الملف المحدد'),
              value: selected == null ? '—' : '${selected!.overallScore}%',
              detail: selected == null
                  ? _sx(
                      context,
                      'choose a retained record',
                      'اختر سجلًا محتفَظًا به',
                    )
                  : _sx(
                      context,
                      'transparent hiring score',
                      'درجة توظيف شفافة',
                    ),
              icon: Icons.person_search_outlined,
              color: Brand.gold,
            ),
          ],
        ),
        const SizedBox(height: 16),
        _SpecialistPanel(
          title: 'Rediscovery context',
          subtitle:
              'The same selection drives ranking, evidence, and shortlist actions.',
          child: LayoutBuilder(
            builder: (context, box) {
              final selector = SizedBox(
                width: box.maxWidth < 700 ? double.infinity : 340,
                child: DropdownButtonFormField<String>(
                  key: ValueKey(requisitionId),
                  initialValue: requisitionId,
                  isExpanded: true,
                  decoration: InputDecoration(
                    isDense: true,
                    labelText: enterpriseTx(context, 'Selected requisition'),
                  ),
                  items: requisitions
                      .map(
                        (item) => DropdownMenuItem(
                          value: item.id,
                          child: Text(
                            '${item.id} · ${item.title}',
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: (value) => setState(() => requisitionId = value),
                ),
              );
              final evidence = Expanded(
                child: Padding(
                  padding: EdgeInsetsDirectional.only(
                    start: box.maxWidth < 700 ? 0 : 24,
                    top: box.maxWidth < 700 ? 16 : 0,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${requisition.skills.length} mandatory skills · ${requisition.location}',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Match confidence uses retained skills, experience, and prior journey data · DEMO / MOCK',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Brand.slate,
                        ),
                      ),
                    ],
                  ),
                ),
              );
              return box.maxWidth < 700
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [selector, evidence],
                    )
                  : Row(children: [selector, evidence]);
            },
          ),
        ),
        const SizedBox(height: 16),
        _TalentSearchToolbar(
          count: people.length,
          onSearch: (value) => setState(() => query = value),
          onCompare: selected == null
              ? null
              : () => _showTalentComparison(context, requisition, selected!),
        ),
        const SizedBox(height: 16),
        LayoutBuilder(
          builder: (context, box) {
            final list = _TalentResults(
              people: people,
              selected: selected,
              onSelect: (candidate) => setState(() => selected = candidate),
              onShortlist: (candidate) {
                widget.store.moveCandidate(
                  candidate,
                  ApplicationStage.shortlisted,
                );
                _toast(
                  context,
                  '${candidate.name} shortlisted for ${requisition.title}',
                );
              },
            );
            final detail = _TalentDetail(
              candidate: selected,
              requisition: requisition,
              onShortlist: selected == null
                  ? null
                  : () {
                      widget.store.moveCandidate(
                        selected!,
                        ApplicationStage.shortlisted,
                      );
                      _toast(
                        context,
                        '${selected!.name} shortlisted for ${requisition.title}',
                      );
                    },
            );
            return box.maxWidth >= 960
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 6, child: list),
                      const SizedBox(width: 16),
                      Expanded(flex: 4, child: detail),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      list,
                      const SizedBox(height: 12),
                      _OpenSelectedDetailButton(
                        subject: selected == null
                            ? 'Talent Pool record'
                            : '${selected!.name} Talent Pool record',
                        onPressed: selected == null
                            ? null
                            : () => _showSelectedDetailSheet(
                                context,
                                title: 'Match evidence · ${selected!.name}',
                                detail: detail,
                              ),
                      ),
                    ],
                  );
          },
        ),
        _SpecialistDataDisclosure(
          label: _sx(
            context,
            'Talent rediscovery, prior-history evidence, and recommendations are retained DEMO / MOCK records only.',
            'إعادة اكتشاف المواهب وأدلة السجل السابق والتوصيات سجلات تجريبية فقط.',
          ),
        ),
      ],
    );
  }

  void _showTalentComparison(
    BuildContext context,
    Requisition requisition,
    Candidate candidate,
  ) => showModalBottomSheet(
    context: context,
    showDragHandle: true,
    builder: (_) => Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Candidate comparison · ${requisition.title}',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 16),
          _DocumentFact('Selected candidate', candidate.name),
          _DocumentFact('Overall match', '${candidate.matchScore}%'),
          _DocumentFact('Skill evidence', candidate.skills.join(' · ')),
          _DocumentFact(
            'Previous outcome',
            candidate.reason.isEmpty
                ? 'Retained from earlier application'
                : candidate.reason,
          ),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close comparison'),
          ),
        ],
      ),
    ),
  );
}

class _TalentSearchToolbar extends StatelessWidget {
  const _TalentSearchToolbar({
    required this.count,
    required this.onSearch,
    required this.onCompare,
  });

  final int count;
  final ValueChanged<String> onSearch;
  final VoidCallback? onCompare;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    label: _sx(
      context,
      'Talent Pool search and comparison controls',
      'عناصر بحث ومقارنة بنك المواهب',
    ),
    child: Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: context.tokens.surfaceBase,
        border: Border.all(color: context.tokens.borderSubtle),
        borderRadius: BorderRadius.circular(EnterpriseRadius.panel),
      ),
      child: FocusTraversalGroup(
        child: LayoutBuilder(
          builder: (context, box) {
            final field = TextField(
              onChanged: onSearch,
              decoration: InputDecoration(
                isDense: true,
                prefixIcon: Icon(Icons.search),
                hintText: enterpriseTx(
                  context,
                  'Search retained skills, experience, department or candidate',
                ),
              ),
            );
            final action = OutlinedButton.icon(
              onPressed: onCompare,
              icon: const Icon(Icons.compare_arrows_outlined, size: 18),
              label: Text(enterpriseTx(context, 'Compare selected')),
            );
            return box.maxWidth < 760
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '$count ${enterpriseTx(context, 'ranked candidates')}',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 10),
                      field,
                      const SizedBox(height: 10),
                      action,
                    ],
                  )
                : Row(
                    children: [
                      Text(
                        '$count ${enterpriseTx(context, 'ranked candidates')}',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(width: 16),
                      Expanded(child: field),
                      const SizedBox(width: 12),
                      action,
                    ],
                  );
          },
        ),
      ),
    ),
  );
}

class _TalentResults extends StatelessWidget {
  const _TalentResults({
    required this.people,
    required this.selected,
    required this.onSelect,
    required this.onShortlist,
  });

  final List<Candidate> people;
  final Candidate? selected;
  final ValueChanged<Candidate> onSelect;
  final ValueChanged<Candidate> onShortlist;

  @override
  Widget build(BuildContext context) => _SpecialistPanel(
    title: 'Talent pool matches',
    subtitle: 'Ranked by explainable, retained demo evidence',
    padding: const EdgeInsets.all(16),
    semanticLabel: _sx(
      context,
      'Talent Pool results with shortlist actions',
      'نتائج بنك المواهب مع إجراءات القائمة المختصرة',
    ),
    child: people.isEmpty
        ? Padding(
            padding: EdgeInsets.all(24),
            child: EmptyState(
              title: enterpriseTx(
                context,
                'No retained talent matches this search',
              ),
              message: enterpriseTx(
                context,
                'Clear the search or select another requisition.',
              ),
            ),
          )
        : LayoutBuilder(
            builder: (context, box) => box.maxWidth < 760
                ? Column(
                    children: people
                        .take(20)
                        .map(
                          (candidate) => _TalentMobileRow(
                            candidate: candidate,
                            selected: identical(candidate, selected),
                            onSelect: onSelect,
                            onShortlist: onShortlist,
                          ),
                        )
                        .toList(),
                  )
                : SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: DataTable(
                      columns: [
                        DataColumn(
                          label: Text(enterpriseTx(context, 'CANDIDATE')),
                        ),
                        DataColumn(label: Text(enterpriseTx(context, 'MATCH'))),
                        DataColumn(
                          label: Text(enterpriseTx(context, 'PRIOR HISTORY')),
                        ),
                        DataColumn(
                          label: Text(enterpriseTx(context, 'ASSESSMENT')),
                        ),
                        DataColumn(
                          label: Text(enterpriseTx(context, 'ACTION')),
                        ),
                      ],
                      rows: people
                          .take(20)
                          .map(
                            (candidate) => DataRow(
                              selected: identical(candidate, selected),
                              onSelectChanged: (_) => onSelect(candidate),
                              cells: [
                                DataCell(
                                  Row(
                                    children: [
                                      CandidateAvatar(
                                        name: candidate.name,
                                        size: 28,
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        candidate.name,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                DataCell(
                                  Text(
                                    '${candidate.matchScore}% · ${candidate.skills.first}',
                                  ),
                                ),
                                DataCell(
                                  SizedBox(
                                    width: 180,
                                    child: Text(
                                      candidate.reason.isEmpty
                                          ? 'Previous application retained'
                                          : candidate.reason,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ),
                                DataCell(
                                  Text(
                                    candidate.assessmentScore == 0
                                        ? 'Not assessed'
                                        : '${candidate.assessmentScore}%',
                                  ),
                                ),
                                DataCell(
                                  FilledButton.tonal(
                                    onPressed: () => onShortlist(candidate),
                                    child: Text(
                                      enterpriseTx(context, 'Shortlist'),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          )
                          .toList(),
                    ),
                  ),
          ),
  );
}

class _TalentMobileRow extends StatelessWidget {
  const _TalentMobileRow({
    required this.candidate,
    required this.selected,
    required this.onSelect,
    required this.onShortlist,
  });

  final Candidate candidate;
  final bool selected;
  final ValueChanged<Candidate> onSelect;
  final ValueChanged<Candidate> onShortlist;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    label: _sx(
      context,
      '${candidate.name}, ${candidate.matchScore}% match. ${candidate.reason.isEmpty ? 'Previous application retained' : candidate.reason}',
      '${candidate.name}، تطابق ${candidate.matchScore}٪. ${candidate.reason.isEmpty ? 'تم الاحتفاظ بالتقديم السابق' : candidate.reason}',
    ),
    child: InkWell(
      onTap: () => onSelect(candidate),
      borderRadius: BorderRadius.circular(EnterpriseRadius.control),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: selected ? context.tokens.info.withValues(alpha: .08) : null,
          border: Border(
            bottom: BorderSide(color: context.tokens.borderSubtle),
          ),
        ),
        child: Row(
          children: [
            CandidateAvatar(name: candidate.name),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    candidate.name,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  Text(
                    '${candidate.matchScore}% ${enterpriseTx(context, 'match')} · ${candidate.skills.first}',
                    style: const TextStyle(fontSize: 12),
                  ),
                  Text(
                    candidate.reason.isEmpty
                        ? 'Previous application retained'
                        : candidate.reason,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 11, color: Brand.slate),
                  ),
                ],
              ),
            ),
            FilledButton.tonal(
              onPressed: () => onShortlist(candidate),
              child: Text(enterpriseTx(context, 'Shortlist')),
            ),
          ],
        ),
      ),
    ),
  );
}

class _TalentDetail extends StatelessWidget {
  const _TalentDetail({
    required this.candidate,
    required this.requisition,
    required this.onShortlist,
  });

  final Candidate? candidate;
  final Requisition requisition;
  final VoidCallback? onShortlist;

  @override
  Widget build(BuildContext context) => _SpecialistPanel(
    title: 'Match evidence',
    subtitle: candidate == null
        ? 'Select a retained profile'
        : '${candidate!.name} · ${candidate!.matchScore}% match',
    child: candidate == null
        ? EmptyState(
            title: enterpriseTx(context, 'No candidate selected'),
            message: enterpriseTx(
              context,
              'Choose a Talent Pool record to review retained evidence.',
            ),
          )
        : Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CandidateAvatar(name: candidate!.name, size: 42),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          candidate!.name,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        Text(
                          '${candidate!.experience} · ${candidate!.education}',
                          style: const TextStyle(fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const Divider(height: 28),
              _DocumentFact('Selected requisition', requisition.title),
              _DocumentFact('Aligned skills', candidate!.skills.join(' · ')),
              _DocumentFact(
                'Assessment result',
                candidate!.assessmentScore == 0
                    ? 'No prior assessment'
                    : '${candidate!.assessmentScore}%',
              ),
              _DocumentFact(
                'Previous outcome',
                candidate!.reason.isEmpty
                    ? 'Retained after prior application'
                    : candidate!.reason,
              ),
              _DocumentFact(
                'Consent and availability',
                'Retained consent · available now · DEMO / MOCK',
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: onShortlist,
                icon: const Icon(Icons.playlist_add_check_outlined),
                label: Text(enterpriseTx(context, 'Shortlist candidate')),
              ),
            ],
          ),
  );
}

class EnterpriseMessagesWorkspace extends StatefulWidget {
  const EnterpriseMessagesWorkspace({super.key, required this.store});

  final DemoStore store;

  @override
  State<EnterpriseMessagesWorkspace> createState() =>
      _EnterpriseMessagesWorkspaceState();
}

class _EnterpriseMessagesWorkspaceState
    extends State<EnterpriseMessagesWorkspace> {
  String filter = 'All';
  NotificationItem? selected;
  _CommunicationMode mode = _CommunicationMode.notifications;

  @override
  Widget build(BuildContext context) {
    final canManageTemplates = widget.store.role == AppRole.hr;
    final activeMode = canManageTemplates
        ? mode
        : _CommunicationMode.notifications;
    final items = widget.store.notifications.where((item) {
      if (filter == 'All') {
        return true;
      }
      if (filter == 'Action required') {
        return item.status == DeliveryState.pending;
      }
      if (filter == 'Failed delivery') {
        return item.status == DeliveryState.failed;
      }
      return filter == item.channel;
    }).toList();

    if (selected == null || !items.contains(selected)) {
      selected = items.isEmpty ? null : items.first;
    }
    final delivered = widget.store.notifications
        .where(
          (item) =>
              item.status == DeliveryState.delivered ||
              item.status == DeliveryState.read,
        )
        .length;
    final pending = widget.store.notifications
        .where((item) => item.status == DeliveryState.pending)
        .length;
    final failed = widget.store.notifications
        .where((item) => item.status == DeliveryState.failed)
        .length;
    final read = widget.store.notifications
        .where((item) => item.status == DeliveryState.read)
        .length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SpecialistHeader(
          eyebrow: 'Communication operations',
          path: widget.store.role == AppRole.manager
              ? 'Hiring Manager / Communications'
              : 'HR & Recruitment / Communications',
          title: 'Notification hub',
          subtitle:
              'Monitor event delivery, recipient communication, and workflow exceptions.',
          primaryLabel: canManageTemplates
              ? activeMode == _CommunicationMode.notifications
                    ? _sx(context, 'Template library', 'مكتبة القوالب')
                    : _sx(
                        context,
                        'Open notification hub',
                        'فتح مركز الإشعارات',
                      )
              : null,
          primaryIcon: activeMode == _CommunicationMode.notifications
              ? Icons.auto_awesome_mosaic_outlined
              : Icons.notifications_outlined,
          onPrimary: canManageTemplates
              ? () => setState(() {
                  mode = activeMode == _CommunicationMode.notifications
                      ? _CommunicationMode.templates
                      : _CommunicationMode.notifications;
                })
              : null,
        ),
        _SpecialistMetricStrip(
          items: [
            _SpecialistMetric(
              label: _sx(context, 'Delivered', 'تم التسليم'),
              value: MaterialLocalizations.of(context).formatDecimal(delivered),
              detail: _sx(
                context,
                'email, SMS, WhatsApp, and in-app',
                'بريد ورسائل وواتساب وداخل التطبيق',
              ),
              icon: Icons.mark_email_read_outlined,
              color: Brand.success,
              onTap: () => setState(() => filter = 'All'),
            ),
            _SpecialistMetric(
              label: _sx(context, 'Pending', 'قيد الانتظار'),
              value: MaterialLocalizations.of(context).formatDecimal(pending),
              detail: _sx(
                context,
                'requires delivery follow-up',
                'يتطلب متابعة التسليم',
              ),
              icon: Icons.schedule_outlined,
              color: Brand.warning,
              onTap: () => setState(() => filter = 'Action required'),
            ),
            _SpecialistMetric(
              label: _sx(context, 'Failed', 'فشل'),
              value: MaterialLocalizations.of(context).formatDecimal(failed),
              detail: _sx(
                context,
                'mock exception queue',
                'قائمة استثناءات تجريبية',
              ),
              icon: Icons.error_outline_rounded,
              color: Brand.danger,
              onTap: () => setState(() => filter = 'Failed delivery'),
            ),
            _SpecialistMetric(
              label: _sx(context, 'Read', 'تمت القراءة'),
              value: MaterialLocalizations.of(context).formatDecimal(read),
              detail: _sx(
                context,
                'in-app engagement signal',
                'إشارة تفاعل داخل التطبيق',
              ),
              icon: Icons.visibility_outlined,
              color: Brand.blue,
              onTap: () => setState(() => filter = 'In-App'),
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (canManageTemplates) ...[
          _SpecialistPanel(
            title: _sx(context, 'Communication workspace', 'مساحة التواصل'),
            subtitle: _sx(
              context,
              'Choose the operational inbox or reusable mock communications.',
              'اختر صندوق الوارد التشغيلي أو المراسلات التجريبية القابلة لإعادة الاستخدام.',
            ),
            padding: const EdgeInsets.all(12),
            child: SegmentedButton<_CommunicationMode>(
              showSelectedIcon: false,
              segments: [
                ButtonSegment(
                  value: _CommunicationMode.notifications,
                  icon: const Icon(Icons.notifications_outlined, size: 17),
                  label: Text(
                    _sx(context, 'Notification hub', 'مركز الإشعارات'),
                  ),
                ),
                ButtonSegment(
                  value: _CommunicationMode.templates,
                  icon: const Icon(Icons.article_outlined, size: 17),
                  label: Text(
                    _sx(context, 'Template library', 'مكتبة القوالب'),
                  ),
                ),
              ],
              selected: {activeMode},
              onSelectionChanged: (values) =>
                  setState(() => mode = values.first),
            ),
          ),
          const SizedBox(height: 16),
        ],
        if (activeMode == _CommunicationMode.templates)
          const _CommunicationTemplateLibrary()
        else
          LayoutBuilder(
            builder: (context, box) {
              final folders = _MessageFolders(
                store: widget.store,
                selected: filter,
                onChanged: (value) => setState(() => filter = value),
              );
              final list = _SpecialistPanel(
                title: '${items.length} ${enterpriseTx(context, 'messages')}',
                subtitle:
                    '${enterpriseTx(context, 'Filter')}: ${enterpriseTx(context, filter)}',
                padding: const EdgeInsets.all(12),
                child: items.isEmpty
                    ? Padding(
                        padding: EdgeInsets.all(20),
                        child: EmptyState(
                          title: enterpriseTx(
                            context,
                            'No messages in this folder',
                          ),
                          message: enterpriseTx(
                            context,
                            'Change the folder or generate a new demo event.',
                          ),
                        ),
                      )
                    : Column(
                        children: items.take(12).map((item) {
                          final active = identical(selected, item);
                          return InkWell(
                            onTap: () {
                              if (item.status == DeliveryState.delivered) {
                                widget.store.markRead(item);
                              }
                              setState(() => selected = item);
                            },
                            child: Container(
                              color: active
                                  ? Brand.blue.withValues(alpha: .07)
                                  : null,
                              padding: const EdgeInsets.all(14),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Icon(
                                    _eventIcon(item.title),
                                    color: item.status == DeliveryState.failed
                                        ? Brand.danger
                                        : Brand.blue,
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          item.title,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        const SizedBox(height: 3),
                                        Text(
                                          item.body,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(fontSize: 12),
                                        ),
                                        const SizedBox(height: 5),
                                        Text(
                                          '${item.channel} · ${dateLabel(item.time)}',
                                          style: const TextStyle(
                                            fontSize: 11,
                                            color: Brand.slate,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  _DeliveryPill(status: item.status),
                                ],
                              ),
                            ),
                          );
                        }).toList(),
                      ),
              );
              final detail = _SpecialistPanel(
                title: 'Message detail',
                subtitle: 'Delivery lifecycle and related workflow',
                child: selected == null
                    ? EmptyState(
                        title: enterpriseTx(context, 'No message selected'),
                        message: enterpriseTx(
                          context,
                          'Choose a message to inspect delivery and context.',
                        ),
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            selected!.title,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 10),
                          Text(selected!.body),
                          const Divider(height: 28),
                          _DocumentFact('Channel', selected!.channel),
                          _DocumentFact(
                            'Delivery state',
                            _deliveryLabel(selected!.status),
                          ),
                          _DocumentFact('Timestamp', dateLabel(selected!.time)),
                          const SizedBox(height: 16),
                          OutlinedButton.icon(
                            onPressed: () => _toast(
                              context,
                              'Mock retry queued for ${selected!.channel} delivery',
                            ),
                            icon: const Icon(Icons.refresh_outlined),
                            label: Text(
                              enterpriseTx(context, 'Retry delivery · Mock'),
                            ),
                          ),
                        ],
                      ),
              );

              return box.maxWidth >= 960
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(width: 220, child: folders),
                        const SizedBox(width: 12),
                        Expanded(flex: 5, child: list),
                        const SizedBox(width: 12),
                        Expanded(flex: 4, child: detail),
                      ],
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        folders,
                        const SizedBox(height: 12),
                        list,
                        const SizedBox(height: 12),
                        _OpenSelectedDetailButton(
                          subject: selected == null
                              ? 'message'
                              : 'message: ${selected!.title}',
                          onPressed: selected == null
                              ? null
                              : () => _showSelectedDetailSheet(
                                  context,
                                  title:
                                      'Message detail · ${selected!.channel}',
                                  detail: detail,
                                ),
                        ),
                      ],
                    );
            },
          ),
        _SpecialistDataDisclosure(
          label: _sx(
            context,
            'Email, SMS, WhatsApp, In-App delivery, and template sends are DEMO / MOCK only.',
            'تسليم البريد والرسائل وواتساب وداخل التطبيق وإرسال القوالب تجريبي فقط.',
          ),
        ),
      ],
    );
  }
}

enum _CommunicationMode { notifications, templates }

class _CommunicationTemplate {
  const _CommunicationTemplate({
    required this.englishName,
    required this.arabicName,
    required this.englishBody,
    required this.arabicBody,
    required this.channels,
    required this.icon,
  });

  final String englishName;
  final String arabicName;
  final String englishBody;
  final String arabicBody;
  final List<String> channels;
  final IconData icon;

  String name(BuildContext context) => _sx(context, englishName, arabicName);
  String body(BuildContext context) => _sx(context, englishBody, arabicBody);
}

class _CommunicationTemplateLibrary extends StatelessWidget {
  const _CommunicationTemplateLibrary();

  static const _templates = <_CommunicationTemplate>[
    _CommunicationTemplate(
      englishName: 'Interview invitation',
      arabicName: 'دعوة مقابلة',
      englishBody:
          'You are invited to a scheduled interview for {{role}}. Confirm your attendance from the candidate portal.',
      arabicBody:
          'تمت دعوتك إلى مقابلة مجدولة لوظيفة {{role}}. يرجى تأكيد الحضور من بوابة المرشح.',
      channels: ['Email', 'WhatsApp', 'In-App'],
      icon: Icons.event_outlined,
    ),
    _CommunicationTemplate(
      englishName: 'Interview reminder',
      arabicName: 'تذكير بالمقابلة',
      englishBody:
          'Your interview begins {{time}}. Meeting details and the panel contact are included below.',
      arabicBody:
          'تبدأ مقابلتك في {{time}}. تفاصيل الاجتماع وبيانات اللجنة مذكورة أدناه.',
      channels: ['SMS', 'WhatsApp', 'In-App'],
      icon: Icons.alarm_outlined,
    ),
    _CommunicationTemplate(
      englishName: 'Assessment invitation',
      arabicName: 'دعوة تقييم',
      englishBody:
          'Your {{assessment}} assessment is ready. Complete it before {{deadline}} to remain in process.',
      arabicBody:
          'تقييم {{assessment}} جاهز. أكمله قبل {{deadline}} للاستمرار في العملية.',
      channels: ['Email', 'SMS', 'In-App'],
      icon: Icons.quiz_outlined,
    ),
    _CommunicationTemplate(
      englishName: 'Shortlist notification',
      arabicName: 'إشعار القائمة المختصرة',
      englishBody:
          'Your profile has progressed to the shortlist for {{role}}. We will contact you with next steps.',
      arabicBody:
          'تم نقل ملفك إلى القائمة المختصرة لوظيفة {{role}}. سنتواصل معك بالخطوات التالية.',
      channels: ['Email', 'In-App'],
      icon: Icons.playlist_add_check_outlined,
    ),
    _CommunicationTemplate(
      englishName: 'Offer letter',
      arabicName: 'خطاب عرض',
      englishBody:
          'Your controlled employment offer for {{role}} is ready to review. Please respond before {{deadline}}.',
      arabicBody:
          'عرض العمل الخاضع للضبط لوظيفة {{role}} جاهز للمراجعة. يرجى الرد قبل {{deadline}}.',
      channels: ['Email', 'WhatsApp', 'In-App'],
      icon: Icons.description_outlined,
    ),
    _CommunicationTemplate(
      englishName: 'Rejection communication',
      arabicName: 'رسالة اعتذار',
      englishBody:
          'Thank you for your time. The application is now closed. Reason: {{reason}}.',
      arabicBody: 'شكرًا لوقتك. تم إغلاق الطلب الآن. السبب: {{reason}}.',
      channels: ['Email', 'SMS', 'WhatsApp', 'In-App'],
      icon: Icons.person_off_outlined,
    ),
    _CommunicationTemplate(
      englishName: 'Welcome to 57357',
      arabicName: 'مرحبًا بك في 57357',
      englishBody:
          'Welcome to 57357. Your onboarding checklist is available in the candidate portal.',
      arabicBody: 'مرحبًا بك في 57357. قائمة بدء العمل متاحة في بوابة المرشح.',
      channels: ['Email', 'WhatsApp', 'In-App'],
      icon: Icons.waving_hand_outlined,
    ),
  ];

  @override
  Widget build(BuildContext context) => _SpecialistPanel(
    title: _sx(
      context,
      'Communication template library',
      'مكتبة قوالب التواصل',
    ),
    subtitle: _sx(
      context,
      'Preview, edit, and simulate reusable workflow communications before mock delivery.',
      'عاين وعدّل وحاكي رسائل سير العمل القابلة لإعادة الاستخدام قبل التسليم التجريبي.',
    ),
    action: const DemoBadge(),
    child: LayoutBuilder(
      builder: (context, box) {
        final width = box.maxWidth >= 1120
            ? (box.maxWidth - 32) / 3
            : box.maxWidth >= 720
            ? (box.maxWidth - 16) / 2
            : box.maxWidth;
        return Wrap(
          spacing: 16,
          runSpacing: 16,
          children: _templates
              .map(
                (template) => SizedBox(
                  width: width,
                  child: _CommunicationTemplateCard(template: template),
                ),
              )
              .toList(growable: false),
        );
      },
    ),
  );
}

class _CommunicationTemplateCard extends StatelessWidget {
  const _CommunicationTemplateCard({required this.template});
  final _CommunicationTemplate template;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    label: _sx(
      context,
      '${template.name(context)} communication template',
      'قالب تواصل ${template.name(context)}',
    ),
    child: Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: context.tokens.surfaceSubtle,
        border: Border.all(color: context.tokens.borderSubtle),
        borderRadius: BorderRadius.circular(EnterpriseRadius.control),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: context.tokens.info.withValues(alpha: .12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  template.icon,
                  color: context.tokens.info,
                  size: 18,
                ),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Text(
                  template.name(context),
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const DemoBadge(),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            template.body(context),
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 12, color: context.tokens.textSecondary),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 5,
            runSpacing: 5,
            children: template.channels
                .map((channel) => StatusPill(channel, Brand.blue))
                .toList(growable: false),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              TextButton.icon(
                onPressed: () => _showTemplateDialog(context, template),
                icon: const Icon(Icons.visibility_outlined, size: 17),
                label: Text(_sx(context, 'Preview & edit', 'معاينة وتعديل')),
              ),
              const Spacer(),
              IconButton(
                tooltip: _sx(
                  context,
                  'Simulate template send',
                  'محاكاة إرسال القالب',
                ),
                onPressed: () => _toast(
                  context,
                  _sx(
                    context,
                    '${template.name(context)} queued for mock delivery',
                    'تمت إضافة ${template.name(context)} إلى قائمة التسليم التجريبي',
                  ),
                ),
                icon: const Icon(Icons.send_outlined, size: 19),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}

void _showTemplateDialog(
  BuildContext context,
  _CommunicationTemplate template,
) {
  showDialog<void>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(template.name(context)),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const DemoBadge(),
            const SizedBox(height: 12),
            Text(
              _sx(
                context,
                'Personalize the mock content before the simulated send. Variables are demonstrational only.',
                'خصّص المحتوى التجريبي قبل الإرسال المحاكى. المتغيرات للعرض فقط.',
              ),
              style: TextStyle(
                fontSize: 13,
                color: context.tokens.textSecondary,
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              initialValue: template.body(context),
              maxLines: 6,
              decoration: InputDecoration(
                labelText: _sx(
                  context,
                  'Mock message content',
                  'محتوى الرسالة التجريبية',
                ),
                alignLabelWithHint: true,
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext),
          child: Text(_sx(context, 'Cancel', 'إلغاء')),
        ),
        FilledButton.icon(
          onPressed: () {
            Navigator.pop(dialogContext);
            _toast(
              context,
              _sx(
                context,
                '${template.name(context)} simulated across ${template.channels.join(', ')} · DEMO / MOCK',
                'تمت محاكاة ${template.name(context)} عبر ${template.channels.join('، ')} · تجريبي',
              ),
            );
          },
          icon: const Icon(Icons.send_outlined, size: 18),
          label: Text(_sx(context, 'Simulate send', 'محاكاة الإرسال')),
        ),
      ],
    ),
  );
}

class _MessageFolders extends StatelessWidget {
  const _MessageFolders({
    required this.store,
    required this.selected,
    required this.onChanged,
  });

  final DemoStore store;
  final String selected;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    const folders = [
      'All',
      'Action required',
      'Failed delivery',
      'In-App',
      'Email',
      'SMS',
      'WhatsApp',
    ];
    return _SpecialistPanel(
      title: 'Message folders',
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: folders.map((folder) {
          final count = _folderCount(store.notifications, folder);
          return Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: ListTile(
              contentPadding: EdgeInsets.zero,
              dense: true,
              selected: selected == folder,
              leading: Icon(
                folder == 'Failed delivery'
                    ? Icons.error_outline
                    : folder == 'Action required'
                    ? Icons.priority_high_outlined
                    : Icons.folder_outlined,
                size: 18,
                color: selected == folder
                    ? context.tokens.info
                    : context.tokens.textSecondary,
              ),
              title: Text(
                enterpriseTx(context, folder),
                style: TextStyle(
                  fontSize: 13,
                  color: context.tokens.textPrimary,
                  fontWeight: selected == folder ? FontWeight.w700 : null,
                ),
              ),
              trailing: Text(
                '$count',
                style: TextStyle(
                  fontSize: 12,
                  color: context.tokens.textSecondary,
                ),
              ),
              onTap: () => onChanged(folder),
            ),
          );
        }).toList(),
      ),
    );
  }
}

int _folderCount(List<NotificationItem> items, String folder) {
  if (folder == 'All') return items.length;
  if (folder == 'Action required') {
    return items.where((item) => item.status == DeliveryState.pending).length;
  }
  if (folder == 'Failed delivery') {
    return items.where((item) => item.status == DeliveryState.failed).length;
  }
  return items.where((item) => item.channel == folder).length;
}

class _DeliveryPill extends StatelessWidget {
  const _DeliveryPill({required this.status});

  final DeliveryState status;

  @override
  Widget build(BuildContext context) =>
      StatusPill(_deliveryLabel(status), switch (status) {
        DeliveryState.failed => Brand.danger,
        DeliveryState.pending => Brand.warning,
        DeliveryState.read => Brand.blue,
        DeliveryState.delivered => Brand.success,
      });
}

String _deliveryLabel(DeliveryState status) => switch (status) {
  DeliveryState.delivered => 'Delivered',
  DeliveryState.pending => 'Pending',
  DeliveryState.failed => 'Failed',
  DeliveryState.read => 'Read',
};

IconData _eventIcon(String title) {
  final lower = title.toLowerCase();
  if (lower.contains('offer')) return Icons.description_outlined;
  if (lower.contains('interview')) return Icons.event_outlined;
  if (lower.contains('approval')) return Icons.approval_outlined;
  return Icons.notifications_outlined;
}

class EnterpriseWorkflowWorkspace extends StatefulWidget {
  const EnterpriseWorkflowWorkspace({super.key, required this.store});

  final DemoStore store;

  @override
  State<EnterpriseWorkflowWorkspace> createState() =>
      _EnterpriseWorkflowWorkspaceState();
}

class _EnterpriseWorkflowWorkspaceState
    extends State<EnterpriseWorkflowWorkspace> {
  String selectedStage = 'Candidate review';

  @override
  Widget build(BuildContext context) {
    final mainFlow = [
      const _WorkflowStage('Request', 'Hiring Manager', '24h', false),
      const _WorkflowStage('Director', 'Department Director', '24h', false),
      const _WorkflowStage('HR approval', 'HR', '24h', false),
      const _WorkflowStage('Publish', 'Recruiter', '4h', false),
      const _WorkflowStage('Candidate review', 'Recruiter', '48h', true),
      const _WorkflowStage('Interview', 'HR + Panel', '72h', true),
      const _WorkflowStage('Offer', 'HR', '120h', true),
    ];
    final finance = const _WorkflowStage(
      'Finance approval',
      'Finance · conditional',
      '24h',
      false,
      conditional: true,
    );
    final active = [...mainFlow, finance].firstWhere(
      (item) => item.title == selectedStage,
      orElse: () => mainFlow.first,
    );
    final risks = widget.store.sla
        .where((item) => item.state != SlaState.healthy)
        .length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SpecialistHeader(
          eyebrow: 'Governance workflow',
          path: 'Intelligence & Governance / Workflow',
          title: 'Recruitment operating model',
          subtitle:
              'Read-only view of owners, SLAs, live volume, and triggered communication.',
          secondaryLabel: _sx(
            context,
            'Open stage detail',
            'فتح تفاصيل المرحلة',
          ),
          secondaryIcon: Icons.open_in_new_outlined,
          onSecondary: () => _toast(
            context,
            _sx(
              context,
              '${active.title} policy context opened · DEMO / MOCK',
              'تم فتح سياق سياسة ${active.title} · تجريبي',
            ),
          ),
        ),
        _SpecialistMetricStrip(
          items: [
            _SpecialistMetric(
              label: _sx(context, 'Active workflow', 'سير العمل النشط'),
              value: MaterialLocalizations.of(context).formatDecimal(
                widget.store.activeCandidates + widget.store.pendingApprovals,
              ),
              detail: _sx(
                context,
                'candidate and approval items',
                'عناصر مرشحين وموافقات',
              ),
              icon: Icons.account_tree_outlined,
              color: Brand.blue,
            ),
            _SpecialistMetric(
              label: _sx(context, 'Approval route', 'مسار الموافقات'),
              value: MaterialLocalizations.of(
                context,
              ).formatDecimal(widget.store.pendingApprovals),
              detail: _sx(
                context,
                'director, finance, and HR',
                'المدير والمالية والموارد البشرية',
              ),
              icon: Icons.approval_outlined,
              color: Brand.warning,
              onTap: () => setState(() => selectedStage = 'Finance approval'),
            ),
            _SpecialistMetric(
              label: _sx(context, 'SLA attention', 'تنبيهات SLA'),
              value: MaterialLocalizations.of(context).formatDecimal(risks),
              detail: _sx(
                context,
                'stages requiring a decision',
                'مراحل تتطلب قرارًا',
              ),
              icon: Icons.timer_outlined,
              color: Brand.danger,
              onTap: () => setState(() => selectedStage = 'Candidate review'),
            ),
            _SpecialistMetric(
              label: _sx(context, 'Triggered messages', 'الرسائل المُشغّلة'),
              value: MaterialLocalizations.of(
                context,
              ).formatDecimal(widget.store.notifications.length),
              detail: _sx(
                context,
                'in-app and channel mock events',
                'أحداث تجريبية داخل التطبيق والقنوات',
              ),
              icon: Icons.notifications_outlined,
              color: Brand.teal,
            ),
          ],
        ),
        const SizedBox(height: 16),
        _SpecialistPanel(
          title: 'Primary recruitment flow',
          subtitle:
              'Select a stage to inspect its live operating context. Finance is an optional branch, not a mandatory step.',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _WorkflowStageGrid(
                stages: mainFlow,
                store: widget.store,
                selectedStage: selectedStage,
                onSelected: (stage) => setState(() => selectedStage = stage),
              ),
              const SizedBox(height: 18),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Brand.gold.withValues(alpha: .07),
                  border: Border.all(color: Brand.gold.withValues(alpha: .35)),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: LayoutBuilder(
                  builder: (context, box) {
                    final branch = SizedBox(
                      width: box.maxWidth < 760 ? double.infinity : 230,
                      child: _FlowNode(
                        stage: finance.title,
                        owner: finance.owner,
                        sla: finance.sla,
                        count: widget.store.pendingApprovals,
                        risk: false,
                        conditional: true,
                        sequence: 3,
                        selected: selectedStage == finance.title,
                        onTap: () =>
                            setState(() => selectedStage = finance.title),
                      ),
                    );
                    final copy = Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          enterpriseTx(context, 'Conditional finance branch'),
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          enterpriseTx(
                            context,
                            'Only invoked when monthly salary exceeds EGP 50,000 or requisition budget exceeds EGP 300,000. It rejoins HR approval when complete.',
                          ),
                          style: const TextStyle(
                            fontSize: 12,
                            color: Brand.slate,
                          ),
                        ),
                      ],
                    );
                    return box.maxWidth < 760
                        ? Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              copy,
                              const SizedBox(height: 12),
                              branch,
                            ],
                          )
                        : Row(
                            children: [
                              Expanded(child: copy),
                              const SizedBox(width: 18),
                              branch,
                            ],
                          );
                  },
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        _WorkflowDetail(stage: active, store: widget.store),
        _SpecialistDataDisclosure(
          label: _sx(
            context,
            'Workflow stages, policy rules, SLA tracking, and communication triggers are read-only DEMO / MOCK views.',
            'مراحل سير العمل وقواعد السياسات وتتبع SLA ومحفزات التواصل عروض تجريبية للقراءة فقط.',
          ),
        ),
      ],
    );
  }
}

class _WorkflowStage {
  const _WorkflowStage(
    this.title,
    this.owner,
    this.sla,
    this.risk, {
    this.conditional = false,
  });

  final String title;
  final String owner;
  final String sla;
  final bool risk;
  final bool conditional;
}

int _workflowCount(String stage, DemoStore store) => switch (stage) {
  'Request' => store.pendingApprovals,
  'Director' => store.pendingApprovals - 1,
  'Finance approval' => store.pendingApprovals,
  'HR approval' => store.pendingApprovals,
  'Publish' => store.publishedRequisitions,
  'Candidate review' => store.activeCandidates,
  'Interview' => store.pendingFeedback,
  'Offer' =>
    store.candidates
        .where((candidate) => candidate.stage == ApplicationStage.offer)
        .length,
  _ => 0,
};

class _WorkflowStageGrid extends StatelessWidget {
  const _WorkflowStageGrid({
    required this.stages,
    required this.store,
    required this.selectedStage,
    required this.onSelected,
  });

  final List<_WorkflowStage> stages;
  final DemoStore store;
  final String selectedStage;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final columns = box.maxWidth >= 1200
          ? 4
          : box.maxWidth >= 900
          ? 3
          : box.maxWidth >= 560
          ? 2
          : 1;
      return GridView.count(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        crossAxisCount: columns,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: columns >= 3
            ? 1.26
            : columns == 2
            ? 1.4
            : 2.15,
        children: stages
            .asMap()
            .entries
            .map(
              (entry) => _FlowNode(
                stage: entry.value.title,
                owner: entry.value.owner,
                sla: entry.value.sla,
                count: _workflowCount(entry.value.title, store),
                risk: entry.value.risk,
                sequence: entry.key + 1,
                selected: selectedStage == entry.value.title,
                onTap: () => onSelected(entry.value.title),
              ),
            )
            .toList(growable: false),
      );
    },
  );
}

class _FlowNode extends StatelessWidget {
  const _FlowNode({
    required this.stage,
    required this.owner,
    required this.sla,
    required this.count,
    required this.risk,
    this.conditional = false,
    this.sequence,
    this.selected = false,
    this.onTap,
  });

  final String stage;
  final String owner;
  final String sla;
  final int count;
  final bool risk;
  final bool conditional;
  final int? sequence;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final borderColor = selected
        ? context.tokens.info
        : risk
        ? context.tokens.warning
        : conditional
        ? context.tokens.warning
        : context.tokens.borderSubtle;
    final accent = conditional
        ? context.tokens.warning
        : risk
        ? context.tokens.warning
        : context.tokens.info;
    return Semantics(
      button: onTap != null,
      selected: selected,
      label: _sx(
        context,
        '${enterpriseTx(context, stage)}. Owner ${enterpriseTx(context, owner)}. SLA $sla. $count active items.',
        '${enterpriseTx(context, stage)}. المسؤول ${enterpriseTx(context, owner)}. SLA $sla. $count عناصر نشطة.',
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(EnterpriseRadius.control),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              border: Border.all(color: borderColor, width: selected ? 2 : 1),
              color: selected
                  ? context.tokens.info.withValues(alpha: .08)
                  : risk
                  ? context.tokens.warning.withValues(alpha: .06)
                  : conditional
                  ? context.tokens.warning.withValues(alpha: .05)
                  : context.tokens.surfaceSubtle,
              borderRadius: BorderRadius.circular(EnterpriseRadius.control),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      conditional
                          ? Icons.call_split_outlined
                          : risk
                          ? Icons.warning_amber_outlined
                          : Icons.account_tree_outlined,
                      color: accent,
                    ),
                    if (sequence != null) ...[
                      const SizedBox(width: 7),
                      Text(
                        _sx(context, 'Stage $sequence', 'المرحلة $sequence'),
                        style: TextStyle(
                          fontSize: 11,
                          color: context.tokens.textTertiary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                    const Spacer(),
                    if (conditional)
                      const StatusPill('Conditional', Brand.gold),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  enterpriseTx(context, stage),
                  style: TextStyle(
                    color: context.tokens.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '${enterpriseTx(context, 'Owner')} · ${enterpriseTx(context, owner)}',
                  style: TextStyle(
                    fontSize: 11,
                    color: context.tokens.textSecondary,
                  ),
                ),
                Text(
                  'SLA · $sla',
                  style: TextStyle(
                    fontSize: 11,
                    color: context.tokens.textSecondary,
                  ),
                ),
                Text(
                  '$count ${enterpriseTx(context, 'active items')}',
                  style: TextStyle(
                    fontSize: 11,
                    color: context.tokens.textSecondary,
                  ),
                ),
                const SizedBox(height: 10),
                LinearProgressIndicator(
                  value: risk ? .82 : .55,
                  color: accent,
                  minHeight: 5,
                ),
                const SizedBox(height: 8),
                Text(
                  enterpriseTx(
                    context,
                    risk
                        ? 'At risk · notifications sent'
                        : conditional
                        ? 'Branch condition evaluated'
                        : 'Healthy · Email + In-App',
                  ),
                  style: TextStyle(
                    fontSize: 10,
                    color: risk
                        ? context.tokens.warning
                        : context.tokens.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _WorkflowDetail extends StatelessWidget {
  const _WorkflowDetail({required this.stage, required this.store});

  final _WorkflowStage stage;
  final DemoStore store;

  @override
  Widget build(BuildContext context) {
    final count = _workflowCount(stage.title, store);
    final risk = stage.risk ? 'Attention required' : 'Within target';
    return _SpecialistPanel(
      title:
          '${enterpriseTx(context, stage.title)} · ${enterpriseTx(context, 'live stage detail')}',
      subtitle:
          'Policy data, live counts, SLA context and triggered communication',
      child: LayoutBuilder(
        builder: (context, box) {
          final facts = [
            _WorkflowFact('Owner', stage.owner),
            _WorkflowFact('SLA target', stage.sla),
            _WorkflowFact('Current work', '$count items'),
            _WorkflowFact('SLA health', risk),
            _WorkflowFact(
              'Notifications',
              stage.risk
                  ? 'Email + In-App escalation'
                  : 'In-App workflow update',
            ),
            _WorkflowFact('Audit evidence', 'Immutable demo event records'),
          ];
          return Wrap(spacing: 24, runSpacing: 18, children: facts);
        },
      ),
    );
  }
}

class _WorkflowFact extends StatelessWidget {
  const _WorkflowFact(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 210,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          enterpriseTx(context, label),
          style: TextStyle(fontSize: 11, color: context.tokens.textTertiary),
        ),
        const SizedBox(height: 5),
        Text(
          enterpriseTx(context, value),
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ],
    ),
  );
}

class EnterpriseAuditWorkspace extends StatefulWidget {
  const EnterpriseAuditWorkspace({super.key, required this.store});

  final DemoStore store;

  @override
  State<EnterpriseAuditWorkspace> createState() =>
      _EnterpriseAuditWorkspaceState();
}

enum _AuditScope { all, workflow, integrations }

class _EnterpriseAuditWorkspaceState extends State<EnterpriseAuditWorkspace> {
  String query = '';
  AuditItem? selected;
  _AuditScope scope = _AuditScope.all;
  DateTime refreshedAt = DateTime.now();

  @override
  Widget build(BuildContext context) {
    final items = widget.store.audit.where((item) {
      final terms = '${item.actor} ${item.action} ${item.entity}'.toLowerCase();
      final source = _auditSource(item);
      final inScope = switch (scope) {
        _AuditScope.all => true,
        _AuditScope.workflow => !source.toLowerCase().contains('mock'),
        _AuditScope.integrations => source.toLowerCase().contains('mock'),
      };
      return inScope && (query.isEmpty || terms.contains(query.toLowerCase()));
    }).toList();
    if (selected == null || !items.contains(selected)) {
      selected = items.isEmpty ? null : items.first;
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SpecialistHeader(
          eyebrow: 'Governance',
          path: 'Intelligence & Governance / Audit',
          title: 'Immutable audit register',
          subtitle:
              'Trace people, workflow actions, and mock integrations through an immutable event record.',
          secondaryLabel: _sx(context, 'Refresh view', 'تحديث العرض'),
          secondaryIcon: Icons.refresh_rounded,
          onSecondary: () {
            setState(() => refreshedAt = DateTime.now());
            _toast(
              context,
              _sx(
                context,
                'Audit view refreshed · in-memory data unchanged',
                'تم تحديث عرض المراجعة · البيانات في الذاكرة لم تتغير',
              ),
            );
          },
          primaryLabel: 'Export',
          primaryIcon: Icons.ios_share_outlined,
          onPrimary: () => _toast(
            context,
            enterpriseTx(
              context,
              'Audit export prepared · PDF / Excel / CSV · DEMO / MOCK',
            ),
          ),
        ),
        _SpecialistMetricStrip(
          items: [
            _SpecialistMetric(
              label: _sx(context, 'Recorded events', 'أحداث مسجلة'),
              value: MaterialLocalizations.of(
                context,
              ).formatDecimal(widget.store.audit.length),
              detail: _sx(
                context,
                'append-only audit register',
                'سجل مراجعة للإلحاق فقط',
              ),
              icon: Icons.history_outlined,
              color: Brand.success,
              onTap: () => setState(() => scope = _AuditScope.all),
            ),
            _SpecialistMetric(
              label: _sx(context, 'Workflow actions', 'إجراءات سير العمل'),
              value: MaterialLocalizations.of(context).formatDecimal(
                widget.store.audit
                    .where(
                      (item) =>
                          !_auditSource(item).toLowerCase().contains('mock'),
                    )
                    .length,
              ),
              detail: _sx(
                context,
                'human and policy decisions',
                'قرارات بشرية وسياسات',
              ),
              icon: Icons.account_tree_outlined,
              color: Brand.blue,
              onTap: () => setState(() => scope = _AuditScope.workflow),
            ),
            _SpecialistMetric(
              label: _sx(context, 'Mock integrations', 'تكاملات تجريبية'),
              value: MaterialLocalizations.of(context).formatDecimal(
                widget.store.audit
                    .where(
                      (item) =>
                          _auditSource(item).toLowerCase().contains('mock'),
                    )
                    .length,
              ),
              detail: _sx(
                context,
                'Teams, assessment, offer, Oracle',
                'Teams والتقييم والعرض وOracle',
              ),
              icon: Icons.hub_outlined,
              color: Brand.teal,
              onTap: () => setState(() => scope = _AuditScope.integrations),
            ),
            _SpecialistMetric(
              label: _sx(context, 'Filtered result', 'نتيجة التصفية'),
              value: MaterialLocalizations.of(
                context,
              ).formatDecimal(items.length),
              detail: _sx(
                context,
                'current view selection',
                'اختيار العرض الحالي',
              ),
              icon: Icons.filter_alt_outlined,
              color: Brand.gold,
            ),
          ],
        ),
        const SizedBox(height: 16),
        _SpecialistPanel(
          title: _sx(context, 'Audit query', 'استعلام المراجعة'),
          subtitle: _sx(
            context,
            'Search immutable events or isolate workflow and mock-integration evidence.',
            'ابحث في الأحداث غير القابلة للتعديل أو اعزل أدلة سير العمل والتكاملات التجريبية.',
          ),
          padding: const EdgeInsets.all(12),
          child: LayoutBuilder(
            builder: (context, box) {
              final field = TextField(
                onChanged: (value) => setState(() => query = value),
                decoration: InputDecoration(
                  isDense: true,
                  prefixIcon: const Icon(Icons.search),
                  hintText: enterpriseTx(
                    context,
                    'Search actor, action, entity or event ID',
                  ),
                ),
              );
              final scopeSelector = SegmentedButton<_AuditScope>(
                showSelectedIcon: false,
                segments: [
                  ButtonSegment(
                    value: _AuditScope.all,
                    label: Text(_sx(context, 'All events', 'كل الأحداث')),
                  ),
                  ButtonSegment(
                    value: _AuditScope.workflow,
                    label: Text(_sx(context, 'Workflow', 'سير العمل')),
                  ),
                  ButtonSegment(
                    value: _AuditScope.integrations,
                    label: Text(
                      _sx(context, 'Mock integrations', 'تكاملات تجريبية'),
                    ),
                  ),
                ],
                selected: {scope},
                onSelectionChanged: (values) =>
                    setState(() => scope = values.first),
              );
              return box.maxWidth < 760
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${items.length} immutable events',
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 10),
                        field,
                        const SizedBox(height: 10),
                        scopeSelector,
                      ],
                    )
                  : Row(
                      children: [
                        Text(
                          '${items.length} immutable events',
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(width: 16),
                        Expanded(child: field),
                        const SizedBox(width: 12),
                        scopeSelector,
                      ],
                    );
            },
          ),
        ),
        const SizedBox(height: 16),
        LayoutBuilder(
          builder: (context, box) {
            final table = _AuditTable(
              items: items,
              selected: selected,
              onSelect: (item) => setState(() => selected = item),
            );
            final detail = _AuditDetail(
              item: selected,
              index: selected == null
                  ? null
                  : widget.store.audit.indexOf(selected!),
            );
            return box.maxWidth >= 960
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 6, child: table),
                      const SizedBox(width: 16),
                      Expanded(flex: 4, child: detail),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      table,
                      const SizedBox(height: 12),
                      _OpenSelectedDetailButton(
                        subject: selected == null
                            ? 'audit event'
                            : 'audit event: ${selected!.action}',
                        onPressed: selected == null
                            ? null
                            : () => _showSelectedDetailSheet(
                                context,
                                title: 'Event detail · ${selected!.action}',
                                detail: detail,
                              ),
                      ),
                    ],
                  );
          },
        ),
        _SpecialistDataDisclosure(
          label: _sx(
            context,
            'Immutable demonstration events shown · refreshed ${MaterialLocalizations.of(context).formatTimeOfDay(TimeOfDay.fromDateTime(refreshedAt))}. Exports are DEMO / MOCK.',
            'يتم عرض أحداث تجريبية غير قابلة للتعديل · تم التحديث ${MaterialLocalizations.of(context).formatTimeOfDay(TimeOfDay.fromDateTime(refreshedAt))}. التصديرات تجريبية.',
          ),
        ),
      ],
    );
  }
}

class _AuditTable extends StatelessWidget {
  const _AuditTable({
    required this.items,
    required this.selected,
    required this.onSelect,
  });
  final List<AuditItem> items;
  final AuditItem? selected;
  final ValueChanged<AuditItem> onSelect;
  @override
  Widget build(BuildContext context) => _SpecialistPanel(
    title: 'Audit events',
    subtitle: 'Africa/Cairo · immutable metadata · DEMO / MOCK',
    padding: const EdgeInsets.all(16),
    semanticLabel: _sx(
      context,
      'Immutable audit events table',
      'جدول أحداث المراجعة غير القابلة للتعديل',
    ),
    child: items.isEmpty
        ? Padding(
            padding: const EdgeInsets.all(24),
            child: EmptyState(
              title: enterpriseTx(context, 'No audit events match this query'),
              message: enterpriseTx(
                context,
                'Clear the search to return to the immutable register.',
              ),
            ),
          )
        : LayoutBuilder(
            builder: (context, box) => box.maxWidth < 760
                ? Column(
                    children: items
                        .take(50)
                        .map(
                          (item) => _AuditMobileRow(
                            item: item,
                            selected: identical(item, selected),
                            onTap: () => onSelect(item),
                          ),
                        )
                        .toList(),
                  )
                : SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: DataTable(
                      headingTextStyle: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: context.tokens.textTertiary,
                      ),
                      columns: [
                        DataColumn(
                          label: Text(enterpriseTx(context, 'TIMESTAMP')),
                        ),
                        DataColumn(label: Text(enterpriseTx(context, 'ACTOR'))),
                        DataColumn(
                          label: Text(enterpriseTx(context, 'ACTION')),
                        ),
                        DataColumn(
                          label: Text(enterpriseTx(context, 'ENTITY')),
                        ),
                        DataColumn(
                          label: Text(enterpriseTx(context, 'SOURCE')),
                        ),
                        DataColumn(
                          label: Text(enterpriseTx(context, 'RESULT')),
                        ),
                      ],
                      rows: items.take(50).map((item) {
                        final time =
                            '${dateLabel(item.time)} ${item.time.hour.toString().padLeft(2, '0')}:${item.time.minute.toString().padLeft(2, '0')}';
                        return DataRow(
                          selected: identical(item, selected),
                          onSelectChanged: (_) => onSelect(item),
                          cells: [
                            DataCell(_TabularText(time)),
                            DataCell(Text(item.actor)),
                            DataCell(
                              Text(
                                item.action,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            DataCell(Text(item.entity)),
                            DataCell(Text(_auditSource(item))),
                            const DataCell(
                              StatusPill('Recorded', Brand.success),
                            ),
                          ],
                        );
                      }).toList(),
                    ),
                  ),
          ),
  );
}

class _AuditMobileRow extends StatelessWidget {
  const _AuditMobileRow({
    required this.item,
    required this.selected,
    required this.onTap,
  });
  final AuditItem item;
  final bool selected;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    label: _sx(
      context,
      '${item.action} by ${item.actor}, ${item.entity}',
      '${item.action} بواسطة ${item.actor}، ${item.entity}',
    ),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(EnterpriseRadius.control),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: selected ? context.tokens.info.withValues(alpha: .08) : null,
          border: Border(
            bottom: BorderSide(color: context.tokens.borderSubtle),
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              Icons.history_outlined,
              color: selected
                  ? context.tokens.info
                  : context.tokens.textTertiary,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.action,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  Text(
                    '${item.actor} · ${item.entity}',
                    style: const TextStyle(fontSize: 12),
                  ),
                  Text(
                    dateLabel(item.time),
                    style: TextStyle(
                      fontSize: 11,
                      color: context.tokens.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const StatusPill('Recorded', Brand.success),
          ],
        ),
      ),
    ),
  );
}

class _AuditDetail extends StatelessWidget {
  const _AuditDetail({required this.item, required this.index});
  final AuditItem? item;
  final int? index;
  @override
  Widget build(BuildContext context) => _SpecialistPanel(
    title: 'Event detail',
    subtitle: 'Immutable read-only record',
    child: item == null
        ? const EmptyState(
            title: 'No event selected',
            message: 'Choose an audit event to inspect its immutable context.',
          )
        : Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item!.action,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 16),
              _DocumentFact(
                'Event ID',
                'AUD-57357-${(index! + 1).toString().padLeft(4, '0')}',
              ),
              _DocumentFact('Actor', item!.actor),
              _DocumentFact('Entity', item!.entity),
              _DocumentFact(
                'Timestamp',
                '${dateLabel(item!.time)} ${item!.time.hour.toString().padLeft(2, '0')}:${item!.time.minute.toString().padLeft(2, '0')} Africa/Cairo',
              ),
              _DocumentFact(
                'Source / correlation',
                '${_auditSource(item!)} · DEMO-MOCK-${index! + 1}',
              ),
              const _DocumentFact(
                'Integrity',
                'Append-only record · no edits or deletes available',
              ),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: () =>
                    _toast(context, 'Related record opened · DEMO / MOCK'),
                icon: const Icon(Icons.open_in_new),
                label: const Text('Open related record'),
              ),
            ],
          ),
  );
}

String _auditSource(AuditItem item) {
  final action = item.action.toLowerCase();
  if (action.contains('teams') || action.contains('interview')) {
    return 'Teams / scheduling mock';
  }
  if (action.contains('assessment')) {
    return 'Assessment mock';
  }
  if (action.contains('offer') || action.contains('oracle')) {
    return 'Offer / Oracle mock';
  }
  return 'Human / Demo Store';
}

class _TabularText extends StatelessWidget {
  const _TabularText(this.value);

  final String value;

  @override
  Widget build(BuildContext context) => Text(
    value,
    style: const TextStyle(fontFeatures: [FontFeature.tabularFigures()]),
  );
}

/// Compact master-detail layouts keep the list in context and move the
/// selected record into a deliberate, keyboard-accessible sheet rather than
/// appending a second, disconnected panel below the list.
class _OpenSelectedDetailButton extends StatelessWidget {
  const _OpenSelectedDetailButton({
    required this.subject,
    required this.onPressed,
  });

  final String subject;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    final hint = enabled
        ? 'Open selected detail for $subject'
        : 'Select a record before opening its detail';
    return Tooltip(
      message: hint,
      child: Semantics(
        button: true,
        enabled: enabled,
        label: hint,
        child: SizedBox(
          width: double.infinity,
          child: FilledButton.tonalIcon(
            onPressed: onPressed,
            icon: const Icon(Icons.open_in_new_outlined),
            label: const Text('Open selected detail'),
          ),
        ),
      ),
    );
  }
}

void _showSelectedDetailSheet(
  BuildContext context, {
  required String title,
  required Widget detail,
}) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (sheetContext) => Semantics(
      namesRoute: true,
      label: '$title selected detail',
      child: DraggableScrollableSheet(
        initialChildSize: .86,
        minChildSize: .52,
        maxChildSize: .96,
        expand: false,
        builder: (_, scrollController) => Material(
          color: Theme.of(sheetContext).colorScheme.surface,
          child: CustomScrollView(
            controller: scrollController,
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(24, 10, 12, 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          title,
                          style: Theme.of(sheetContext).textTheme.titleLarge,
                        ),
                      ),
                      IconButton(
                        tooltip: 'Close selected detail',
                        onPressed: () => Navigator.of(sheetContext).pop(),
                        icon: const Icon(Icons.close),
                      ),
                    ],
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                sliver: SliverToBoxAdapter(child: detail),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

void _toast(BuildContext context, String message) => ScaffoldMessenger.of(
  context,
).showSnackBar(SnackBar(content: Text(message)));
