import 'package:flutter/material.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/constants/app_colors.dart';

class ActivePlanCard extends StatelessWidget {
  const ActivePlanCard({
    super.key,
    required this.planTitle,
    required this.price,
    required this.period,
    required this.isActive,
    required this.renewsAt,
  });

  final String planTitle;
  final String price;
  final String period;
  final bool isActive;
  final String renewsAt;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF0A495C), Color(0xFF158DB2)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Image.asset(AppAssets.kingCrown, width: 20, height: 20),
              const SizedBox(width: 8),
              Text(
                planTitle,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.white,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: isActive ? const Color(0x334CD995) : const Color(0x33FFFFFF),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.circle,
                      size: 7,
                      color: isActive ? const Color(0xFF4CD995) : const Color(0xFFD6EEF6),
                    ),
                    const SizedBox(width: 5),
                    Text(
                      isActive ? 'Active' : 'Free',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: isActive ? const Color(0xFF9DF2C9) : AppColors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                price,
                style: const TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w800,
                  color: AppColors.white,
                ),
              ),
              const SizedBox(width: 4),
              Text(
                period,
                style: const TextStyle(fontSize: 13, color: Color(0xFFCDE9F3)),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            isActive
                ? (renewsAt != '—' ? 'Renews automatically on $renewsAt' : 'Premium features unlocked')
                : 'Upgrade to Premium for unlimited AI chat & fax',
            style: const TextStyle(fontSize: 12, color: Color(0xFFD6EEF6)),
          ),
        ],
      ),
    );
  }
}

class BillingDetailsCard extends StatelessWidget {
  const BillingDetailsCard({
    super.key,
    required this.startedAt,
    required this.nextBilling,
    required this.autoRenew,
  });

  final String startedAt;
  final String nextBilling;
  final bool autoRenew;

  @override
  Widget build(BuildContext context) {
    final rows = [
      ('Started', startedAt),
      ('Next billing', nextBilling),
      ('Auto-renew', autoRenew ? 'On' : 'Off'),
      ('Billed through', 'App Store'),
    ];
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          for (int i = 0; i < rows.length; i++) ...[
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 13),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(rows[i].$1, style: const TextStyle(fontSize: 13, color: AppColors.grey)),
                  Text(
                    rows[i].$2,
                    style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: AppColors.ink),
                  ),
                ],
              ),
            ),
            if (i < rows.length - 1) const Divider(height: 1, color: AppColors.border),
          ],
        ],
      ),
    );
  }
}
