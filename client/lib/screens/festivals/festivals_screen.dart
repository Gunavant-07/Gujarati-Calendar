import 'package:flutter/material.dart';
import '../../design/app_colors.dart';
import '../../design/app_typography.dart';
import '../../models/festival_models.dart';
import '../../services/festival_api_service.dart';
import '../reminders/widgets/add_reminder_sheet.dart';
import 'widgets/festival_detail_sheet.dart';

/// Phase 9 Festivals & Holidays screen — docs/design-spec.md Section 4.7
///
/// • Toggle: Hindu / Jain / Both (segmented control)
/// • Filter chips: Bank Holidays, Vrats
/// • Search bar
/// • Grouped list by month with sticky headers (CustomScrollView + SliverPersistentHeader)
/// • Tap → FestivalDetailSheet bottom sheet
class FestivalsScreen extends StatefulWidget {
  final FestivalApiService? apiService;

  const FestivalsScreen({super.key, this.apiService});

  @override
  State<FestivalsScreen> createState() => _FestivalsScreenState();
}

class _FestivalsScreenState extends State<FestivalsScreen> {
  late final FestivalApiService _api;
  List<FestivalMonthGroup> _groups = [];
  bool _isLoading = true;
  String _error = '';

  // Filter state
  String _tradition = 'all'; // all | hindu | jain
  bool _showBankHolidays = false;
  bool _showVrats = false;
  final TextEditingController _searchCtrl = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _api = widget.apiService ?? FestivalApiService();
    _loadFestivals();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadFestivals() async {
    setState(() {
      _isLoading = true;
      _error = '';
    });
    try {
      final result = await _api.getFestivals(
        tradition: _tradition,
        year: DateTime.now().year,
        search: _searchQuery.isEmpty ? null : _searchQuery,
      );
      if (mounted) {
        setState(() {
          _groups = result.groups;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = 'Panchang ડેટા લોડ નહીં થઈ શક્યો. ફરી પ્રયાસ કરો.';
          _isLoading = false;
        });
      }
    }
  }

  List<FestivalMonthGroup> get _filteredGroups {
    if (!_showBankHolidays && !_showVrats && _searchQuery.isEmpty) {
      return _groups;
    }

    return _groups
        .map((g) {
          final filtered = g.festivals.where((f) {
            if (_showBankHolidays && !_showVrats) {
              return f.isBankHoliday || f.tradition == 'bank_holiday';
            }
            if (_showVrats && !_showBankHolidays) {
              return f.tradition == 'vrat';
            }
            return true;
          }).where((f) {
            if (_searchQuery.isEmpty) return true;
            final q = _searchQuery.toLowerCase();
            return f.nameGujarati.toLowerCase().contains(q) ||
                f.nameEnglish.toLowerCase().contains(q) ||
                f.significance.toLowerCase().contains(q);
          }).toList();
          return FestivalMonthGroup(
            monthNumber: g.monthNumber,
            monthNameGujarati: g.monthNameGujarati,
            monthNameEnglish: g.monthNameEnglish,
            year: g.year,
            festivals: filtered,
          );
        })
        .where((g) => g.festivals.isNotEmpty)
        .toList();
  }

  void _onTraditionChanged(String? value) {
    if (value == null || value == _tradition) return;
    setState(() => _tradition = value);
    _loadFestivals();
  }

  void _onSearchChanged(String value) {
    setState(() => _searchQuery = value);
  }

  void _onFestivalTap(FestivalItem festival) {
    FestivalDetailSheet.show(
      context,
      festival: festival,
      onSetReminder: () => _onSetReminder(festival),
    );
  }

