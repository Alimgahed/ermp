import 'package:flutter/material.dart';

import '../../core/localization/enterprise_localizations.dart';
import '../../models/domain.dart';

class ShellDestination {
  const ShellDestination(this.id, this.icon);
  final String id;
  final IconData icon;
}

class ShellNavigateNotification extends Notification {
  const ShellNavigateNotification(this.page);
  final String page;
}

class ShellGroup {
  const ShellGroup(this.label, this.destinations);
  final AppString label;
  final List<ShellDestination> destinations;
}

const _destinations = <String, ShellDestination>{
  'overview': ShellDestination('overview', Icons.space_dashboard_outlined),
  'requisitions': ShellDestination('requisitions', Icons.assignment_outlined),
  'publishing': ShellDestination('publishing', Icons.campaign_outlined),
  'candidates': ShellDestination('candidates', Icons.groups_2_outlined),
  'interviews': ShellDestination('interviews', Icons.calendar_month_outlined),
  'offers': ShellDestination('offers', Icons.description_outlined),
  'talent': ShellDestination('talent', Icons.hub_outlined),
  'messages': ShellDestination('messages', Icons.mark_email_unread_outlined),
  'analytics': ShellDestination('analytics', Icons.query_stats_outlined),
  'workflow': ShellDestination('workflow', Icons.account_tree_outlined),
  'administration': ShellDestination(
    'administration',
    Icons.admin_panel_settings_outlined,
  ),
  'audit': ShellDestination('audit', Icons.policy_outlined),
  'jobs': ShellDestination('jobs', Icons.work_outline),
  'applications': ShellDestination(
    'applications',
    Icons.track_changes_outlined,
  ),
  'workforce': ShellDestination('workforce', Icons.groups_outlined),

  'my_interviews': ShellDestination('my_interviews', Icons.event_available_outlined),
  'profile': ShellDestination('profile', Icons.person_outline),
  'saved_jobs': ShellDestination('saved_jobs', Icons.favorite_border_outlined),
  'documents': ShellDestination('documents', Icons.folder_outlined),
  'settings': ShellDestination('settings', Icons.settings_outlined),
};

List<ShellGroup> shellGroups(AppRole role, {bool isInterviewer = false}) {
  final groups = switch (role) {
  AppRole.hr => [
    ShellGroup(AppString.groupWorkforce, [
      _destinations['overview']!,

      _destinations['requisitions']!,
    ]),
    ShellGroup(AppString.groupTalent, [
      _destinations['publishing']!,
      _destinations['candidates']!,
      _destinations['talent']!,
    ]),
    ShellGroup(AppString.groupDecision, [
      _destinations['interviews']!,
      _destinations['offers']!,
    ]),
    ShellGroup(AppString.groupCommunication, [_destinations['messages']!]),
    ShellGroup(AppString.groupGovernance, [
      _destinations['workflow']!,
      _destinations['administration']!,
      _destinations['audit']!,
    ]),
  ],
  AppRole.manager => [
    ShellGroup(AppString.groupWorkforce, [
      _destinations['workforce']!,
    ]),
    ShellGroup(AppString.groupMyWork, [
      _destinations['overview']!,
      _destinations['requisitions']!,
      _destinations['candidates']!,
    ]),
    ShellGroup(AppString.groupDecision, [_destinations['interviews']!]),
    ShellGroup(AppString.groupCommunication, [_destinations['messages']!]),
  ],
  AppRole.candidate => [
    ShellGroup(AppString.groupMyCareer, [
      _destinations['overview']!,
      _destinations['applications']!,
      _destinations['interviews']!,
      _destinations['offers']!,
    ]),
    ShellGroup(AppString.groupDiscover, [
      _destinations['jobs']!,
      _destinations['saved_jobs']!,
    ]),
    ShellGroup(AppString.groupAccount, [
      _destinations['profile']!,
      _destinations['documents']!,
      _destinations['settings']!,
    ]),
  ],
  AppRole.executive => [
    ShellGroup(AppString.groupLeadership, [
      _destinations['overview']!,
      _destinations['analytics']!,
    ]),
    ShellGroup(AppString.groupGovernance, [
      _destinations['workflow']!,
      _destinations['audit']!,
    ]),
  ],
  };

  if (isInterviewer) {
    groups.insert(0, ShellGroup(AppString.groupDecision, [
      _destinations['my_interviews']!,
    ]));
  }
  return groups;
}

List<String> shellPageIds(AppRole role, {bool isInterviewer = false}) => shellGroups(role, isInterviewer: isInterviewer)
    .expand((group) => group.destinations)
    .map((destination) => destination.id)
    .toList(growable: false);
