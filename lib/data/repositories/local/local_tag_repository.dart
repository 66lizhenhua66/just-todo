import 'package:drift/drift.dart';
import 'package:just_todo/data/database/app_database.dart' as db;
import 'package:just_todo/data/database/dao/tag_dao.dart';
import 'package:just_todo/data/repositories/tag_repository.dart';
import 'package:just_todo/domain/entities/tag.dart';
import 'package:uuid/uuid.dart';

class LocalTagRepository implements TagRepository {
  final TagDao _dao;
  final _uuid = const Uuid();

  LocalTagRepository(db.AppDatabase database) : _dao = TagDao(database);

  @override
  Stream<List<Tag>> watchAll() =>
    _dao.watchAll().map((rows) => rows.map((r) =>
      Tag(id: r.id, name: r.name, color: r.color, ownerId: r.ownerId, organizationId: r.organizationId)).toList());

  @override
  Future<Tag> createTag({required String name, int? color}) async {
    final companion = db.TagsCompanion.insert(id: _uuid.v4(), name: name, color: Value(color));
    final row = await _dao.insert(companion);
    return Tag(id: row.id, name: row.name, color: row.color, ownerId: row.ownerId, organizationId: row.organizationId);
  }

  @override
  Future<Tag> updateTag(Tag tag) async {
    await _dao.updateTag(db.TagsCompanion(
      id: Value(tag.id), name: Value(tag.name), color: Value(tag.color), ownerId: Value(tag.ownerId), organizationId: Value(tag.organizationId)));
    return tag;
  }

  @override
  Future<void> deleteTag(String id) => _dao.deleteTag(id);
}