  void _onSetReminder(FestivalItem festival) {
    final date = _parseDate(festival.date);
    AddReminderSheet.show(
      context,
      initialDate: date,
      initialTitle: festival.nameGujarati,
      onSave: (reminder) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'રીમાઇન્ડર સાચવ્યું: ${reminder.title}',
              style: AppTypography.body14.copyWith(color: AppColors.parchmentIvory),
            ),
            backgroundColor: AppColors.deepMaroon,
          ),
        );
      },
    );
  }

  DateTime? _parseDate(String isoDate) {
    try {
      return DateTime.parse(isoDate);
    } catch (_) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppColors.indigoNight : AppColors.parchmentIvory,
      appBar: AppBar(
        backgroundColor: isDark ? AppColors.indigoNight : AppColors.deepMaroon,
        foregroundColor: AppColors.parchmentIvory,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: Text(
          'તહેવારો & ઉત્સવો',
          style: AppTypography.display22.copyWith(color: AppColors.parchmentIvory),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(
            height: 1,
            color: AppColors.antiqueGold.withValues(alpha: 0.4),
          ),
        ),
      ),
      body: Column(
        children: [
          _buildFiltersSection(isDark),
          const Divider(height: 1, color: AppColors.antiqueGold),
          Expanded(
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(color: AppColors.deepMaroon),
                  )
                : _error.isNotEmpty
                    ? _buildErrorState()
                    : _filteredGroups.isEmpty
                        ? _buildEmptyState(isDark)
                        : _buildGroupedList(isDark),
          ),
        ],
      ),
    );
  }

  Widget _buildFiltersSection(bool isDark) {
    return Container(
      color: isDark ? AppColors.indigoNight : AppColors.parchmentIvory,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Search bar
          TextField(
            controller: _searchCtrl,
            onChanged: _onSearchChanged,
            style: AppTypography.body14.copyWith(
              color: isDark ? AppColors.parchmentIvory : AppColors.charcoalInk,
            ),
            decoration: InputDecoration(
              hintText: 'તહેવાર શોધો... (Search festivals)',
              hintStyle: AppTypography.body14.copyWith(
                color: isDark
                    ? AppColors.parchmentIvory.withValues(alpha: 0.5)
                    : AppColors.charcoalInk.withValues(alpha: 0.4),
              ),
              prefixIcon: Icon(
                Icons.search,
                color: isDark ? AppColors.antiqueGold : AppColors.deepMaroon,
                size: 20,
              ),
              suffixIcon: _searchQuery.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear, size: 18),
                      onPressed: () {
                        _searchCtrl.clear();
                        _onSearchChanged('');
                      },
                    )
                  : null,
              filled: true,
              fillColor: isDark
                  ? AppColors.charcoalInk.withValues(alpha: 0.25)
                  : AppColors.antiqueGold.withValues(alpha: 0.08),
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(4),
                borderSide: BorderSide(
                  color: AppColors.antiqueGold.withValues(alpha: 0.3),
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(4),
                borderSide: const BorderSide(color: AppColors.antiqueGold),
              ),
            ),
          ),
          const SizedBox(height: 10),

          // Tradition toggle (segmented control)
          _TraditionToggle(
            value: _tradition,
            onChanged: _onTraditionChanged,
            isDark: isDark,
          ),
          const SizedBox(height: 8),

          // Extra filter chips
          Wrap(
            spacing: 8,
            children: [
              _FilterChip(
                label: '🏛️ સરકારી રજા',
                selected: _showBankHolidays,
                isDark: isDark,
                onTap: () => setState(() => _showBankHolidays = !_showBankHolidays),
              ),
              _FilterChip(
                label: '🙏 વ્રત',
                selected: _showVrats,
                isDark: isDark,
                onTap: () => setState(() => _showVrats = !_showVrats),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildGroupedList(bool isDark) {
    final filtered = _filteredGroups;

    // Build a flat list of items with sticky-header simulation via SliverList
    return CustomScrollView(
      physics: const BouncingScrollPhysics(),
      slivers: filtered.map((group) {
        return _MonthGroupSliver(
          group: group,
          isDark: isDark,
          onFestivalTap: _onFestivalTap,
        );
      }).toList(),
    );
  }

  Widget _buildEmptyState(bool isDark) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.celebration_outlined,
              size: 64,
              color: AppColors.antiqueGold.withValues(alpha: 0.5),
            ),
            const SizedBox(height: 16),
            Text(
              'કોઈ તહેવાર મળ્યો નહીં',
              style: AppTypography.display18.copyWith(
                color: isDark ? AppColors.parchmentIvory : AppColors.deepMaroon,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'ફિલ્ટર બદલો અથવા નામ ફરી લખો.',
              textAlign: TextAlign.center,
              style: AppTypography.body14.copyWith(
                color: isDark
                    ? AppColors.parchmentIvory.withValues(alpha: 0.6)
                    : AppColors.charcoalInk.withValues(alpha: 0.6),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off_outlined, size: 48, color: AppColors.deepMaroon),
            const SizedBox(height: 16),
            Text(
              _error,
              textAlign: TextAlign.center,
              style: AppTypography.body16.copyWith(color: AppColors.deepMaroon),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loadFestivals,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.deepMaroon,
                foregroundColor: AppColors.parchmentIvory,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
              ),
              child: Text('ફરી પ્રયાસ કરો', style: AppTypography.body14),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Tradition Toggle ───────────────────────────────────────────────────────

class _TraditionToggle extends StatelessWidget {
  final String value;
  final ValueChanged<String?> onChanged;
  final bool isDark;

  const _TraditionToggle({
    required this.value,
    required this.onChanged,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final options = [
      ('all', 'બધા'),
      ('hindu', 'હિન્દુ'),
      ('jain', 'જૈન'),
    ];

    return Container(
      decoration: BoxDecoration(
        color: isDark
            ? AppColors.charcoalInk.withValues(alpha: 0.3)
            : AppColors.antiqueGold.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(
          color: AppColors.antiqueGold.withValues(alpha: 0.4),
        ),
      ),
      child: Row(
        children: options.map((opt) {
          final (key, label) = opt;
          final selected = value == key;
          return Expanded(
            child: GestureDetector(
              onTap: () => onChanged(key),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                padding: const EdgeInsets.symmetric(vertical: 8),
                decoration: BoxDecoration(
                  color: selected ? AppColors.deepMaroon : Colors.transparent,
                  borderRadius: BorderRadius.circular(3),
                ),
                alignment: Alignment.center,
                child: Text(
                  label,
                  style: AppTypography.body14.copyWith(
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
                    color: selected
                        ? AppColors.parchmentIvory
                        : (isDark
                            ? AppColors.parchmentIvory.withValues(alpha: 0.7)
                            : AppColors.charcoalInk),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

// ─── Filter Chip ────────────────────────────────────────────────────────────

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final bool isDark;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.selected,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.marigoldSaffron
              : (isDark
                  ? AppColors.charcoalInk.withValues(alpha: 0.3)
                  : AppColors.antiqueGold.withValues(alpha: 0.1)),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? AppColors.marigoldSaffron : AppColors.antiqueGold,
            width: 1,
          ),
        ),
        child: Text(
          label,
          style: AppTypography.body12.copyWith(
            fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
            color: selected
                ? AppColors.indigoNight
                : (isDark ? AppColors.parchmentIvory : AppColors.charcoalInk),
          ),
        ),
      ),
    );
  }
}

// ─── Month Group Sliver ──────────────────────────────────────────────────────

class _MonthGroupSliver extends StatelessWidget {
  final FestivalMonthGroup group;
  final bool isDark;
  final ValueChanged<FestivalItem> onFestivalTap;

  const _MonthGroupSliver({
    required this.group,
    required this.isDark,
    required this.onFestivalTap,
  });

  @override
  Widget build(BuildContext context) {
    return SliverMainAxisGroup(
      slivers: [
        // Sticky month header
        SliverPersistentHeader(
          pinned: true,
          delegate: _MonthHeaderDelegate(
            month: group.monthNameGujarati,
            count: group.festivals.length,
            isDark: isDark,
          ),
        ),
        // Festival items for this month
        SliverList(
          delegate: SliverChildBuilderDelegate(
            (ctx, i) {
              final f = group.festivals[i];
              return _FestivalTile(
                festival: f,
                isDark: isDark,
                onTap: () => onFestivalTap(f),
              );
            },
            childCount: group.festivals.length,
          ),
        ),
      ],
    );
  }
}

// ─── Sticky Month Header Delegate ───────────────────────────────────────────

class _MonthHeaderDelegate extends SliverPersistentHeaderDelegate {
  final String month;
  final int count;
  final bool isDark;

  const _MonthHeaderDelegate({
    required this.month,
    required this.count,
    required this.isDark,
  });

  @override
  double get minExtent => 38;
  @override
  double get maxExtent => 38;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(
      height: 38,
      color: isDark ? AppColors.indigoNight : AppColors.parchmentIvory,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Container(
            width: 3,
            height: 18,
            decoration: BoxDecoration(
              color: AppColors.marigoldSaffron,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              month,
              style: AppTypography.display18.copyWith(
                color: isDark ? AppColors.marigoldSaffron : AppColors.deepMaroon,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Text(
            '$count',
            style: AppTypography.body12.copyWith(
              color: isDark
                  ? AppColors.parchmentIvory.withValues(alpha: 0.5)
                  : AppColors.charcoalInk.withValues(alpha: 0.5),
            ),
          ),
          const Divider(),
        ],
      ),
    );
  }

  @override
  bool shouldRebuild(_MonthHeaderDelegate oldDelegate) =>
      month != oldDelegate.month || count != oldDelegate.count || isDark != oldDelegate.isDark;
}

// ─── Festival Tile ───────────────────────────────────────────────────────────

class _FestivalTile extends StatelessWidget {
  final FestivalItem festival;
  final bool isDark;
  final VoidCallback onTap;

  const _FestivalTile({
    required this.festival,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isMajor = festival.isMajor;

    return InkWell(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isDark
              ? AppColors.darkSurface
              : (isMajor
                  ? AppColors.softCream
                  : AppColors.surfaceWhite),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isMajor
                ? AppColors.sunriseOrange.withValues(alpha: 0.6)
                : (isDark ? AppColors.darkElevated : AppColors.softPeach),
            width: isMajor ? 1.5 : 1.2,
          ),
          boxShadow: [
            BoxShadow(
              color: isDark ? Colors.black26 : const Color(0x0CFF6B35),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Left: tradition icon with colored badge
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: festival.traditionColor.withValues(alpha: isDark ? 0.2 : 0.12),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: festival.traditionColor.withValues(alpha: 0.3),
                ),
              ),
              child: Icon(
                festival.traditionIcon,
                size: 20,
                color: festival.traditionColor,
              ),
            ),
            const SizedBox(width: 12),

            // Middle: name + tithi + significance
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Text(
                          festival.nameGujarati,
                          style: AppTypography.display18.copyWith(
                            color: isDark ? AppColors.parchmentIvory : AppColors.deepMaroon,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      if (isMajor)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                          decoration: BoxDecoration(
                            color: AppColors.marigoldSaffron,
                            borderRadius: BorderRadius.circular(2),
                          ),
                          child: Text(
                            'મુખ્ય',
                            style: AppTypography.body12.copyWith(
                              color: AppColors.indigoNight,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${festival.dateFormatted}  •  ${festival.gujaratiMonth} ${festival.paksha} ${festival.tithi}',
                    style: AppTypography.body12.copyWith(
                      color: isDark
                          ? AppColors.antiqueGold.withValues(alpha: 0.9)
                          : AppColors.antiqueGold,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  if (festival.significance.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      festival.significance,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.body14.copyWith(
                        color: isDark
                            ? AppColors.parchmentIvory.withValues(alpha: 0.7)
                            : AppColors.charcoalInk.withValues(alpha: 0.75),
                      ),
                    ),
                  ],
                ],
              ),
            ),

            // Right: chevron
            Icon(
              Icons.chevron_right,
              color: isDark
                  ? AppColors.parchmentIvory.withValues(alpha: 0.3)
                  : AppColors.charcoalInk.withValues(alpha: 0.3),
            ),
          ],
        ),
      ),
    );
  }
}
