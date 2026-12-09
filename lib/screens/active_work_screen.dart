import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_theme.dart';
import '../core/l10n.dart';
import '../core/routes.dart';
import '../models/models.dart';
import '../state/worker_controller.dart';
import '../widgets/bottom_navs.dart';
import '../widgets/common.dart';

/// SCREEN 11 - My Active Work (worker)
class ActiveWorkScreen extends StatefulWidget {
  const ActiveWorkScreen({super.key});

  @override
  State<ActiveWorkScreen> createState() => _ActiveWorkScreenState();
}

class _ActiveWorkScreenState extends State<ActiveWorkScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<WorkerController>().ensureAll();
    });
  }

  @override
  Widget build(BuildContext context) {
    final w = context.watch<WorkerController>();

    return TasklyScaffold(
      bottomBar: const WorkerBottomNav(active: WorkerTab.work),
      body: Column(
        children: [
          AppHeader(title: context.tr('My Active Work', 'میرا جاری کام')),
          Expanded(
            child: StatusView(
              status: w.workStatus,
              onRetry: w.loadWork,
              builder: (ctx) => RefreshIndicator(
                color: AppColors.orange,
                onRefresh: w.loadWork,
                child: w.work.isEmpty
                    ? ListView(
                        padding: const EdgeInsets.all(16),
                        children: [
                          const SizedBox(height: 24),
                          EmptyStateCard(
                            icon: Icons.work_outline_rounded,
                            title: ctx.tr('No active work yet', 'ابھی کوئی جاری کام نہیں'),
                            message: ctx.tr(
                              'Accept a hiring request and it will show up here.',
                              'کوئی پیشکش قبول کریں، وہ یہاں نظر آئے گی۔',
                            ),
                            buttonLabel: ctx.tr('See Offers', 'پیشکشیں دیکھیں'),
                            onPressed: () => Navigator.pushReplacementNamed(ctx, AppRoutes.offers),
                          ),
                        ],
                      )
                    : ListView.separated(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                        itemCount: w.work.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 14),
                        itemBuilder: (c, i) => _WorkCard(work: w.work[i]),
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _WorkCard extends StatelessWidget {
  const _WorkCard({required this.work});
  final ActiveWork work;

  String _pillText(BuildContext context) {
    if (work.step == WorkStep.completed) return context.tr('Completed', 'مکمل');
    if (work.step == WorkStep.inProgress) return context.tr('In Progress', 'جاری ہے');
    return formatSchedule(work.scheduledAt, context.isUr);
  }

  @override
  Widget build(BuildContext context) {
    final highlighted = work.step != WorkStep.accepted || isToday(work.scheduledAt);
    final subtitle = work.contactUnlocked ? work.customerName : '${work.customerName} · ${work.areaShort}';

    return SoftCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              SizedBox(
                width: 56,
                height: 56,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: AppImage(url: work.imageUrl, categoryId: work.categoryId),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                      decoration: BoxDecoration(
                        color: highlighted ? AppColors.peachSoft : AppColors.stoneBg,
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: Text(
                        _pillText(context),
                        style: context.ts(
                          10,
                          weight: FontWeight.w800,
                          color: highlighted ? AppColors.orange : AppColors.muted,
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(context.loc(work.title), style: context.ts(14, weight: FontWeight.w800, height: 1.3)),
                    Text(subtitle, style: context.ts(12, weight: FontWeight.w500, color: AppColors.muted)),
                  ],
                ),
              ),
              CircleIconButton(
                icon: Icons.chat_bubble_outline_rounded,
                color: AppColors.orange,
                background: AppColors.peachSoft,
                size: 40,
                onTap: () => Navigator.pushNamed(context, AppRoutes.chat, arguments: work.customerName),
              ),
            ],
          ),
          // Address + phone are only shown when the backend says they are unlocked.
          if (work.contactUnlocked) ...[
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.cream,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0x80F6D8BE)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.lock_open_rounded, size: 14, color: AppColors.success),
                      const SizedBox(width: 6),
                      Text(
                        context.tr('Authorized Contact Unlocked', 'مکمل پتہ اور رابطہ دستیاب ہے'),
                        style: context.ts(11, weight: FontWeight.w700, color: AppColors.success),
                      ),
                    ],
                  ),
                  if (work.address != null) ...[
                    const SizedBox(height: 4),
                    Text(work.address!, style: context.ts(12, weight: FontWeight.w600)),
                  ],
                  if (work.customerPhone != null) ...[
                    const SizedBox(height: 2),
                    // Phone numbers stay left-to-right even in Urdu.
                    Directionality(
                      textDirection: TextDirection.ltr,
                      child: Text(
                        work.customerPhone!,
                        style: context.ts(12, weight: FontWeight.w700, color: AppColors.orange),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 12),
            GlossyButton(
              leading: Icons.tune_rounded,
              label: context.tr('Update Work Progress', 'کام کی پیشرفت اپڈیٹ کریں'),
              verticalPadding: 12,
              fontSize: 12,
              onPressed: () => Navigator.pushNamed(context, AppRoutes.progress, arguments: work.id),
            ),
          ],
        ],
      ),
    );
  }
}
