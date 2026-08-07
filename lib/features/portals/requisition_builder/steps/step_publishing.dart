import 'package:flutter/material.dart';
import '../../../../core/design_system/enterprise_tokens.dart';
import '../../../../core/localization.dart';
import '../../../../store/requisition_draft_store.dart';
import '../../../../store/demo_store.dart';
import '../../../../domain/models/draft_models.dart';

class StepPublishing extends StatefulWidget {
  const StepPublishing({super.key, required this.draftStore, this.store});
  final RequisitionDraftStore draftStore;
  final DemoStore? store;

  @override
  State<StepPublishing> createState() => _StepPublishingState();
}

class _StepPublishingState extends State<StepPublishing> {
  @override
  void initState() {
    super.initState();
    _initializeSocialPosts();
  }

  void _initializeSocialPosts() {
    if (widget.store == null) return;

    // Initialize social posts if they don't exist
    if (widget.draftStore.draft.socialPosts.isEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        widget.draftStore.updateField((draft) {
          draft.socialPosts = [
            DraftSocialPost(
              platform: 'LinkedIn',
              content: _generateDefaultContent(draft, 'LinkedIn'),
            ),
            DraftSocialPost(
              platform: 'Facebook',
              content: _generateDefaultContent(draft, 'Facebook'),
            ),
            DraftSocialPost(
              platform: 'Instagram',
              content: _generateDefaultContent(draft, 'Instagram'),
            ),
          ];
        });
      });
    }
  }

  String _generateDefaultContent(RequisitionDraft draft, String platform) {
    final title =
        draft.title ??
        tx(context, 'Exciting New Role', 'فرصة وظيفية جديدة ومميزة');
    final departmentName =
        widget.store!.masterData.departments[draft.departmentId]?.name;
    final locationName =
        widget.store!.masterData.locations[draft.locationId]?.name;
    final dept = departmentName == null
        ? tx(context, 'our team', 'فريقنا')
        : enterpriseTx(context, departmentName);
    final loc = locationName == null
        ? tx(context, 'Egypt', 'مصر')
        : enterpriseTx(context, locationName);

    String content = '';

    if (Directionality.of(context) == TextDirection.rtl) {
      if (platform == 'LinkedIn') {
        return '🚀 نبحث عن $title للانضمام إلى $dept في $loc!\n\n'
            'هل ترغب في صنع أثر حقيقي؟ نبحث عن كفاءات متميزة لتنمو معنا.\n\n'
            'قدّم الآن وكن جزءًا من قصة نجاحنا.\n\n'
            '#توظيف #وظائف #مستشفى_57357';
      }
      if (platform == 'Facebook') {
        return '🌟 فرصة عمل جديدة 🌟\n\n'
            'الوظيفة: $title\n'
            'الموقع: $loc\n'
            'القسم: $dept\n\n'
            'انضم إلى فريقنا وقدّم من خلال الرابط أدناه. 👇\n'
            '#وظائف_مصر #توظيف';
      }
      return 'نبحث عن $title!\n📍 $loc\n🏢 $dept\n\n'
          'قدّم من خلال الرابط في النبذة. ✨ #توظيف #وظائف';
    }

    if (platform == 'LinkedIn') {
      content =
          '🚀 We are hiring a $title to join $dept in $loc!\n\n'
          'Are you passionate about making an impact? We are looking for talented professionals to grow with us.\n\n'
          'Apply now and be part of our success story!\n\n'
          '#Hiring #$dept #$loc #Jobs';
    } else if (platform == 'Facebook') {
      content =
          '🌟 WE ARE HIRING! 🌟\n\n'
          'Position: $title\n'
          'Location: $loc\n'
          'Department: $dept\n\n'
          'Join our amazing team! Click the link below to apply. 👇\n'
          '#JobsInEgypt #HiringNow';
    } else {
      content =
          'We\'re looking for a $title!\n📍 $loc\n🏢 $dept\n\nApply via link in bio! ✨ #hiring #jobsearch';
    }

    return content;
  }

  @override
  Widget build(BuildContext context) {
    if (widget.store == null) return const SizedBox.shrink();
    final draft = widget.draftStore.draft;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          tx(context, 'Publishing & Distribution', 'النشر والتوزيع'),
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 8),
        Text(
          tx(
            context,
            'Review generated campaigns and schedule social media publishing.',
            'راجع الحملات المُنشأة وحدد موعد النشر على قنوات التواصل.',
          ),
        ),
        const SizedBox(height: 32),

        // Internal/External Career Sites
        Card(
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(color: context.tokens.borderSubtle),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tx(context, 'Career Portals', 'بوابات الوظائف'),
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 16),
                _PublishingFields(
                  children: [
                    Expanded(
                      child: CheckboxListTile(
                        title: Text(
                          tx(
                            context,
                            'Internal Career Site',
                            'بوابة الوظائف الداخلية',
                          ),
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Text(
                          tx(
                            context,
                            'Visible to current employees only.',
                            'مرئية للموظفين الحاليين فقط.',
                          ),
                        ),
                        value: draft.publishingChannels.contains('Internal'),
                        onChanged: (v) {
                          widget.draftStore.updateField((d) {
                            if (v == true) {
                              d.publishingChannels.add('Internal');
                            } else {
                              d.publishingChannels.remove('Internal');
                            }
                          });
                        },
                      ),
                    ),
                    Expanded(
                      child: CheckboxListTile(
                        title: Text(
                          tx(
                            context,
                            'External Career Site',
                            'بوابة الوظائف الخارجية',
                          ),
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Text(
                          tx(
                            context,
                            'Visible to the public.',
                            'مرئية للجمهور.',
                          ),
                        ),
                        value: draft.publishingChannels.contains('External'),
                        onChanged: (v) {
                          widget.draftStore.updateField((d) {
                            if (v == true) {
                              d.publishingChannels.add('External');
                            } else {
                              d.publishingChannels.remove('External');
                            }
                          });
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  secondary: const Icon(Icons.group_add_outlined),
                  title: Text(
                    tx(
                      context,
                      'Employee Referral Campaign',
                      'حملة ترشيحات الموظفين',
                    ),
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(
                    tx(
                      context,
                      'Create a tracked internal referral link and source journey · DEMO / MOCK',
                      'إنشاء رابط ترشيح داخلي قابل للتتبع ورحلة مصدر · تجريبي / محاكاة',
                    ),
                  ),
                  value: draft.publishingChannels.contains('Referral'),
                  onChanged: (value) {
                    widget.draftStore.updateField((item) {
                      if (value == true) {
                        item.publishingChannels.add('Referral');
                      } else {
                        item.publishingChannels.remove('Referral');
                      }
                    });
                  },
                ),
                const SizedBox(height: 16),
                _PublishingFields(
                  children: [
                    Expanded(
                      child: TextFormField(
                        initialValue:
                            draft.publishingDate
                                ?.toIso8601String()
                                .split('T')
                                .first ??
                            '',
                        decoration: InputDecoration(
                          labelText: tx(context, 'Publish Date', 'تاريخ النشر'),
                          border: const OutlineInputBorder(),
                          prefixIcon: const Icon(Icons.calendar_today),
                        ),
                        onChanged: (v) {
                          widget.draftStore.updateField(
                            (d) => d.publishingDate = DateTime.tryParse(v),
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: TextFormField(
                        initialValue:
                            draft.expiryDate
                                ?.toIso8601String()
                                .split('T')
                                .first ??
                            '',
                        decoration: InputDecoration(
                          labelText: tx(
                            context,
                            'Unpublish Date (automatic)',
                            'تاريخ إيقاف النشر (تلقائي)',
                          ),
                          border: const OutlineInputBorder(),
                          prefixIcon: const Icon(Icons.event_busy),
                        ),
                        onChanged: (v) {
                          widget.draftStore.updateField(
                            (d) => d.expiryDate = DateTime.tryParse(v),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 32),
        Text(
          tx(context, 'Social Media Campaigns', 'حملات التواصل الاجتماعي'),
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 16),

        ...draft.socialPosts.asMap().entries.map((entry) {
          final index = entry.key;
          final post = entry.value;

          Widget avatarChild;
          late Color color;

          if (post.platform == 'LinkedIn') {
            color = const Color(0xFF0A66C2);
            avatarChild = ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Image.asset(
                'assets/images/linkedin_logo.png',
                width: 24,
                height: 24,
                fit: BoxFit.cover,
              ),
            );
          } else if (post.platform == 'Facebook') {
            color = const Color(0xFF1877F2);
            avatarChild = Icon(Icons.facebook, color: color);
          } else {
            color = const Color(0xFFE4405F);
            avatarChild = ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Image.asset(
                'assets/images/instagram_logo.jpg',
                width: 24,
                height: 24,
                fit: BoxFit.cover,
              ),
            );
          }

          return Card(
            margin: const EdgeInsets.only(bottom: 16),
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(color: context.tokens.borderSubtle),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                children: [
                  CircleAvatar(
                    backgroundColor: color.withValues(alpha: 0.1),
                    child: avatarChild,
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          enterpriseTx(context, post.platform),
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          post.enabled
                              ? '${tx(context, 'Scheduled for', 'مجدول في')} '
                                    '${draft.publishingDate?.toIso8601String().split('T').first ?? tx(context, 'publish date', 'تاريخ النشر')}'
                              : tx(context, 'Not scheduled', 'غير مجدول'),
                          style: TextStyle(
                            color: post.enabled
                                ? context.tokens.success
                                : context.tokens.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  OutlinedButton.icon(
                    onPressed: () => _showPreviewDialog(context, post, index),
                    icon: const Icon(Icons.preview),
                    label: Text(
                      tx(
                        context,
                        'Preview & Edit Post',
                        'معاينة المنشور وتعديله',
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Switch(
                    value: post.enabled,
                    activeThumbColor: color,
                    onChanged: (val) {
                      widget.draftStore.updateField((d) {
                        d.socialPosts[index].enabled = val;
                      });
                    },
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  void _showPreviewDialog(
    BuildContext context,
    DraftSocialPost post,
    int index,
  ) {
    final controller = TextEditingController(text: post.content);

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(
            '${enterpriseTx(context, post.platform)} · '
            '${tx(context, 'Post Preview', 'معاينة المنشور')}',
          ),
          content: SizedBox(
            width: 500,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Mock UI of the platform
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: context.tokens.surfaceSubtle,
                      border: Border.all(color: context.tokens.borderSubtle),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            CircleAvatar(
                              backgroundColor: Colors.white,
                              backgroundImage: const NetworkImage(
                                'https://www.57357.org/wp-content/uploads/2019/04/logo-1.png',
                              ),
                            ),
                            const SizedBox(width: 8),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  tx(context, 'Hospital 57357', 'مستشفى 57357'),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  tx(context, 'Just now • 🌍', 'الآن • 🌍'),
                                  style: TextStyle(
                                    color: context.tokens.textSecondary,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        TextField(
                          controller: controller,
                          maxLines: 8,
                          decoration: InputDecoration(
                            border: InputBorder.none,
                            hintText: tx(
                              context,
                              'What do you want to talk about?',
                              'ما الذي تريد مشاركته؟',
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Container(
                          height: 200,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: context.tokens.surfaceStrong,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: context.tokens.borderSubtle,
                            ),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.image,
                                size: 48,
                                color: context.tokens.textTertiary,
                              ),
                              const SizedBox(height: 8),
                              TextButton.icon(
                                onPressed: () {
                                  // Real app would open file picker here
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        tx(
                                          context,
                                          'Image picker opened · DEMO / MOCK',
                                          'تم فتح اختيار الصورة · تجريبي / محاكاة',
                                        ),
                                      ),
                                    ),
                                  );
                                },
                                icon: const Icon(Icons.upload_file),
                                label: Text(
                                  tx(
                                    context,
                                    'Upload Custom Image',
                                    'رفع صورة مخصصة',
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(tx(context, 'Cancel', 'إلغاء')),
            ),
            FilledButton(
              onPressed: () {
                widget.draftStore.updateField((d) {
                  d.socialPosts[index].content = controller.text;
                  d.socialPosts[index].enabled =
                      true; // Auto enable if they save
                });
                Navigator.pop(context);
              },
              child: Text(tx(context, 'Save Content', 'حفظ المحتوى')),
            ),
          ],
        );
      },
    );
  }
}

class _PublishingFields extends StatelessWidget {
  const _PublishingFields({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      if (constraints.maxWidth >= 760) return Row(children: children);
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children.map((child) {
          if (child is Expanded) return child.child;
          if (child is SizedBox && child.width != null) {
            return SizedBox(height: child.width);
          }
          return child;
        }).toList(),
      );
    },
  );
}
