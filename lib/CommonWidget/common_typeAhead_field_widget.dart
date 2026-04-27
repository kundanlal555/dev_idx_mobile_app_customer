import 'package:flutter_typeahead/flutter_typeahead.dart';

import '../AppUtils/app_export_file.dart';
import '../AppUtils/app_style.dart';

class CommonTypeAheadField<T> extends StatelessWidget {
  final String hintText;
  final Future<List<T>> Function(String) suggestionsCallback;
  final Widget Function(BuildContext, T) itemBuilder;
  final void Function(T) onItemSelected;
    TextEditingController externalController;
    final Color ? color;
  final SuggestionsController<T>? suggestionsController; // Optional, pass from parent
  final StringToVoidFunc? onChanged;
   CommonTypeAheadField({
    super.key,
    required this.hintText,
    required this.suggestionsCallback,
    required this.itemBuilder,
    required this.onItemSelected,
    required this.externalController,this.color,
     required this.onChanged,
    this.suggestionsController,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: AppStyle.textInputHeight,
      clipBehavior: Clip.antiAliasWithSaveLayer,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppStyle.borderRadiusButton),
      ),
      child: TypeAheadField<T>(
        debounceDuration: const Duration(milliseconds: 400),
        suggestionsController: suggestionsController,
        controller: externalController,
        builder: (context, controllers, focusNode) {

              externalController =
                  controllers; // Store controller reference
          return TextField(
            controller:  controllers,
            focusNode: focusNode,
            keyboardAppearance:
            Theme.of(context).colorScheme.brightness,
            decoration: InputDecoration(
              hintText: hintText,
              prefixIcon: Image.asset(
                AssetsImage.searchIcon,
                color: Theme.of(context).iconTheme.color,
              ),
              suffixIconColor: Theme.of(context).iconTheme.color,
              hintStyle: TextStyle(
                color: AppColors.outLineGrayColor400,
                fontFamily: fontfamily,
                fontSize: 14.0,
              ),

              contentPadding: const EdgeInsets.only(top: 5),
              enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      fillColor: color?? Theme.of(context).colorScheme.onPrimary,
                      filled: true,

                      border: OutlineInputBorder(),
                suffixIcon:       Visibility(
                    visible: controllers.text.isNotEmpty,
                    child: IconButton(
                      onPressed: () {
                        controllers.text="";
                        onChanged?.call("");
                        // Optional: parent.clearSearch();
                      },
                      icon: const Icon(Icons.close),
                    ))

            ),

            style: TextStyle(
              letterSpacing: 1,

              color: Theme.of(context).textTheme.titleMedium!.color,
              // color: AppColors.pureBlackColor,
            ),
            onChanged: (value) {
              onChanged?.call(value);
            },
            onTapOutside: (PointerDownEvent event) {
                      FocusManager.instance.primaryFocus?.unfocus();
                    },
          );
        },
        itemBuilder: (context, suggestion) => itemBuilder(context, suggestion),
        onSelected: onItemSelected,
        suggestionsCallback: suggestionsCallback,
      ),
    );
  }
}
