import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_theme.dart';
import '../core/l10n.dart';
import '../core/routes.dart';
import '../models/models.dart';
import '../state/worker_controller.dart';
import '../widgets/bottom_navs.dart';
import '../widgets/common.dart';

/// SCREEN 10 - Hiring Requests (worker)
class HiringRequestsScreen extends StatefulWidget {
  const HiringRequestsScreen({super.key});

  @override
  State<HiringRequestsScreen> createState() => _HiringRequestsScreenState();
}

class _HiringRequestsScreenState extends State<HiringRequestsScreen> {
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<WorkerController>().ensureAll();
    });
    // Refresh the countdown text every 30 seconds.
    _ticker = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  Future<void> _accept(HiringRequest hr) async {
    final w = context.read<WorkerController>();
    final nav = Navigator.of(context);
    final okMsg = context.trNow('Assignment confirmed!', 'کام منظور ہو گیا!');
    final failMsg = context.trNow('Something went wrong. Try again.', 'کچھ غلط ہو گیا۔ دوبارہ کوشش کریں۔');

    final confirmed = await showConfirmDialog(
      context,
      title: context.trNow('Accept Hiring Request?', 'کام کی پیشکش قبول کریں؟'),
      message: context.trNow(
        'Confirm accepting "${hr.service.en}" from ${hr.customerName} for ${formatMoney(hr.budget)}?',
        'کیا آپ ${hr.customerName} کا کام ${formatMoney(hr.budget)} میں قبول کرنا چاہتے ہیں؟',
      ),
      icon: Icons.check_circle_rounded,
      confirmLabel: context.trNow('Accept', 'قبول کریں'),
      cancelLabel: context.trNow('Cancel', 'منسوخ'),
    );
    if (confirmed != true || !mounted) return;

    final ok = await w.respond(hr.id, accept: true);
    if (!mounted) return;
    showToast(context, ok ? okMsg : failMsg);
    if (ok) nav.pushReplacementNamed(AppRoutes.work);
  }

  Future<void> _decline(HiringRequest hr) async {
    final w = context.read<WorkerController>();
    final okMsg = context.trNow('Declined', 'مسترد کر دی گئی');
    final failMsg = context.trNow('Something went wrong. Try again.', 'کچھ غلط ہو گیا۔ دوبارہ کوشش کریں۔');

    final confirmed = await showConfirmDialog(
      context,
      title: context.trNow('Decline Request?', 'پیشکش مسترد کریں؟'),
      message: context.trNow(
        "Decline ${hr.customerName}'s hiring request?",
        'کیا آپ ${hr.customerName} کی پیشکش مسترد کرنا چاہتے ہیں؟',
      ),
      icon: Icons.error_outline_rounded,
      confirmLabel: context.trNow('Decline', 'مسترد'),
      cancelLabel: context.trNow('Keep', 'رہنے دیں'),
      danger: true,
    );
    if (confirmed != true || !mounted) return;

    final ok = await w.respond(hr.id, accept: false);
    if (!mounted) return;
    showToast(context, ok ? okMsg : failMsg);
  }

  @override
  Widget build(BuildContext context) {
    final w = context.watch<WorkerController>();
    final offers = w.openOffers;

    return TasklyScaffold(
      bottomBar: const WorkerBottomNav(active: WorkerTab.offers),
      body: Column(
        children: [
          AppHeader(
            title: context.tr('Hiring Requests', 'کام کی پیشکشیں'),
            actions: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(color: AppColors.peachSoft, borderRadius: BorderRadius.circular(30)),
                child: Text(
                  '${offers.length} ${context.tr('New', 'نئی')}',
                  style: context.ts(11, weight: FontWeight.w800, color: AppColors.orange),
                ),
              ),
            ],
          ),
          Expanded(
            child: StatusView(
              status: w.hiringStatus,
              onRetry: w.loadHiring,
              builder: (ctx) => RefreshIndicator(
                color: AppColors.orange,
                onRefresh: w.loadHiring,
                child: offers.isEmpty
                    ? ListView(
                        padding: const EdgeInsets.all(16),
                        children: [
                          const SizedBox(height: 24),
                          EmptyStateCard(
                            icon: Icons.done_all_rounded,
                            iconColor: AppColors.success,
                            iconBackground: AppColors.successBg,
                            title: ctx.tr('All caught up!', 'تمام پیشکشیں مکمل!'),
                            message: ctx.tr(
                              'View your confirmed assignments in My Active Work.',
                              'منظور شدہ کام دیکھنے کے لیے میرا کام کھولیں۔',
                            ),
                            buttonLabel: ctx.tr('Go to Active Work', 'میرا جاری کام'),
                            onPressed: () => Navigator.pushReplacementNamed(ctx, AppRoutes.work),
                          ),
                        ],
                      )
                    : ListView.separated(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                        itemCount: offers.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 14),
                        itemBuilder: (c, i) => _OfferCard(
                          offer: offers[i],
                          busy: w.busyIds.contains(offers[i].id),
                          onAccept: () => _accept(offers[i]),
                          onDecline: () => _decline(offers[i]),
                        ),
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _OfferCard extends StatelessWidget {
  const _OfferCard({required this.offer, required this.busy, required this.onAccept, required this.onDecline});
  final HiringRequest offer;
  final bool busy;
  final VoidCallback onAccept;
  final VoidCallback onDecline;

  @override
  Widget build(BuildContext context) {
    final hr = offer;
    return SoftCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              StatusBadge(
                label: formatTimeLeft(hr.expiresAt, context.isUr),
                icon: Icons.timer_outlined,
                background: AppColors.peachSoft,
                foreground: AppColors.orange,
              ),
              Text(formatMoney(hr.budget), style: context.ts(16, weight: FontWeight.w800)),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              SizedBox(
                width: 56,
                height: 56,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: AppImage(url: hr.imageUrl, categoryId: hr.categoryId),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(context.loc(hr.service), style: context.ts(15, weight: FontWeight.w800)),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            hr.customerName,
                            overflow: TextOverflow.ellipsis,
                            style: context.ts(12, weight: FontWeight.w700, color: const Color(0xFF57534E)),
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Icon(Icons.star_rounded, size: 14, color: Color(0xFFFBBF24)),
                        Text(
                          ' ${hr.customerRating.toStringAsFixed(1)}',
                          style: context.ts(12, weight: FontWeight.w700, color: const Color(0xFFF59E0B)),
                        ),
                        if (hr.customerVerified) ...[
                          const SizedBox(width: 6),
                          const Icon(Icons.verified_rounded, size: 15, color: AppColors.success),
                        ],
                      ],
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        const Icon(Icons.location_on_rounded, size: 12, color: AppColors.orange),
                        const SizedBox(width: 3),
                        Expanded(
                          child: Text(
                            context.loc(hr.area),
                            overflow: TextOverflow.ellipsis,
                            style: context.ts(11, weight: FontWeight.w500, color: AppColors.faint),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (context.loc(hr.message).trim().isNotEmpty) ...[
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: AppColors.cream, borderRadius: BorderRadius.circular(16)),
              child: Text(
                context.loc(hr.message),
                style: context.ts(12, weight: FontWeight.w500, color: AppColors.muted, fontStyle: FontStyle.italic),
              ),
            ),
          ],
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Opacity(
                  opacity: busy ? 0.5 : 1,
                  child: OutlinedButton.icon(
                    onPressed: busy ? null : onDecline,
                    icon: const Icon(Icons.close_rounded, size: 18),
                    label: Text(context.tr('Decline', 'انکار'), style: context.ts(12, weight: FontWeight.w700, color: AppColors.danger)),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.danger,
                      backgroundColor: AppColors.dangerBg,
                      side: const BorderSide(color: Color(0xFFFECDD3)),
                      shape: const StadiumBorder(),
                      padding: const EdgeInsets.symmetric(vertical: 11),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: GlossyButton(
                  label: context.tr('Accept', 'قبول کریں'),
                  leading: Icons.check_rounded,
                  loading: busy,
                  verticalPadding: 11,
                  fontSize: 12,
                  onPressed: onAccept,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
