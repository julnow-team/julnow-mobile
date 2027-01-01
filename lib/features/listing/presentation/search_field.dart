import 'dart:async';

import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/theme/app_palette.dart';
import 'listings_provider.dart';

// Search box from Figma (Home). Searches the title after a short pause.
class SearchField extends ConsumerStatefulWidget {
  const SearchField({super.key});

  @override
  ConsumerState<SearchField> createState() => _SearchFieldState();
}

class _SearchFieldState extends ConsumerState<SearchField> {
  late final _controller = TextEditingController(
    text: ref.read(searchTextProvider),
  );
  Timer? _timer;

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _search() {
    _timer?.cancel();
    ref.read(searchTextProvider.notifier).search(_controller.text);
  }

  void _onChanged(String text) {
    setState(() {}); // shows or hides the clear button
    _timer?.cancel();
    _timer = Timer(const Duration(milliseconds: 400), _search);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    const border = OutlineInputBorder(
      borderRadius: BorderRadius.all(Radius.circular(10)),
      borderSide: BorderSide.none,
    );

    return TextField(
      controller: _controller,
      onChanged: _onChanged,
      onSubmitted: (_) => _search(),
      onTapOutside: (_) => FocusScope.of(context).unfocus(),
      textInputAction: TextInputAction.search,
      inputFormatters: [LengthLimitingTextInputFormatter(SearchText.maxLength)],
      style: const TextStyle(fontSize: 12),
      decoration: InputDecoration(
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(vertical: 10),
        prefixIconConstraints: const BoxConstraints(
          minWidth: 35,
          minHeight: 36,
        ),
        suffixIconConstraints: const BoxConstraints(
          minWidth: 36,
          minHeight: 36,
        ),
        fillColor: context.colors.searchField,
        hintText: t.searchHint,
        hintStyle: TextStyle(color: context.colors.textMuted, fontSize: 12),
        border: border,
        enabledBorder: border,
        prefixIcon: Icon(
          CupertinoIcons.search,
          size: 18,
          color: context.colors.textMuted,
        ),
        suffixIcon: _controller.text.isEmpty
            ? null
            : IconButton(
                icon: const Icon(CupertinoIcons.xmark, size: 18),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints.tightFor(
                  width: 36,
                  height: 36,
                ),
                style: const ButtonStyle(
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                tooltip: t.searchClear,
                onPressed: () {
                  _controller.clear();
                  setState(() {});
                  _search();
                },
              ),
      ),
    );
  }
}
