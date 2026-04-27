import 'package:cached_network_image/cached_network_image.dart';

import '../AppUtils/app_export_file.dart';
import '../property_tour_web_view.dart';
import 'image_gallery_component.dart';

class GalleryViewPage extends StatelessWidget {
  const GalleryViewPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: customAppBar(title: "Gallery"),
      body: Padding(
        padding: EdgeInsets.only(left: 10, right: 10),
        child: SingleChildScrollView(
          child: Consumer<GalleryViewController>(
            builder:
                (context, galleryProvider, child) => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    commonVerticalSpace(0.02),
                    SizedBox(
                      width: double.infinity,
                      height: 40,
                      child: ListView.builder(
                        padding: EdgeInsets.zero,
                        itemCount: galleryTaber.length,
                        scrollDirection: Axis.horizontal,
                        itemBuilder: (BuildContext context, int index) {
                          return GestureDetector(
                            onTap: () {
                              galleryProvider.setTaberValue(index);
                            },
                            child: Container(
                              width: 70,
                              margin: EdgeInsets.all(5),
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color:
                                    Theme.of(context).scaffoldBackgroundColor,
                                borderRadius: BorderRadius.circular(11),
                                border:
                                    galleryProvider.galleryTaber == index
                                        ? Border.all(
                                          color:
                                              Theme.of(
                                                context,
                                              ).textTheme.titleLarge!.color!,
                                        )
                                        : null,
                              ),
                              // padding: EdgeInsets.all(10),
                              child: AppText(
                                text: galleryTaber[index],
                                textSize: 14.0,
                                color:
                                    Theme.of(
                                      context,
                                    ).textTheme.titleLarge!.color,
                                style: AppTextStyle.medium,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    commonVerticalSpace(0.02),
                    Container(
                      padding: EdgeInsets.only(left: 10, right: 10),
                      decoration: BoxDecoration(
                        color:
                            Theme.of(
                              navigatorGlobalKey.currentState!.context,
                            ).scaffoldBackgroundColor,

                        // Color(0xFFF7F7F7),
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          commonVerticalSpace(0.01),
                          AppText(
                            text: galleryTaber[galleryProvider.galleryTaber],
                            style: AppTextStyle.medium,
                            textSize: 20.0,
                          ),
                          galleryProvider
                                  .galleryImageVideo[galleryProvider
                                      .galleryTaber]!
                                  .isEmpty
                              ? commonVerticalSpace(0.2)
                              : commonVerticalSpace(0.01),
                          galleryProvider
                                  .galleryImageVideo[galleryProvider
                                      .galleryTaber]!
                                  .isEmpty
                              ? Center(
                                child: AppText(
                                  text:
                                      "No Record ${galleryTaber[galleryProvider.galleryTaber]}",
                                  style: AppTextStyle.medium,
                                  textSize: 20.0,
                                ),
                              )
                              : ImageGalleryComponent(
                                galleryProvider: galleryProvider,
                              ),

                        ],
                      ),
                    ),
                  ],
                ),
          ),
        ),
      ),
    );
  }
}
