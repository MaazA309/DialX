import 'package:flutter/material.dart';
import '../services/contact_repository.dart';
import '../theme/app_theme.dart';
import 'contact_form_sheet.dart';

const double kKeySize = 76;

class DialerScreen extends StatefulWidget {
  final ContactRepository repository;
  final Future<void> Function(String number) onCall;

  const DialerScreen({
    super.key,
    required this.repository,
    required this.onCall,
  });

  @override
  State<DialerScreen> createState() => _DialerScreenState();
}

class _DialerScreenState extends State<DialerScreen> {
  String _number = '';

  void _add(String value) => setState(() => _number += value);

  void _backspace() {
    if (_number.isEmpty) return;
    setState(() => _number = _number.substring(0, _number.length - 1));
  }

  void _clear() => setState(() => _number = '');

  Future<void> _call() async {
    if (_number.isEmpty) {
      _showMessage('Enter a number first');
      return;
    }
    await widget.onCall(_number);
  }

  void _save() {
    if (_number.isEmpty) return;
    showContactForm(context, widget.repository, initialNumber: _number);
  }

  void _showMessage(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  Widget _key(String digit, {String letters = '', String? longPressValue}) {
    return _DialKey(
      digit: digit,
      letters: letters,
      onTap: () => _add(digit),
      onLongPress: longPressValue == null ? null : () => _add(longPressValue),
    );
  }

  Widget _row(List<Widget> keys) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: keys,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.repository,
      builder: (context, _) {
        final isEmpty = _number.isEmpty;
        // Hash table lookup: is the typed number already a saved contact?
        final matched =
            isEmpty ? null : widget.repository.findByNumber(_number);

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: [
              Expanded(
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          isEmpty ? 'Enter number' : _number,
                          style: TextStyle(
                            fontSize: 40,
                            fontWeight: FontWeight.w300,
                            letterSpacing: 1.5,
                            color: isEmpty
                                ? AppColors.textSecondary
                                : AppColors.textPrimary,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        height: 22,
                        child: matched == null
                            ? null
                            : Text(
                                matched.name,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.accent,
                                ),
                              ),
                      ),
                    ],
                  ),
                ),
              ),
              _row([
                _key('1'),
                _key('2', letters: 'ABC'),
                _key('3', letters: 'DEF'),
              ]),
              _row([
                _key('4', letters: 'GHI'),
                _key('5', letters: 'JKL'),
                _key('6', letters: 'MNO'),
              ]),
              _row([
                _key('7', letters: 'PQRS'),
                _key('8', letters: 'TUV'),
                _key('9', letters: 'WXYZ'),
              ]),
              _row([
                _key('*'),
                _key('0', letters: '+', longPressValue: '+'),
                _key('#'),
              ]),
              Padding(
                padding: const EdgeInsets.only(top: 8, bottom: 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    SizedBox(
                      width: kKeySize,
                      height: kKeySize,
                      child: (isEmpty || matched != null)
                          ? null
                          : InkResponse(
                              onTap: _save,
                              radius: 36,
                              child: const Center(
                                child: Icon(
                                  Icons.person_add_alt_1_outlined,
                                  color: AppColors.accent,
                                  size: 28,
                                ),
                              ),
                            ),
                    ),
                    Material(
                      color: AppColors.call,
                      shape: const CircleBorder(),
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: _call,
                        child: const SizedBox(
                          width: kKeySize,
                          height: kKeySize,
                          child: Center(
                            child: Icon(
                              Icons.call,
                              color: Colors.white,
                              size: 32,
                            ),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(
                      width: kKeySize,
                      height: kKeySize,
                      child: isEmpty
                          ? null
                          : InkResponse(
                              onTap: _backspace,
                              onLongPress: _clear,
                              radius: 36,
                              child: Center(
                                child: Icon(
                                  Icons.backspace_outlined,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _DialKey extends StatelessWidget {
  final String digit;
  final String letters;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  const _DialKey({
    required this.digit,
    required this.onTap,
    this.letters = '',
    this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      shape: const CircleBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        child: SizedBox(
          width: kKeySize,
          height: kKeySize,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                digit,
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w500,
                ),
              ),
              if (letters.isNotEmpty)
                Text(
                  letters,
                  style: TextStyle(
                    fontSize: 10,
                    letterSpacing: 1.5,
                    color: AppColors.textSecondary,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}