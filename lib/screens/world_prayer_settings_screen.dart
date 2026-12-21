import 'package:flutter/material.dart';
import '../services/locale_service.dart';
import '../services/global_prayer_service.dart';
import '../services/native_bridge.dart';
import '../theme/qalbe_theme.dart';
import '../widgets/islamic_pattern.dart';
import '../widgets/qalbe_components.dart';

class WorldPrayerSettingsScreen extends StatefulWidget {
  const WorldPrayerSettingsScreen({super.key});

  @override
  State<WorldPrayerSettingsScreen> createState() => _WorldPrayerSettingsScreenState();
}

class _WorldPrayerSettingsScreenState extends State<WorldPrayerSettingsScreen> {
  String _query = '';
  String _selectedRegion = 'সব';

  static const List<String> _regions = [
    'সব',
    'বাংলাদেশ',
    'মধ্যপ্রাচ্য',
    'এশিয়া',
    'ইউরোপ',
    'আমেরিকা',
    'অস্ট্রেলিয়া ও আফ্রিকা',
  ];

  List<WorldPrayerCity> get _filteredCities {
    final q = _query.trim().toLowerCase();
    return kWorldPrayerCities.where((c) {
      final regOk = _selectedRegion == 'সব' || c.regionBn == _selectedRegion;
      if (!regOk) return false;
      if (q.isEmpty) return true;
      return c.cityBn.toLowerCase().contains(q) ||
          c.cityEn.toLowerCase().contains(q) ||
          c.countryBn.toLowerCase().contains(q) ||
          c.ianaZone.toLowerCase().contains(q);
    }).toList();
  }

