import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_theme.dart';
import '../core/l10n.dart';
import '../core/routes.dart';
import '../state/customer_controller.dart';
import '../widgets/common.dart';

/// SCREEN 16b - Job Published
class JobPublishedScreen extends StatelessWidget {
  const JobPublishedScreen({super.key});

  void _backHome(BuildContext context) {
    final c = context.read<CustomerController>();
    Navigator.popUntil(context, (r) => r.isFirst);
    c.resetDraft();
  }

  void _postAnother(BuildContext context) {
    final c = context.read<CustomerController>();
    final nav = Navigator.of(context);
    nav.pushNamedAndRemoveUntil(AppRoutes.categories, (r) => r.isFirst);
    c.resetDraft();
  }

  @override
  Widget build(BuildContext context) {
    final job = context.watch<CustomerController>().published;

    // Nothing was published (e.g. opened by mistake): go home.
    if (job == null) {
      return TasklyScaffold(
        body: Center(
          child: GlossyButton(
            label: context.tr('Back to Home', 'ہوم پر واپس جائیں'),
            expand: false,
            onPressed: () => Navigator.popUntil(context, (r) => r.isFirst),
          ),
        ),
      );
    }

    final zone = context.loc(job.zone);

    return TasklyScaffold(
      body: Column(
        children: [
          AppHeader(title: context.tr('Published', 'شائع ہو گیا'), showBack: false),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: MediaQuery.of(context).size.height * 0.6),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // pop-in animation for the check circle
                    TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0.6, end: 1),
                      duration: const Duration(milliseconds: 450),
                      curve: Curves.easeOutBack,
                      builder: (ctx, v, child) => Transform.scale(scale: v, child: child),
                      child: Container(
                        width: 96,
                        height: 96,
                        decoration: const BoxDecoration(
                          gradient: AppGradients.glossy,
                          shape: BoxShape.circle,
                          boxShadow: AppShadows.glossy,
                        ),
                        child: const Icon(Icons.check_rounded, size: 52, color: Colors.white),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
                      decoration: BoxDecoration(color: AppColors.peachSoft, borderRadius: BorderRadius.circular(30)),
                      child: Text(
                        '${context.tr('Job Ref', 'حوالہ نمبر')}: ${job.reference}',
                        style: context.ts(12, weight: FontWeight.w800, color: AppColors.orange),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      context.tr('Your Job is Live!', 'آپ کا کام شائع ہو گیا!'),
                      style: context.ts(21, weight: FontWeight.w800),
                    ),
                    const SizedBox(height: 8),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 280),
                      child: Text(
                        context.tr(
                          'Nearby verified workers in $zone are being notified right now.',
                          'قریبی تصدیق شدہ کاریگروں کو $zone میں اطلاع بھیجی جا رہی ہے۔',
                        ),
                        textAlign: TextAlign.center,
                        style: context.ts(12, weight: FontWeight.w500, color: AppColors.muted, height: 1.5),
                      ),
                    ),
                    const SizedBox(height: 24),
                    SoftCard(
                      child: Column(
                        children: [
                          _summaryRow(context, context.tr('Job', 'کام'), job.title, AppColors.ink, FontWeight.w700),
                          const SizedBox(height: 8),
                          _summaryRow(context, context.tr('Budget', 'بجٹ'), job.budgetLabel, AppColors.orange, FontWeight.w800),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
            child: Column(
              children: [
                GlossyButton(
                  label: context.tr('Back to Home', 'ہوم پر واپس جائیں'),
                  onPressed: () => _backHome(context),
                ),
                const SizedBox(height: 6),
                TextButton(
                  onPressed: () => _postAnother(context),
                  child: Text(
                    context.tr('Post Another Job', 'ایک اور کام پوسٹ کریں'),
                    style: context.ts(12.5, weight: FontWeight.w700, color: AppColors.muted),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _summaryRow(BuildContext context, String label, String value, Color valueColor, FontWeight weight) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: context.ts(12, weight: FontWeight.w500, color: AppColors.faint)),
        const SizedBox(width: 16),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            overflow: TextOverflow.ellipsis,
            style: context.ts(12, weight: weight, color: valueColor),
          ),
        ),
      ],
    );
  }
}
