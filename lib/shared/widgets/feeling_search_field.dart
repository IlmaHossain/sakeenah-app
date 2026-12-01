/// The prominent "How are you feeling today?" search field.
///
/// Layer: shared/widgets. A forui `FTextField` restyled to the mockup: white
/// fill, 1.5px emerald border, 16px radius, search icon in front. It owns
/// no logic. It reports a trimmed, non-empty query through [onSubmit], so
/// blank submissions are ignored. Used on Home and on Search, where
/// [FeelingSearchField.clearable] adds forui's own clear (×) button and
/// [FeelingSearchField.multiline] lets it grow to 5 lines (it starts as one; Enter
/// adds a line, and the screen's "Ask AI" button
/// searches, reading [controller]). The multiline field draws its own
/// one-line placeholder, aligned with typed text, while it's empty.
library;

// OutlineInputBorder (the border type forui's text field uses) lives in Material.
import 'package:material_ui/material_ui.dart' show OutlineInputBorder;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';

import '../../core/theme/app_colors.dart';

class FeelingSearchField extends StatefulWidget {
  const FeelingSearchField({
    super.key,
    required this.onSubmit,
    this.initialText = '',
    this.clearable = false,
    this.multiline = false,
    this.controller,
    this.hint = 'How are you feeling today?',
  });

  final ValueChanged<String> onSubmit;
  final String initialText;

  /// Shows a clear button while there's text (the Search screen).
  final bool clearable;

  /// One line that grows to 5 as the user presses Enter (which inserts a
  /// newline instead of searching).
  final bool multiline;

  /// Lets the parent read the text (for a search button). When null the
  /// field makes and disposes its own.
  final TextEditingController? controller;

  final String hint;

  @override
  State<FeelingSearchField> createState() => _FeelingSearchFieldState();
}

class _FeelingSearchFieldState extends State<FeelingSearchField> {
  late final _controller =
      widget.controller ?? TextEditingController(text: widget.initialText);

  static const _border = OutlineInputBorder(
    borderSide: BorderSide(color: AppColors.primary, width: 1.5),
    borderRadius: BorderRadius.all(Radius.circular(AppRadii.input)),
  );

  @override
  void dispose() {
    if (widget.controller == null) _controller.dispose();
    super.dispose();
  }

  void _submit(String value) {
    final text = value.trim();
    if (text.isNotEmpty) widget.onSubmit(text);
  }

  @override
  Widget build(BuildContext context) => widget.multiline
      ? ListenableBuilder(
          listenable: _controller,
          builder: (context, _) {
            final empty = _controller.text.isEmpty;
            // forui's own hint wraps when the field is narrow, which makes
            // the whole box taller. The multiline field draws a one-line
            // placeholder itself instead, starting where typed text starts.
            return Stack(
              alignment: AlignmentDirectional.centerStart,
              children: [
                _field(hint: null),
                if (empty)
                  IgnorePointer(
                    child: Padding(
                      padding: const EdgeInsetsDirectional.only(
                        start: 44,
                        end: 16,
                      ),
                      child: Text(
                        widget.hint,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 16,
                          color: AppColors.textPlaceholder,
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        )
      : _field(hint: widget.hint);

  Widget _field({required String? hint}) => FTextField(
    control: FTextFieldControl.managed(controller: _controller),
    hint: hint,
    textInputAction: widget.multiline
        ? TextInputAction.newline
        : TextInputAction.search,
    keyboardType: widget.multiline ? TextInputType.multiline : null,
    minLines: 1,
    maxLines: widget.multiline ? 5 : 1,
    // The backend accepts up to 500 characters (no visible counter).
    inputFormatters: [LengthLimitingTextInputFormatter(500)],
    onSubmit: widget.multiline ? null : _submit,
    clearable: widget.clearable
        ? (value) => value.text.isNotEmpty
        : (_) => false,
    style: FTextFieldStyleDelta.delta(
      color: FVariantsValueDelta.delta([
        FVariantValueDeltaOperation.all(AppColors.surface),
      ]),
      border: FVariantsValueDelta.delta([
        FVariantValueDeltaOperation.all(_border),
      ]),
    ),
    prefixBuilder: (context, style, variants) => const Padding(
      padding: EdgeInsetsDirectional.only(start: 14, end: 4),
      child: Icon(
        FLucideIcons.search,
        size: 18,
        color: AppColors.textPlaceholder,
      ),
    ),
  );
}
