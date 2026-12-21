import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';
import '../services/locale_service.dart';
import '../services/native_bridge.dart';
import '../theme/qalbe_theme.dart';
import '../widgets/islamic_pattern.dart';

class AppLockScreen extends StatefulWidget {
  final String pinHash;
  final VoidCallback onUnlocked;

  const AppLockScreen({super.key, required this.pinHash, required this.onUnlocked});

  @override
  State<AppLockScreen> createState() => _AppLockScreenState();
}

class _AppLockScreenState extends State<AppLockScreen> {
  final _auth = LocalAuthentication();
  String _pin = '';
  String _error = '';

  void _onDigit(String digit) {
    if (_pin.length >= 4) return;
    HapticFeedback.selectionClick();
    setState(() {
      _error = '';
      _pin += digit;
    });
    if (_pin.length == 4) {
      Future.delayed(const Duration(milliseconds: 110), _checkPin);
    }
  }

  void _onBackspace() {
    if (_pin.isEmpty) return;
    HapticFeedback.selectionClick();
    setState(() {
      _error = '';
      _pin = _pin.substring(0, _pin.length - 1);
    });
  }

  Future<void> _checkPin() async {
    final pin = _pin.trim();
    if (pin.length < 4) return;
    final h = sha256.convert(utf8.encode('qalbe_salim_pin::$pin')).toString();
    if (h == widget.pinHash) {
      QalbeNativeBridge.playSound('complete');
      widget.onUnlocked();
    } else {
      QalbeNativeBridge.vibrate('tasbih_tick', withSound: false);
      if (!mounted) return;
      setState(() {
        _error = QalbeLocaleService.tr(
          'ভুল পিন — অনুগ্রহ করে আবার চেষ্টা করুন',
          'Incorrect PIN — please try again',
        );
        _pin = '';
      });
    }
  }

  Future<void> _biometric() async {
    QalbeNativeBridge.playSound('click');
    try {
      final ok = await _auth.authenticate(
        localizedReason: QalbeLocaleService.tr(
          'ক্বালবে সালীম আনলক করতে ফিঙ্গারপ্রিন্ট দিন',
          'Authenticate with biometrics to unlock Qalbe Salim',
        ),
        options: const AuthenticationOptions(biometricOnly: true),
      );
      if (!mounted) return;
      if (ok) {
        QalbeNativeBridge.playSound('complete');
        widget.onUnlocked();
      }
    } catch (_) {
      if (!mounted) return;
      setState(
        () => _error = QalbeLocaleService.tr(
          'বায়োমেট্রিক পাওয়া যায়নি — ৪ সংখ্যার পিন দিন',
          'Biometric unavailable — enter your 4-digit PIN',
        ),
      );
    }
  }

