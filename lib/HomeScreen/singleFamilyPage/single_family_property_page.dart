import '../../AppUtils/app_export_file.dart';

class SingleFamilyPropertyPage extends StatelessWidget {
  HomeDetailProvider detailProvider;

  SingleFamilyPropertyPage({required this.detailProvider, super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppText(
          text: "Property Summary",
          lineHeight: 1.8,
          textSize: 17.0,
          style: AppTextStyle.medium,
        ),

        commonVerticalSpace(0.01),
        ListView.builder(
          shrinkWrap: true,
          padding: EdgeInsets.zero,
          physics: NeverScrollableScrollPhysics(),
          itemCount: detailProvider.propertyElement.length,
          itemBuilder: (context, index) {
            final key = detailProvider.propertyElement.keys.elementAt(index);
            final value = detailProvider.propertyElement[key];
            return displayPropertyValue(key, value);
          },
        ),
      ],
    );
  }
}

Row displayPropertyValue(String heading, String value) {
  return Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Expanded(
        child: AppText(
          text: heading,
          lineHeight: 1.5,
          textSize: 14.0,
          color:
              Theme.of(
                navigatorGlobalKey.currentState!.context,
              ).textTheme.headlineMedium!.color,
          // color: AppColors.charcoalGrayColor,
          style: AppTextStyle.regular,
        ),
      ),
      Expanded(
        flex: 1,
        child: AppText(
          text: value,
          lineHeight: 1.5,
          textSize: 14.0,
          style: AppTextStyle.medium,
        ),
      ),

      commonVerticalSpace(0.03),
    ],
  );
}
