import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_theme.dart';
import '../core/l10n.dart';
import '../models/models.dart';
import '../state/worker_controller.dart';
import '../widgets/common.dart';

/// SCREEN 12 - Work Progress (worker). Opened with the work id as argument.
class WorkProgressScreen extends StatelessWidget {
  const WorkProgressScreen({super.key});

  Future<void> _start(BuildContext context, ActiveWork work) async {
    final w = context.read<WorkerController>();
    final failMsg = context.trNow('Could not update. Try again.', 'اپڈیٹ نہیں ہو سکا۔ دوبارہ کوشش کریں۔');
    final ok = await w.setStep(work.id, WorkStep.inProgress);
    if (!ok && context.mounted) showToast(context, failMsg);
  }

  Future<void> _complete(BuildContext context, ActiveWork work) async {
    final w = context.read<WorkerController>();
    final okMsg = context.trNow('Marked completed!', 'مکمل قرار دیا گیا!');
    final failMsg = context.trNow('Could not update. Try again.', 'اپڈیٹ نہیں ہو سکا۔ دوبارہ کوشش کریں۔');

    final confirmed = await showConfirmDialog(
      context,
      title: context.trNow('Mark Completed?', 'کام مکمل ہو گیا؟'),
      message: context.trNow(
        'The customer will be notified to confirm completion.',
        'کسٹمر کو تصدیق کے لیے اطلاع بھیجی جائے گی۔',
      ),
      icon: Icons.check_circle_rounded,
      confirmLabel: context.trNow('Confirm', 'مکمل ہے'),
      cancelLabel: context.trNow('Not Yet', 'ابھی نہیں'),
    );
    if (confirmed != true || !context.mounted) return;

    final ok = await w.setStep(work.id, WorkStep.completed);
    if (context.mounted) showToast(context, ok ? okMsg : failMsg);
  }

