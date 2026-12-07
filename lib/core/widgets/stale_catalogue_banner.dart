import 'package:flutter/material.dart';

class StaleCatalogueBanner extends StatelessWidget {
  const StaleCatalogueBanner({super.key});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.secondaryContainer,
        borderRadius: BorderRadius.circular(8),
      ),
      child: const Padding(
        padding: EdgeInsets.all(12),
        child: Row(
          children: [
            Icon(Icons.cloud_off_outlined),
            SizedBox(width: 10),
            Expanded(
              child: Text(
                'Offline: saved search results. They may be outdated.',
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
