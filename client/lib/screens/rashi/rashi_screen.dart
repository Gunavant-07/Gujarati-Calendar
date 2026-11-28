import 'package:flutter/material.dart';
import '../../design/app_colors.dart';
import '../../design/app_typography.dart';
import '../../models/rashi_models.dart';
import '../../services/rashi_api_service.dart';

/// Phase 10: Rashi Screen per docs/design-spec.md Section 4.6 & docs/feature-spec.md Section 3
class RashiScreen extends StatefulWidget {
  final RashiApiService? apiService;
  final String? initialRashiId;

  const RashiScreen({
    super.key,
    this.apiService,
    this.initialRashiId,
  });

  @override
  State<RashiScreen> createState() => _RashiScreenState();
}

class _RashiScreenState extends State<RashiScreen> {
  late final RashiApiService _api;
  List<RashiSummaryItem> _rashis = [];
  String _selectedRashiId = 'mesh';
  RashiPeriod _selectedPeriod = RashiPeriod.today;
  RashiDetail? _currentDetail;
  bool _isLoading = true;
  bool _isDetailLoading = false;

  @override
  void initState() {
    super.initState();
    _api = widget.apiService ?? RashiApiService();
    if (widget.initialRashiId != null) {
      _selectedRashiId = widget.initialRashiId!;
    }
    _loadInitialData();
  }

  Future<void> _loadInitialData() async {
    setState(() => _isLoading = true);
    final rashis = await _api.getAllRashis();
    if (mounted) {
      setState(() {
        _rashis = rashis;
        _isLoading = false;
      });
      _loadDetail(_selectedRashiId, _selectedPeriod);
    }
  }

  Future<void> _loadDetail(String rashiId, RashiPeriod period) async {
    setState(() => _isDetailLoading = true);
    final detail = await _api.getRashiDetail(rashiId: rashiId, period: period);
    if (mounted) {
      setState(() {
        _currentDetail = detail;
        _isDetailLoading = false;
      });
    }
  }

  void _onRashiSelected(String rashiId) {
    if (_selectedRashiId == rashiId) return;
    setState(() => _selectedRashiId = rashiId);
    _loadDetail(rashiId, _selectedPeriod);
  }

  void _onPeriodChanged(RashiPeriod period) {
    if (_selectedPeriod == period) return;
    setState(() => _selectedPeriod = period);
    _loadDetail(_selectedRashiId, period);
  }

