import '../../AppUtils/app_style.dart';

import '../AppUtils/app_export_file.dart';

class FormDropDown<T> extends StatefulWidget {
  String title;
  ValueChanged selectedItem;
  T multiOption;
  String selectValue;
  final BoxDecoration? decorationBox;
  final Color? color;
  final Color? dropBackgroundItemColor;
  bool? readOnly = false;
  bool? disableIcon = false;
  bool isLoader = false;
  IconData ?iconData;
  VoidCallback ?onclick;

  FormDropDown({
    super.key,
    required this.title,
    required this.selectedItem,
    required this.multiOption,
    required this.selectValue,
    this.decorationBox,
    this.disableIcon,
    this.readOnly,
    this.color,
    this.iconData,
    this.dropBackgroundItemColor,
    this.onclick
  });

  @override
  State<FormDropDown> createState() => _FormDropDownState();
}

class _FormDropDownState extends State<FormDropDown> {
  dynamic dropdownValue;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    setData();
  }

  @override
  void didUpdateWidget(covariant FormDropDown oldWidget) {
    // TODO: implement didUpdateWidget
    if (oldWidget.selectValue != widget.selectValue) {
      setData();
    }
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      ignoring: widget.readOnly ?? false,
      child: Container(
        height: AppStyle.heightDropDown,
        decoration:
            widget.decorationBox ??
            BoxDecoration(

              borderRadius: BorderRadius.circular(5),
              border:

              Border.all(color:Theme.of(context).scaffoldBackgroundColor==AppColors.whiteColor? AppColors.darkGrayColor.withAlpha(50):AppColors.whiteColor.withAlpha(50)
              ),
            ),

        child: DropdownButton<dynamic>(
          value: dropdownValue,
          key: ValueKey(widget.title),
          dropdownColor: Theme.of(context).colorScheme.secondaryContainer,
          isExpanded: true,
          hint: Padding(
            padding: const EdgeInsets.only(left: 10),
            child:

            AppText(
              text: widget.title,
              color: Theme.of(context).textTheme.titleMedium!.color,
              fontWeight: FontWeight.w500,
              style: AppTextStyle.medium,
              textSize: 15.0,
            ),
          ),

          icon:
              widget.disableIcon == true
                  ? const SizedBox()
                  : GestureDetector(
                onTap: widget.iconData==null?null:widget.onclick,
                    child: Padding(
                      padding:   EdgeInsets.all(5.0),
                      child: Icon(
                                     widget.iconData?? Icons.arrow_drop_down,

                        color: Theme.of(context).textTheme.titleMedium!.color,
                      ),
                    ),
                  ),

          underline: Container(margin: EdgeInsets.only(left: 5, right: 5)),
          // fontFamily: AppFonts.primaryFont,
          // fontWeight: FontWeight.normal,
          // color:widget.color??AppColors.bankTextColor,
          // fontSize: AppFontSize.fontSize),
          onChanged: (var newValue) {
            dropdownValue = newValue!;
            widget.selectedItem(newValue);
          },
          items: widget.multiOption,
        ),
      ),
    );
  }

  @override
  // Widget build(BuildContext context) {
  //   return FutureBuilder(
  //     future: null, // ✅ called once and rebuilds on complete
  //     builder: (context, snapshot) {
  //       if (snapshot.connectionState == ConnectionState.waiting) {
  //         return const CircularProgressIndicator(); // or shimmer, etc.
  //       } else if (snapshot.hasError) {
  //         return Text("Error: ${snapshot.error}");
  //       }
  //
  //       // ✅ Build actual dropdown UI after data is ready
  //       return IgnorePointer(
  //         ignoring: widget.readOnly ?? false,
  //         child: Container(
  //           decoration: widget.decorationBox ??
  //               BoxDecoration(
  //                 borderRadius: BorderRadius.circular(5),
  //                 border: Border.all(color: AppColors.darkGrayColor),
  //               ),
  //           child: DropdownButton<dynamic>(
  //             value: dropdownValue,
  //             isExpanded: true,
  //             dropdownColor: Theme.of(context).colorScheme.secondaryContainer,
  //             hint: Padding(
  //               padding: const EdgeInsets.only(left: 10),
  //               child: AppText(
  //                 text: 'Select ${widget.title}',
  //                 color: AppColors.charcoalGrayLightColor,
  //                 fontWeight: FontWeight.w400,
  //               ),
  //             ),
  //             icon: widget.disableIcon == true
  //                 ? const SizedBox()
  //                 : Icon(
  //               Icons.arrow_drop_down,
  //               color: AppColors.charcoalGrayLightColor,
  //             ),
  //             underline: Container(margin: EdgeInsets.symmetric(horizontal: 5)),
  //             onChanged: (newValue) {
  //               setState(() {
  //                 dropdownValue = newValue!;
  //                 widget.selectedItem(newValue);
  //               });
  //             },
  //             items: widget.multiOption,
  //           ),
  //         ),
  //       );
  //     },
  //   );
  // }
  Future<void> setData() async {
    // Simulate async setup

    if (widget.selectValue.isNotEmpty) {
      dropdownValue = widget.selectValue;

      widget.selectedItem(dropdownValue);
    } else {
      dropdownValue = null;
    }
  }
}
