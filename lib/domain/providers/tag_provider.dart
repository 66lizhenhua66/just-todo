import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_todo/data/repositories/local/local_tag_repository.dart';
import 'package:just_todo/data/repositories/tag_repository.dart';
import 'package:just_todo/domain/entities/tag.dart';
import 'database_provider.dart';

final tagRepositoryProvider = Provider<TagRepository>((ref) {
  final db = ref.watch(databaseProvider);
  return LocalTagRepository(db);
});

final allTagsProvider = StreamProvider<List<Tag>>((ref) {
  final repo = ref.watch(tagRepositoryProvider);
  return repo.watchAll();
});
