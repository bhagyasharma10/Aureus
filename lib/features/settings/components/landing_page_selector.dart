import 'package:flutter/material.dart';

import '../../dashboard/widgets/app_shell.dart';

class LandingPageSelector extends StatelessWidget {
  const LandingPageSelector({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final String value;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final validPaths = aureusNavItems.map((item) => item.path).toSet();
    final selected = validPaths.contains(value) ? value : '/';

    return DropdownButtonFormField<String>(
      initialValue: selected,
      decoration: const InputDecoration(labelText: 'Default landing page'),
      items: aureusNavItems
          .map(
            (item) => DropdownMenuItem(
              value: item.path,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(item.icon, size: 18),
                  const SizedBox(width: 8),
                  Text(item.label),
                ],
              ),
            ),
          )
          .toList(),
      onChanged: (path) {
        if (path != null) onChanged(path);
      },
    );
  }
}