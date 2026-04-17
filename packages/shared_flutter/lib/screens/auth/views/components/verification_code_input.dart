import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:expandly/components/custom_ui.dart';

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
    final digitsOnly = pastedText.replaceAll(RegExp(r'[^0-9]'), '');

    if (digitsOnly.length >= widget.length) {
      final code = digitsOnly.substring(0, widget.length);

      for (int i = 0; i < widget.length; i++) {
        _codes[i] = code[i];
        _controllers[i].text = code[i];
      }

      _pasteController.clear();

      _focusNodes[widget.length - 1].requestFocus();

      _checkCompletion();
    } else if (digitsOnly.isNotEmpty) {
      for (int i = 0; i < digitsOnly.length && i < widget.length; i++) {
        _codes[i] = digitsOnly[i];
        _controllers[i].text = digitsOnly[i];
      }
      final nextIndex = digitsOnly.length < widget.length
          ? digitsOnly.length
          : widget.length - 1;
      _focusNodes[nextIndex].requestFocus();
      _checkCompletion();
    }
  }

  void _onCodeChanged(int index, String value) {
    if (value.length > 1) {
      _handlePaste(value);
      _controllers[index].clear();
      return;
    }

    _codes[index] = value;
    _checkCompletion();

    if (value.isNotEmpty && index < widget.length - 1) {
      _focusNodes[index + 1].requestFocus();
    } else if (value.isEmpty && index > 0) {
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
        Positioned(
          left: -1000,
          top: -1000,
          child: SizedBox(
            width: 1,
            height: 1,
            child: AppTextField(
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
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: List.generate(
            widget.length,
            (index) => SizedBox(
              width: 50,
              height: 60,
              child: Focus(
                onKeyEvent: (node, event) {
                  if (event is KeyDownEvent) {
                    final isMetaPressed =
                        HardwareKeyboard.instance.isMetaPressed;
                    final isControlPressed =
                        HardwareKeyboard.instance.isControlPressed;
                    if (event.logicalKey == LogicalKeyboardKey.keyV &&
                        (isMetaPressed || isControlPressed)) {
                      _pasteFocusNode.requestFocus();
                      Future.delayed(const Duration(milliseconds: 100),
                          () async {
                        final clipboardData =
                            await Clipboard.getData(Clipboard.kTextPlain);
                        if (clipboardData?.text != null) {
                          _handlePaste(clipboardData!.text!);
                        }
                      });
                      return KeyEventResult.handled;
                    }
                    if (event.logicalKey == LogicalKeyboardKey.backspace) {
                      if (_controllers[index].text.isEmpty && index > 0) {
                        _focusNodes[index - 1].requestFocus();
                        _controllers[index - 1].clear();
                        _codes[index - 1] = '';
                        _checkCompletion();
                        return KeyEventResult.handled;
                      } else if (_controllers[index].text.isNotEmpty) {
                        _controllers[index].clear();
                        _codes[index] = '';
                        _checkCompletion();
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
                    final clipboardData =
                        await Clipboard.getData(Clipboard.kTextPlain);
                    if (clipboardData?.text != null) {
                      _handlePaste(clipboardData!.text!);
                    }
                  },
                  child: AppTextField(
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
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                    contentPadding:
                        const EdgeInsets.symmetric(vertical: 0, horizontal: 4),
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
