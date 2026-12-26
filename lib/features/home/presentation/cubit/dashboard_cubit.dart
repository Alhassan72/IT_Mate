import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sqflite/sqflite.dart';
import '../../../../core/database/app_database.dart';
import '../../../../core/database/db_tables.dart';
import '../../../../core/utils/date_formatter.dart';

class RecentActivityItem extends Equatable {
  const RecentActivityItem({
    required this.id,
    required this.entityType,
    required this.entityId,
    required this.title,
    required this.subtitle,
    required this.createdAt,
  });

  final String id;
  final String entityType;
  final String entityId;
  final String title;
  final String subtitle;
  final DateTime createdAt;

  @override
  List<Object?> get props => [id, entityType, entityId, title, subtitle, createdAt];
}

class RecentProblemItem extends Equatable {
  const RecentProblemItem({
    required this.id,
    required this.title,
    required this.categoryName,
    required this.stepsCount,
  });

  final String id;
  final String title;
  final String categoryName;
  final int stepsCount;

  @override
  List<Object?> get props => [id, title, categoryName, stepsCount];
}

class DashboardState extends Equatable {
  const DashboardState({
    this.loading = true,
    this.problemsCount = 0,
    this.devicesCount = 0,
    this.notesCount = 0,
    this.passwordsCount = 0,
    this.recentProblems = const [],
    this.activities = const [],
  });

  final bool loading;
  final int problemsCount;
  final int devicesCount;
  final int notesCount;
  final int passwordsCount;
  final List<RecentProblemItem> recentProblems;
  final List<RecentActivityItem> activities;

  @override
  List<Object?> get props => [
        loading,
        problemsCount,
        devicesCount,
        notesCount,
        passwordsCount,
        recentProblems,
        activities,
      ];
}

class DashboardCubit extends Cubit<DashboardState> {
  DashboardCubit(this._appDatabase) : super(const DashboardState());
  final AppDatabase _appDatabase;

  Future<void> refresh() async {
    final db = await _appDatabase.database;
    final pCount = Sqflite.firstIntValue(await db.rawQuery('SELECT COUNT(*) FROM ${DbTables.problems}')) ?? 0;
    final dCount = Sqflite.firstIntValue(await db.rawQuery('SELECT COUNT(*) FROM ${DbTables.devices}')) ?? 0;
    final nCount = Sqflite.firstIntValue(await db.rawQuery('SELECT COUNT(*) FROM ${DbTables.notes}')) ?? 0;
    final pwCount = Sqflite.firstIntValue(await db.rawQuery('SELECT COUNT(*) FROM ${DbTables.passwords}')) ?? 0;

    final recentRows = await db.rawQuery('''
      SELECT p.id, p.title, c.name AS cat_name,
        (SELECT COUNT(*) FROM ${DbTables.problemSteps} s WHERE s.problem_id = p.id) AS steps_count
      FROM ${DbTables.problems} p
      INNER JOIN ${DbTables.problemCategories} c ON c.id = p.category_id
      ORDER BY COALESCE(p.last_opened_at, p.updated_at) DESC
      LIMIT 3
    ''');

    final actRows = await db.query(
      DbTables.recentActivity,
      orderBy: 'created_at DESC',
      limit: 6,
    );

    emit(DashboardState(
      loading: false,
      problemsCount: pCount,
      devicesCount: dCount,
      notesCount: nCount,
      passwordsCount: pwCount,
      recentProblems: recentRows
          .map((r) => RecentProblemItem(
                id: r['id'] as String,
                title: r['title'] as String,
                categoryName: (r['cat_name'] as String?) ?? 'Other',
                stepsCount: (r['steps_count'] as int?) ?? 0,
              ))
          .toList(),
      activities: actRows
          .map((r) => RecentActivityItem(
                id: r['id'] as String,
                entityType: r['entity_type'] as String,
                entityId: r['entity_id'] as String,
                title: r['title'] as String,
                subtitle: (r['subtitle'] as String?) ?? '',
                createdAt: DateFormatter.parseIso(r['created_at'] as String?),
              ))
          .toList(),
    ));
  }
}
