
import '../../BuildingOnMapScreen/filter_component/property_type_filter.dart';
import '../../BuildingOnMapScreen/filter_component/view_property_filter.dart';

import '../../AppUtils/app_export_file.dart';
import '../Controller/filter_building_controller.dart';
import 'building_filter_page.dart';
import 'farm_filter_page.dart';
import 'include_filter_page.dart';
import 'land_filter_page.dart';
import 'listing_detail_filter_page.dart';
import 'owership_type_filter_page.dart';

class ForSaleFilterPage extends StatelessWidget {
  FilterBuildingController controller;
  String name;

  ForSaleFilterPage({required this.controller, required this.name, super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppText(
          text: "Price Range",
          textSize: 14.0,
          style: AppTextStyle.medium,
        ),
        commonVerticalSpace(0.02),
        RangeSlider(
          values: RangeValues(controller.minPrice, controller.maxPrice),
          onChanged: (value) {
            controller.setPriceRangeValue(value);
          },
          padding: EdgeInsets.zero,
          inactiveColor: Color(0xffDBDBDB),
          activeColor: Color(0xffE50914),
          min: controller.filter.price!.min![0].value ?? 0.0,
          max:
              controller
                  .filter
                  .price!
                  .max![controller.filter.price!.max!.length - 1]
                  .value ??
              0.0,
        ),
        commonVerticalSpace(0.01),
        controller.minPriceController.text.isEmpty?SizedBox():      Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            AppText(
              text:
                  "\$${formatPrice(int.parse(controller.minPriceController.text))}",
              textSize: 14.0,
              style: AppTextStyle.medium,
            ),
            AppText(
              text:
                  "\$${formatPrice(int.parse(controller.maxPriceController.text))}",
              textSize: 14.0,
              style: AppTextStyle.medium,
            ),
          ],
        ),
        commonVerticalSpace(0.02),
        // SizedBox(
        //   width: MediaQuery.of(context).size.width,
        //   child: Row(
        //     children: [
        //       Expanded(
        //         flex: 1,
        //         child: CustomTextField(
        //           keyboardType: TextInputType.number,
        //           inputFormatters: [
        //             FilteringTextInputFormatter.digitsOnly,
        //           ],
        //
        //           controller: controller.minPriceController,
        //
        //
        //           hintText: "No Min",
        //           cPadding: EdgeInsets.only(left: 10, top: 10),
        //
        //           numberOfLines: 1,
        //           onChanged: (value) {
        //             controller.setPriceMin(value);
        //           },
        //         ),
        //       ),
        //       commonHorizontalSpace(0.04),
        //       AppText(text: "to", textSize: 16.0, style: AppTextStyle.regular),
        //       commonHorizontalSpace(0.04),
        //       Expanded(
        //         flex: 1,
        //         child: CustomTextField(
        //
        //           keyboardType: TextInputType.number,
        //           inputFormatters: [
        //             FilteringTextInputFormatter.digitsOnly,
        //           ],
        //           controller: controller.maxPriceController,
        //           hintText: "No Max",
        //           cPadding: EdgeInsets.only(left: 10, top: 10),
        //
        //           numberOfLines: 1,
        //           onChanged: (value) {
        //             controller.setPriceMax(value);
        //           },
        //         ),
        //       ),
        //     ],
        //   ),
        // ),
        // commonVerticalSpace(0.025),
        Divider(),
        commonVerticalSpace(0.015),

        AppText(text: "Bedrooms", textSize: 14.0, style: AppTextStyle.medium),
        commonVerticalSpace(0.02),

