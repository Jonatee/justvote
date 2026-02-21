import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class JoinPrivateVoteScreen extends StatefulWidget {
  const JoinPrivateVoteScreen({super.key});

  @override
  State<JoinPrivateVoteScreen> createState() => _JoinPrivateVoteScreenState();
}

class _JoinPrivateVoteScreenState extends State<JoinPrivateVoteScreen> {
  final List<TextEditingController> _controllers = List.generate(
    6,
    (index) => TextEditingController(),
  );
  final List<FocusNode> _focusNodes = List.generate(6, (index) => FocusNode());
  String? errorMessage;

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

  void _onChanged(String value, int index) {
    if (value.isNotEmpty && index < 5) {
      _focusNodes[index + 1].requestFocus();
    }

    // Clear error when user starts typing
    if (errorMessage != null) {
      setState(() {
        errorMessage = null;
      });
    }
  }

  void _onBackspace(int index) {
    if (index > 0) {
      _controllers[index].clear();
      _focusNodes[index - 1].requestFocus();
    }
  }

  String _getCode() {
    return _controllers.map((c) => c.text).join();
  }

  bool _isCodeComplete() {
    return _getCode().length == 6;
  }

  void _submitCode() {
    final code = _getCode();

    if (code.length != 6) {
      setState(() {
        errorMessage = "Please enter all 6 digits";
      });
      return;
    }

    // TODO: Implement API call to verify code
    print("Submitted code: $code");

    // Example error handling:
    // setState(() {
    //   errorMessage = "Invalid code, please try again.";
    // });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      backgroundColor: colors.surface,
      appBar: AppBar(
        backgroundColor: colors.surface,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new, color: colors.onSurface),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          'Join a Private Vote',
          style: theme.textTheme.titleLarge!.copyWith(
            fontWeight: FontWeight.bold,
            color: colors.onSurface,
          ),
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  const SizedBox(height: 20),

                  // Headline
                  Text(
                    'Enter the vote code',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.headlineSmall!.copyWith(
                      fontWeight: FontWeight.bold,
                      color: colors.onSurface,
                    ),
                  ),

                  const SizedBox(height: 12),

                  // Body Text
                  Text(
                    'Private votes require a unique code provided by the vote creator.',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyLarge!.copyWith(
                      color: colors.onSurface.withOpacity(0.7),
                    ),
                  ),

                  const SizedBox(height: 32),

                  // Code Input Fields
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(6, (index) {
                      return Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: index == 5 ? 0 : 6,
                        ),
                        child: _CodeInputField(
                          controller: _controllers[index],
                          focusNode: _focusNodes[index],
                          onChanged: (value) => _onChanged(value, index),
                          onBackspace: () => _onBackspace(index),
                        ),
                      );
                    }),
                  ),

                  const SizedBox(height: 24),

                  // Error Message Area
                  SizedBox(
                    height: 24,
                    child: errorMessage != null
                        ? Text(
                            errorMessage!,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: colors.error,
                            ),
                            textAlign: TextAlign.center,
                          )
                        : const SizedBox.shrink(),
                  ),
                ],
              ),
            ),
          ),

          // Bottom Section
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Join Vote Button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _isCodeComplete() ? _submitCode : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: colors.primary,
                      foregroundColor: colors.onPrimary,
                      disabledBackgroundColor: colors.surfaceContainerHighest,
                      disabledForegroundColor: colors.onSurfaceVariant
                          .withOpacity(0.5),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 2,
                    ),
                    child: Text(
                      'Join Vote',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: _isCodeComplete()
                            ? colors.onPrimary
                            : colors.onSurfaceVariant.withOpacity(0.5),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                // Don't have a code link
                GestureDetector(
                  onTap: () {
                    // TODO: Navigate to help or info screen
                    print("Don't have a code tapped");
                  },
                  child: Text(
                    "Don't have a code?",
                    style: theme.textTheme.bodyMedium!.copyWith(
                      color: colors.onSurface.withOpacity(0.6),
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CodeInputField extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final Function(String) onChanged;
  final VoidCallback onBackspace;

  const _CodeInputField({
    required this.controller,
    required this.focusNode,
    required this.onChanged,
    required this.onBackspace,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return SizedBox(
      width: 48,
      height: 64,
      child: TextField(
        controller: controller,
        focusNode: focusNode,
        textAlign: TextAlign.center,
        keyboardType: TextInputType.number,
        maxLength: 1,
        style: TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.bold,
          color: colors.onSurface,
        ),
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        decoration: InputDecoration(
          counterText: '',
          contentPadding: EdgeInsets.zero,
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide(color: colors.outline, width: 1),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide(color: colors.primary, width: 2),
          ),
          filled: true,
          fillColor: colors.surface,
        ),
        onChanged: (value) {
          if (value.isEmpty) {
            return;
          }
          onChanged(value);
        },
        onTap: () {
          // Select all text when tapping the field
          controller.selection = TextSelection(
            baseOffset: 0,
            extentOffset: controller.text.length,
          );
        },
        onEditingComplete: () {
          // Move to next field on keyboard done/next
          if (controller.text.isNotEmpty) {
            focusNode.nextFocus();
          }
        },
        // Handle backspace
        onSubmitted: (_) {
          if (controller.text.isEmpty) {
            onBackspace();
          }
        },
      ),
    );
  }
}