  Widget _buildKeyButton({
    required Widget child,
    required VoidCallback onTap,
    bool accent = false,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        splashColor: const Color(0xFF67E8F9).withValues(alpha: 0.25),
        child: Container(
          height: 62,
          decoration: BoxDecoration(
            color: accent
                ? const Color(0xFF06B6D4).withValues(alpha: 0.22)
                : Colors.white.withValues(alpha: 0.18),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: accent
                  ? const Color(0xFF67E8F9).withValues(alpha: 0.50)
                  : Colors.white.withValues(alpha: 0.36),
              width: 1.1,
            ),
          ),
          alignment: Alignment.center,
          child: child,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF0D47A1), Color(0xFF0284C7), Color(0xFF00A3E0)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Stack(
          children: [
            const Positioned.fill(
              child: AnimatedIslamicPatternOverlay(
                color: Color(0x3CFFFFFF),
                duration: Duration(seconds: 24),
              ),
            ),
            SafeArea(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 380),
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 20),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Stack(
                          alignment: Alignment.bottomRight,
                          children: [
                            Container(
                              width: 96,
                              height: 96,
                              padding: const EdgeInsets.all(3),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: const LinearGradient(
                                  colors: [Color(0xFF67E8F9), Color(0xFF10B981)],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(0xFF06B6D4).withValues(alpha: 0.40),
                                    blurRadius: 24,
                                    spreadRadius: 2,
                                  ),
                                ],
                              ),
                              child: ClipOval(
                                child: Image.asset(
                                  'assets/images/qalbe_salim_logo.png',
                                  fit: BoxFit.cover,
                                  filterQuality: FilterQuality.high,
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: const Color(0xFF059669),
                                shape: BoxShape.circle,
                                border: Border.all(color: Colors.white, width: 2),
                              ),
                              child: const Icon(
                                Icons.lock_rounded,
                                size: 15,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          QalbeLocaleService.tr('ক্বালবে সালীম সুরক্ষিত', 'Qalbe Salim Protected'),
                          textAlign: TextAlign.center,
                          style: qalbeBnStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          QalbeLocaleService.tr(
                            'আপনার ব্যক্তিগত ৪ সংখ্যার নিরাপত্তা পিন দিন',
                            'Enter your 4-digit security PIN to unlock',
                          ),
                          textAlign: TextAlign.center,
                          style: qalbeBnStyle(
                            color: const Color(0xFFBAE6FD),
                            fontSize: 12.8,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 22),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: List.generate(4, (i) {
                            final filled = i < _pin.length;
                            return AnimatedContainer(
                              duration: const Duration(milliseconds: 180),
                              margin: const EdgeInsets.symmetric(horizontal: 10),
                              width: filled ? 20 : 16,
                              height: filled ? 20 : 16,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: filled
                                    ? const Color(0xFF67E8F9)
                                    : Colors.white.withValues(alpha: 0.16),
                                border: Border.all(
                                  color: _error.isNotEmpty
                                      ? const Color(0xFFFCA5A5)
                                      : (filled
                                          ? Colors.white
                                          : Colors.white.withValues(alpha: 0.45)),
                                  width: 1.8,
                                ),
                                boxShadow: filled
                                    ? [
                                        BoxShadow(
                                          color: const Color(0xFF67E8F9).withValues(alpha: 0.55),
                                          blurRadius: 10,
                                        ),
                                      ]
                                    : null,
                              ),
                            );
                          }),
                        ),
                        const SizedBox(height: 14),
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 220),
                          child: _error.isNotEmpty
                              ? Container(
                                  key: ValueKey(_error),
                                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFDC2626).withValues(alpha: 0.25),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: const Color(0xFFFCA5A5).withValues(alpha: 0.55),
                                    ),
                                  ),
                                  child: Text(
                                    _error,
                                    textAlign: TextAlign.center,
                                    style: qalbeBnStyle(
                                      color: Colors.white,
                                      fontSize: 12.2,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                )
                              : const SizedBox(height: 30),
                        ),
                        const SizedBox(height: 14),
                        for (final row in const [
                          ['1', '2', '3'],
                          ['4', '5', '6'],
                          ['7', '8', '9'],
                        ]) ...[
                          Row(
                            children: [
                              for (int c = 0; c < 3; c++) ...[
                                if (c > 0) const SizedBox(width: 12),
                                Expanded(
                                  child: _buildKeyButton(
                                    onTap: () => _onDigit(row[c]),
                                    child: Text(
                                      QalbeLocaleService.formatDigits(row[c]),
                                      style: qalbeBnStyle(
                                        color: Colors.white,
                                        fontSize: 23,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: 12),
                        ],
                        Row(
                          children: [
                            Expanded(
                              child: _buildKeyButton(
                                accent: true,
                                onTap: _biometric,
                                child: const Icon(
                                  Icons.fingerprint_rounded,
                                  color: Color(0xFFA5F3FC),
                                  size: 28,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _buildKeyButton(
                                onTap: () => _onDigit('0'),
                                child: Text(
                                  QalbeLocaleService.formatDigits('0'),
                                  style: qalbeBnStyle(
                                    color: Colors.white,
                                    fontSize: 23,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _buildKeyButton(
                                onTap: _onBackspace,
                                child: const Icon(
                                  Icons.backspace_outlined,
                                  color: Colors.white,
                                  size: 23,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
