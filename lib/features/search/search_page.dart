import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_todo/domain/providers/task_provider.dart';
import 'package:just_todo/shared/widgets/empty_state.dart';
import 'search_result_item.dart';

class SearchPage extends ConsumerStatefulWidget {
  const SearchPage({super.key});

  @override
  ConsumerState<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends ConsumerState<SearchPage> {
  final _controller = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: TextField(
          controller: _controller,
          autofocus: true,
          decoration: InputDecoration(hintText: l.searchTasks),
          onChanged: (value) => setState(() => _query = value),
        ),
      ),
      body: _query.isEmpty
        ? Center(child: Text(l.searchHint))
        : _buildResults(l),
    );
  }

  Widget _buildResults(l) {
    final resultsAsync = ref.watch(searchTasksProvider(_query));
    return resultsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Error: $e')),
      data: (tasks) {
        if (tasks.isEmpty) return EmptyState(icon: Icons.search_off, text: l.noResults);
        return ListView.builder(
          itemCount: tasks.length,
          itemBuilder: (_, i) => SearchResultItem(task: tasks[i]),
        );
      },
    );
  }
}
