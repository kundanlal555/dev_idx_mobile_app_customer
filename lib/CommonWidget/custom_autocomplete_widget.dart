import 'dart:async';

import 'package:flutter/material.dart';
import '../../AppUtils/app_export_file.dart';


class CustomAutocomplete<T extends Object> extends StatefulWidget {
  final Map<String, List<T>> options;
  final String hintText;
  final List<T> Function(String query) onSearch;
  final void Function(T) onSelected;
  final String Function(T) getString;

  const CustomAutocomplete({
    super.key,
    required this.options,
    required this.getString,
    required this.onSearch,
    required this.onSelected,
    this.hintText = 'Search...',
  });

  @override
  State<CustomAutocomplete<T>> createState() => _CustomAutocompleteState<T>();
}

class _CustomAutocompleteState<T extends Object> extends State<CustomAutocomplete<T>> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  Timer? _debounce;

  bool _showSuggestions = false;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_onFocusChanged);
  }

  void _onFocusChanged() {
    setState(() {
      _showSuggestions = _focusNode.hasFocus && _controller.text.isNotEmpty;
    });
  }

  void _onQueryChanged(String query) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      widget.onSearch(query); // API call
    });

    setState(() {
      _showSuggestions = query.isNotEmpty && _focusNode.hasFocus;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(

      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // 1. TextField
          TextField(
            controller: _controller,
            focusNode: _focusNode,
            decoration: InputDecoration(
              hintText: widget.hintText,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.grey.shade300),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.blue, width: 2),
              ),
              filled: true,
              fillColor: Colors.grey.shade50,
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              suffixIcon: _controller.text.isNotEmpty
                  ? IconButton(
                icon: const Icon(Icons.clear),
                onPressed: () {
                  _controller.clear();
                  setState(() => _showSuggestions = false);
                },
              )
                  : null,
            ),
            onChanged: _onQueryChanged,
          ),

          // 2. Suggestions Dropdown
          if (_showSuggestions) ...[
            const SizedBox(height: 8),
            Material(
              elevation: 4,
              borderRadius: BorderRadius.circular(12),
              child: _buildSuggestions(),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSuggestions() {
    return Container(
      constraints: const BoxConstraints(maxHeight: 300),
      child: ListView.builder(
        padding: const EdgeInsets.all(8),
        itemCount: widget.options.length,
        itemBuilder: (context, groupIndex) {
          final groupKey = widget.options.keys.elementAt(groupIndex);
          final groupItems = widget.options[groupKey]!;

          final filteredItems = groupItems.where((item) {
            return widget.getString(item)
                .toLowerCase()
                .contains(_controller.text.toLowerCase());
          }).toList();

          if (filteredItems.isEmpty) return const SizedBox.shrink();

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Group Header
              Padding(
                padding: const EdgeInsets.only(left: 12, bottom: 8),
                child: Text(
                  groupKey.toUpperCase(),
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Colors.grey.shade700,
                  ),
                ),
              ),
              // Group Items
              ...filteredItems.map((item) => _SuggestionItem(
                item: item,
                getString: widget.getString,
                onTap: () => _onItemSelected(item),
              )),
            ],
          );
        },
      ),
    );
  }

  void _onItemSelected(T item) {
    _controller.text = widget.getString(item);
    _controller.selection = TextSelection.fromPosition(
      TextPosition(offset: _controller.text.length),
    );
    widget.onSelected(item);
    // ✅ Suggestions STAY OPEN - perfect UX!
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _focusNode.dispose();
    _controller.dispose();
    super.dispose();
  }
}

class _SuggestionItem<T> extends StatelessWidget {
  final T item;
  final String Function(T) getString;
  final VoidCallback onTap;

