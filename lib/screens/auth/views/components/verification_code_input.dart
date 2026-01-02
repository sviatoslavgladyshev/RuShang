import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:shop/l10n/app_localizations.dart';
import 'package:shop/constants.dart';

class VerificationCodeInput extends StatefulWidget {
  final int length;
  final ValueChanged<String>? onCompleted;
  final VoidCallback? onResend;
  final bool autoFocus;

  const VerificationCodeInput({
    super.key,
    this.length = 6,
    this.onCompleted,
    this.onResend,
    this.autoFocus = true,
  });

  @override
  State<VerificationCodeInput> createState() => _VerificationCodeInputState();
}

class _VerificationCodeInputState extends State<VerificationCodeInput> {
  final List<TextEditingController> _controllers = [];
  final List<FocusNode> _focusNodes = [];
  final List<String> _codes = [];

  @override
  void initState() {
    super.initState();
    for (int i = 0; i < widget.length; i++) {
      _controllers.add(TextEditingController());
      _focusNodes.add(FocusNode());
      _codes.add('');
    }
    if (widget.autoFocus && _focusNodes.isNotEmpty) {
      Future.delayed(const Duration(milliseconds: 100), () {
        _focusNodes[0].requestFocus();
      });
    }
  }

  @override
  void dispose() {
    for (var controller in _controllers) {
      controller.dispose();
    }
    for (var node in _focusNodes) {
      node.dispose();
    }
    super.dispose();
  }

  void _onCodeChanged(int index, String value) {
    if (value.length > 1) {
      // Handle paste
      final pastedCode = value.substring(0, widget.length);
      for (int i = 0; i < pastedCode.length && i < widget.length; i++) {
        _codes[i] = pastedCode[i];
        _controllers[i].text = pastedCode[i];
        if (i < widget.length - 1) {
          _focusNodes[i + 1].requestFocus();
        }
      }
      _checkCompletion();
      return;
    }

    _codes[index] = value;
    _checkCompletion();

    if (value.isNotEmpty && index < widget.length - 1) {
      // Move to next field when a digit is entered
      _focusNodes[index + 1].requestFocus();
    } else if (value.isEmpty && index > 0) {
      // Move to previous field when field is cleared
      _focusNodes[index - 1].requestFocus();
    }
  }


  void _checkCompletion() {
    final code = _codes.join('');
    if (code.length == widget.length) {
      widget.onCompleted?.call(code);
    }
  }

  void clear() {
    for (int i = 0; i < widget.length; i++) {
      _controllers[i].clear();
      _codes[i] = '';
    }
    _focusNodes[0].requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: List.generate(
        widget.length,
        (index) => SizedBox(
          width: 50,
          height: 60,
          child: Focus(
            onKeyEvent: (node, event) {
              if (event is KeyDownEvent && 
                  event.logicalKey == LogicalKeyboardKey.backspace) {
                if (_controllers[index].text.isEmpty && index > 0) {
                  // If current field is empty, move to previous and clear it
                  _focusNodes[index - 1].requestFocus();
                  _controllers[index - 1].clear();
                  _codes[index - 1] = '';
                  _checkCompletion();
                  return KeyEventResult.handled;
                } else if (_controllers[index].text.isNotEmpty) {
                  // If current field has text, clear it first
                  // The onChanged will handle moving to previous if needed
                  _controllers[index].clear();
                  _codes[index] = '';
                  _checkCompletion();
                  // If field is now empty and not first, move to previous
                  if (index > 0) {
                    Future.microtask(() {
                      _focusNodes[index - 1].requestFocus();
                    });
                  }
                  return KeyEventResult.handled;
                }
              }
              return KeyEventResult.ignored;
            },
            child: TextField(
              controller: _controllers[index],
              focusNode: _focusNodes[index],
              textAlign: TextAlign.center,
              textAlignVertical: TextAlignVertical.center,
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(1),
              ],
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
              decoration: InputDecoration(
                contentPadding: const EdgeInsets.symmetric(vertical: 0),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(defaultBorderRadious),
                  borderSide: BorderSide(
                    color: Theme.of(context).dividerColor,
                  ),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(defaultBorderRadious),
                  borderSide: BorderSide(
                    color: Theme.of(context).dividerColor,
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(defaultBorderRadious),
                  borderSide: BorderSide(
                    color: Theme.of(context).colorScheme.primary,
                    width: 2,
                  ),
                ),
                filled: true,
                fillColor: Theme.of(context).colorScheme.surface,
              ),
              onChanged: (value) => _onCodeChanged(index, value),
            ),
          ),
        ),
      ),
    );
  }
}

