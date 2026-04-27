import 'AppUtils/app_export_file.dart';

class CommonGridViewItem extends StatelessWidget {
  final String price, location;
  final bool like;
  final int totalNumberBed;
  final int totalNumberBathRoom;
  final String squareFeet;
  final String imageUrl;
  final VoidCallback onCLick;
  const CommonGridViewItem({
    super.key,
    required this.price,
    required this.location,
    required this.like,
    required this.totalNumberBed,
    required this.totalNumberBathRoom,
    required this.squareFeet,
    required this.imageUrl,
    required  this.onCLick,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onCLick,
      child: Container(
        padding: const EdgeInsets.all(7),
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              blurRadius: 5,
              offset: Offset(0, 0),
              color: AppColors.charcoalGrayColor.withAlpha(35),
            ),
            BoxShadow(
              blurRadius: 5,
              offset: Offset(-5, -5),
              color: AppColors.charcoalGrayColor.withAlpha(35),
            ),
          ],
          color: Theme.of(context).colorScheme.onPrimaryContainer,
        ),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              height: 110,
              clipBehavior: Clip.antiAliasWithSaveLayer,
              decoration: BoxDecoration(borderRadius: BorderRadius.circular(5)),
              child: NetworkImageWidget(
                firstName:
                    "https://as2.ftcdn.net/jpg/02/44/43/69/1000_F_244436923_vkMe10KKKiw5bjhZeRDT05moxWcPpdmb.jpg",
                imageUrl:
                imageUrl,
                lastName: "l",
                fit: BoxFit.cover,
              ),
            ),
            commonVerticalSpace(0.01),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                AppText(text: price, style: AppTextStyle.medium, textSize: 18.0),

                GestureDetector(
                  onTap: () {},
                  child: SvgPicture.asset(
                    AssetsImage.likedSvgIcon,
                    height: 20.0,
                    width: 20.0,
                    allowDrawingOutsideViewBox: true,
                    color: like == true ? AppColors.redColor : null,
                  ),
                ),
              ],
            ),
            commonVerticalSpace(0.008),
            SizedBox(
              width: MediaQuery.of(context).size.width / 3,
              child: AppText(
                text: location,
                style: AppTextStyle.regular,
                textSize: 12.0,
                lineHeight: 1.4,
                overflow: TextOverflow.fade,
                maxlines: 1,
              ),
            ),
            commonVerticalSpace(0.008),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                displayTextRow(AssetsImage.bedSvgIcon, "$totalNumberBed Beds"),
                commonHorizontalSpace(0.01),
                displayTextRow(
                  AssetsImage.bathSvgIcon,
                  "$totalNumberBathRoom Baths",
                ),
              ],
            ),
            commonVerticalSpace(0.008),
            Row(children: [displayTextRow(AssetsImage.areaSvgIcon, squareFeet)]),
          ],
        ),
      ),
    );
  }
}