  void _showRashiFinderDialog(bool isDark) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: isDark ? AppColors.indigoNight : AppColors.parchmentIvory,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
        title: Text(
          'રાશિ ઓળખ (નામ પરથી)',
          style: AppTypography.display18.copyWith(
            color: isDark ? AppColors.marigoldSaffron : AppColors.deepMaroon,
          ),
        ),
        content: SizedBox(
          width: double.maxFinite,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: _rashis.map((r) {
                return ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  leading: CircleAvatar(
                    radius: 14,
                    backgroundColor: AppColors.antiqueGold.withValues(alpha: 0.2),
                    child: Text(
                      '${r.order}',
                      style: AppTypography.body12.copyWith(
                        fontWeight: FontWeight.bold,
                        color: isDark ? AppColors.marigoldSaffron : AppColors.deepMaroon,
                      ),
                    ),
                  ),
                  title: Text(
                    '${r.nameGujarati} (${r.nameEnglish})',
                    style: AppTypography.body14.copyWith(
                      fontWeight: FontWeight.w600,
                      color: isDark ? AppColors.parchmentIvory : AppColors.charcoalInk,
                    ),
                  ),
                  subtitle: Text(
                    'અક્ષરો: ${r.nameLetters.join(", ")}',
                    style: AppTypography.body12.copyWith(
                      color: isDark
                          ? AppColors.parchmentIvory.withValues(alpha: 0.6)
                          : AppColors.charcoalInk.withValues(alpha: 0.7),
                    ),
                  ),
                  onTap: () {
                    Navigator.of(ctx).pop();
                    _onRashiSelected(r.id);
                  },
                );
              }).toList(),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(
              'બંધ કરો',
              style: AppTypography.body14.copyWith(color: AppColors.antiqueGold),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppColors.indigoNight : AppColors.parchmentIvory,
      appBar: AppBar(
        backgroundColor: isDark ? AppColors.indigoNight : AppColors.parchmentIvory,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: Text(
          'રાશિ ભવિષ્ય (Horoscope)',
          style: AppTypography.display22.copyWith(
            color: isDark ? AppColors.marigoldSaffron : AppColors.deepMaroon,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'નામ પરથી રાશિ શોધો',
            icon: Icon(
              Icons.search_outlined,
              color: isDark ? AppColors.parchmentIvory : AppColors.deepMaroon,
            ),
            onPressed: () => _showRashiFinderDialog(isDark),
          ),
          const SizedBox(width: 8),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(
            height: 1,
            color: AppColors.antiqueGold.withValues(alpha: 0.3),
          ),
        ),
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.deepMaroon),
            )
          : Column(
              children: [
                // 1. Horizontal swipeable row of 12 zodiac icons
                _buildRashiSelectorRow(isDark),
                const Divider(height: 1, color: AppColors.antiqueGold),

                // 2. Main content area: Period Segmented Control + Horoscope Details
                Expanded(
                  child: _isDetailLoading
                      ? const Center(
                          child: CircularProgressIndicator(color: AppColors.deepMaroon),
                        )
                      : _currentDetail == null
                          ? const SizedBox.shrink()
                          : SingleChildScrollView(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                              physics: const BouncingScrollPhysics(),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Timeframe Toggle (Today / Weekly / Monthly)
                                  _buildPeriodSegmentedControl(isDark),
                                  const SizedBox(height: 14),

                                  // Header Card with Name, Letters & Headline
                                  _buildHeadlineCard(isDark),
                                  const SizedBox(height: 14),

                                  // Lucky Elements Chips Grid
                                  _buildLuckyChipsSection(isDark),
                                  const SizedBox(height: 16),

                                  // Category-wise Predictions
                                  _buildAspectsList(isDark),
                                  const SizedBox(height: 24),
                                ],
                              ),
                            ),
                ),
              ],
            ),
    );
  }

  Widget _buildRashiSelectorRow(bool isDark) {
    return Container(
      height: 108,
      color: isDark ? AppColors.indigoNight : AppColors.parchmentIvory,
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 8),
        itemCount: _rashis.length,
        itemBuilder: (context, index) {
          final item = _rashis[index];
          final isSelected = item.id == _selectedRashiId;

          return GestureDetector(
            onTap: () => _onRashiSelected(item.id),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              width: 74,
              margin: const EdgeInsets.symmetric(horizontal: 4),
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
              decoration: BoxDecoration(
                color: isSelected
                    ? (isDark ? AppColors.charcoalInk : Colors.white)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(4),
                border: Border.all(
                  color: isSelected
                      ? AppColors.marigoldSaffron
                      : AppColors.antiqueGold.withValues(alpha: 0.3),
                  width: isSelected ? 1.5 : 0.8,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    item.icon,
                    size: 22,
                    color: isSelected
                        ? AppColors.marigoldSaffron
                        : (isDark
                            ? AppColors.parchmentIvory.withValues(alpha: 0.6)
                            : AppColors.deepMaroon.withValues(alpha: 0.8)),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    item.nameGujarati,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.body12.copyWith(
                      fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                      color: isSelected
                          ? (isDark ? AppColors.marigoldSaffron : AppColors.deepMaroon)
                          : (isDark ? AppColors.parchmentIvory : AppColors.charcoalInk),
                    ),
                  ),
                  Text(
                    item.nameEnglish,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.body12.copyWith(
                      fontSize: 9,
                      color: isDark
                          ? AppColors.parchmentIvory.withValues(alpha: 0.5)
                          : AppColors.charcoalInk.withValues(alpha: 0.5),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildPeriodSegmentedControl(bool isDark) {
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
        children: RashiPeriod.values.map((p) {
          final isSelected = p == _selectedPeriod;
          return Expanded(
            child: GestureDetector(
              onTap: () => _onPeriodChanged(p),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                padding: const EdgeInsets.symmetric(vertical: 8),
                decoration: BoxDecoration(
                  gradient: isSelected ? AppColors.sunriseGradientH : null,
                  borderRadius: BorderRadius.circular(10),
                ),
                alignment: Alignment.center,
                child: Text(
                  p.labelGujarati,
                  style: AppTypography.body14.copyWith(
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                    color: isSelected
                        ? Colors.white
                        : (isDark
                            ? AppColors.softCream.withValues(alpha: 0.7)
                            : AppColors.warmBrown),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildHeadlineCard(bool isDark) {
    final detail = _currentDetail!;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.surfaceWhite,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? AppColors.darkElevated : AppColors.softPeach,
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: isDark ? Colors.black26 : const Color(0x10FF6B35),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                '${detail.nameGujarati} (${detail.nameEnglish})',
                style: AppTypography.display18.copyWith(
                  color: isDark ? AppColors.goldenYellow : AppColors.sunriseOrange,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkElevated : AppColors.softCream,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: AppColors.warmSaffron.withValues(alpha: 0.5),
                  ),
                ),
                child: Text(
                  'અક્ષરો: ${detail.lucky.nameLetters.join(" ")}',
                  style: AppTypography.body12.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppColors.warmSaffron,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            detail.dateRange,
            style: AppTypography.body12.copyWith(
              color: isDark
                  ? AppColors.parchmentIvory.withValues(alpha: 0.6)
                  : AppColors.charcoalInk.withValues(alpha: 0.6),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            detail.headline,
            style: AppTypography.body16.copyWith(
              fontWeight: FontWeight.w500,
              height: 1.45,
              color: isDark ? AppColors.parchmentIvory : AppColors.charcoalInk,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLuckyChipsSection(bool isDark) {
    final lucky = _currentDetail!.lucky;

    final chips = [
      ('શુભ રંગ', lucky.luckyColor, Icons.palette_outlined),
      ('શુભ અંક', '${lucky.luckyNumber}', Icons.tag),
      ('શુભ વાર', lucky.luckyDay, Icons.calendar_today_outlined),
      ('સ્વામી ગ્રહ', lucky.rulingPlanet, Icons.public_outlined),
      ('તત્વ', lucky.element, Icons.local_fire_department_outlined),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 3,
              height: 14,
              decoration: BoxDecoration(
                color: AppColors.marigoldSaffron,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              'શુભ પરિમાણો (Lucky Elements)',
              style: AppTypography.body14.copyWith(
                fontWeight: FontWeight.w700,
                color: isDark ? AppColors.marigoldSaffron : AppColors.deepMaroon,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: chips.map((chip) {
            final (label, val, icon) = chip;
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: isDark
                    ? AppColors.charcoalInk.withValues(alpha: 0.25)
                    : AppColors.antiqueGold.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(4),
                border: Border.all(
                  color: AppColors.antiqueGold.withValues(alpha: 0.35),
                  width: 0.8,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, size: 14, color: AppColors.marigoldSaffron),
                  const SizedBox(width: 6),
                  Text(
                    '$label: ',
                    style: AppTypography.body12.copyWith(
                      color: isDark
                          ? AppColors.parchmentIvory.withValues(alpha: 0.6)
                          : AppColors.charcoalInk.withValues(alpha: 0.6),
                    ),
                  ),
                  Text(
                    val,
                    style: AppTypography.body12.copyWith(
                      fontWeight: FontWeight.w700,
                      color: isDark ? AppColors.parchmentIvory : AppColors.deepMaroon,
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildAspectsList(bool isDark) {
    final aspects = _currentDetail!.aspects;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 3,
              height: 14,
              decoration: BoxDecoration(
                color: AppColors.marigoldSaffron,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              'વિસ્તૃત ફળાદેશ (Aspects)',
              style: AppTypography.body14.copyWith(
                fontWeight: FontWeight.w700,
                color: isDark ? AppColors.marigoldSaffron : AppColors.deepMaroon,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ...aspects.map((aspect) {
          return Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: isDark
                  ? AppColors.charcoalInk.withValues(alpha: 0.3)
                  : Colors.white.withValues(alpha: 0.7),
              borderRadius: BorderRadius.circular(4),
              border: Border.all(
                color: AppColors.antiqueGold.withValues(alpha: 0.2),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      aspect.category,
                      style: AppTypography.body14.copyWith(
                        fontWeight: FontWeight.w700,
                        color: isDark ? AppColors.antiqueGold : AppColors.deepMaroon,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '(${aspect.categoryEn})',
                      style: AppTypography.body12.copyWith(
                        fontSize: 10,
                        color: isDark
                            ? AppColors.parchmentIvory.withValues(alpha: 0.5)
                            : AppColors.charcoalInk.withValues(alpha: 0.5),
                      ),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColors.antiqueGold.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(2),
                      ),
                      child: Text(
                        '${aspect.score}% અનુકૂળ',
                        style: AppTypography.body12.copyWith(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: AppColors.antiqueGold,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(2),
                  child: LinearProgressIndicator(
                    value: aspect.score / 100.0,
                    minHeight: 4,
                    backgroundColor: AppColors.antiqueGold.withValues(alpha: 0.15),
                    valueColor: const AlwaysStoppedAnimation<Color>(AppColors.antiqueGold),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  aspect.prediction,
                  style: AppTypography.body14.copyWith(
                    height: 1.45,
                    color: isDark ? AppColors.parchmentIvory : AppColors.charcoalInk,
                  ),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }
}
