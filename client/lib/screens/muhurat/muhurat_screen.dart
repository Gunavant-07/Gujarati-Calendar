import 'package:flutter/material.dart';
import '../../design/app_colors.dart';
import '../../design/app_typography.dart';
import '../../models/muhurat_models.dart';
import '../../services/panchang_api_service.dart';
import '../reminders/widgets/add_reminder_sheet.dart';

/// Muhurat Screen styled for Sacred Sunrise design system
class MuhuratScreen extends StatefulWidget {
  final PanchangApiService? apiService;

  const MuhuratScreen({super.key, this.apiService});

  @override
  State<MuhuratScreen> createState() => _MuhuratScreenState();
}

class _MuhuratScreenState extends State<MuhuratScreen> {
  late final PanchangApiService _apiService;
  String _selectedEventKey = 'marriage';
  int _selectedDaysRange = 30;
  bool _isLoading = false;
  List<MuhuratResult> _muhurats = [];

  @override
  void initState() {
    super.initState();
    _apiService = widget.apiService ?? PanchangApiService();
    _loadMuhurats();
  }

  Future<void> _loadMuhurats() async {
    setState(() => _isLoading = true);
    try {
      final results = await _apiService.getMuhurats(
        eventType: _selectedEventKey,
        daysRange: _selectedDaysRange,
      );
      if (mounted) {
        setState(() {
          _muhurats = results;
        });
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _onEventSelected(String key) {
    if (_selectedEventKey == key) return;
    setState(() {
      _selectedEventKey = key;
    });
    _loadMuhurats();
  }

  void _onRangeSelected(int days) {
    if (_selectedDaysRange == days) return;
    setState(() {
      _selectedDaysRange = days;
    });
    _loadMuhurats();
  }

  void _onAddReminder(MuhuratResult item) {
    AddReminderSheet.show(
      context,
      initialTitle: '${item.eventTypeGujarati} મુહૂર્ત',
      initialDate: item.date,
      onSave: (reminder) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '${item.eventTypeGujarati} (${item.dateFormatted}) નું રીમાઇન્ડર સાચવ્યું.',
              style: AppTypography.body14.copyWith(color: AppColors.surfaceWhite),
            ),
            backgroundColor: AppColors.sunriseOrange,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            duration: const Duration(seconds: 2),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBase : AppColors.creamWhite,
      appBar: AppBar(
        backgroundColor: isDark ? AppColors.darkSurface : AppColors.surfaceWhite,
        elevation: 0,
        scrolledUnderElevation: 1,
        shadowColor: const Color(0x14FF6B35),
        leading: Navigator.canPop(context) ? IconButton(
          icon: Icon(
            Icons.arrow_back_rounded,
            color: isDark ? AppColors.softCream : AppColors.warmBrown,
          ),
          onPressed: () => Navigator.maybePop(context),
        ) : null,
        automaticallyImplyLeading: false,
        title: Text(
          'શુભ મુહૂર્ત (Muhurat)',
          style: AppTypography.display18.copyWith(
            color: isDark ? AppColors.goldenYellow : AppColors.sunriseOrange,
            fontWeight: FontWeight.w800,
          ),
        ),
        bottom: _isLoading
            ? const PreferredSize(
                preferredSize: Size.fromHeight(3),
                child: LinearProgressIndicator(
                  minHeight: 3,
                  color: AppColors.sunriseOrange,
                  backgroundColor: AppColors.softPeach,
                ),
              )
            : null,
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 10),

            // 1. Filter Chips Row (Horizontal Scroll)
            _buildEventFilterChips(isDark),
            const SizedBox(height: 14),

            // 2. Segmented Range Selector (30 / 60 / 90 Days)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: _buildRangeSelector(isDark),
            ),
            const SizedBox(height: 16),

            // 3. Results Header with Count
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'ઉપલબ્ધ મુહૂર્ત (${_muhurats.length})',
                    style: AppTypography.display18.copyWith(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: isDark ? AppColors.goldenYellow : AppColors.sunriseOrange,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.darkElevated : AppColors.softCream,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      'આગામી $_selectedDaysRange દિવસ',
                      style: AppTypography.body12.copyWith(
                        color: AppColors.warmSaffron,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),

            // 4. Vertical Results List
            Expanded(
              child: _isLoading
                  ? const Center(
                      child: CircularProgressIndicator(
                        color: AppColors.sunriseOrange,
                      ),
                    )
                  : _muhurats.isEmpty
                      ? _buildEmptyState(isDark)
                      : RefreshIndicator(
                          onRefresh: _loadMuhurats,
                          color: AppColors.sunriseOrange,
                          backgroundColor: isDark ? AppColors.darkSurface : AppColors.surfaceWhite,
                          child: ListView.separated(
                            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                            itemCount: _muhurats.length,
                            separatorBuilder: (_, __) => const SizedBox(height: 14),
                            itemBuilder: (context, index) {
                              final item = _muhurats[index];
                              return _buildMuhuratCard(context, item, isDark);
                            },
                          ),
                        ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEventFilterChips(bool isDark) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Row(
        children: MuhuratEventType.all.map((event) {
          final isSelected = _selectedEventKey == event.key;
          return Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: FilterChip(
              avatar: Icon(
                event.icon,
                size: 16,
                color: isSelected
                    ? Colors.white
                    : (isDark ? AppColors.softCream : AppColors.sunriseOrange),
              ),
              label: Text(
                '${event.labelGujarati} (${event.labelEnglish})',
                style: AppTypography.body12.copyWith(
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  color: isSelected
                      ? Colors.white
                      : (isDark ? AppColors.softCream : AppColors.warmBrown),
                ),
              ),
              selected: isSelected,
              onSelected: (_) => _onEventSelected(event.key),
              backgroundColor: isDark
                  ? AppColors.darkSurface
                  : AppColors.surfaceWhite,
              selectedColor: AppColors.sunriseOrange,
              checkmarkColor: Colors.white,
              showCheckmark: false,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: BorderSide(
                  color: isSelected
                      ? AppColors.sunriseOrange
                      : (isDark ? AppColors.darkElevated : AppColors.softPeach),
                  width: 1.2,
                ),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildRangeSelector(bool isDark) {
    final ranges = [30, 60, 90];

    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.surfaceWhite,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark ? AppColors.darkElevated : AppColors.softPeach,
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: isDark ? Colors.black26 : const Color(0x0CFF6B35),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.all(4),
      child: Row(
        children: ranges.map((days) {
          final isSelected = _selectedDaysRange == days;
          return Expanded(
            child: GestureDetector(
              onTap: () => _onRangeSelected(days),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 9),
                decoration: BoxDecoration(
                  gradient: isSelected ? AppColors.sunriseGradientH : null,
                  borderRadius: BorderRadius.circular(10),
                ),
                alignment: Alignment.center,
                child: Text(
                  '$days દિવસ ($days Days)',
                  style: AppTypography.body12.copyWith(
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                    color: isSelected
                        ? Colors.white
                        : (isDark ? AppColors.softCream : AppColors.warmBrown),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildMuhuratCard(BuildContext context, MuhuratResult item, bool isDark) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.surfaceWhite,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: item.isHighlyAuspicious
              ? AppColors.sunriseOrange.withValues(alpha: 0.6)
              : (isDark ? AppColors.darkElevated : AppColors.softPeach),
          width: item.isHighlyAuspicious ? 1.5 : 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: isDark ? Colors.black26 : const Color(0x10FF6B35),
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Card Header: Date + Quality Badge
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  item.dateFormatted,
                  style: AppTypography.display18.copyWith(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: isDark ? AppColors.softCream : AppColors.warmBrown,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: item.qualityColor.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: item.qualityColor,
                    width: 1,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: item.qualityColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 5),
                    Text(
                      item.qualityTag,
                      style: AppTypography.body12.copyWith(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: item.qualityColor,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // 2. Time Window Pill
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: isDark
                  ? AppColors.darkElevated
                  : AppColors.softCream,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isDark ? AppColors.darkElevated : AppColors.softPeach,
                width: 1,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.access_time_rounded,
                  size: 15,
                  color: AppColors.sunriseOrange,
                ),
                const SizedBox(width: 7),
                Text(
                  'શુભ સમય: ${item.timeWindow}',
                  style: AppTypography.body14.copyWith(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: isDark ? AppColors.goldenYellow : AppColors.sunriseOrange,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),

          // 3. Tithi & Nakshatra Metadata Row
          Row(
            children: [
              Expanded(
                child: Text(
                  'તિથિ: ${item.tithi}',
                  style: AppTypography.body12.copyWith(
                    color: AppColors.mutedBrown,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              Expanded(
                child: Text(
                  'નક્ષત્ર: ${item.nakshatra}',
                  style: AppTypography.body12.copyWith(
                    color: AppColors.mutedBrown,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // 4. Action Button (Add Reminder)
          Align(
            alignment: Alignment.centerRight,
            child: OutlinedButton.icon(
              onPressed: () => _onAddReminder(item),
              style: OutlinedButton.styleFrom(
                foregroundColor: isDark ? AppColors.goldenYellow : AppColors.sunriseOrange,
                side: BorderSide(
                  color: AppColors.sunriseOrange.withValues(alpha: 0.5),
                  width: 1.2,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                minimumSize: const Size(44, 38),
              ),
              icon: const Icon(Icons.alarm_add_rounded, size: 16),
              label: Text(
                'રીમાઇન્ડર સેટ કરો (Set Reminder)',
                style: AppTypography.body12.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(bool isDark) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: AppColors.softCream,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.event_busy_rounded,
                size: 32,
                color: AppColors.warmSaffron,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              'આ સમયગાળામાં કોઈ મુહૂર્ત ઉપલબ્ધ નથી',
              textAlign: TextAlign.center,
              style: AppTypography.display18.copyWith(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: isDark ? AppColors.goldenYellow : AppColors.sunriseOrange,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'વધુ મુહૂર્ત જોવા માટે સમયગાળો 60 અથવા 90 દિવસ પસંદ કરો.',
              textAlign: TextAlign.center,
              style: AppTypography.body12.copyWith(
                color: AppColors.mutedBrown,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
