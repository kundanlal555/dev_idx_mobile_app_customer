import '../AppUtils/app_export_file.dart';
import '../CommonWidget/common_no_record_widget.dart';
import '../ShinnerLoader/liked_loading_item.dart';
import 'Controller/favourite_item_controller.dart';

class FavouriteItemPage extends StatelessWidget {
  const FavouriteItemPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: customAppBar(title: "Liked"),
      body: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Consumer<FavouriteItemController>(
          builder: (context, favouriteController, child) {
            if (favouriteController.loading) {
              return const LikedLoadingItem();
            } else if (favouriteController.favouriteList.isEmpty) {
              return NoRecordFoundWidget(
                onCLick: () => favouriteController.refresh(),
                subTitle: "Add items to your favorites to see them here",
                title: "No favorites yet!",
              );
            }

            return RefreshIndicator(
              onRefresh: () => favouriteController.refresh(),
              child: ListView.builder(
                controller: favouriteController.scrollController,
                padding: EdgeInsets.zero,

                itemCount: favouriteController.favouriteList.length +
              (favouriteController.hasMore && !favouriteController.favouriteList.isEmpty ? 1 : 0),
                itemBuilder: (context, index) {
                  // Load more trigger
                  if (index == favouriteController.favouriteList.length)
                  {  // favouriteController.loadMore();
                    return LikedLoadingItem();
                  }

                  return InkWell(
                    onTap:
                        () => Navigator.pushNamed(
                          context,
                          dashboardItemDetailRoute,
                          arguments: {
                            "propertyType":
                                favouriteController
                                    .favouriteList[index]
                                    .propertyType,
                            "buildingPrice":
                                favouriteController.favouriteList[index].price,
                            "numberOfBathRoom":
                                favouriteController.favouriteList[index].baths,
                            "numberOfBedRoom":
                                favouriteController.favouriteList[index].beds,
                            "numberOfArea": "",
                            "index": index,
                            "address":
                                favouriteController
                                    .favouriteList[index]
                                    .address,
                            "postTime":
                                calculateDaysBetween(
                                  favouriteController
                                          .favouriteList[index]
                                          .listedDate ??
                                      DateTime.now(),
                                ).toString(),

                            "isLike":
                                favouriteController.favouriteList[index].like,
                            "description":
                                favouriteController
                                    .favouriteList[index]
                                    .description ??
                                "",
                            "propertyId":
                                favouriteController.favouriteList[index].id
                                    .toString(),
                            "propertyList":
                                favouriteController.favouriteList[index],
                            "mls":
                                favouriteController
                                    .favouriteList[index]
                                    .mlmNumber,
                            "status":
                                favouriteController
                                    .favouriteList[index]
                                    .standardStatus,
                            "threeViewMedia":
                            favouriteController.favouriteList[index].threeViewMedia??[],
                            "videoMedia":
                            favouriteController.favouriteList[index].videoMedia??[],
                            "buildingMedia":
                            favouriteController.favouriteList[index].imageMedia,
                          },
                        ),
                    child: Padding(
                      padding: const EdgeInsets.all(4.0),
                      child: Container(
                        decoration: BoxDecoration(
                          color:
                              Theme.of(context).colorScheme.onPrimaryContainer,
                          borderRadius: BorderRadius.circular(10),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.grey.withOpacity(0.2),
                              spreadRadius: 2,
                              blurRadius: 2,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Row(
                          spacing: 8,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Image Container (unchanged)
                            Container(
                              width: 160,
                              height: 140,
                              margin: const EdgeInsets.all(5),
                              clipBehavior: Clip.antiAliasWithSaveLayer,
                              decoration: const BoxDecoration(
                                borderRadius: BorderRadius.all(
                                  Radius.circular(5),
                                ),
                              ),
                              child: NetworkImageWidget(
                                lastName: "",
                                firstName: "",
                                imageUrl:
                                    favouriteController
                                                .favouriteList[index]
                                                .media
                                                ?.isNotEmpty ==
                                            true
                                        ? favouriteController
                                                .favouriteList[index]
                                                .media![0]
                                                .mediaUrl ??
                                            ""
                                        : "",
                                fit: BoxFit.contain,
                                errorWidget: Container(
                                  width: 160,
                                  height: 120,
                                  decoration: BoxDecoration(
                                    color:
                                        Theme.of(
                                          context,
                                        ).scaffoldBackgroundColor,
                                    borderRadius: const BorderRadius.all(
                                      Radius.circular(5),
                                    ),
                                  ),
                                  clipBehavior: Clip.antiAliasWithSaveLayer,
                                  child: Image.asset(
                                    AssetsImage.noImageFount,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              ),
                            ),

                            // Details Column
                            Expanded(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.start,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  commonVerticalSpace(0.01),

                                  // Like Button
                                  Padding(
                                    padding: const EdgeInsets.only(
                                      right: 15,
                                      top: 4,
                                    ),
                                    child: InkWell(
                                      onTap:
                                          () => favouriteController.setLikeAPI(
                                            favouriteController
                                                .favouriteList[index]
                                                .id
                                                .toString(),
                                            index,
                                          ),
                                      child: Align(
                                        alignment: Alignment.topRight,
                                        child:
                                            favouriteController
                                                        .favouriteList[index]
                                                        .like ==
                                                    true
                                                ? SvgPicture.asset(
                                                  AssetsImage.likedSvgIcon,
                                                  height: 20.0,
                                                  width: 20.0,
                                                  color: AppColors.redColor,
                                                  allowDrawingOutsideViewBox:
                                                      true,
                                                )
                                                : SvgPicture.asset(
                                                  AssetsImage
                                                      .likedOutlinedSvgIcon,
                                                  height: 20.0,
                                                  width: 20.0,
                                                  allowDrawingOutsideViewBox:
                                                      true,
                                                  color:
                                                      Theme.of(
                                                        context,
                                                      ).iconTheme.color,
                                                ),
                                      ),
                                    ),
                                  ),

                                  // Price
                                  AppText(
                                    text:
                                        "\$${favouriteController.favouriteList[index].price}",
                                    style: AppTextStyle.medium,
                                    textSize: 16.0,
                                  ),
                                  commonVerticalSpace(0.01),

                                  // Beds/Baths/Area Row
                                  if (!(favouriteController
                                              .favouriteList[index]
                                              .baths ==
                                          0 &&
                                      favouriteController
                                              .favouriteList[index]
                                              .beds ==
                                          0 &&
                                      favouriteController
                                              .favouriteList[index]
                                              .squareFootageMin ==
                                          null))
                                    Row(
                                      children: [
                                        if (favouriteController
                                                .favouriteList[index]
                                                .beds !=
                                            0)
                                          displayFavouriteItem(
                                            AssetsImage.bedSvgIcon,
                                            "${favouriteController.favouriteList[index].beds}",
                                          ),

                                        if (favouriteController
                                                .favouriteList[index]
                                                .baths !=
                                            0)
                                          displayFavouriteItem(
                                            AssetsImage.bathSvgIcon,
                                            "${favouriteController.favouriteList[index].baths}",
                                          ),

                                        if (favouriteController
                                                .favouriteList[index]
                                                .squareFootageMin !=
                                            null)
                                          displayFavouriteItem(
                                            AssetsImage.areaSvgIcon,
                                            "${favouriteController.favouriteList[index].squareFootageMin} sqft",
                                          ),
                                      ],
                                    ),

                                  commonVerticalSpace(0.01),
                                  AppText(
                                    text:
                                        "${favouriteController.favouriteList[index].address}",
                                    style: AppTextStyle.regular,
                                    textSize: 12.5,
                                    lineHeight: 1.3,
                                  ),
                                  commonVerticalSpace(0.02),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            );
          },
        ),
      ),
    );
  }
}

Widget displayFavouriteItem(String imageIcon, String value) {
  return Padding(
    padding: EdgeInsets.only(right: 8.0),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SvgPicture.asset(
          imageIcon,
          height: 15.0,
          width: 15.0,
          color:
              Theme.of(
                navigatorGlobalKey.currentState!.context,
              ).iconTheme.color,
        ),
        SizedBox(width: 4.0),
        AppText(text: value, style: AppTextStyle.medium, textSize: 12.0),
      ],
    ),
  );
}
