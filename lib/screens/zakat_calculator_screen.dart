import 'package:flutter/material.dart';
import '../services/locale_service.dart';
import '../services/native_bridge.dart';
import '../theme/qalbe_theme.dart';
import '../widgets/islamic_pattern.dart';

class ZakatCalculatorScreen extends StatefulWidget {
  const ZakatCalculatorScreen({super.key});

  @override
  State<ZakatCalculatorScreen> createState() => _ZakatCalculatorScreenState();
}

class _ZakatCalculatorScreenState extends State<ZakatCalculatorScreen> {
  final _cashCtrl = TextEditingController();
  final _goldCtrl = TextEditingController();
  final _silverCtrl = TextEditingController();
  final _businessCtrl = TextEditingController();
  final _receivableCtrl = TextEditingController();
  final _debtCtrl = TextEditingController();
  final _nisabCtrl = TextEditingController(text: '105000'); // ~52.5 bhori silver default BDT

  double _val(TextEditingController c) {
    final clean = c.text.replaceAll(',', '').trim();
    return double.tryParse(clean) ?? 0.0;
  }

  double get _totalAssets =>
      _val(_cashCtrl) +
      _val(_goldCtrl) +
      _val(_silverCtrl) +
      _val(_businessCtrl) +
      _val(_receivableCtrl);

  double get _totalDebt => _val(_debtCtrl);
  double get _netWealth => (_totalAssets - _totalDebt).clamp(0.0, double.infinity);
  double get _nisab => _val(_nisabCtrl) <= 0 ? 105000.0 : _val(_nisabCtrl);
  bool get _isZakatDue => _netWealth >= _nisab;
  double get _payableZakat => _isZakatDue ? _netWealth * 0.025 : 0.0;

