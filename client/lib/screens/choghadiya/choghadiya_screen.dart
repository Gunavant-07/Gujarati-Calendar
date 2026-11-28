import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../design/app_colors.dart';
import '../../design/app_typography.dart';
import '../../models/panchang_models.dart';
import '../../services/panchang_api_service.dart';
import '../day_detail/widgets/choghadiya_timeline_strip.dart';

/// Standalone Choghadiya screen — Sacred Sunrise design
class ChoghadiyaScreen extends StatefulWidget {
  final PanchangApiService? apiService;

  const ChoghadiyaScreen({super.key, this.apiService});

  @override
  State<ChoghadiyaScreen> createState() => _ChoghadiyaScreenState();
}

class _ChoghadiyaScreenState extends State<ChoghadiyaScreen> {
  late final PanchangApiService _apiService;
  late DateTime _selectedDate;
  bool _isLoading = false;

  List<ChoghadiyaSlot> _daySlots = [];
  List<ChoghadiyaSlot> _nightSlots = [];
  String _vaar = '';
  String _sunrise = '';
  String _sunset = '';

  @override
  void initState() {
    super.initState();
    _apiService = widget.apiService ?? PanchangApiService();
    _selectedDate = DateTime.now();
    _loadChoghadiya();
  }

  Future<void> _loadChoghadiya() async {
    setState(() => _isLoading = true);
    try {
      final data = await _apiService.getDailyChoghadiya(date: _selectedDate);
      if (mounted) {
        setState(() {
          _vaar = data['vaar'] as String? ?? '';
          _sunrise = data['sunrise'] as String? ?? '';
          _sunset = data['sunset'] as String? ?? '';

          final rawDay = data['day_choghadiya'] as List<dynamic>? ?? [];
          _daySlots = rawDay
              .map((e) => ChoghadiyaSlot.fromJson(e as Map<String, dynamic>))
              .toList();

          final rawNight = data['night_choghadiya'] as List<dynamic>? ?? [];
          _nightSlots = rawNight
              .map((e) => ChoghadiyaSlot.fromJson(e as Map<String, dynamic>))
              .toList();
        });
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: Theme.of(context).colorScheme.copyWith(
                  primary: AppColors.sunriseOrange,
                  onPrimary: Colors.white,
                  secondary: AppColors.warmSaffron,
                ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && picked != _selectedDate) {
      setState(() => _selectedDate = picked);
      _loadChoghadiya();
    }
  }

  bool get _isToday {
    final now = DateTime.now();
    return _selectedDate.year == now.year &&
        _selectedDate.month == now.month &&
        _selectedDate.day == now.day;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final dateLabel = DateFormat('d MMMM yyyy').format(_selectedDate);

    return Scaffold(
      backgroundColor:
          isDark ? AppColors.darkBase : AppColors.creamWhite,
      appBar: AppBar(
        backgroundColor:
            isDark ? AppColors.darkSurface : AppColors.surfaceWhite,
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
          'ચોઘડિયા (Choghadiya)',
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
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Date Picker Banner
              _buildDatePickerBanner(isDark, dateLabel),
              const SizedBox(height: 16),

              // 2. Sun/Vaar Info Row
              if (_vaar.isNotEmpty || _sunrise.isNotEmpty)
                _buildInfoRow(isDark),
              if (_vaar.isNotEmpty || _sunrise.isNotEmpty)
                const SizedBox(height: 16),

              // 3. Choghadiya Timeline Strips
              if (!_isLoading)
                ChoghadiyaTimelineStrip(
                  daySlots: _daySlots.isNotEmpty
                      ? _daySlots
                      : PanchangDayData.mockForDate(_selectedDate).dayChoghadiya,
                  nightSlots: _nightSlots.isNotEmpty
                      ? _nightSlots
                      : PanchangDayData.mockForDate(_selectedDate).nightChoghadiya,
                  isToday: _isToday,
                ),

              if (_isLoading)
                const Padding(
                  padding: EdgeInsets.only(top: 48),
                  child: Center(
                    child: CircularProgressIndicator(
                      color: AppColors.sunriseOrange,
                    ),
                  ),
                ),

              const SizedBox(height: 24),

              // 4. Auspiciousness Guide
              _buildQualityGuide(isDark),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDatePickerBanner(bool isDark, String dateLabel) {
    return GestureDetector(
      onTap: _pickDate,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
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
              blurRadius: 12,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.softCream,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.calendar_month_rounded,
                size: 22,
                color: AppColors.sunriseOrange,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    dateLabel,
                    style: AppTypography.display18.copyWith(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: isDark ? AppColors.softCream : AppColors.warmBrown,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'ચોઘડિયા જોવા માટે તારીખ બદલો (Tap to change date)',
                    style: AppTypography.body12.copyWith(
                      fontSize: 11,
                      color: AppColors.mutedBrown,
                    ),
                  ),
                ],
              ),
            ),
            if (_isToday)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  gradient: AppColors.sunriseGradientH,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  'આજ (Today)',
                  style: AppTypography.body12.copyWith(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
            const SizedBox(width: 6),
            Icon(
              Icons.chevron_right_rounded,
              size: 20,
              color: AppColors.mutedBrown,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(bool isDark) {
    return Row(
      children: [
        if (_vaar.isNotEmpty)
          _infoChip(
            icon: Icons.star_rounded,
            label: _vaar,
            isDark: isDark,
          ),
        if (_vaar.isNotEmpty && _sunrise.isNotEmpty) const SizedBox(width: 8),
        if (_sunrise.isNotEmpty)
          _infoChip(
            icon: Icons.wb_sunny_rounded,
            label: 'ઉગ: $_sunrise',
            isDark: isDark,
          ),
        if (_sunset.isNotEmpty) const SizedBox(width: 8),
        if (_sunset.isNotEmpty)
          _infoChip(
            icon: Icons.nights_stay_rounded,
            label: 'અસ્ત: $_sunset',
            isDark: isDark,
          ),
      ],
    );
  }

  Widget _infoChip({
    required IconData icon,
    required String label,
    required bool isDark,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.softCream,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: isDark ? AppColors.darkElevated : AppColors.softPeach,
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 14,
            color: AppColors.sunriseOrange,
          ),
          const SizedBox(width: 5),
          Text(
            label,
            style: AppTypography.body12.copyWith(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: isDark ? AppColors.softCream : AppColors.warmBrown,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQualityGuide(bool isDark) {
    final guide = [
      ('અમૃત (Amrut)', 'ઉત્તમ — Best for all new starts', true, true),
      ('શુભ (Shubh)', 'શ્રેષ્ઠ — Highly auspicious', true, false),
      ('લાભ (Labh)', 'સારો — Good for trade & education', true, false),
      ('ચલ (Chal)', 'સામાન્ય — Neutral / travel ok', true, false),
      ('ઉદ્વેગ (Udveg)', 'ટાળો — Avoid new work', false, false),
      ('કાળ (Kaal)', 'ટાળો — Inauspicious', false, false),
      ('રોગ (Rog)', 'ટાળો — Avoid health decisions', false, false),
    ];

    return Container(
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
          Text(
            'ચોઘડિયા ગુણ માર્ગદર્શિકા (Quality Guide)',
            style: AppTypography.body14.copyWith(
              fontWeight: FontWeight.w800,
              color: isDark ? AppColors.goldenYellow : AppColors.sunriseOrange,
            ),
          ),
          const SizedBox(height: 10),
          ...guide.map((g) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: g.$3
                            ? AppColors.auspiciousGreen
                            : AppColors.cautionRed,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      g.$1,
                      style: AppTypography.body12.copyWith(
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                        color: isDark ? AppColors.softCream : AppColors.warmBrown,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '— ${g.$2}',
                        style: AppTypography.body12.copyWith(
                          fontSize: 11,
                          color: AppColors.mutedBrown,
                        ),
                      ),
                    ),
                  ],
                ),
              )),
        ],
      ),
    );
  }
}
