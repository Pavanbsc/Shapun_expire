import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:intl/intl.dart';
import '../../services/item_service.dart';
import '../../theme/app_theme.dart';

class ExpiryCard extends StatelessWidget {
  final ExpiryItem item;
  final VoidCallback? onTap;

  const ExpiryCard({super.key, required this.item, this.onTap});

  @override
  Widget build(BuildContext context) {
    final days = item.daysRemaining;
    Color statusColor;
    double progressValue; // 0.0 to 1.0

    // Logic for color and progress
    if (days < 0) {
      statusColor = AppTheme.error;
      progressValue = 0.0;
    } else if (days <= 7) {
      statusColor = Colors.orange;
      progressValue = days / 30.0;
    } else if (days <= 30) {
      statusColor = Colors.amber.shade700;
      progressValue = days / 60.0;
    } else {
      statusColor = AppTheme.secondary;
      progressValue = 1.0;
    }

    // Clamp progress
    progressValue = progressValue.clamp(0.0, 1.0);

    return Card(
      elevation: 4,
      shadowColor: Colors.black.withValues(alpha: 0.05),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.grey.withValues(alpha: 0.1)),
          ),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Icon Container
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: statusColor.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Icon(
                        _getCategoryIcon(item.category),
                        color: statusColor,
                        size: 24,
                      ),
                    ),
                    const Gap(16),
                    // Content
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.title,
                            style: Theme.of(
                              context,
                            ).textTheme.titleLarge?.copyWith(fontSize: 16),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const Gap(4),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: Theme.of(
                                context,
                              ).colorScheme.surfaceContainerHighest,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              item.category,
                              style: Theme.of(context).textTheme.labelSmall
                                  ?.copyWith(
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.onSurfaceVariant,
                                    fontWeight: FontWeight.normal,
                                  ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Gap(8),
                    // Date
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          DateFormat('MMM dd').format(item.expiryDate),
                          style: Theme.of(context).textTheme.bodyLarge
                              ?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: statusColor,
                              ),
                        ),
                        Text(
                          DateFormat('yyyy').format(item.expiryDate),
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              // Progress Bar
              ClipRRect(
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(20),
                  bottomRight: Radius.circular(20),
                ),
                child: LinearProgressIndicator(
                  value: progressValue,
                  backgroundColor: statusColor.withValues(alpha: 0.1),
                  valueColor: AlwaysStoppedAnimation<Color>(statusColor),
                  minHeight: 6,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  IconData _getCategoryIcon(String category) {
    switch (category.toLowerCase()) {
      case 'food':
        return Icons.restaurant;
      case 'medicine':
        return Icons.medication;
      case 'document':
        return Icons.description;
      case 'gadget':
        return Icons.devices;
      default:
        return Icons.inventory_2_outlined;
    }
  }
}
