import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/providers/task_provider.dart';
import '../models/task_view_filter.dart';

class TaskToolbar extends ConsumerStatefulWidget {
  const TaskToolbar({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  final TaskViewFilter selected;
  final ValueChanged<TaskViewFilter> onChanged;

  @override
  ConsumerState<TaskToolbar> createState() =>
      _TaskToolbarState();
}

class _TaskToolbarState
    extends ConsumerState<TaskToolbar> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();

    _searchController = TextEditingController();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment:
          CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 350,
          child: TextField(
            controller: _searchController,
            onChanged: (value) {
                ref
                    .read(
                        taskSearchProvider.notifier,
                    )
                    .setQuery(value);

                setState(() {});
                },
            decoration: InputDecoration(
              hintText: 'Search tasks...',
              prefixIcon:
                  const Icon(Icons.search),
              suffixIcon:
                  _searchController.text.isEmpty
                      ? null
                      : IconButton(
                          icon: const Icon(
                            Icons.clear,
                          ),
                          onPressed: () {
                            _searchController
                                .clear();

                            ref
                                .read(
                                  taskSearchProvider
                                      .notifier,
                                )
                                .clear();

                            setState(() {});
                          },
                        ),
              border:
                  const OutlineInputBorder(),
            ),
          ),
        ),

        const SizedBox(height: 16),

        Wrap(
          spacing: 12,
          runSpacing: 8,
          children: TaskViewFilter.values
              .map(
                (filter) => ChoiceChip(
                  label: Text(filter.name),
                  selected:
                      widget.selected ==
                      filter,
                  onSelected: (_) =>
                      widget.onChanged(filter),
                ),
              )
              .toList(),
        ),
      ],
    );
  }
}