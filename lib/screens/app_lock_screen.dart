import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:local_auth/local_auth.dart';
import '../services/native_bridge.dart';
import '../theme/qalbe_theme.dart';

class AppLockScreen extends StatefulWidget {
  final String pinHash;
  final VoidCallback onUnlocked;

  const AppLockScreen({super.key, required this.pinHash, required this.onUnlocked});

  @override
  State<AppLockScreen> createState() => _AppLockScreenState();
}

class _AppLockScreenState extends State<AppLockScreen> {
  final _pinCtrl = TextEditingController();
  final _auth = LocalAuthentication();
  String _error = '';

  Future<void> _checkPin() async {
    QalbeNativeBridge.playSound('click');
    final pin = _pinCtrl.text.trim();
    final h = sha256.convert(utf8.encode('qalbe_salim_pin::$pin')).toString();
    if (h == widget.pinHash) {
      widget.onUnlocked();
    } else {
      QalbeNativeBridge.vibrate('tasbih_tick', withSound: false);
      if (!mounted) return;
      setState(() => _error = 'ভুল পিন — আবার চেষ্টা করুন');
      _pinCtrl.clear();
    }
  }

  Future<void> _biometric() async {
    QalbeNativeBridge.playSound('click');
    try {
      final ok = await _auth.authenticate(
        localizedReason: 'ক্বালবে সালীম আনলক করতে ফিঙ্গারপ্রিন্ট দিন',
        options: const AuthenticationOptions(biometricOnly: true),
      );
      if (!mounted) return;
      if (ok) widget.onUnlocked();
    } catch (_) {
      if (!mounted) return;
      setState(() => _error = 'বায়োমেট্রিক পাওয়া যায়নি — পিন দিন');
    }
  }

  @override
  void dispose() {
    _pinCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: QalbePalette.heroGradient),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 92,
                    height: 92,
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(color: Color(0x33000000), blurRadius: 16, offset: Offset(0, 6)),
                      ],
                    ),
                    child: ClipOval(
                      child: Image.asset(
                        'assets/images/qalbe_salim_logo.png',
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    'ক্বালবে সালীম সুরক্ষিত',
                    style: qalbeBnStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 18),
                  TextField(
                    controller: _pinCtrl,
                    keyboardType: TextInputType.number,
                    obscureText: true,
                    maxLength: 4,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white, fontSize: 22, letterSpacing: 10),
                    decoration: InputDecoration(
                      hintText: '••••',
                      hintStyle: const TextStyle(color: Colors.white54),
                      filled: true,
                      fillColor: const Color(0x22FFFFFF),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    onSubmitted: (_) => _checkPin(),
                  ),
                  if (_error.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Text(
                        _error,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Color(0xFFBAE6FD)),
                      ),
                    ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: QalbePalette.sapphire,
                            minimumSize: const Size.fromHeight(48),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                          ),
                          onPressed: _checkPin,
                          child: const Text('আনলক করুন'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      IconButton.filled(
                        style: IconButton.styleFrom(
                          backgroundColor: const Color(0x33FFFFFF),
                          foregroundColor: Colors.white,
                          minimumSize: const Size(48, 48),
                        ),
                        onPressed: _biometric,
                        icon: const Icon(Icons.fingerprint_rounded),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
