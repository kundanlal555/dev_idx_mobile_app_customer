
import '../AppUtils/app_export_file.dart';

import 'Controller/filter_building_controller.dart';
import 'filter_component/commercial_filter_page.dart';
import 'filter_component/for_sale_filter_page.dart';
import 'filter_component/sold_buidling_filter_page.dart';

class FilterBuildingPage extends StatelessWidget {
  const FilterBuildingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: customAppBar(title: "Filter"),
      bottomNavigationBar: _buildActionButtons(context),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Consumer<FilterBuildingController>(
            builder:
                (context, controller, child) => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    commonVerticalSpace(0.02),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,

                      children: [
                        commonHorizontalSpace(0.02),
                        InkWell(
                          onTap: () {
                            controller.setResidentialValue(true);
                          },
                          child: AppText(
                            text: "Residential",
                            textSize: 18.0,
                            style: AppTextStyle.medium,
                          ),
                        ),
                        commonHorizontalSpace(0.04),
                        InkWell(
                          onTap: () {
                            controller.setResidentialValue(false);
                          },
                          child: AppText(
                            text: "Commercial",
                            textSize: 18.0,
                            style: AppTextStyle.medium,
                          ),
                        ),
                      ],
                    ),
                    commonVerticalSpace(0.01),
                    CommonBoxShadowWidget(
                      BorderRadiusCircle: 1.0,
                      cMargin: EdgeInsets.only(left: 10, right: 10),
                      cPadding: EdgeInsets.zero,
                      color: Color(0xffDBDBDB),
                      child: Row(
                        children: [
                          Expanded(
                            child: LinearProgressIndicator(
                              color:
                                  Theme.of(context).scaffoldBackgroundColor ==
                                          AppColors.whiteColor
                                      ? AppColors.redColor
                                      : AppColors.whiteColor,
                              minHeight: 4,
                              backgroundColor:
                                  Theme.of(context).scaffoldBackgroundColor ==
                                          AppColors.whiteColor
                                      ? AppColors.transparentColor
                                      : AppColors.darkGrayColor,

                              value: controller.selectResidential ? 1 : 0,
                            ),
                          ),
                          Expanded(
                            child: LinearProgressIndicator(
                              color:
                                  Theme.of(context).scaffoldBackgroundColor ==
                                          AppColors.whiteColor
                                      ? AppColors.redColor
                                      : AppColors.whiteColor,
                              minHeight: 4,
                              backgroundColor:
                                  Theme.of(context).scaffoldBackgroundColor ==
                                          AppColors.whiteColor
                                      ? AppColors.transparentColor
                                      : AppColors.darkGrayColor,

                              value: !controller.selectResidential ? 1 : 0,
                            ),
                          ),
                        ],
                      ),

                      // Theme.of(context).colorScheme.onPrimaryContainer,
                    ),
                    commonVerticalSpace(0.03),
                    AppText(
                      text: "Transaction Type",
                      textSize: 14.0,
                      style: AppTextStyle.medium,
                    ),
                    commonVerticalSpace(0.015),
                    SizedBox(
                      width: double.infinity,

                      height: 35,
                      child: CommonBoxShadowWidget(
                        cMargin: EdgeInsets.zero,
                        cPadding: EdgeInsets.zero,
                        BorderRadiusCircle: 0,
                        color: Theme.of(context).colorScheme.onSecondaryContainer,
                        child: ListView.separated(

                          padding: EdgeInsets.only(left: 20),
                          itemCount: controller.filter.transactionTypes!.length,

                          scrollDirection: Axis.horizontal,
                          itemBuilder: (BuildContext context, int index) {
                            return GestureDetector(
                              onTap: () {
                                controller.setTransactionTabberValue(controller.filter.transactionTypes?[index].label??"");
                              },
                              child: Container(
                                padding:
                                controller.transactionTaber.toLowerCase().trim()==controller.filter.transactionTypes![index].label!.toLowerCase().trim()
                                    ? EdgeInsets.only(left: 45, right: 45)
                                    : EdgeInsets.only(left: 15, right: 15),

                                alignment: Alignment.center,
                                decoration:
                                controller.transactionTaber.toLowerCase().trim()==controller.filter.transactionTypes![index].label!.toLowerCase().trim()
                                    ? BoxDecoration(
                                  border: Border.all(
                                    color: Color(0xffC3C3C3),
                                  ),
                                  color: AppColors.charcoalGrayColor
                                      .withAlpha(20),
                                  borderRadius: BorderRadius.circular(25),
                                )
                                    : null,
                                child: AppText(
                                  text: controller.filter.transactionTypes?[index].label??"",
                                  style: AppTextStyle.medium,
                                  textSize: 13.0,
                                ),
                              ),
                            );
                          },    separatorBuilder: (_, __) => SizedBox(width: requestCall.length*1),

                        ),
                      ),
                    ),
                    commonVerticalSpace(0.03),
                !controller.selectResidential?    CommercialFilterPage(controller: controller, name: ""):
                    controller.selectResidential==true &&controller.transactionTaber=="Sold"
                        ? SoldBuildingFilterPage(
                          controller: controller,
                          name: "",
                        ): ForSaleFilterPage(controller: controller, name: "")
                    // ,
                  ],
                ),
          ),
        ),
      ),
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

  Widget _buildActionButtons(BuildContext context) {
    return SizedBox(
      width: double.maxFinite,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          commonVerticalSpace(0.02),
          Consumer<FilterBuildingController>(
            builder:
                (context, controller, child) => Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,

                  children: [
                    SizedBox(
                      width: MediaQuery.of(context).size.width * 0.35,
                      height: 45,
                      child: ElevatedButton(
                        onPressed: () {
                          controller.resetFilter();
                        },
                        child: Text(
                          "Clear",
                          style: Theme.of(
                            context,
                          ).elevatedButtonTheme.style?.textStyle?.resolve({}),
                        ),
                      ),
                    ),
                    SizedBox(
                      width: MediaQuery.of(context).size.width * 0.35,
                      height: 45,
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.pop(context, {
                            "maxPrice":
                            controller.maxPriceController.text.isEmpty?0.0:
                            controller.maxPrice,
                            "minPrice":
                            controller.minPriceController.text.isEmpty?0.0:
                            controller.minPrice,
                            "bedRooms": controller.selectBedrooms,
                            "Bathrooms": controller.selectBathrooms,
                            "minSquare":
                            controller.minSquareController.text.isEmpty?0.0:
                            controller.minSquare,
                            "maxSquare":

                            controller.maxSquareController.text.isEmpty?0.0:
                            controller.maxSquare,
                            "buildingType": controller.buildingType,
                            "maxMaintenance":
                                controller.maintenanceFeeMMonthlyMin,
                            "minMaintenance":
                                controller.maintenanceFeeMonthlyMax,
                            "minYearBuilt": controller.yearlyBuildMin,
                            "maxYearBuilt": controller.yearlyBuildMax,
                            "minStoreys": controller.storeysMin,
                            "maxStoreys": controller.storeysMax,
                            "viewProperty": controller.selectViewPropertyList,
                            "included": controller.selectIncludedList,
                            "minLandSize": controller.selectMinLandSize,
                            "maxLandSize": controller.selectMaxLandSize,
                            "ownerShipType": controller.selectOwnerShipType,
                            "propertyTaxYearlyMin":
                                controller.propertyTaxYearlyMin,
                            "propertyTaxYearlyMax":
                                controller.propertyTaxYearlyMax,
                            "selectPropertyName":
                          controller.selectPropertyName,
                            "bedRoomsName":controller.selectBedrooms,
                            "bathRoomsName": controller.selectBathrooms,
                            "ListingDetail":controller.selectListingDetail,
                            "transactionType":controller.transactionTaber,
                            "selectSoldLast":controller.selectSoldLast,
                            "buildSized":controller.buildingSize,
                            "keywords":controller.searchController.text,
                          });
                        },
                        child: Text(
                          "Submit",
                          style: Theme.of(
                            context,
                          ).elevatedButtonTheme.style?.textStyle?.resolve({}),
                        ),
                      ),
                    ),
                  ],
                ),
          ),
          commonVerticalSpace(0.02),
        ],
      ),
    );
  }
}
