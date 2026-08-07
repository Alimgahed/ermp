import '../../models/domain.dart';

enum EntityType {
  requisition,
  candidate,
  application,
  interview,
  offer,
  notification,
  auditEvent,
}

class EntityRef {
  const EntityRef(this.type, this.id);
  final EntityType type;
  final String id;

  @override
  bool operator ==(Object other) =>
      other is EntityRef && other.type == type && other.id == id;

  @override
  int get hashCode => Object.hash(type, id);
}

enum SortDirection { ascending, descending }

class SortClause {
  const SortClause(this.field, {this.direction = SortDirection.ascending});
  final String field;
  final SortDirection direction;
}

class QueryScope {
  const QueryScope({
    required this.role,
    this.userId,
    this.departmentId,
    this.organizationId = 'CCHF-57357',
  });

  final AppRole role;
  final String? userId;
  final String? departmentId;
  final String organizationId;
}

class EnterpriseQuery<TFilter> {
  const EnterpriseQuery({
    required this.scope,
    required this.filter,
    this.sort = const [],
    this.page = 1,
    this.pageSize = 25,
    this.selected,
    this.savedViewId,
  });

  final QueryScope scope;
  final TFilter filter;
  final List<SortClause> sort;
  final int page;
  final int pageSize;
  final EntityRef? selected;
  final String? savedViewId;
}

class PageSlice<T> {
  const PageSlice({
    required this.items,
    required this.page,
    required this.pageSize,
    required this.total,
  });

  final List<T> items;
  final int page;
  final int pageSize;
  final int total;
}

class EnterpriseSearchResult {
  const EnterpriseSearchResult({
    required this.ref,
    required this.title,
    required this.subtitle,
    required this.keywords,
  });

  final EntityRef ref;
  final String title;
  final String subtitle;
  final String keywords;
}
