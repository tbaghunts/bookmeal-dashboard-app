import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import 'app_sidebar.dart'; // BusinessPickerSheet

/// Shown in any screen that requires a selected business when none is chosen.
/// Displays a prompt with a button that opens the [BusinessPickerSheet].
class NoBusiness extends StatelessWidget {
  const NoBusiness({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: AppColors.blue.withValues(alpha: 0.10),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.store_outlined,
                size: 40,
                color: AppColors.blue,
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'No Business Selected',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Select or create a business to see data here.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.gray500,
                fontSize: 14,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 28),
            FilledButton.icon(
              icon: const Icon(Icons.business_outlined),
              label: const Text('Select Business'),
              onPressed: () => showModalBottomSheet<void>(
                context: context,
                isScrollControlled: true,
                shape: const RoundedRectangleBorder(
                    borderRadius:
                        BorderRadius.vertical(top: Radius.circular(20))),
                builder: (_) => const BusinessPickerSheet(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
