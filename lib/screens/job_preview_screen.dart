import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_theme.dart';
import '../core/l10n.dart';
import '../core/routes.dart';
import '../models/models.dart';
import '../state/customer_controller.dart';
import '../state/load_status.dart';
import '../widgets/bottom_action_bar.dart';
import '../widgets/common.dart';

/// SCREEN 16 - Job Preview
class JobPreviewScreen extends StatelessWidget {
  const JobPreviewScreen({super.key});

  /// Go back to the form if it is already in the stack, otherwise open it.
  void _edit(BuildContext context) {
    final nav = Navigator.of(context);
    var found = false;
    nav.popUntil((route) {
      if (route.settings.name == AppRoutes.post) {
        found = true;
        return true;
      }
      return route.isFirst;
    });
    if (!found) nav.pushNamed(AppRoutes.post);
  }

  Future<void> _publish(BuildContext context) async {
    final c = context.read<CustomerController>();
    final nav = Navigator.of(context);
    final failMsg = context.trNow('Could not publish. Please try again.', 'شائع نہیں ہو سکا۔ دوبارہ کوشش کریں۔');
    final ok = await c.publish();
    if (ok) {
      // Keep only Home underneath, so Back from "Published" goes Home.
      nav.pushNamedAndRemoveUntil(AppRoutes.published, (r) => r.isFirst);
    } else if (context.mounted) {
      showToast(context, failMsg);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<CustomerController>();
    final cat = c.selectedCategory;
    final draft = c.draft;

    // Preview tab opened before any job was started.
    if (cat == null || draft.title.trim().isEmpty) {
      return TasklyScaffold(
        body: Column(
          children: [
            AppHeader(title: context.tr('Job Preview', 'پیش نظارہ')),
            Padding(
              padding: const EdgeInsets.all(20),
              child: EmptyStateCard(
                icon: Icons.assignment_outlined,
                title: context.tr('Nothing to preview yet', 'ابھی دکھانے کو کچھ نہیں'),
                message: context.tr(
                  'Start posting a job and your preview will appear here.',
                  'کام پوسٹ کرنا شروع کریں، پیش نظارہ یہاں نظر آئے گا۔',
                ),
                buttonLabel: context.tr('Post a Job', 'نیا کام پوسٹ کریں'),
                onPressed: () => Navigator.pushReplacementNamed(context, AppRoutes.categories),
              ),
            ),
          ],
        ),
      );
    }

    return TasklyScaffold(
      bottomBar: Container(
        decoration: const BoxDecoration(
          color: Color(0xF0FFFFFF),
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          boxShadow: AppShadows.bar,
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
            child: Row(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(context.tr('Budget', 'بجٹ'), style: context.ts(10, weight: FontWeight.w700, color: AppColors.faint)),
                    Text(draft.budget?.label ?? '-', style: context.ts(18, weight: FontWeight.w800)),
                  ],
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: GlossyButton(
                    label: context.tr('Publish Job', 'شائع کریں'),
                    loading: c.publishing,
                    onPressed: () => _publish(context),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      body: Column(
        children: [
          // ---- curved cream stage with the round picture
          Container(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
            decoration: const BoxDecoration(
              gradient: AppGradients.stage,
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(44)),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    CircleIconButton(
                      icon: Icons.arrow_back_rounded,
                      size: 38,
                      onTap: () => Navigator.of(context).maybePop(),
                    ),
                    Expanded(
                      child: Text(
                        context.tr('Job Preview', 'پیش نظارہ'),
                        textAlign: TextAlign.center,
                        style: context.ts(14, weight: FontWeight.w800),
                      ),
                    ),
                    CircleIconButton(
                      icon: draft.saved ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                      size: 38,
                      color: draft.saved ? Colors.redAccent : AppColors.faint,
                      onTap: () => c.updateDraft((d) => d.saved = !d.saved),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Container(
                  width: 160,
                  height: 160,
                  padding: const EdgeInsets.all(8),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(color: Color(0x29784A22), blurRadius: 30, offset: Offset(0, 14)),
                    ],
                  ),
                  child: ClipOval(child: AppImage(url: cat.imageUrl, categoryId: cat.id)),
                ),
              ],
            ),
          ),

          // ---- details
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(draft.title, style: context.ts(16, weight: FontWeight.w800, height: 1.3)),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                const Icon(Icons.star_rounded, size: 16, color: Color(0xFFFBBF24)),
                                const SizedBox(width: 4),
                                Text(
                                  '${cat.avgRating.toStringAsFixed(1)}/5',
                                  style: context.ts(12, weight: FontWeight.w700, color: AppColors.muted),
                                ),
                                Text(
                                  '  · ${context.loc(cat.name)}',
                                  style: context.ts(12, weight: FontWeight.w500, color: AppColors.faint),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      GestureDetector(
                        onTap: () => _edit(context),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                          decoration: BoxDecoration(color: AppColors.peachSoft, borderRadius: BorderRadius.circular(30)),
                          child: Text(
                            context.tr('Edit', 'ترمیم'),
                            style: context.ts(11, weight: FontWeight.w700, color: AppColors.orange),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  _optionsBlock(context, c),
                  if (draft.description.trim().isNotEmpty) ...[
                    const SizedBox(height: 14),
                    Text(context.tr('Description', 'تفصیل'), style: context.ts(12, weight: FontWeight.w800)),
                    const SizedBox(height: 4),
                    Text(
                      draft.description,
                      style: context.ts(11.5, weight: FontWeight.w500, color: AppColors.muted, height: 1.5),
                    ),
                  ],
                  if (draft.areaText.trim().isNotEmpty) ...[
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        const Icon(Icons.location_on_rounded, size: 14, color: AppColors.orange),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            draft.areaText,
                            style: context.ts(11.5, weight: FontWeight.w600, color: AppColors.muted),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// "When" and "Area" pill rows. The choices come from the backend.
  Widget _optionsBlock(BuildContext context, CustomerController c) {
    if (c.optionsStatus == LoadStatus.loading || c.optionsStatus == LoadStatus.idle) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 12),
        child: Center(child: CircularProgressIndicator(color: AppColors.orange, strokeWidth: 2)),
      );
    }
    final o = c.options;
    if (c.optionsStatus == LoadStatus.error || o == null) {
      return GestureDetector(
        onTap: () {
          final id = c.draft.categoryId;
          if (id != null) c.loadOptions(id);
        },
        child: Text(
          context.tr('Could not load options. Tap to retry.', 'آپشنز لوڈ نہیں ہوئے۔ دوبارہ کوشش کریں۔'),
          style: context.ts(12, weight: FontWeight.w600, color: AppColors.danger),
        ),
      );
    }
    return Column(
      children: [
        _optionRow(
          context,
          label: context.tr('When', 'وقت'),
          options: o.urgencies,
          selectedId: c.draft.urgencyId,
          onPick: (id) => c.updateDraft((d) => d.urgencyId = id),
        ),
        const SizedBox(height: 10),
        _optionRow(
          context,
          label: context.tr('Area', 'علاقہ'),
          options: o.zones,
          selectedId: c.draft.zoneId,
          onPick: (id) => c.updateDraft((d) => d.zoneId = id),
        ),
      ],
    );
  }

  Widget _optionRow(
    BuildContext context, {
    required String label,
    required List<ChoiceOption> options,
    required String? selectedId,
    required void Function(String id) onPick,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 56,
          child: Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(label, style: context.ts(12, weight: FontWeight.w700, color: const Color(0xFF44403C))),
          ),
        ),
        Expanded(
          child: Wrap(
            alignment: WrapAlignment.end,
            spacing: 6,
            runSpacing: 6,
            children: options
                .map((opt) => SoftPill(
                      label: context.loc(opt.label),
                      selected: selectedId == opt.id,
                      onTap: () => onPick(opt.id),
                    ))
                .toList(),
          ),
        ),
      ],
    );
  }
}
