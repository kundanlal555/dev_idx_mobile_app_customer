import 'app_export_file.dart';

AppText displayFilterHeading(String heading) {
  return AppText(
    text: heading,
    textSize: 16.0,
    style: AppTextStyle.medium,
    color: AppColors.charcoalGrayLightColor,
  );
}


AppText displayDropDownText(String value)
{
  return AppText(
    textSize: 16.0,
    text: value,
    overflow: TextOverflow.ellipsis,
    maxlines: 1,
    lineHeight: 1.2,
  );
}