  @override
  Widget build(BuildContext context) {
    final id = ModalRoute.of(context)?.settings.arguments;
    final w = context.watch<WorkerController>();
    final work = id is String ? w.workById(id) : null;

    if (work == null) {
      return TasklyScaffold(
        body: Column(
          children: [
            AppHeader(title: context.tr('Work Progress', 'کام کی پیشرفت')),
            Padding(
              padding: const EdgeInsets.all(20),
              child: EmptyStateCard(
                icon: Icons.search_off_rounded,
                title: context.tr('Job not found', 'کام نہیں ملا'),
                message: context.tr('This job may have been removed.', 'ہو سکتا ہے یہ کام ہٹا دیا گیا ہو۔'),
              ),
            ),
          ],
        ),
      );
    }

    final busy = w.busyWorkIds.contains(work.id);
    final hasPhoto = work.completionPhotoName != null;

    return TasklyScaffold(
      body: Column(
        children: [
          AppHeader(title: context.tr('Work Progress', 'کام کی پیشرفت')),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
              child: Column(
                children: [
                  // ---- job summary
                  SoftCard(
                    child: Row(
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
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    work.reference,
                                    style: context.ts(11, weight: FontWeight.w700, color: AppColors.orange),
                                  ),
                                  Text(formatMoney(work.budget), style: context.ts(14, weight: FontWeight.w800)),
                                ],
                              ),
                              Text(context.loc(work.title), style: context.ts(14, weight: FontWeight.w800, height: 1.3)),
                              Text(
                                '${work.customerName} · ${work.areaShort}',
                                style: context.ts(11, weight: FontWeight.w500, color: AppColors.muted),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  // ---- 3 step stepper
                  SoftCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(context.tr('Assignment Stepper', 'کام کے مراحل'), style: context.ts(12, weight: FontWeight.w800)),
                        const SizedBox(height: 16),
                        _Stepper(step: work.step),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  // ---- completion photo
                  SoftCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          context.tr('Completion Photo (Optional)', 'مکمل کام کی تصویر (اختیاری)'),
                          style: context.ts(12, weight: FontWeight.w800),
                        ),
                        const SizedBox(height: 10),
                        GestureDetector(
                          onTap: busy || hasPhoto ? null : () => w.attachCompletionPhoto(work.id),
                          child: Container(
                            width: double.infinity,
                            height: 96,
                            decoration: BoxDecoration(
                              color: hasPhoto ? AppColors.successBg : AppColors.cream,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: hasPhoto ? AppColors.success : AppColors.peachMid,
                                width: 2,
                              ),
                            ),
                            child: busy
                                ? const Center(
                                    child: SizedBox(
                                      width: 22,
                                      height: 22,
                                      child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.orange),
                                    ),
                                  )
                                : Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        hasPhoto ? Icons.check_circle_outline_rounded : Icons.camera_alt_outlined,
                                        size: 26,
                                        color: hasPhoto ? AppColors.success : AppColors.orange,
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        hasPhoto
                                            ? '${work.completionPhotoName} ${context.tr('attached', 'منسلک')}'
                                            : context.tr('Tap to upload completion photo', 'تصویر شامل کریں'),
                                        style: context.ts(
                                          12,
                                          weight: FontWeight.w700,
                                          color: hasPhoto ? AppColors.success : AppColors.muted,
                                        ),
                                      ),
                                    ],
                                  ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // ---- actions depend on the current step
                  if (work.step == WorkStep.accepted) ...[
                    GlossyButton(
                      teal: true,
                      leading: Icons.play_arrow_rounded,
                      label: context.tr('Start Work', 'کام شروع کریں'),
                      loading: busy,
                      onPressed: () => _start(context, work),
                    ),
                    const SizedBox(height: 10),
                  ],
                  if (work.step != WorkStep.completed)
                    GlossyButton(
                      leading: Icons.check_circle_rounded,
                      label: context.tr('Mark Completed', 'کام مکمل نشان زد کریں'),
                      loading: busy && work.step == WorkStep.inProgress,
                      onPressed: busy ? null : () => _complete(context, work),
                    )
                  else
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(color: const Color(0xFF059669), borderRadius: BorderRadius.circular(18)),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.celebration_rounded, size: 18, color: Colors.white),
                          const SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              context.tr(
                                'Reported Completed · Awaiting Customer Confirmation',
                                'کام مکمل رپورٹ ہو گیا',
                              ),
                              textAlign: TextAlign.center,
                              style: context.ts(12, weight: FontWeight.w700, color: Colors.white),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Accepted -> In Progress -> Completed
class _Stepper extends StatelessWidget {
  const _Stepper({required this.step});
  final WorkStep step;

  @override
  Widget build(BuildContext context) {
    final labels = [
      context.tr('Accepted', 'منظور'),
      context.tr('In Progress', 'جاری'),
      context.tr('Completed', 'مکمل'),
    ];
    final reached = step == WorkStep.accepted ? 0 : (step == WorkStep.inProgress ? 1 : 2);
    final fill = reached / 2; // 0, 0.5, 1

    return LayoutBuilder(
      builder: (ctx, box) {
        final col = box.maxWidth / 3; // 3 equal columns
        return Stack(
          children: [
            // grey track + orange progress, from the 1st circle center to the 3rd
            PositionedDirectional(
              start: col / 2,
              end: col / 2,
              top: 14,
              height: 4,
              child: Stack(
                children: [
                  Container(decoration: BoxDecoration(color: const Color(0xFFE7E5E4), borderRadius: BorderRadius.circular(4))),
                  FractionallySizedBox(
                    alignment: AlignmentDirectional.centerStart,
                    widthFactor: fill,
                    child: Container(decoration: BoxDecoration(color: AppColors.orange, borderRadius: BorderRadius.circular(4))),
                  ),
                ],
              ),
            ),
            Row(
              children: List.generate(3, (i) {
                final done = i <= reached;
                return Expanded(
                  child: Column(
                    children: [
                      Container(
                        width: 32,
                        height: 32,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          gradient: done ? AppGradients.glossy : null,
                          color: done ? null : Colors.white,
                          shape: BoxShape.circle,
                          border: done ? null : Border.all(color: const Color(0xFFD6D3D1), width: 2),
                        ),
                        child: done
                            ? const Icon(Icons.check_rounded, size: 17, color: Colors.white)
                            : Text('${i + 1}', style: ctx.ts(12, weight: FontWeight.w700, color: AppColors.faint)),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        labels[i],
                        textAlign: TextAlign.center,
                        style: ctx.ts(11, weight: FontWeight.w700, color: done ? AppColors.orange : AppColors.faint),
                      ),
                    ],
                  ),
                );
              }),
            ),
          ],
        );
      },
    );
  }
}
