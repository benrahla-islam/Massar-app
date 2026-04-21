import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../l10n/app_localizations.dart';
import '../../theme/app_theme.dart';
import '../../services/ai_resource_service.dart';
import '../../models/ai_result_model.dart';

class GuideScreen extends ConsumerStatefulWidget {
  final bool standalone;
  const GuideScreen({super.key, this.standalone = true});

  @override
  ConsumerState<GuideScreen> createState() => _GuideScreenState();
}

class _GuideScreenState extends ConsumerState<GuideScreen> {
  String _category = '';
  String _query = '';

  bool _isLoading = true;
  AiResultPayload? _payload;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final service = ref.read(aiResourceServiceProvider);
    final payload = await service.getResources();
    setState(() {
      _payload = payload;
      if (payload.categories.isNotEmpty) {
        _category = payload.categories.first.category;
      }
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    // If you need L10N in title, you can keep pulling AppLocalizations here
    // final l = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final bg1 = isDark ? AppColors.background1 : const Color(0xFFF2F5FB);
    final bg2 = isDark ? AppColors.background2 : const Color(0xFFE8EEF8);
    final textPrimary = isDark ? AppColors.textPrimary : const Color(0xFF0A0E1A);
    final textSecondary = isDark ? AppColors.textSecondary : const Color(0xFF64748B);

    if (_isLoading) {
      return Scaffold(
        backgroundColor: bg1,
        body: const Center(
          child: CircularProgressIndicator(color: AppColors.accent),
        ),
      );
    }

    final categories = _payload?.categories ?? [];
    // Get currently selected category
    final selectedCat = categories.firstWhere(
      (c) => c.category == _category,
      orElse: () => AiResourceCategory(category: '', resources: []),
    );
    
    // Filter resources
    final filtered = selectedCat.resources.where((r) =>
      (_query.isEmpty || r.name.toLowerCase().contains(_query.toLowerCase()))
    ).toList();

    return Scaffold(
      backgroundColor: bg1,
      body: Stack(
        children: [
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [bg1, bg2]),
            ),
          ),
          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                  child: Row(
                    children: [
                      if (widget.standalone) ...[
                        GestureDetector(
                          onTap: () => context.pop(),
                          child: Container(
                            width: 40, height: 40,
                            decoration: BoxDecoration(
                              color: isDark ? AppColors.glassFill : Colors.white,
                              shape: BoxShape.circle,
                              border: Border.all(color: isDark ? AppColors.glassBorder : Colors.black.withAlpha(18)),
                            ),
                            child: Icon(Icons.arrow_back_ios_new_rounded, color: textSecondary, size: 16),
                          ),
                        ),
                        const SizedBox(width: 16),
                      ],
                      Text("Resources", style: TextStyle(color: textPrimary, fontSize: 18, fontWeight: FontWeight.w700)),
                      if (_payload?.isCpst == true) ...[
                        const SizedBox(width: 10),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.accent.withAlpha(40),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: AppColors.accent.withAlpha(100)),
                          ),
                          child: const Text('CPST Active', style: TextStyle(color: AppColors.accent, fontSize: 12, fontWeight: FontWeight.w700)),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Map feature card
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: GestureDetector(
                    onTap: () => context.push('/map'),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                          decoration: BoxDecoration(
                            color: isDark ? AppColors.accent.withAlpha(18) : AppColors.accent.withAlpha(15),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: AppColors.accent.withAlpha(50)),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 40, height: 40,
                                decoration: BoxDecoration(
                                  color: AppColors.accent.withAlpha(30),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Icon(Icons.map_rounded, color: AppColors.accent, size: 22),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(l.homeNavGuide, style: TextStyle(color: textPrimary, fontSize: 14, fontWeight: FontWeight.w600)),
                                    const SizedBox(height: 2),
                                    Text('اكتشف الشركات والمؤسسات القريبة منك', style: TextStyle(color: textSecondary, fontSize: 12)),
                                  ],
                                ),
                              ),
                              Icon(Icons.arrow_forward_ios_rounded, color: AppColors.accent, size: 16),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ).animate(delay: 50.ms).fadeIn(duration: 300.ms),
                const SizedBox(height: 14),

                // Search bar
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        decoration: BoxDecoration(
                          color: isDark ? AppColors.glassFill : Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: isDark ? AppColors.glassBorder : Colors.black.withAlpha(18)),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.search_rounded, color: textSecondary, size: 18),
                            const SizedBox(width: 10),
                            Expanded(
                              child: TextField(
                                onChanged: (v) => setState(() => _query = v),
                                style: TextStyle(color: textPrimary, fontSize: 14),
                                decoration: InputDecoration(
                                  hintText: 'Search resources...',
                                  hintStyle: TextStyle(color: textSecondary, fontSize: 14),
                                  border: InputBorder.none,
                                  enabledBorder: InputBorder.none,
                                  focusedBorder: InputBorder.none,
                                  filled: false,
                                  contentPadding: const EdgeInsets.symmetric(vertical: 14),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ).animate().fadeIn(duration: 300.ms),
                const SizedBox(height: 14),

                // Category tabs
                SizedBox(
                  height: 38,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    physics: const BouncingScrollPhysics(),
                    children: categories.map((c) {
                      final isActive = c.category == _category;
                      final isCpstTab = c.category == 'CPST Resources';
                      return Padding(
                        padding: const EdgeInsets.only(right: 10),
                        child: GestureDetector(
                          onTap: () => setState(() => _category = c.category),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 180),
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: isActive ? AppColors.accent.withAlpha(30) : (isDark ? AppColors.glassFill : Colors.white),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: isActive ? AppColors.accent : (isDark ? AppColors.glassBorder : Colors.black.withAlpha(18))),
                            ),
                            child: Row(
                              children: [
                                if (isCpstTab) const Padding(padding: EdgeInsets.only(right: 6), child: Icon(Icons.star_rounded, color: AppColors.accent, size: 14)),
                                Text(c.category,
                                  style: TextStyle(
                                    color: isActive ? AppColors.accent : textSecondary,
                                    fontSize: 13, fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
                                  )),
                              ],
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ).animate(delay: 80.ms).fadeIn(duration: 300.ms),
                const SizedBox(height: 16),

                // Resource list
                Expanded(
                  child: filtered.isEmpty
                    ? Center(child: Text('No results', style: TextStyle(color: textSecondary, fontSize: 14)))
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
                        physics: const BouncingScrollPhysics(),
                        itemCount: filtered.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 12),
                        itemBuilder: (_, i) {
                          final item = filtered[i];
                          final isCpstTab = _category == 'CPST Resources';
                          return _ResourceCard(
                            resource: item, isDark: isDark, isCpst: isCpstTab,
                            onTap: () => _showDetail(context, item, isDark, isCpstTab),
                          ).animate(delay: Duration(milliseconds: 80 + i * 70)).fadeIn(duration: 280.ms).slideY(begin: 0.03, end: 0);
                        },
                      ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showDetail(BuildContext context, AiResourceItem r, bool isDark, bool isCpstTab) {
    final textPrimary = isDark ? AppColors.textPrimary : const Color(0xFF0A0E1A);
    final textSecondary = isDark ? AppColors.textSecondary : const Color(0xFF64748B);
    
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xED0D1425) : Colors.white,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
              border: Border(top: BorderSide(color: isDark ? AppColors.glassBorder : Colors.black.withAlpha(15))),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: isDark ? AppColors.glassBorder : Colors.black.withAlpha(18), borderRadius: BorderRadius.circular(2)))),
                const SizedBox(height: 20),
                if (isCpstTab) ...[
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(color: AppColors.accent.withAlpha(40), borderRadius: BorderRadius.circular(8)),
                    child: const Text('Massar+ CPST Pick', style: TextStyle(color: AppColors.accent, fontSize: 12, fontWeight: FontWeight.w700)),
                  ),
                  const SizedBox(height: 10),
                ],
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 52, height: 52,
                      decoration: BoxDecoration(
                        color: AppColors.accent.withAlpha(20),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.accent.withAlpha(40)),
                      ),
                      child: Center(child: Text(r.type == 'video' ? '▶️' : (r.type == 'drive' ? '📁' : '📄'), style: const TextStyle(fontSize: 24))),
                    ),
                    const SizedBox(width: 14),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(r.name, style: TextStyle(color: textPrimary, fontSize: 17, fontWeight: FontWeight.w700)),
                      const SizedBox(height: 4),
                      Text('${r.language} · ${r.cost}', style: TextStyle(color: textSecondary, fontSize: 12)),
                    ])),
                  ],
                ),
                const SizedBox(height: 16),
                Text(r.description, style: TextStyle(color: textSecondary, fontSize: 14, height: 1.6)),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.accent,
                      foregroundColor: Colors.black,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(50)),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    icon: const Icon(Icons.open_in_new_rounded, size: 20),
                    label: const Text('Open Resource', style: TextStyle(fontWeight: FontWeight.w700)),
                    onPressed: () async {
                      final url = Uri.parse(r.url);
                      if (await canLaunchUrl(url)) {
                        await launchUrl(url, mode: LaunchMode.externalApplication);
                      }
                    },
                  ),
                ),
                SizedBox(height: MediaQuery.of(context).padding.bottom + 8),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ResourceCard extends StatelessWidget {
  final AiResourceItem resource;
  final bool isDark;
  final bool isCpst;
  final VoidCallback onTap;
  
  const _ResourceCard({required this.resource, required this.isDark, required this.isCpst, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final textPrimary = isDark ? AppColors.textPrimary : const Color(0xFF0A0E1A);
    final textSecondary = isDark ? AppColors.textSecondary : const Color(0xFF64748B);
    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isDark ? AppColors.glassFill : Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: isCpst ? AppColors.accent.withAlpha(100) : (isDark ? AppColors.glassBorder : Colors.black.withAlpha(18))),
            ),
            child: Row(
              children: [
                Container(
                  width: 52, height: 52,
                  decoration: BoxDecoration(
                    color: isCpst ? AppColors.accent.withAlpha(30) : AppColors.accent.withAlpha(10),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.accent.withAlpha(40)),
                  ),
                  child: Center(child: Text(resource.type == 'video' ? '▶️' : (resource.type == 'drive' ? '📁' : '📄'), style: const TextStyle(fontSize: 24))),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(child: Text(resource.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: textPrimary, fontSize: 14, fontWeight: FontWeight.w600))),
                          if (isCpst) const Icon(Icons.star_rounded, color: AppColors.accent, size: 14),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(children: [
                        Text(resource.type, style: TextStyle(color: textSecondary, fontSize: 12)),
                        Text(' · ', style: TextStyle(color: textSecondary, fontSize: 12)),
                        Text(resource.language, style: const TextStyle(color: AppColors.accent, fontSize: 12)),
                      ]),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right_rounded, color: textSecondary, size: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
