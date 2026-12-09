import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_theme.dart';
import '../core/l10n.dart';
import '../core/routes.dart';
import '../models/models.dart';
import '../state/customer_controller.dart';
import '../widgets/bottom_action_bar.dart';
import '../widgets/common.dart';

/// SCREEN 15 - Post a Job
class PostJobScreen extends StatefulWidget {
  const PostJobScreen({super.key});

  @override
  State<PostJobScreen> createState() => _PostJobScreenState();
}

class _PostJobScreenState extends State<PostJobScreen> {
  late final TextEditingController _title;
  late final TextEditingController _desc;
  late final TextEditingController _area;
  bool _voiceOn = false;

  @override
  void initState() {
    super.initState();
    // Start the fields from whatever is already in the draft
    // (so coming back from Preview keeps what the user typed).
    final d = context.read<CustomerController>().draft;
    _title = TextEditingController(text: d.title);
    _desc = TextEditingController(text: d.description);
    _area = TextEditingController(text: d.areaText);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<CustomerController>().ensureLoaded();
    });
  }

  @override
  void dispose() {
    _title.dispose();
    _desc.dispose();
    _area.dispose();
    super.dispose();
  }

  String _issueMessage(DraftIssue issue) {
    switch (issue) {
      case DraftIssue.category:
        return context.trNow('Please choose a category.', 'براہ کرم کیٹیگری منتخب کریں۔');
      case DraftIssue.title:
        return context.trNow('Please add a job title.', 'براہ کرم کام کا عنوان لکھیں۔');
      case DraftIssue.area:
        return context.trNow('Please add your approximate area.', 'براہ کرم اپنا علاقہ لکھیں۔');
      case DraftIssue.budget:
        return context.trNow('Please pick an estimated budget.', 'براہ کرم متوقع بجٹ منتخب کریں۔');
      default:
        return '';
    }
  }

  void _toPreview() {
    FocusScope.of(context).unfocus();
    final issue = context.read<CustomerController>().draft.firstIssue;
    if (issue != DraftIssue.none) {
      showToast(context, _issueMessage(issue));
      return;
    }
    Navigator.pushNamed(context, AppRoutes.preview);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<CustomerController>();
    final cat = c.selectedCategory;
    final draft = c.draft;

    // Opened without a category (should not normally happen)
    if (cat == null) {
      return TasklyScaffold(
        body: Column(
          children: [
            AppHeader(title: context.tr('Post a Job', 'نیا کام پوسٹ کریں')),
            Padding(
              padding: const EdgeInsets.all(20),
              child: EmptyStateCard(
                icon: Icons.category_rounded,
                title: context.tr('Choose a category first', 'پہلے کیٹیگری منتخب کریں'),
                message: context.tr('We need to know what kind of worker you need.', 'ہمیں جاننا ہے کہ آپ کو کس قسم کا کاریگر چاہیے۔'),
                buttonLabel: context.tr('Choose Category', 'کیٹیگری منتخب کریں'),
                onPressed: () => Navigator.pushReplacementNamed(context, AppRoutes.categories),
              ),
            ),
          ],
        ),
      );
    }

    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTap: () => FocusScope.of(context).unfocus(),
      child: TasklyScaffold(
        bottomBar: BottomActionBar(
          child: GlossyButton(
            label: context.tr('Preview Job', 'پیش نظارہ دیکھیں'),
            trailing: Icons.arrow_forward_rounded,
            onPressed: _toPreview,
          ),
        ),
        body: Column(
          children: [
            AppHeader(
              title: context.tr('Post a Job', 'نیا کام پوسٹ کریں'),
              actions: [
                GestureDetector(
                  // Change category, then come straight back here.
                  onTap: () => Navigator.pushNamed(
                    context,
                    AppRoutes.categories,
                    arguments: const CategoryScreenArgs(popOnContinue: true),
                  ),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                    decoration: BoxDecoration(color: AppColors.peachSoft, borderRadius: BorderRadius.circular(30)),
                    child: Text(
                      context.loc(cat.name),
                      style: context.ts(11, weight: FontWeight.w800, color: AppColors.orange),
                    ),
                  ),
                ),
              ],
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ---- Title
                    _label(context.tr('Job Title', 'کام کا عنوان')),
                    _fieldBox(
                      TextField(
                        controller: _title,
                        onChanged: (v) => c.updateDraft((d) => d.title = v, rebuild: false),
                        style: context.ts(12.5),
                        decoration: _inputDecoration(),
                      ),
                    ),
                    if (cat.quickTitles.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: cat.quickTitles.map((chip) {
                          return GestureDetector(
                            onTap: () {
                              _title.text = chip;
                              c.updateDraft((d) => d.title = chip, rebuild: false);
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(30),
                                boxShadow: AppShadows.soft,
                              ),
                              child: Text(
                                '+ $chip',
                                style: context.ts(10.5, weight: FontWeight.w700, color: AppColors.muted),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                    const SizedBox(height: 16),

                    // ---- Description + mic
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _label(context.tr('Description', 'تفصیل')),
                        Text(
                          context.tr('Voice input ready', 'آواز سے لکھیں'),
                          style: context.ts(10.5, weight: FontWeight.w700, color: AppColors.orange),
                        ),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: AppShadows.soft,
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _desc,
                              maxLines: 3,
                              onChanged: (v) => c.updateDraft((d) => d.description = v, rebuild: false),
                              style: context.ts(12.5, weight: FontWeight.w500),
                              decoration: _inputDecoration(
                                hint: context.tr('Describe the problem...', 'مسئلہ بیان کریں...'),
                                padding: EdgeInsets.zero,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          GestureDetector(
                            onTap: () {
                              // TODO: real speech-to-text (package: speech_to_text)
                              setState(() => _voiceOn = !_voiceOn);
                              if (_voiceOn) {
                                showToast(context, context.trNow('Voice input active', 'آواز سے لکھنا شروع ہے'));
                              }
                            },
                            child: Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                gradient: _voiceOn ? AppGradients.glossy : null,
                                color: _voiceOn ? null : AppColors.peachSoft,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.mic_rounded,
                                size: 18,
                                color: _voiceOn ? Colors.white : AppColors.orange,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),

                    // ---- Photo
                    SoftCard(
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        children: [
                          GestureDetector(
                            onTap: c.togglePhoto,
                            child: Container(
                              width: 64,
                              height: 64,
                              decoration: BoxDecoration(
                                color: draft.photoName != null ? AppColors.successBg : AppColors.cream,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: draft.photoName != null ? AppColors.success : AppColors.peachMid,
                                  width: 2,
                                ),
                              ),
                              child: c.photoBusy
                                  ? const Center(
                                      child: SizedBox(
                                        width: 20,
                                        height: 20,
                                        child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.orange),
                                      ),
                                    )
                                  : Column(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Icon(
                                          draft.photoName != null
                                              ? Icons.check_circle_outline_rounded
                                              : Icons.camera_alt_outlined,
                                          size: 22,
                                          color: draft.photoName != null ? AppColors.success : AppColors.orange,
                                        ),
                                        Text(
                                          draft.photoName != null
                                              ? context.tr('Added', 'شامل')
                                              : context.tr('Photo', 'تصویر'),
                                          style: context.ts(
                                            9.5,
                                            weight: FontWeight.w700,
                                            color: draft.photoName != null ? AppColors.success : AppColors.orange,
                                          ),
                                        ),
                                      ],
                                    ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  context.tr('Attach Photo (Optional)', 'تصویر شامل کریں (اختیاری)'),
                                  style: context.ts(12, weight: FontWeight.w800),
                                ),
                                Text(
                                  context.tr('Helps workers give an accurate estimate.', 'کام سمجھنے میں آسانی رہتی ہے۔'),
                                  style: context.ts(11, weight: FontWeight.w500, color: AppColors.muted),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // ---- Area
                    Row(
                      children: [
                        const Icon(Icons.location_on_rounded, size: 15, color: AppColors.orange),
                        const SizedBox(width: 4),
                        _label(context.tr('Approximate Area', 'قریبی علاقہ')),
                      ],
                    ),
                    _fieldBox(
                      TextField(
                        controller: _area,
                        onChanged: (v) => c.updateDraft((d) => d.areaText = v, rebuild: false),
                        style: context.ts(12.5),
                        decoration: _inputDecoration(
                          hint: context.tr('e.g. G-11 Markaz, Islamabad', 'مثلاً جی-11 مرکز، اسلام آباد'),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // ---- Budget
                    _label(context.tr('Estimated Budget', 'متوقع بجٹ')),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: cat.budgetPresets.map((p) {
                        return PillChip(
                          label: p.label,
                          selected: draft.budget?.amount == p.amount,
                          onTap: () => c.updateDraft((d) => d.budget = p),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---- small layout helpers for this screen
  Widget _label(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Text(text, style: context.ts(12, weight: FontWeight.w800)),
      );

  Widget _fieldBox(Widget child) => Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: AppShadows.soft,
        ),
        child: child,
      );

  InputDecoration _inputDecoration({String? hint, EdgeInsets? padding}) => InputDecoration(
        border: InputBorder.none,
        hintText: hint,
        hintStyle: context.ts(12.5, weight: FontWeight.w500, color: AppColors.faint),
        isDense: true,
        contentPadding: padding ?? const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
      );
}