  String _formatClockBn(DateTime dt) {
    final h12 = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final mm = dt.minute.toString().padLeft(2, '0');
    final suffix = dt.hour >= 12 ? 'PM' : 'AM';
    return '${QalbeLocaleService.formatDigits(h12)}:${QalbeLocaleService.formatDigits(mm)} $suffix';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return ValueListenableBuilder<int>(
      valueListenable: GlobalPrayerService.notifier,
      builder: (_, __, ___) {
        final city = GlobalPrayerService.currentCity;
        final localNow = GlobalPrayerService.cityNow();
        final sched = computeFullDaySchedule(localNow);
        final hijri = computeHijriDateBn(localNow);
        final cities = _filteredCities;

        return Scaffold(
          appBar: AppBar(
            title: Text(
              QalbeLocaleService.t('world_prayer_title'),
              style: qalbeBnStyle(fontWeight: FontWeight.w900, fontSize: 16),
            ),
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 28),
            children: [
              // Active City & Live Timezone Hero Card
              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: const BoxDecoration(gradient: QalbePalette.heroGradient),
                  child: Stack(
                    children: [
                      const Positioned.fill(
                        child: CustomPaint(
                          painter: IslamicGeometricPainter(color: Color(0x16FFFFFF)),
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.16),
                                  borderRadius: BorderRadius.circular(13),
                                ),
                                child: const Icon(Icons.public_rounded, color: Color(0xFFA5F3FC), size: 24),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      city.displayLabelBn,
                                      style: qalbeBnStyle(
                                        color: Colors.white,
                                        fontSize: 17,
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                    Text(
                                      '${city.ianaZone} · ${city.utcLabel}${GlobalPrayerService.dstEnabled ? " (+DST)" : ""}',
                                      style: qalbeBnStyle(
                                        color: const Color(0xFFCCFBF1),
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.18),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  _formatClockBn(localNow),
                                  style: qalbeBnStyle(
                                    color: Colors.white,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'হিজরি তারিখ: $hijri',
                            style: qalbeBnStyle(color: const Color(0xFFA5F3FC), fontSize: 12.5, fontWeight: FontWeight.w800),
                          ),
                          const SizedBox(height: 6),
                          Wrap(
                            spacing: 8,
                            runSpacing: 6,
                            children: [
                              _miniTimeBadge('ফজর', sched.fajr.formatted12hAmPm),
                              _miniTimeBadge('যোহর', sched.dhuhr.formatted12hAmPm),
                              _miniTimeBadge('আসর', sched.asr.formatted12hAmPm),
                              _miniTimeBadge('মাগরিব', sched.maghrib.formatted12hAmPm),
                              _miniTimeBadge('এশা', sched.isha.formatted12hAmPm),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Calculation Method & Madhhab Card
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: isDark ? QalbePalette.darkCard : Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: isDark ? QalbePalette.darkBorder : const Color(0xFFD8E4EF)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'নামাজের সময় গণনা পদ্ধতি ও মাযহাব',
                      style: qalbeBnStyle(fontSize: 14.5, fontWeight: FontWeight.w900),
                    ),
                    const SizedBox(height: 10),
                    DropdownButtonFormField<PrayerCalcMethod>(
                      value: GlobalPrayerService.method,
                      isExpanded: true,
                      decoration: InputDecoration(
                        labelText: 'হিসাব পদ্ধতি (Calculation Method)',
                        labelStyle: qalbeBnStyle(fontSize: 12.5),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      items: PrayerCalcMethod.values.map((m) {
                        final spec = kPrayerMethodSpecs[m]!;
                        return DropdownMenuItem(
                          value: m,
                          child: Text(
                            spec.nameBn,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: qalbeBnStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
                          ),
                        );
                      }).toList(),
                      onChanged: (v) {
                        if (v != null) {
                          QalbeNativeBridge.playSound('toggle');
                          GlobalPrayerService.setMethod(v);
                        }
                      },
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'আসরের ওয়াক্ত (মাযহাব)',
                      style: qalbeBnStyle(fontSize: 12.5, fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 6),
                    QalbeSegmentedBar(
                      labels: const ['হানাফী (২x ছায়া)', 'শাফেয়ী / জমহুর (১x)'],
                      selectedIndex: GlobalPrayerService.hanafiAsr ? 0 : 1,
                      activeColor: QalbePalette.emerald,
                      onChanged: (i) => GlobalPrayerService.setHanafiAsr(i == 0),
                    ),
                    const SizedBox(height: 12),

                    // Hijri Moon-Sighting Adjustment
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'হিজরি চাঁদ দেখা সমন্বয় (Moon Sighting)',
                                style: qalbeBnStyle(fontSize: 12.5, fontWeight: FontWeight.w800),
                              ),
                              Text(
                                'বাংলাদেশ ও সৌদি আরবের চাঁদ দেখার পার্থক্য ঠিক করুন',
                                style: qalbeBnStyle(
                                  fontSize: 11,
                                  color: isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    QalbeSegmentedBar(
                      labels: const ['-২', '-১', 'স্বাভাবিক', '+১', '+২'],
                      selectedIndex: (GlobalPrayerService.hijriDayOffset + 2).clamp(0, 4),
                      activeColor: QalbePalette.violet,
                      onChanged: (i) => GlobalPrayerService.setHijriOffset(i - 2),
                    ),
                    const SizedBox(height: 8),

                    if (city.supportsDst)
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        dense: true,
                        title: Text(
                          QalbeLocaleService.tr('ডে-লাইট সেভিং টাইম (DST +১ ঘণ্টা)', 'Daylight Saving Time (DST +1h)'),
                          style: qalbeBnStyle(fontSize: 12.5, fontWeight: FontWeight.w800),
                        ),
                        subtitle: Text(
                          QalbeLocaleService.tr('ইউরোপ, যুক্তরাষ্ট্র, কানাডা বা অস্ট্রেলিয়ার গ্রীষ্মকালীন সময়ের জন্য চালু করুন', 'Enable only during seasonal summer time in Europe, US, Canada or Australia'),
                          style: qalbeBnStyle(fontSize: 11),
                        ),
                        value: GlobalPrayerService.dstEnabled,
                        onChanged: (v) {
                          QalbeNativeBridge.playSound('toggle');
                          GlobalPrayerService.setDst(v);
                        },
                      )
                    else
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                        decoration: BoxDecoration(
                          color: QalbePalette.emerald.withValues(alpha: isDark ? 0.16 : 0.08),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.verified_rounded, color: QalbePalette.emerald, size: 17),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                QalbeLocaleService.tr(
                                  '${city.cityBn} (${city.utcShortLabel}) — স্থায়ী মান সময় চালু আছে (DST প্রযোজ্য নয়)',
                                  '${city.cityEn} (${city.utcShortLabel}) — Standard Time Locked (No DST)',
                                ),
                                style: qalbeBnStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                  color: QalbePalette.emerald,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    if (GlobalPrayerService.prayerOffsets.values.any((v) => v != 0)) ...[
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: QalbePalette.royalBlue,
                            side: BorderSide(color: QalbePalette.royalBlue.withValues(alpha: 0.4)),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          onPressed: () async {
                            QalbeNativeBridge.playSound('click');
                            await GlobalPrayerService.resetPrayerOffsets();
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    QalbeLocaleService.tr('সব ওয়াক্তের ম্যানুয়াল পরিবর্তন রিসেট হয়েছে।', 'All manual prayer time adjustments reset.'),
                                    style: qalbeBnStyle(),
                                  ),
                                ),
                              );
                            }
                          },
                          icon: const Icon(Icons.restart_alt_rounded, size: 18),
                          label: Text(
                            QalbeLocaleService.tr('সব ওয়াক্তের সময় ডিফল্টে রিসেট করুন', 'Reset All Prayer Time Offsets'),
                            style: qalbeBnStyle(fontSize: 12.2, fontWeight: FontWeight.w800),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Global City Search
              Text(
                'বাংলাদেশের ৬৪ জেলা ও বিশ্ব শহর (${QalbeLocaleService.formatDigits(kWorldPrayerCities.length)}টি)',
                style: qalbeBnStyle(fontSize: 14.5, fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 8),
              TextField(
                onChanged: (v) => setState(() => _query = v),
                decoration: InputDecoration(
                  hintText: QalbeLocaleService.tr('শহর বা দেশের নাম লিখুন (যেমন: ঢাকা, Makkah, London)...', 'Search city or country (e.g., Dhaka, Makkah, London)...'),
                  hintStyle: qalbeBnStyle(fontSize: 12.5),
                  prefixIcon: const Icon(Icons.search_rounded, size: 20),
                  filled: true,
                  fillColor: isDark ? QalbePalette.darkCard : Colors.white,
                  contentPadding: const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                ),
              ),
              const SizedBox(height: 10),

              // Region Filter Chips
              SizedBox(
                height: 36,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _regions.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (_, idx) {
                    final r = _regions[idx];
                    final active = _selectedRegion == r;
                    return GestureDetector(
                      onTap: () {
                        QalbeNativeBridge.playSound('toggle');
                        setState(() => _selectedRegion = r);
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                        decoration: BoxDecoration(
                          color: active
                              ? QalbePalette.royalBlue
                              : (isDark ? QalbePalette.darkCard : Colors.white),
                          borderRadius: BorderRadius.circular(11),
                          border: Border.all(
                            color: active
                                ? QalbePalette.royalBlue
                                : (isDark ? QalbePalette.darkBorder : const Color(0xFFD5E1EC)),
                          ),
                        ),
                        child: Text(
                          r,
                          style: qalbeBnStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: active ? Colors.white : null,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 10),

              // City List
              ...cities.map((c) {
                final selected = c.id == city.id;
                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  decoration: BoxDecoration(
                    color: selected
                        ? QalbePalette.royalBlue.withValues(alpha: isDark ? 0.22 : 0.09)
                        : (isDark ? QalbePalette.darkCard : Colors.white),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: selected
                          ? QalbePalette.royalBlue
                          : (isDark ? QalbePalette.darkBorder : const Color(0xFFD8E4EF)),
                      width: selected ? 1.5 : 1.0,
                    ),
                  ),
                  child: ListTile(
                    dense: true,
                    onTap: () async {
                      QalbeNativeBridge.playSound('click');
                      await GlobalPrayerService.selectCity(c);
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              '${c.displayLabelBn} (${c.utcLabel}) সক্রিয় করা হয়েছে',
                              style: qalbeBnStyle(),
                            ),
                            duration: const Duration(seconds: 2),
                          ),
                        );
                      }
                    },
                    leading: CircleAvatar(
                      radius: 18,
                      backgroundColor: (selected ? QalbePalette.royalBlue : QalbePalette.cyan)
                          .withValues(alpha: isDark ? 0.25 : 0.14),
                      child: Icon(
                        selected ? Icons.check_circle_rounded : Icons.location_city_rounded,
                        size: 19,
                        color: selected ? QalbePalette.royalBlue : QalbePalette.cyan,
                      ),
                    ),
                    title: Text(
                      '${c.cityBn} · ${c.countryBn}',
                      style: qalbeBnStyle(fontSize: 13.5, fontWeight: FontWeight.w800),
                    ),
                    subtitle: Text(
                      '${c.cityEn} · ${c.ianaZone} (${c.utcLabel})',
                      style: qalbeBnStyle(
                        fontSize: 11,
                        color: isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted,
                      ),
                    ),
                    trailing: Text(
                      kPrayerMethodSpecs[c.recommendedMethod]!.shortBn,
                      style: qalbeBnStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        color: QalbePalette.emerald,
                      ),
                    ),
                  ),
                );
              }),
            ],
          ),
        );
      },
    );
  }

  Widget _miniTimeBadge(String label, String time) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        '$label $time',
        style: qalbeBnStyle(color: Colors.white, fontSize: 10.8, fontWeight: FontWeight.w700),
      ),
    );
  }
}
