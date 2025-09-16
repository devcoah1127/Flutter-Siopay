import 'package:dropdown_search/dropdown_search.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class CustomDropDownSearch<T> extends StatefulWidget {
  const CustomDropDownSearch(
      {super.key,
      required this.items,
      this.hintText,
      this.filterFn,
      this.itemAsString,
      this.onChanged,
      this.selectedItem,
      this.validator,
      this.searchText,
      this.showSearchbar,
      this.maxPopupHeight,
      this.inputFormatters,
      this.keyboardType});

  // final String label;
  final String? Function(T?)? validator;
  final String? hintText;

  final String Function(T)? itemAsString;
  final bool Function(T, String)? filterFn;
  final T? selectedItem;
  final List<T> items;
  final void Function(T?)? onChanged;
  final String? searchText;
  final bool? showSearchbar;
  final double? maxPopupHeight;
  final List<TextInputFormatter>? inputFormatters;
  final TextInputType? keyboardType;

  @override
  State<CustomDropDownSearch<T>> createState() =>
      _CustomDropDownSearchState<T>();
}

class _CustomDropDownSearchState<T> extends State<CustomDropDownSearch<T>> {
  @override
  Widget build(BuildContext context) {
    return DropdownSearch<T>(
      validator: widget.validator,
      decoratorProps: DropDownDecoratorProps(
        baseStyle: const TextStyle(fontSize: 16),
        decoration: InputDecoration(
          filled: true,
          fillColor: Colors.transparent,
          labelStyle: const TextStyle(fontSize: 16),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(6),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(6),
            borderSide: BorderSide.none,
          ),
          hintText: widget.hintText ?? 'Select One',
          hintStyle: const TextStyle(fontSize: 14),
        ),
        //     fillColor: MyTheme.solitude,
        //     labelStyle: const TextStyle(fontSize: 16),
        //     border: OutlineInputBorder(
        //         borderRadius: BorderRadius.circular(6),
        //         borderSide: BorderSide.none),
        //     focusedBorder: OutlineInputBorder(
        //         borderRadius: BorderRadius.circular(6),
        //         borderSide: BorderSide.none),
        //     hintText: widget.hintText ?? 'Select One',
        //     hintStyle: const TextStyle(fontSize: 14)),
      ),
      popupProps: PopupProps.menu(
        fit: FlexFit.loose,
        itemBuilder: (context, item, isDisabled, isSelected) {
          return ListTile(
            // visualDensity: const VisualDensity(vertical: 0),
            title: Text(widget.itemAsString!(item)),
          );
        },
        // itemBuilder: (context, item, isSelected) {
        //   return ListTile(
        //     visualDensity: const VisualDensity(vertical: -3),
        //     title: Text(widget.itemAsString!(item)),
        //   );
        // },
        // dialogProps: DialogProps(
        //     backgroundColor: Colors.white,
        //     shape: RoundedRectangleBorder(
        //         borderRadius: BorderRadius.circular(10))),
        constraints: BoxConstraints(maxHeight: widget.maxPopupHeight ?? 250),
        showSearchBox: widget.showSearchbar ?? true,
        searchFieldProps: TextFieldProps(
          decoration: InputDecoration(
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(6),
              ),
              labelText: widget.searchText),
        ),
      ),
      itemAsString: widget.itemAsString,
      filterFn: widget.filterFn,
      selectedItem: widget.selectedItem,
      onChanged: widget.onChanged,
      items: (filter, loadProps) => widget.items,
    );
  }
}

// DropDown2
class CustomDropDownSearch2<T> extends StatefulWidget {
  const CustomDropDownSearch2(
      {super.key,
      required this.items,
      this.hintText,
      this.filterFn,
      this.itemAsString,
      this.onChanged,
      this.selectedItem,
      this.validator,
      this.searchText,
      this.hintColor,
      this.showSearchbar,
      this.maxPopupHeight,
      this.inputFormatters,
      this.keyboardType});

  // final String label;
  final String? Function(T?)? validator;
  final String? hintText;
  final Color? hintColor;
  final String Function(T)? itemAsString;
  final bool Function(T, String)? filterFn;
  final T? selectedItem;
  final List<T> items;
  final void Function(T?)? onChanged;
  final String? searchText;
  final bool? showSearchbar;
  final double? maxPopupHeight;
  final List<TextInputFormatter>? inputFormatters;
  final TextInputType? keyboardType;

  @override
  State<CustomDropDownSearch<T>> createState() =>
      _CustomDropDownSearchState<T>();
}
