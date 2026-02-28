import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:carminder/core/constants/app_colors.dart';
import 'package:carminder/features/home/providers/car_providers.dart';
import 'package:carminder/features/home/providers/service_providers.dart';
import 'package:carminder/features/reminders/providers/reminder_providers.dart';

class DashboardSummary extends ConsumerWidget {
  const DashboardSummary({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedCar = ref.watch(selectedCarProvider);
    if (selectedCar == null) return const SizedBox.shrink();

    final servicesAsync = ref.watch(servicesByCarProvider(selectedCar.id!));
    final remindersAsync = ref.watch(pendingRemindersProvider(selectedCar.id!));

    return Card(
      elevation: 2, // Senior Tip: Softer shadows are more modern
      shadowColor: Colors.black12,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Overview', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                Icon(Icons.bar_chart_rounded, color: AppColors.primary),
              ],
            ),
            const SizedBox(height: 20),
            // Senior Tip: IntrinsicHeight allows VerticalDividers to work properly in a Row
            IntrinsicHeight(
              child: Row(
                children: [
                  Expanded(
                    child: _SummaryItem(
                      label: 'Total Spent',
                      // Senior Tip: Handle loading gracefully with a small text placeholder or skeleton
                      value: servicesAsync.when(
                        data: (s) => '\$${s.fold(0.0, (sum, item) => sum + item.totalPrice).toStringAsFixed(0)}',
                        loading: () => '-',
                        error: (_,__) => 'Error',
                      ),
                      icon: Icons.attach_money,
                      color: Colors.green,
                    ),
                  ),
                  const VerticalDivider(thickness: 1, width: 32, color: Colors.grey),
                  Expanded(
                    child: _SummaryItem(
                      label: 'Services',
                      value: servicesAsync.when(
                        data: (s) => s.length.toString(),
                        loading: () => '-',
                        error: (_,__) => '-',
                      ),
                      icon: Icons.build_circle_outlined,
                      color: Colors.blue,
                    ),
                  ),
                  const VerticalDivider(thickness: 1, width: 32, color: Colors.grey),
                  Expanded(
                    child: _SummaryItem(
                      label: 'Pending',
                      value: remindersAsync.when(
                        data: (r) => r.length.toString(),
                        loading: () => '-',
                        error: (_,__) => '-',
                      ),
                      icon: Icons.notifications_active_outlined,
                      color: Colors.orange,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryItem extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _SummaryItem({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: color, size: 20),
        ),
        const SizedBox(height: 8),
        Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
        Text(label, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.grey)),
      ],
    );
  }
}