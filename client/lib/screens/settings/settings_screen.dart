import 'package:flutter/material.dart';
import '../../design/app_colors.dart';
import '../../design/app_typography.dart';
import '../../main.dart';

/// Settings Screen per docs/design-spec.md Section 4.10
/// Standard grouped list style: Language, Calendar system (Hindu/Jain),
/// Location, Notification preferences, Theme, and About.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  // General
  String _selectedLanguage = 'gu'; // 'gu' | 'en'
  String _selectedCalendar = 'hindu'; // 'hindu' | 'jain'
  String _selectedCity = 'અમદાવાદ (Ahmedabad)';

  // Notifications
  bool _dailyMorningPanchang = true;
  bool _choghadiyaAlerts = true;
  bool _ekadashiVratAlerts = true;

  // Appearance
  String _selectedTheme = 'light'; // 'light' by default per Sacred Sunrise
  bool _reducedMotion = false;

  final List<String> _cities = [
    'અમદાવાદ (Ahmedabad)',
    'સુરત (Surat)',
    'વડોદરા (Vadodara)',
    'રાજકોટ (Rajkot)',
    'ભાવનગર (Bhavnagar)',
    'જામનગર (Jamnagar)',
    'જૂનાગઢ (Junagadh)',
    'મુંબઈ (Mumbai)',
    'નવી દિલ્હી (New Delhi)',
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppColors.indigoNight : AppColors.parchmentIvory,
      appBar: AppBar(
        backgroundColor: isDark ? AppColors.indigoNight : AppColors.parchmentIvory,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_rounded,
            color: isDark ? AppColors.parchmentIvory : AppColors.deepMaroon,
          ),
          onPressed: () => Navigator.maybePop(context),
        ),
        title: Text(
          'સેટિંગ્સ (Settings)',
          style: AppTypography.display18.copyWith(
            color: isDark ? AppColors.parchmentIvory : AppColors.deepMaroon,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          children: [
            // ─── 1. સામાન્ય સેટિંગ્સ (General Settings) ───────────────────
            _buildSectionHeader('સામાન્ય સેટિંગ્સ (General)', isDark),
            _buildSettingsCard(
              isDark,
              children: [
                _buildRadioTile(
                  title: 'ભાષા (Language)',
                  subtitle: _selectedLanguage == 'gu' ? 'ગુજરાતી' : 'English',
                  icon: Icons.language_rounded,
                  isDark: isDark,
                  onTap: _showLanguagePicker,
                ),
                _buildDivider(),
                _buildRadioTile(
                  title: 'પંચાંગ પદ્ધતિ (Calendar System)',
                  subtitle: _selectedCalendar == 'hindu'
                      ? 'હિન્દુ પંચાંગ (Hindu Vikram Samvat)'
                      : 'જૈન વીર સંવત (Jain Vira Nirvana)',
                  icon: Icons.auto_stories_outlined,
                  isDark: isDark,
                  onTap: _showCalendarSystemPicker,
                ),
                _buildDivider(),
                _buildRadioTile(
                  title: 'મુખ્ય શહેર (Default Location)',
                  subtitle: _selectedCity,
                  icon: Icons.location_on_outlined,
                  isDark: isDark,
                  onTap: _showCityPicker,
                ),
              ],
            ),

            const SizedBox(height: 20),

            // ─── 2. સૂચનાઓ (Notification Preferences) ─────────────────────
            _buildSectionHeader('સૂચનાઓ (Notifications)', isDark),
            _buildSettingsCard(
              isDark,
              children: [
                SwitchListTile.adaptive(
                  value: _dailyMorningPanchang,
                  activeColor: isDark ? AppColors.marigoldSaffron : AppColors.deepMaroon,
                  title: Text(
                    'દૈનિક સવારનું પંચાંગ (Morning Alert)',
                    style: AppTypography.body14.copyWith(
                      fontWeight: FontWeight.w600,
                      color: isDark ? AppColors.parchmentIvory : AppColors.charcoalInk,
                    ),
                  ),
                  subtitle: Text(
                    'રોજ સવારે ૬:૦૦ વાગ્યે આજના પંચાંગની સૂચના',
                    style: AppTypography.body12.copyWith(
                      color: isDark
                          ? AppColors.parchmentIvory.withValues(alpha: 0.6)
                          : AppColors.charcoalInk.withValues(alpha: 0.6),
                    ),
                  ),
                  onChanged: (val) => setState(() => _dailyMorningPanchang = val),
                ),
                _buildDivider(),
                SwitchListTile.adaptive(
                  value: _choghadiyaAlerts,
                  activeColor: isDark ? AppColors.marigoldSaffron : AppColors.deepMaroon,
                  title: Text(
                    'ચોઘડિયા પરિવર્તન એલર્ટ (Choghadiya Alerts)',
                    style: AppTypography.body14.copyWith(
                      fontWeight: FontWeight.w600,
                      color: isDark ? AppColors.parchmentIvory : AppColors.charcoalInk,
                    ),
                  ),
                  subtitle: Text(
                    'શુભ/અમૃત ચોઘડિયું શરૂ થતાં ૧૦ મિનિટ પહેલાં સૂચના',
                    style: AppTypography.body12.copyWith(
                      color: isDark
                          ? AppColors.parchmentIvory.withValues(alpha: 0.6)
                          : AppColors.charcoalInk.withValues(alpha: 0.6),
                    ),
                  ),
                  onChanged: (val) => setState(() => _choghadiyaAlerts = val),
                ),
                _buildDivider(),
                SwitchListTile.adaptive(
                  value: _ekadashiVratAlerts,
                  activeColor: isDark ? AppColors.marigoldSaffron : AppColors.deepMaroon,
                  title: Text(
                    'એકાદશી અને વ્રત સૂચના (Vrat Reminders)',
                    style: AppTypography.body14.copyWith(
                      fontWeight: FontWeight.w600,
                      color: isDark ? AppColors.parchmentIvory : AppColors.charcoalInk,
                    ),
                  ),
                  subtitle: Text(
                    'એકાદશી અને મહત્વપૂર્ણ તહેવારના એક દિવસ પહેલાં સૂચના',
                    style: AppTypography.body12.copyWith(
                      color: isDark
                          ? AppColors.parchmentIvory.withValues(alpha: 0.6)
                          : AppColors.charcoalInk.withValues(alpha: 0.6),
                    ),
                  ),
                  onChanged: (val) => setState(() => _ekadashiVratAlerts = val),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // ─── 3. દેખાવ અને થીમ (Appearance & Motion) ───────────────────
            _buildSectionHeader('દેખાવ (Appearance & Motion)', isDark),
            _buildSettingsCard(
              isDark,
              children: [
                _buildRadioTile(
                  title: 'થીમ (App Theme)',
                  subtitle: _selectedTheme == 'system'
                      ? 'સિસ્ટમ ડિફોલ્ટ (System Default)'
                      : _selectedTheme == 'light'
                          ? 'લાઇટ થીમ (Light)'
                          : 'ડાર્ક થીમ (Dark)',
                  icon: Icons.palette_outlined,
                  isDark: isDark,
                  onTap: _showThemePicker,
                ),
                _buildDivider(),
                SwitchListTile.adaptive(
                  value: _reducedMotion,
                  activeColor: isDark ? AppColors.marigoldSaffron : AppColors.deepMaroon,
                  title: Text(
                    'મર્યાદિત એનિમેશન (Reduced Motion)',
                    style: AppTypography.body14.copyWith(
                      fontWeight: FontWeight.w600,
                      color: isDark ? AppColors.parchmentIvory : AppColors.charcoalInk,
                    ),
                  ),
                  subtitle: Text(
                    'પૃષ્ઠ પલટાવવાનું એનિમેશન સરળ ફેડમાં બદલો',
                    style: AppTypography.body12.copyWith(
                      color: isDark
                          ? AppColors.parchmentIvory.withValues(alpha: 0.6)
                          : AppColors.charcoalInk.withValues(alpha: 0.6),
                    ),
                  ),
                  onChanged: (val) => setState(() => _reducedMotion = val),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // ─── 4. એપ વિશે (About & Attribution) ─────────────────────────
            _buildSectionHeader('એપ વિશે (About)', isDark),
            _buildSettingsCard(
              isDark,
              children: [
                ListTile(
                  leading: const Icon(Icons.info_outline_rounded, color: AppColors.antiqueGold),
                  title: Text(
                    'ગુજરાતી પંચાંગ કૅલેન્ડર',
                    style: AppTypography.body14.copyWith(
                      fontWeight: FontWeight.w700,
                      color: isDark ? AppColors.parchmentIvory : AppColors.deepMaroon,
                    ),
                  ),
                  subtitle: Text(
                    'આવૃત્તિ ૧.૦.૦ (Version 1.0.0)',
                    style: AppTypography.body12.copyWith(
                      color: isDark
                          ? AppColors.parchmentIvory.withValues(alpha: 0.6)
                          : AppColors.charcoalInk.withValues(alpha: 0.6),
                    ),
                  ),
                ),
                _buildDivider(),
                ListTile(
                  leading: const Icon(Icons.verified_outlined, color: AppColors.marigoldSaffron),
                  title: Text(
                    'ડેટા સ્ત્રોત અને ગણતરી (Attribution)',
                    style: AppTypography.body14.copyWith(
                      fontWeight: FontWeight.w600,
                      color: isDark ? AppColors.parchmentIvory : AppColors.charcoalInk,
                    ),
                  ),
                  subtitle: Text(
                    'Swiss Ephemeris વૈદિક ખગોળીય ગણતરી અને DivineAPI ડેટાબેઝ આધારિત',
                    style: AppTypography.body12.copyWith(
                      color: isDark
                          ? AppColors.parchmentIvory.withValues(alpha: 0.6)
                          : AppColors.charcoalInk.withValues(alpha: 0.6),
                    ),
                  ),
                ),
                _buildDivider(),
                ListTile(
                  leading: const Icon(Icons.privacy_tip_outlined, color: AppColors.deepMaroon),
                  title: Text(
                    'અસ્વીકરણ (Disclaimer)',
                    style: AppTypography.body14.copyWith(
                      fontWeight: FontWeight.w600,
                      color: isDark ? AppColors.parchmentIvory : AppColors.charcoalInk,
                    ),
                  ),
                  subtitle: Text(
                    'આ પંચાંગ ધાર્મિક તથા જ્યોતિષીય માર્ગદર્શન માટે છે. સ્થાનિક સૂર્યોદયના આધારે સમયમાં ૨-૩ મિનિટનો તફાવત હોઈ શકે છે.',
                    style: AppTypography.body12.copyWith(
                      color: isDark
                          ? AppColors.parchmentIvory.withValues(alpha: 0.6)
                          : AppColors.charcoalInk.withValues(alpha: 0.6),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, bool isDark) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        title,
        style: AppTypography.body14.copyWith(
          fontWeight: FontWeight.w700,
          color: isDark ? AppColors.marigoldSaffron : AppColors.deepMaroon,
        ),
      ),
    );
  }

  Widget _buildSettingsCard(bool isDark, {required List<Widget> children}) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.surfaceWhite,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? AppColors.darkElevated : AppColors.softPeach,
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: isDark ? Colors.black26 : const Color(0x0CFF6B35),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );
  }

  Widget _buildRadioTile({
    required String title,
    required String subtitle,
    required IconData icon,
    required bool isDark,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(icon, color: AppColors.antiqueGold, size: 22),
      title: Text(
        title,
        style: AppTypography.body14.copyWith(
          fontWeight: FontWeight.w600,
          color: isDark ? AppColors.parchmentIvory : AppColors.charcoalInk,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: AppTypography.body12.copyWith(
          color: isDark ? AppColors.marigoldSaffron : AppColors.deepMaroon,
          fontWeight: FontWeight.w600,
        ),
      ),
      trailing: Icon(
        Icons.chevron_right_rounded,
        size: 20,
        color: isDark
            ? AppColors.parchmentIvory.withValues(alpha: 0.4)
            : AppColors.charcoalInk.withValues(alpha: 0.3),
      ),
      onTap: onTap,
    );
  }

  Widget _buildDivider() {
    return Divider(
      height: 1,
      thickness: 0.5,
      indent: 16,
      endIndent: 16,
      color: AppColors.antiqueGold.withValues(alpha: 0.2),
    );
  }

  void _showLanguagePicker() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(8))),
      builder: (ctx) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                title: const Text('ગુજરાતી (Gujarati)'),
                trailing: _selectedLanguage == 'gu' ? const Icon(Icons.check, color: AppColors.deepMaroon) : null,
                onTap: () {
                  setState(() => _selectedLanguage = 'gu');
                  Navigator.pop(ctx);
                },
              ),
              ListTile(
                title: const Text('English'),
                trailing: _selectedLanguage == 'en' ? const Icon(Icons.check, color: AppColors.deepMaroon) : null,
                onTap: () {
                  setState(() => _selectedLanguage = 'en');
                  Navigator.pop(ctx);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _showCalendarSystemPicker() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(8))),
      builder: (ctx) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                title: const Text('હિન્દુ પંચાંગ (Hindu Vikram Samvat)'),
                subtitle: const Text('કારતક થી આસો મહિનો (દિવાળી નવું વર્ષ)'),
                trailing: _selectedCalendar == 'hindu' ? const Icon(Icons.check, color: AppColors.deepMaroon) : null,
                onTap: () {
                  setState(() => _selectedCalendar = 'hindu');
                  Navigator.pop(ctx);
                },
              ),
              ListTile(
                title: const Text('જૈન પંચાંગ (Jain Vira Nirvana Samvat)'),
                subtitle: const Text('જૈન તિથિઓ અને પર્યુષણ પર્વ વિશેષ'),
                trailing: _selectedCalendar == 'jain' ? const Icon(Icons.check, color: AppColors.deepMaroon) : null,
                onTap: () {
                  setState(() => _selectedCalendar = 'jain');
                  Navigator.pop(ctx);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _showCityPicker() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(8))),
      builder: (ctx) {
        return SafeArea(
          child: ListView(
            shrinkWrap: true,
            children: _cities.map((city) {
              final isSelected = _selectedCity == city;
              return ListTile(
                title: Text(city),
                trailing: isSelected ? const Icon(Icons.check, color: AppColors.deepMaroon) : null,
                onTap: () {
                  setState(() => _selectedCity = city);
                  Navigator.pop(ctx);
                },
              );
            }).toList(),
          ),
        );
      },
    );
  }

  void _showThemePicker() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                title: const Text('સિસ્ટમ ડિફોલ્ટ (System Default)'),
                trailing: _selectedTheme == 'system' ? const Icon(Icons.check, color: AppColors.sunriseOrange) : null,
                onTap: () {
                  setState(() => _selectedTheme = 'system');
                  appThemeModeNotifier.value = ThemeMode.system;
                  Navigator.pop(ctx);
                },
              ),
              ListTile(
                title: const Text('લાઇટ થીમ (Light)'),
                trailing: _selectedTheme == 'light' ? const Icon(Icons.check, color: AppColors.sunriseOrange) : null,
                onTap: () {
                  setState(() => _selectedTheme = 'light');
                  appThemeModeNotifier.value = ThemeMode.light;
                  Navigator.pop(ctx);
                },
              ),
              ListTile(
                title: const Text('ડાર્ક થીમ (Dark)'),
                trailing: _selectedTheme == 'dark' ? const Icon(Icons.check, color: AppColors.sunriseOrange) : null,
                onTap: () {
                  setState(() => _selectedTheme = 'dark');
                  appThemeModeNotifier.value = ThemeMode.dark;
                  Navigator.pop(ctx);
                },
              ),
            ],
          ),
        );
      },
    );
  }
}