        SizedBox(
          width: double.infinity,

          height: 35,
          child: CommonBoxShadowWidget(
            cMargin: EdgeInsets.zero,
            cPadding: EdgeInsets.zero,
            BorderRadiusCircle: 0,
            color: Theme.of(context).colorScheme.onSecondaryContainer,
            child: ListView.separated(
              padding: EdgeInsets.zero,
              itemCount: controller.filter.bedroomOptions!.length,

              scrollDirection: Axis.horizontal,
              itemBuilder: (BuildContext context, int index) {
                return GestureDetector(
                  onTap: () {
                    controller.setBedroomsValue(index);
                  },
                  child: Container(
                    padding:
                        controller.selectBedrooms.toString() == controller.filter.bedroomOptions![index].value
                            ? EdgeInsets.only(left: 45, right: 45)
                            : EdgeInsets.only(left: 15, right: 15),

                    alignment: Alignment.center,
                    decoration:
                    controller.selectBedrooms.toString() == controller.filter.bedroomOptions![index].value
                            ? BoxDecoration(
                              border: Border.all(color: Color(0xffC3C3C3)),
                              color: AppColors.charcoalGrayColor.withAlpha(20),
                              borderRadius: BorderRadius.circular(25),
                            )
                            : null,
                    child: AppText(
                      text:
                          controller.filter.bedroomOptions?[index].label ?? "",
                      style: AppTextStyle.medium,
                      textSize: 13.0,
                    ),
                  ),
                );
              },
              separatorBuilder:
                  (_, __) => SizedBox(width: requestCall.length * 1),
            ),
          ),
        ),
        // SizedBox(
        //   width: double.infinity,
        //   height: 40,
        //   child: ListView.builder(
        //     itemCount: controller.filter.bedroomOptions!.length,
        //     padding: EdgeInsets.zero,
        //     scrollDirection: Axis.horizontal,
        //     shrinkWrap: true,
        //     itemBuilder: (BuildContext context, int index) {
        //       return displayNumber(
        //         controller.filter.bedroomOptions![index].label ?? "",
        //         () {
        //           controller.setBedroomsValue(index);
        //         },
        //         controller.selectBedrooms,
        //         index,
        //       );
        //     },
        //   ),
        // ),
        commonVerticalSpace(0.025),
        AppText(text: "Bathrooms", textSize: 14.0, style: AppTextStyle.medium),
        commonVerticalSpace(0.01),
        SizedBox(
          width: double.infinity,

          height: 35,
          child: CommonBoxShadowWidget(
            cMargin: EdgeInsets.zero,
            cPadding: EdgeInsets.zero,
            BorderRadiusCircle: 0,
            color: Theme.of(context).colorScheme.onSecondaryContainer,
            child: ListView.separated(
              padding: EdgeInsets.zero,
              itemCount: controller.filter.bedroomOptions!.length,

              scrollDirection: Axis.horizontal,
              itemBuilder: (BuildContext context, int index) {
                return GestureDetector(
                  onTap: () {
                    controller.setBathrooms(index);
                  },
                  child: Container(
                    padding:
                        controller.selectBathrooms ==controller.filter.bathroomOptions![index].value
                            ? EdgeInsets.only(left: 45, right: 45)
                            : EdgeInsets.only(left: 15, right: 15),

                    alignment: Alignment.center,
                    decoration:
                    controller.selectBathrooms ==controller.filter.bathroomOptions![index].value
                            ? BoxDecoration(
                              border: Border.all(color: Color(0xffC3C3C3)),
                              color: AppColors.charcoalGrayColor.withAlpha(20),
                              borderRadius: BorderRadius.circular(25),
                            )
                            : null,
                    child: AppText(
                      text:
                          controller.filter.bedroomOptions?[index].label ?? "",
                      style: AppTextStyle.medium,
                      textSize: 13.0,
                    ),
                  ),
                );
              },
              separatorBuilder:
                  (_, __) => SizedBox(width: requestCall.length * 1),
            ),
          ),
        ),
        // SizedBox(
        //   width: double.infinity,
        //   height: 40,
        //   child: ListView.builder(
        //     itemCount: controller.filter.bedroomOptions!.length,
        //     padding: EdgeInsets.zero,
        //     scrollDirection: Axis.horizontal,
        //     shrinkWrap: true,
        //     itemBuilder: (BuildContext context, int index) {
        //       return displayNumber(
        //         controller.filter.bedroomOptions![index].label ?? "",
        //         () {
        //           controller.setBathrooms(index);
        //         },
        //         controller.selectBathrooms,
        //         index,
        //       );
        //     },
        //   ),
        // ),
        commonVerticalSpace(0.02),
        Divider(),
        commonVerticalSpace(0.02),
        AppText(
          text: "Square Footage",
          textSize: 14.0,
          style: AppTextStyle.medium,
        ),
        commonVerticalSpace(0.02),
        RangeSlider(
          values: RangeValues(controller.minSquare, controller.maxSquare),
          onChanged: (value) {
            controller.setSquareValue(value);
          },
          padding: EdgeInsets.zero,
          inactiveColor: Color(0xffDBDBDB),
          activeColor: Color(0xffE50914),
          min: controller.filter.squareFootage!.min![0].value ?? 0.0,
          max:
              controller
                  .filter
                  .squareFootage!
                  .max![controller.filter.squareFootage!.max!.length - 1]
                  .value ??
              0.0,
        ),
        commonVerticalSpace(0.01),
        controller.minSquareController.text.isEmpty?SizedBox(): Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            AppText(
              text: "${controller.minSquareController.text} sqft",
              textSize: 14.0,
              style: AppTextStyle.medium,
            ),
            AppText(
              text: "${controller.maxSquareController.text} sqft",
              textSize: 14.0,
              style: AppTextStyle.medium,
            ),
          ],
        ),

        commonVerticalSpace(0.02),
        Divider(),
        ListView.separated(
          shrinkWrap: true,
          physics: NeverScrollableScrollPhysics(),
          itemCount: controller.selectedSoldFilter.length,
          itemBuilder: (context, i) {
            // SAFETY #1: Index bounds
            if (i >= controller.selectedSoldFilter.length) {
              return SizedBox.shrink();
            }

            final filterName = controller.selectedSoldFilter[i];  // SAFE

            return Padding(
              padding: EdgeInsets.only(left: 5, right: 5, top: 5, bottom: 5),
              child: ExpansionPanelList(
                elevation: 0,
                expandIconColor: Theme.of(context).expansionTileTheme.textColor,
                expandedHeaderPadding: EdgeInsets.symmetric(vertical: 0),
                expansionCallback: (int index, bool isExpanded) {
                  controller.setPropertyValue(i);  // SAFE i
                },
                children: [
                  ExpansionPanel(
                    canTapOnHeader: true,
                    isExpanded: controller.selectPropertyType == i,
                    headerBuilder: (context, isExpanded) => Padding(
                      padding: EdgeInsets.only(left: 10, right: 10, top: 10, bottom: 10),
                      child: AppText(
                        text: filterName,  // ✅ EXTRA SAFE
                        lineHeight: 1.8,
                        textSize: 17.0,
                        color: Theme.of(context).expansionTileTheme.textColor,
                        style: AppTextStyle.medium,
                      ),
                    ),
                    body: openNavigation(filterName, controller),
                  ),
                ],
              ),
            );
          },
          separatorBuilder: (context, index) {
            // SAFETY #2: Separator bounds
            return index < controller.selectedSoldFilter.length - 1
                ? Divider(height: 0.5)
                : SizedBox.shrink();
          },
        ),
        Divider(),
        commonVerticalSpace(0.01),
        Padding(
          padding: const EdgeInsets.only(left: 10,right: 10),
          child: AppText(
            text: "Keywords",
            textSize: 14.0,
            style: AppTextStyle.medium,
          ),
        ),

        commonVerticalSpace(0.02),
        CustomTextField(
          controller: controller.searchController,
          cPadding: EdgeInsets.only(left: 10, top: 10),
          keyboardType: TextInputType.text,
          decorationBox: InputDecoration(
            hintText: "Waterfront,Garden",

            contentPadding: EdgeInsets.only(top: 5),
            prefixIcon: Image.asset(
              AssetsImage.searchIcon,
              color: Theme.of(context).iconTheme.color,
              // color: Color(0xff909090),
            ),
            suffixIconColor: Theme.of(context).iconTheme.color,
            //AppColors.grayLightTextColor,
            hintStyle: TextStyle(
              color: AppColors.outLineGrayColor400,
              fontFamily: fontfamily,
              fontSize: 14.0,
            ),
            enabledBorder: InputBorder.none,
            focusedBorder: InputBorder.none,
            fillColor:
            Theme.of(
              context,
            ).colorScheme.onSurfaceVariant,

            ///Color(0xffC3C3C3).withAlpha(50),
            filled: true,
          ),

          onChanged: (value) {

          },
          numberOfLines: 1,
        )
        // controller.selectedFilter.isEmpty?SizedBox():  ListView.separated(
        //   itemCount: controller.selectedFilter.length,
        //   padding: EdgeInsets.zero,
        //
        //   physics: NeverScrollableScrollPhysics(),
        //   shrinkWrap: true,
        //   itemBuilder: (context, i) {
        //     return Padding(
        //       padding: EdgeInsets.only(left: 5, right: 5, top: 5, bottom: 5),
        //       child: ExpansionPanelList(
        //         elevation: 0,
        //         expandIconColor:
        //         i == controller.selectPropertyType
        //             ? Theme.of(context).expansionTileTheme.textColor
        //             : Theme.of(context).expansionTileTheme.textColor,
        //         expandedHeaderPadding: const EdgeInsets.symmetric(vertical: 0),
        //         expansionCallback: (int index, bool isExpanded) {
        //           controller.setPropertyValue(i);
        //         },
        //         children: [
        //           ExpansionPanel(
        //             canTapOnHeader: true,
        //             isExpanded:
        //                 controller.selectPropertyType == i ? true : false,
        //             // i == detailProvider.selectValue ? true : false,
        //
        //             //
        //             headerBuilder: (BuildContext context, bool isExpanded) {
        //               return Padding(
        //                 padding: EdgeInsets.only(
        //                   left: 10,
        //                   right: 10,
        //                   top: 10,
        //                   bottom: 10,
        //                 ),
        //                 child: AppText(
        //                   text: controller.selectedFilter[i],
        //                   lineHeight: 1.8,
        //                   textSize: 17.0,
        //                   color: Theme.of(context).expansionTileTheme.textColor,
        //                   style: AppTextStyle.medium,
        //                 ),
        //               );
        //             },
        //
        //             body: openNavigation(
        //               controller.selectedFilter[i],
        //               controller,
        //             ),
        //
        //             // BuildingFilterPage(
        //             //   filter: filter,
        //             // )
        //             // PropertyTypeFilter(
        //             //   filter: filter,
        //             // )
        //           ),
        //         ],
        //       ),
        //     );
        //   },
        //   separatorBuilder: (BuildContext context, int index) {
        //     return Divider(height: 0.5);
        //   },
        // ),
      ],
    );
  }

  Row displayTextRadioButton(bool value, String name) {
    return Row(
      children: [
        Container(
          width: 18,
          height: 18,
          padding: EdgeInsets.all(1.7),
          decoration:
              value
                  ? BoxDecoration(
                    color:
                        Theme.of(
                          navigatorGlobalKey.currentState!.context,
                        ).colorScheme.onTertiaryContainer,
                    border: Border.all(width: 2),
                    shape: BoxShape.circle,
                  )
                  : BoxDecoration(
                    border: Border.all(
                      color: AppColors.charcoalGrayLightColor,
                      width: 2,
                    ),
                    shape: BoxShape.circle,
                  ),
          child:
              value
                  ? Container(
                    decoration: BoxDecoration(
                      color:
                          Theme.of(
                            navigatorGlobalKey.currentState!.context,
                          ).colorScheme.secondaryContainer,
                      border: Border.all(width: 2),
                      shape: BoxShape.circle,
                    ),
                  )
                  : SizedBox(),

          // value == false
          //     ? BoxDecoration(
          //       border: Border.all(
          //         color: AppColors.charcoalGrayLightColor,
          //         width: 2,
          //       ),
          //       shape: BoxShape.circle,
          //     )
          //     : BoxDecoration(
          //       border: Border.all(color: AppColors.whiteColor, width: 5),
          //       shape: BoxShape.circle,
          //     ),
        ),
        commonHorizontalSpace(0.02),
        AppText(
          text: name,
          textSize: 18.0,
          style: AppTextStyle.medium,
          color: value ? null : AppColors.charcoalGrayLightColor,
        ),
      ],
    );
  }

  GestureDetector displayNumber(String name, VoidCallback onTap, int value, int index) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.only(left: 20, right: 20, top: 10, bottom: 10),

        margin: EdgeInsets.only(left: 4, right: 4),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(3),
          border: Border.all(
            width: 2,
            color:
                index == value
                    ? AppColors.redColor
                    : Theme.of(
                      navigatorGlobalKey.currentState!.context,
                    ).colorScheme.onPrimary,
          ),
        ),
        child: AppText(text: name, textSize: 15.0, style: AppTextStyle.medium),
      ),
    );
  }

  Widget openNavigation(String headingFilter, FilterBuildingController controller) {

    switch (headingFilter) {
      case "Property type":
        return PropertyTypeFilter(
          filter: controller.filter,
          controller: controller,
        );
      case "Building":
        return BuildingFilterPage(
          filter: controller.filter,
          controller: controller,
        );
      case "View from Property":
        return ViewPropertyFilter(
          filter: controller.filter,
          controller: controller,
        );
      case "What's included":
        return IncludeFilterPage(
          filter: controller.filter,
          controller: controller,
        );
      case "Farm type":
        return FarmFilterPage(
          filter: controller.filter,
          controller: controller,
        );
      case "Land":
        return LandFilterPage(
          filter: controller.filter,
          controller: controller,
        );
      case "Listing details":
        return ListingDetailFilterPage(
          filter: controller.filter,
          controller: controller,
        );
      case "Ownership type":
        return OwnershipTypeFilterPage(
          filter: controller.filter,
          controller: controller,
        );
      default:
        return SizedBox();
    }
  }
}