  String _fmtTaka(double amount) {
    final rounded = amount.round();
    final s = rounded.toString();
    final buf = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      final posFromEnd = s.length - i;
      buf.write(s[i]);
      if (posFromEnd > 1 && posFromEnd % 3 == 1) {
        buf.write(',');
      }
    }
    return '৳ ${QalbeLocaleService.formatDigits(buf.toString())}';
  }

  void _resetAll() {
    QalbeNativeBridge.playSound('click');
    _cashCtrl.clear();
    _goldCtrl.clear();
    _silverCtrl.clear();
    _businessCtrl.clear();
    _receivableCtrl.clear();
    _debtCtrl.clear();
    setState(() {});
  }

  @override
  void dispose() {
    _cashCtrl.dispose();
    _goldCtrl.dispose();
    _silverCtrl.dispose();
    _businessCtrl.dispose();
    _receivableCtrl.dispose();
    _debtCtrl.dispose();
    _nisabCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          QalbeLocaleService.t('zakat_title'),
          style: qalbeBnStyle(fontWeight: FontWeight.w900, fontSize: 17),
        ),
        actions: [
          TextButton.icon(
            onPressed: _resetAll,
            icon: const Icon(Icons.refresh_rounded, size: 18),
            label: Text(QalbeLocaleService.t('reset'), style: qalbeBnStyle(fontWeight: FontWeight.w800, fontSize: 12.5)),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 30),
        children: [
          // Live Zakat Result Hero Card
          ClipRRect(
            borderRadius: BorderRadius.circular(22),
            child: Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: _isZakatDue ? QalbePalette.emeraldGradient : QalbePalette.heroGradient,
              ),
              child: Stack(
                children: [
                  const Positioned.fill(
                    child: CustomPaint(
                      painter: IslamicGeometricPainter(color: Color(0x18FFFFFF)),
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.20),
                              borderRadius: BorderRadius.circular(99),
                            ),
                            child: Text(
                              _isZakatDue ? 'যাকাত ফরজ হয়েছে (২.৫%)' : 'এখনো নিসাবের নিচে',
                              style: qalbeBnStyle(
                                color: _isZakatDue ? const Color(0xFFA5F3FC) : Colors.white,
                                fontSize: 11.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          const Spacer(),
                          const Icon(Icons.calculate_rounded, color: Colors.white, size: 22),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'আপনার প্রদেয় যাকাত',
                        style: qalbeBnStyle(
                          color: const Color(0xFFCCFBF1),
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _fmtTaka(_payableZakat),
                        style: qalbeBnStyle(
                          color: Colors.white,
                          fontSize: 30,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(QalbeLocaleService.tr('নিট যাকাতযোগ্য সম্পদ', 'Net Zakatable Wealth'), style: qalbeBnStyle(color: const Color(0xFFCCFBF1), fontSize: 11)),
                                  Text(_fmtTaka(_netWealth), style: qalbeBnStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 13.5)),
                                ],
                              ),
                            ),
                            Container(width: 1, height: 28, color: Colors.white.withValues(alpha: 0.25)),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(QalbeLocaleService.tr('নিসাব সীমা (রুপা ৫২.৫ ভরি)', 'Nisab Threshold (Silver 612.36g)'), style: qalbeBnStyle(color: const Color(0xFFCCFBF1), fontSize: 11)),
                                  Text(_fmtTaka(_nisab), style: qalbeBnStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 13.5)),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Input Form Card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: qalbeCardDecoration(isDark),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'সম্পদের হিসাব দিন (টাকায়)',
                  style: qalbeBnStyle(fontSize: 15, fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 12),
                _field(isDark, _cashCtrl, 'নগদ টাকা ও ব্যাংক ব্যালেন্স', Icons.account_balance_wallet_rounded, QalbePalette.royalBlue),
                _field(isDark, _goldCtrl, 'স্বর্ণের বর্তমান বাজারমূল্য', Icons.workspace_premium_rounded, QalbePalette.gold),
                _field(isDark, _silverCtrl, 'রুপার বর্তমান বাজারমূল্য', Icons.diamond_outlined, QalbePalette.cyan),
                _field(isDark, _businessCtrl, 'ব্যবসায়িক পণ্য, শেয়ার ও বিনিয়োগ', Icons.storefront_rounded, QalbePalette.emerald),
                _field(isDark, _receivableCtrl, 'নিশ্চিত পাওনা টাকা', Icons.call_received_rounded, QalbePalette.violet),
                const Divider(height: 24),
                _field(isDark, _debtCtrl, 'বিয়োগযোগ্য ঋণ ও বকেয়া দায় (মাইনাস হবে)', Icons.remove_circle_outline_rounded, const Color(0xFFE11D48)),
                _field(isDark, _nisabCtrl, 'বর্তমান নিসাব সীমা (৫২.৫ ভরি রুপার মূল্য)', Icons.scale_rounded, QalbePalette.sapphire),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // 8 Masarif of Zakat (Surah At-Tawbah 9:60)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: qalbeCardDecoration(isDark),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'যাকাত প্রদানের ৮টি খাত (সূরা আত-তাওবা ৯:৬০)',
                  style: qalbeBnStyle(fontSize: 14.5, fontWeight: FontWeight.w900, color: QalbePalette.emerald),
                ),
                const SizedBox(height: 8),
                Text(
                  '১. ফকির (অভাবগ্রস্ত দরিদ্র)\n'
                  '২. মিসকিন (নিঃস্ব ও অসহায়)\n'
                  '৩. যাকাত সংগ্রহ ও বিতরণে নিয়োজিত কর্মী\n'
                  '৪. নওমুসলিম বা ইসলামের প্রতি আকৃষ্ট ব্যক্তি\n'
                  '৫. দাসমুক্তি বা বন্দিমুক্তির জন্য\n'
                  '৬. ঋণগ্রস্ত ব্যক্তি (যারা ঋণ পরিশোধে অক্ষম)\n'
                  '৭. আল্লাহর পথে (দ্বীনের খেদমত ও কল্যাণে)\n'
                  '৮. অসহায় মুসাফির (পথে নিঃস্ব হয়ে পড়া পথিক)',
                  style: qalbeBnStyle(fontSize: 13, height: 1.65),
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: QalbePalette.gold.withValues(alpha: isDark ? 0.16 : 0.09),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    'নোট: নিসাব পরিমাণ সম্পদ পূর্ণ এক চন্দ্রবছর (হিজরি বছর) মালিকানায় থাকলেই মোট নিট সম্পদের ২.৫% (৪০ ভাগের ১ ভাগ) যাকাত ফরজ হয়।',
                    style: qalbeBnStyle(fontSize: 12.2, height: 1.5, fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _field(
    bool isDark,
    TextEditingController ctrl,
    String label,
    IconData icon,
    Color color,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TextField(
        controller: ctrl,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        onChanged: (_) => setState(() {}),
        style: qalbeBnStyle(fontSize: 14, fontWeight: FontWeight.w700),
        decoration: InputDecoration(
          isDense: true,
          labelText: label,
          labelStyle: qalbeBnStyle(fontSize: 12.5),
          prefixIcon: Icon(icon, color: color, size: 20),
          prefixText: '৳ ',
          filled: true,
          fillColor: isDark ? const Color(0xFF0A1926) : const Color(0xFFF8FBFE),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: isDark ? QalbePalette.darkBorder : QalbePalette.lightBorder),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: isDark ? QalbePalette.darkBorder : QalbePalette.lightBorder),
          ),
        ),
      ),
    );
  }
}
