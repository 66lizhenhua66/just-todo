import 'package:just_todo/domain/entities/tag.dart';

abstract class TagRepository {
  Stream<List<Tag>> watchAll();
  Future<Tag> createTag({required String name, int? color});
  Future<Tag> updateTag(Tag tag);
  Future<void> deleteTag(String id);
}
