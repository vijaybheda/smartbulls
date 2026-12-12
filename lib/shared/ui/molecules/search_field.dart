import 'package:flutter/material.dart';
import 'package:smartbulls/app/theme/app_colors.dart';
import 'package:smartbulls/app/theme/app_spacing.dart';
import 'package:smartbulls/shared/ui/atoms/app_icon.dart';
import 'package:smartbulls/core/extensions/theme_context.dart';

/// Pill search field; owns and disposes its controller and focus node.
class SearchField extends StatefulWidget {
  const SearchField({
    required this.hint,
    required this.onChanged,
    this.autofocus = false,
    super.key,
  });

  final String hint;
  final ValueChanged<String> onChanged;
  final bool autofocus;

  @override
  State<SearchField> createState() => _SearchFieldState();
}

class _SearchFieldState extends State<SearchField> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focus = FocusNode();

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _clear() {
    _controller.clear();
    widget.onChanged('');
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final pill = OutlineInputBorder(
      borderRadius: AppRadius.pillRadius,
      borderSide: BorderSide(color: colors.border),
    );
    return TextField(
      controller: _controller,
      focusNode: _focus,
      autofocus: widget.autofocus,
      onChanged: widget.onChanged,
      onTapOutside: (_) => _focus.unfocus(),
      textInputAction: TextInputAction.search,
      autocorrect: false,
      enableSuggestions: false,
      maxLength: 40,
      decoration: InputDecoration(
        hintText: widget.hint,
        counterText: '',
        isDense: true,
        prefixIcon: AppIcon.inputPrefix(
          AppIcons.search,
          color: colors.textSecondary,
        ),
        prefixIconConstraints: const BoxConstraints(
          minWidth: 40,
          minHeight: 40,
        ),
        suffixIcon: ValueListenableBuilder<TextEditingValue>(
          valueListenable: _controller,
          builder: (context, value, _) => value.text.isEmpty
              ? const SizedBox.shrink()
              : IconButton(
                  onPressed: _clear,
                  tooltip: MaterialLocalizations.of(context)
                      .deleteButtonTooltip,
                  icon: AppIcon.field(
                    AppIcons.close,
                    color: colors.textSecondary,
                  ),
                ),
        ),
        border: pill,
        enabledBorder: pill,
        focusedBorder: pill.copyWith(
          borderSide: BorderSide(color: colors.brandPrimary),
        ),
      ),
    );
  }
}
