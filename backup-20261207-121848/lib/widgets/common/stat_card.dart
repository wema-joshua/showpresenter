import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/extensions/context_extensions.dart';
import '../../core/models/misc_models.dart';
import '../../core/theme/app_text_styles.dart';
import 'glass_card.dart';

class StatCard extends StatelessWidget {
  final StatDatum data;
  const StatCard({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(9),
                decoration: BoxDecoration(
                  color: data.color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(data.icon, size: 18, color: data.color),
              ),
              if (data.delta != null)
                Row(
                  children: [
                    Icon(
                      data.deltaPositive
                          ? LucideIcons.trendingUp
                          : LucideIcons.trendingDown,
                      size: 12,
                      color: data.deltaPositive
                          ? Colors.green
                          : Colors.redAccent,
                    ),
                  ],
                ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            data.value,
            style: AppTextStyles.displayMd(color: context.textPrimaryColor),
          ),
          const SizedBox(height: 4),
          Text(data.label, style: AppTextStyles.body()),
          if (data.delta != null) ...[
            const SizedBox(height: 6),
            Text(
              data.delta!,
              style: AppTextStyles.caption(
                color: data.deltaPositive
                    ? Colors.green.shade600
                    : Colors.redAccent,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
