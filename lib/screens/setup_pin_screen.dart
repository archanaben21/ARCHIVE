
import 'package:flutter/material.dart';
import '../auth/auth_service.dart';

class SetupPinScreen extends StatefulWidget {
  final VoidCallback onComplete;

  const SetupPinScreen({
    super.key,
    required this.onComplete,
  });

  @override
  State<SetupPinScreen> createState() => _SetupPinScreenState();
}

class _SetupPinScreenState extends State<SetupPinScreen> {
  final _pinController = TextEditingController();
  final _confirmController = TextEditingController();

  bool _isSaving = false;
  bool _obscurePin = true;
  String? _errorMessage;

  @override
  void dispose() {
    _pinController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _savePin() async {
    final pin = _pinController.text.trim();
    final confirmation = _confirmController.text.trim();

    if (!RegExp(r'^\d{6}$').hasMatch(pin)) {
      setState(() => _errorMessage = 'Enter a 6-digit PIN.');
      return;
    }

    if (pin != confirmation) {
      setState(() => _errorMessage = 'Your PINs do not match.');
      return;
    }

    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });

    try {
      await AuthService.instance.setPin(pin);

      if (!mounted) return;
      widget.onComplete();
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _errorMessage = 'Could not save PIN. Please try again.';
        _isSaving = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    const charcoal = Color(0xFF33332F);
    const muted = Color(0xFF858078);
    const accent = Color(0xFFAA9275);

    return Scaffold(
      backgroundColor: const Color(0xFFF7F4EE),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(28),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.lock_outline_rounded,
                  size: 48,
                  color: accent,
                ),
                const SizedBox(height: 28),
                const Text(
                  'Welcome to ARCHIVE',
                  style: TextStyle(
                    fontFamily: 'Georgia',
                    fontSize: 27,
                    color: charcoal,
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Create a private 6-digit PIN to protect your personal collection.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    height: 1.6,
                    color: muted,
                  ),
                ),
                const SizedBox(height: 35),
                TextField(
                  controller: _pinController,
                  obscureText: _obscurePin,
                  keyboardType: TextInputType.number,
                  maxLength: 6,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 22,
                    letterSpacing: 12,
                  ),
                  decoration: InputDecoration(
                    labelText: 'Create PIN',
                    counterText: '',
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide.none,
                    ),
                    suffixIcon: IconButton(
                      onPressed: () {
                        setState(() => _obscurePin = !_obscurePin);
                      },
                      icon: Icon(
                        _obscurePin
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _confirmController,
                  obscureText: _obscurePin,
                  keyboardType: TextInputType.number,
                  maxLength: 6,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 22,
                    letterSpacing: 12,
                  ),
                  decoration: InputDecoration(
                    labelText: 'Confirm PIN',
                    counterText: '',
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide.none,
                    ),
                  ),
                  onSubmitted: (_) => _savePin(),
                ),
                if (_errorMessage != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    _errorMessage!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.redAccent,
                      fontSize: 13,
                    ),
                  ),
                ],
                const SizedBox(height: 25),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: _isSaving ? null : _savePin,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: charcoal,
                      foregroundColor: Colors.white,
                    ),
                    child: _isSaving
                        ? const CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          )
                        : const Text('Create secure PIN'),
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Your PIN verifier is stored securely on this device.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 11,
                    color: muted,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