  const _SuggestionItem({
    required this.item,
    required this.getString,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Icon(Icons.location_on, color: Colors.blue.shade600, size: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                getString(item),
                style: const TextStyle(fontSize: 16),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// class CustomAutocomplete<T extends Object> extends StatelessWidget {
//   final Map<String, List<T>> options;
//   final T? initValue;
//   final String hintText;
//   final List<T> Function(String query) onSearch;
//   final void Function(T) onSelected;
//   final String Function(T) getString;
//
//   const CustomAutocomplete({
//     Key? key,
//     required this.options,
//     required this.getString,
//     this.initValue,
//     this.hintText = '',
//     required this.onSearch,
//     required this.onSelected,
//   }) : super(key: key);
//
//   @override
//   Widget build(BuildContext context) {
//   return  SizedBox(
//       width: double.infinity,
//       height: 300,
//       child: Column(  // ✅ Use Column instead of Stack
//         children: [
//           // Search TextField
//           CustomTextField(
//             textInputAction: TextInputAction.done,
//             cPadding: EdgeInsets.only(left: 10, top: 10),
//             keyboardType: TextInputType.text,
//             numberOfLines: 1,
//             onChanged: onSearch,
//           ),
//
//           SizedBox(height: 8), // Spacing between TextField and list
//
//           // Scrollable List
//        Expanded(  // ✅ Use Expanded instead of fixed height
//             child: ListView.builder(
//               itemCount: options.length,
//               itemBuilder: (BuildContext context, int index) {
//                 String dateKey = options.keys.elementAt(
//                   index,
//                 );
//                 List<T> notifications =
//                 options[dateKey]!;
//
//                 return Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Padding(
//                       padding: EdgeInsets.only(
//                         left: 20,
//                         top: 10,
//                         bottom: 10,
//                         right: 20,
//                       ),
//                       child: AppText(
//                         text: dateKey??"",
//                         textSize: 18.0,
//                         fontWeight: FontWeight.w700,
//                       ),
//                     ),
//
//                     ListView.builder(
//                       itemCount: notifications.length,
//                       shrinkWrap: true,
//                       physics: const NeverScrollableScrollPhysics(),
//                       itemBuilder: (BuildContext context, int indexx) {
//                         return Padding(
//                           padding: const EdgeInsets.all(8.0),
//                           child: AppText(
//                             text:
//                            "getString",
//                             textSize: 17.0,
//                             lineHeight: 1.5,
//                             fontWeight: FontWeight.w700,
//                             maxlines: 2,
//                           )
//                         );
//                       },
//                     ),
//                   ],
//                 );
//               },
//           ),
//
//       ),
//     ]
//       )
//     );
//
//     // return Autocomplete<T>(
//     //   initialValue: initValue != null ? TextEditingValue(text: getString(initValue!)) : TextEditingValue.empty,
//     //   optionsBuilder: (TextEditingValue textEditingValue) {
//     //     if (textEditingValue.text.isEmpty) {
//     //       return onSearch("");
//     //     }
//     //     else
//     //       {
//     //         return onSearch(textEditingValue.text);
//     //       }
//     //
//     //
//     //   },
//     //   displayStringForOption: getString,
//     //
//     //   onSelected: onSelected,
//     //   fieldViewBuilder: (context, controller, focusNode, onEditingComplete) {
//     //     return  CustomTextField(
//     //       controller: controller,
//     //       focusNode: focusNode,
//     //
//     //       cPadding: EdgeInsets.only(left: 10, top: 10),
//     //       keyboardType: TextInputType.text,
//     //       decorationBox: InputDecoration(
//     //         hintText: "Search contact",
//     //         prefixIcon: Image.asset(
//     //           AssetsImage.searchIcon,
//     //           color: Theme.of(context).iconTheme.color,
//     //           // color: Color(0xff909090),
//     //         ),
//     //         suffixIconColor: Theme.of(context).iconTheme.color,
//     //         //AppColors.grayLightTextColor,
//     //         hintStyle: TextStyle(
//     //           color: AppColors.outLineGrayColor400,
//     //           fontFamily: fontfamily,
//     //           fontSize: 14.0,
//     //         ),
//     //         enabledBorder: InputBorder.none,
//     //         focusedBorder: InputBorder.none,
//     //         fillColor: Theme.of(context).colorScheme.onPrimary,
//     //
//     //         ///Color(0xffC3C3C3).withAlpha(50),
//     //         filled: true,
//     //       ),
//     //       numberOfLines: 1,
//     //     );
//     //
//     //
//     //     //   TextField(
//     //     //   controller: controller,
//     //     //   focusNode: focusNode,
//     //     //   decoration:    InputDecoration(
//     //     //
//     //     //     suffixIconColor: AppColors.grayLightTextColor,
//     //     //     enabledBorder: OutlineInputBorder(
//     //     //       borderRadius: BorderRadius.circular(5),
//     //     //       borderSide: BorderSide(
//     //     //         color:
//     //     //
//     //     //         AppColors.outLineGrayColor400,
//     //     //         //AppColors.outLineGrayColor400,
//     //     //         width: 2.0,
//     //     //       ),
//     //     //     ),
//     //     //
//     //     //     focusedBorder: OutlineInputBorder(
//     //     //       borderRadius: BorderRadius.circular(5),
//     //     //       borderSide: BorderSide(
//     //     //         color:
//     //     //         AppColors.outLineGrayColor400,
//     //     //
//     //     //       ),
//     //     //     ),
//     //     //     hintStyle: TextStyle(
//     //     //       color: Color(0xffAFAFAF),
//     //     //       fontSize:  15.0,
//     //     //       fontFamily: fontfamily,
//     //     //     ),
//     //     //     // disabledBorder: InputBorder.none,
//     //     //     hintText: hintText ?? "",
//     //     //     // hintStyle: TextStyle(
//     //     //     //   fontWeight: hintFontWeight,
//     //     //     //   fontSize: hintTextSize ?? 15.0,
//     //     //     //   fontFamily: fontfamily,
//     //     //     //   color: AppColors.lightGray,
//     //     //     //   // Theme.of(context).inputDecorationTheme.hintStyle!.color!.withAlpha(150),
//     //     //     //   fontStyle: FontStyle.normal,
//     //     //     // ),
//     //     //
//     //     //
//     //     //   ),
//     //     //   onEditingComplete: onEditingComplete,
//     //     // );
//     //   },
//     // );
//
//     // class CustomAutocomplete<T> extends StatelessWidget {
//     //   final List<T> options;
//     //   final T? initValue;
//     //   final String hintText;
//     //   final List<T> Function(String query) onSearch;
//     //   final void Function(T) onSelected;
//     //   final String Function(T) getString;
//     //
//     //   const CustomAutocomplete({
//     //     Key? key,
//     //     required this.options,
//     //     required this.getString,
//     //     this.initValue,
//     //     this.hintText = '',
//     //     required this.onSearch,
//     //     required this.onSelected,
//     //   }) : super(key: key);
//     //
//     //   @override
//     //   Widget build(BuildContext context) {
//     //     return  Autocomplete<T>(
//     //       optionsBuilder: (TextEditingValue textEditingValue) {
//     //         if (textEditingValue.text.isEmpty) {
//     //           return const Iterable<LocationModel>.empty();
//     //         }
//     //         else
//     //         {
//     //
//     //           _debouncer.run(() {
//     //             controller.locationSearch(textEditingValue.text); // will update locationSearchList and notify
//     //           });
//     //         }
//     //         return controller.locationSearchList.where((LocationModel city) =>
//     //             city.name.toLowerCase().contains(textEditingValue.text.toLowerCase())
//     //         );
//     //       },
//     //       displayStringForOption: (LocationModel option) => option.name,
//     //       onSelected: (LocationModel selection) {
//     //         print('You selected ${selection.name}');
//     //       },
//     //     );
//
//     // return SearchAutocomplete<T>(
//     //   options: options,
//     //   initValue: initValue,
//     //   getString: getString,
//     //   onSearch: onSearch,
//     //   onSelected: onSelected,
//     //   hintText: hintText,
//     //   dropDownBuilder: (options, onSelected, controller) {
//     //     print("options${options.length}");
//     //     return CommonBoxShadowWidget(
//     //       cMargin: EdgeInsets.zero,
//     //       cPadding: EdgeInsets.zero,
//     //       color:  Theme.of(context).colorScheme.secondaryContainer,
//     //       child: ListView.builder(
//     //         itemCount: options.length,
//     //
//     //         padding: EdgeInsets.zero,
//     //
//     //         itemBuilder: (context, index) {
//     //           final option = options[index];
//     //           return ListTile(
//     //             leading: const Icon(Icons.location_pin),
//     //             title: Text(getString(option)),
//     //             onTap: () => onSelected(option),
//     //           );
//     //         },
//     //       ),
//     //     );
//     //   },
//     //
//     //   emptyDropDown: (controller, close) {
//     //     return Center(child: Text('No results found.'));
//     //   },
//     // );
//   }
// }
