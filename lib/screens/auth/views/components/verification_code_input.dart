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
  final TextEditingController _pasteController = TextEditingController();
  final FocusNode _pasteFocusNode = FocusNode();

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
    _pasteController.dispose();
    _pasteFocusNode.dispose();
    super.dispose();
  }

  void _handlePaste(String pastedText) {
    // Extract only digits from pasted text
    final digitsOnly = pastedText.replaceAll(RegExp(r'[^0-9]'), '');
    
    if (digitsOnly.length >= widget.length) {
      // Take first 6 digits
      final code = digitsOnly.substring(0, widget.length);
      
      // Fill all fields with the pasted code
      for (int i = 0; i < widget.length; i++) {
        _codes[i] = code[i];
        _controllers[i].text = code[i];
      }
      
      // Clear paste controller
      _pasteController.clear();
      
      // Focus on last field
      _focusNodes[widget.length - 1].requestFocus();
      
      // Check if complete
      _checkCompletion();
    } else if (digitsOnly.isNotEmpty) {
      // Partial paste - fill what we can
      for (int i = 0; i < digitsOnly.length && i < widget.length; i++) {
        _codes[i] = digitsOnly[i];
        _controllers[i].text = digitsOnly[i];
      }
      // Focus on next empty field or last field
      final nextIndex = digitsOnly.length < widget.length ? digitsOnly.length : widget.length - 1;
      _focusNodes[nextIndex].requestFocus();
      _checkCompletion();
    }
  }

  void _onCodeChanged(int index, String value) {
    if (value.length > 1) {
      // Handle paste in individual field
      _handlePaste(value);
      // Clear the field that received the paste
      _controllers[index].clear();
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
    return Stack(
      children: [
        // Hidden TextField for paste - positioned off-screen but can receive focus
        Positioned(
          left: -1000,
          top: -1000,
          child: SizedBox(
            width: 1,
            height: 1,
            child: TextField(
              controller: _pasteController,
              focusNode: _pasteFocusNode,
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(widget.length),
              ],
              onChanged: (value) {
                if (value.length >= widget.length) {
                  _handlePaste(value);
                }
              },
            ),
          ),
        ),
        // Main code input fields
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: List.generate(
            widget.length,
            (index) => SizedBox(
              width: 50,
              height: 60,
              child: Focus(
                onKeyEvent: (node, event) {
                  // Handle Ctrl+V or Cmd+V for paste
                  if (event is KeyDownEvent) {
                    final isMetaPressed = HardwareKeyboard.instance.isMetaPressed;
                    final isControlPressed = HardwareKeyboard.instance.isControlPressed;
                    if (event.logicalKey == LogicalKeyboardKey.keyV &&
                        (isMetaPressed || isControlPressed)) {
                      // Trigger paste by focusing the hidden field
                      _pasteFocusNode.requestFocus();
                      // Wait a bit then try to paste
                      Future.delayed(const Duration(milliseconds: 100), () async {
                        final clipboardData = await Clipboard.getData(Clipboard.kTextPlain);
                        if (clipboardData?.text != null) {
                          _handlePaste(clipboardData!.text!);
                        }
                      });
                      return KeyEventResult.handled;
                    }
                    if (event.logicalKey == LogicalKeyboardKey.backspace) {
                      if (_controllers[index].text.isEmpty && index > 0) {
                        // If current field is empty, move to previous and clear it
                        _focusNodes[index - 1].requestFocus();
                        _controllers[index - 1].clear();
                        _codes[index - 1] = '';
                        _checkCompletion();
                        return KeyEventResult.handled;
                      } else if (_controllers[index].text.isNotEmpty) {
                        // If current field has text, clear it first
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
                  }
                  return KeyEventResult.ignored;
                },
                child: GestureDetector(
                  onLongPress: () async {
                    // On long press, show paste option or handle paste
                    final clipboardData = await Clipboard.getData(Clipboard.kTextPlain);
                    if (clipboardData?.text != null) {
                      _handlePaste(clipboardData!.text!);
                    }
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
                      contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 4),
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
          ),
        ),
      ],
    );
  }
}

