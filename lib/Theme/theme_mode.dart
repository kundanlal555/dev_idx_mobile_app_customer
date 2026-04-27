import 'package:flutter/material.dart';
import '../../AppUtils/app_constant.dart';

import '../AppUtils/app_colors.dart';
import '../AppUtils/app_style.dart';

var colorLightScheme = ColorSchemes.lightCodeColorScheme;

class ColorSchemes {
  static final lightCodeColorScheme = ColorScheme.light(
    primary: AppColors.darkBlueColor,
    secondaryContainer: AppColors.whiteTaberColor,
    primaryContainer: AppColors.whiteColor,
    onPrimaryContainer: AppColors.whiteColor,
    outline: AppColors.blackColor,
    brightness: Brightness.light,

    //0xffF8F8F8
    onSecondary: AppColors.whiteTaberColor,
    onPrimary: Color(0xffC3C3C3).withAlpha(50),
    tertiaryContainer: Color(0xffE0E0E0),
    onSecondaryContainer: AppColors.whiteColor,
    surface: AppColors.whiteColor,
    onSurface: AppColors.gray20Color,
    surfaceContainer: AppColors.lightSearchBackgroundColor.withAlpha(60),
    onTertiaryContainer: AppColors.blackColor,
    onSecondaryFixed: AppColors.profileSettingBackgroundWhiteColor,
    onPrimaryFixed: Color(0xffA0A0A0),
    secondaryFixed: AppColors.backgroundChatLightMode,
    onSurfaceVariant: Color(0xffF7F5F5),
  );

  static final darkCodeColorScheme = ColorScheme.light(
    primary: AppColors.darkBlueColor,
    secondaryContainer: AppColors.blackColor,
    primaryContainer: AppColors.darkGrayColor,
    onPrimaryContainer: AppColors.buttonBlackColor,
    outline: AppColors.blackColor,
    onSecondary: AppColors.darkGrayColor,
    onPrimary: AppColors.blackColor,
    tertiaryContainer: AppColors.darkGrayColor,
    onSecondaryContainer: AppColors.transparentColor,
    surface: AppColors.darkGrayColor,
    onSurface: AppColors.whiteColor,
    surfaceContainer: AppColors.buttonBlackColor,
    onTertiaryContainer: AppColors.whiteColor,
    onSecondaryFixed: AppColors.profileSettingBackgroundDarkerColor,
    onPrimaryFixed: Color(0xffA0A0A0),
      secondaryFixed: AppColors.blackColor,
    onSurfaceVariant: Color(0xff222222),
    brightness: Brightness.dark,
  );
}

final ThemeData lightTheme = ThemeData(
  colorScheme: ColorSchemes.lightCodeColorScheme,
  brightness: Brightness.light,
  scaffoldBackgroundColor: AppColors.whiteColor,
  primaryColorDark: AppColors.charcoalGrayColor,
  useMaterial3: true,
  iconTheme: IconThemeData(color: AppColors.blackColor),
  primaryColor: AppColors.redColor,
  visualDensity: VisualDensity.standard,
  appBarTheme: AppBarTheme(
    scrolledUnderElevation: 0,
    centerTitle: true,
    backgroundColor: AppColors.whiteColor,
    //Color(0xff1e1e1e)
    titleTextStyle: TextStyle(color: AppColors.blackColor),
    // Ensure the AppBar is white

    // Dark text color on AppBar
    elevation: 0,
  ),

  tabBarTheme: TabBarThemeData(
    indicatorColor: AppColors.charcoalGrayColor
        .withAlpha(20)
  ),

  textTheme: TextTheme(
    titleLarge: TextStyle(color: AppColors.blackColor, fontSize: 18.0),

    titleMedium: TextStyle(
      color: AppColors.blackColor,
      fontFamily: fontfamily,
      fontWeight: FontWeight.w500,
      fontSize: 18.0,
      overflow: TextOverflow.ellipsis,
    ),
    bodyMedium: TextStyle(color: AppColors.grayTextColor),
    labelMedium: TextStyle(color: AppColors.grayLightTextColor),
    displayMedium: TextStyle(color: AppColors.blackColor),
    labelLarge: TextStyle(color: AppColors.charcoalGrayColor),
    displaySmall: TextStyle(color: AppColors.lightLittleGray),
    bodySmall: TextStyle(color: AppColors.charcoalGrayColor),
    headlineMedium: TextStyle(color: AppColors.blackColor),
    bodyLarge: TextStyle(color: AppColors.whiteColor),
  ),
  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: AppColors.textControllerLightColor,

  ),
  bottomSheetTheme: BottomSheetThemeData(
    backgroundColor:

    Color(0xfff4f4f4),
    surfaceTintColor:AppColors.whiteColor,


  ),
  // checkboxTheme: CheckboxThemeData(
  //   fillColor: WidgetStateProperty.all(AppColors.transparentColor),
  //   checkColor: WidgetStateProperty.all(AppColors.blackColor),
  //
  //   shape: RoundedRectangleBorder(
  //     borderRadius: BorderRadius.circular(5.0),
  //     side: BorderSide(width: 0.4, color: AppColors.grayTextColor),
  //   ),
  // ),
  checkboxTheme: CheckboxThemeData(
    fillColor: WidgetStateProperty.resolveWith<Color>((states) {
      if (states.contains(WidgetState.selected)) {
        return Colors.black; // Fill color when selected
      }
      return AppColors.transparentColor; // Fill color when unselected
    }),
    checkColor: WidgetStateProperty.all(AppColors.whiteColor),

    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(5.0),
      side: BorderSide(
        width: 0.4,
        color: AppColors.grayTextColor, // Default border color
      ),
    ),
    side: WidgetStateBorderSide.resolveWith((states) {
      if (states.contains(WidgetState.selected)) {
        return BorderSide(
          color: Colors.white,
          width: 1.5,
        ); // Border color when selected
      }
      return BorderSide(
        color: AppColors.grayTextColor,
        width: 0.4,
      ); // Unselected border color
    }),
  ),

  outlinedButtonTheme: OutlinedButtonThemeData(
    style: ButtonStyle(
      iconColor: WidgetStateProperty.all(AppColors.blackColor),
      side: WidgetStateProperty.resolveWith<BorderSide>((_) {
        return BorderSide(color: AppColors.outLineGrayColor400);
      }),

      shape: WidgetStateProperty.resolveWith<OutlinedBorder>((_) {
        return RoundedRectangleBorder(borderRadius: BorderRadius.circular(8));
      }),
      backgroundColor: WidgetStateProperty.all(AppColors.whiteColor),
    ),
  ),
  expansionTileTheme: ExpansionTileThemeData(
    backgroundColor: Color(0xffF7F7F7),
    textColor: AppColors.blackColor,
    iconColor: AppColors.charcoalGrayColor,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
  ),
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ButtonStyle(
      textStyle: WidgetStateProperty.resolveWith<TextStyle>((_) {
        return TextStyle(
          color: AppColors.whiteColor,
          fontFamily: fontfamily,
          fontWeight: FontWeight.w500,
          fontSize: 18.0,
          overflow: TextOverflow.ellipsis,
        );
      }),
      foregroundColor: WidgetStateProperty.all(AppColors.blackColor),
      side: WidgetStateProperty.resolveWith<BorderSide>((_) {
        return BorderSide(color: AppColors.outLineGrayColor400);
      }),

      shape: WidgetStateProperty.resolveWith<OutlinedBorder>((_) {
        return RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppStyle.borderRadiusButton),
        );
      }),
      backgroundColor: WidgetStateProperty.all(AppColors.blackColor),
    ),
  ),
  switchTheme: SwitchThemeData(
    trackOutlineColor: WidgetStateColor.resolveWith((states) {
      if (states.contains(WidgetState.selected)) {
        return AppColors.transparentColor;
      }
      return AppColors.grayColor2;
    }),
    thumbColor: WidgetStateColor.resolveWith((states) {
      if (states.contains(WidgetState.selected)) {
        return AppColors.whiteColor;
      }
      return AppColors.grayColor2;
    }),
    // Customizing thumb color
    trackColor: WidgetStateColor.resolveWith((states) {
      if (states.contains(WidgetState.selected)) {
        return AppColors.greenColor;
      }
      return AppColors.whiteColor;
    }),
    // WidgetStateProperty.all(
    //     AppColors.grayColor400), // Customizing track color
  ),
  radioTheme: RadioThemeData(
    fillColor: WidgetStateColor.resolveWith((states) {
      if (states.contains(WidgetState.selected)) {
        return AppColors.redColor;
      }
      return AppColors.charcoalGrayColor;
    }),
    overlayColor: WidgetStateColor.resolveWith((states) {
      if (states.contains(WidgetState.selected)) {
        return AppColors.redColor;
      }
      return AppColors.charcoalGrayColor;
    }),
  ),
  bottomNavigationBarTheme: BottomNavigationBarThemeData(
    // padding: EdgeInsets.zero,
    backgroundColor: AppColors.whiteColor,
    selectedIconTheme: IconThemeData(color: AppColors.redColor),
    unselectedIconTheme: IconThemeData(color: AppColors.charcoalGrayColor),

    // elevation: 20,
    // height: 50,
    // shadowColor: Color(0xff000000),
  ),
  dividerTheme: DividerThemeData(
    color: AppColors.gray20Color.withAlpha(50),
    thickness: 0.5,

    // color:
    // Theme.of(
    //   context,
    // ).dividerTheme.color,
  ),
);

final ThemeData darkTheme = ThemeData(
  colorScheme: ColorSchemes.darkCodeColorScheme,
  brightness: Brightness.dark,
  scaffoldBackgroundColor: AppColors.blackColor,
  primaryColorDark: AppColors.blackColor,
  useMaterial3: true,
  primaryColor: AppColors.redColor,
  visualDensity: VisualDensity.standard,
  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: AppColors.textControllerDarkColor,
  ),
 bottomSheetTheme: BottomSheetThemeData(
   backgroundColor:

    Color(0xff171717),
   surfaceTintColor:  Color(0xff242626),
 ),

  tabBarTheme: TabBarThemeData(
    indicatorColor: Color(0xff171717)
  ),
  appBarTheme: AppBarTheme(
    scrolledUnderElevation: 0,
    centerTitle: true,
    backgroundColor: AppColors.backgroundDarkColor,

    titleTextStyle: TextStyle(color: AppColors.whiteColor),
    // Ensure the AppBar is white

    // Dark text color on AppBar
    elevation: 0,
  ),
  expansionTileTheme: ExpansionTileThemeData(
    backgroundColor: AppColors.darkGrayColor,
    textColor: AppColors.whiteColor,
    iconColor: AppColors.whiteColor,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
  ),
  textTheme: TextTheme(
    titleLarge: TextStyle(color: AppColors.whiteColor, fontSize: 18.0),

    titleMedium: TextStyle(
      color: AppColors.whiteColor,
      fontFamily: fontfamily,
      fontWeight: FontWeight.w500,
      fontSize: 18.0,
      overflow: TextOverflow.ellipsis,
    ),
    labelLarge: TextStyle(color: AppColors.whiteColor),
    bodyMedium: TextStyle(color: AppColors.whiteColor),
    labelMedium: TextStyle(color: AppColors.grayLightTextColor),
    displayMedium: TextStyle(color: AppColors.whiteColor),
    displaySmall: TextStyle(color: Color(0xFF6B6B6B)),
    displayLarge: TextStyle(color: AppColors.whiteColor),
    bodySmall: TextStyle(color: AppColors.charcoalGrayLightColor),
    headlineMedium: TextStyle(color: Color(0xffA4A4A4)),
    bodyLarge: TextStyle(color: AppColors.buttonBlackColor),
  ),
  timePickerTheme: TimePickerThemeData(
    backgroundColor: AppColors.gray20Color,
    hourMinuteTextColor: Colors.white,
    dayPeriodTextColor: Colors.white,
    entryModeIconColor: Colors.white,
    dialHandColor: Colors.white,
    dialTextColor: Colors.white,
    helpTextStyle: const TextStyle(color: Colors.white),
  ),
  iconTheme: IconThemeData(color: AppColors.whiteColor),

  outlinedButtonTheme: OutlinedButtonThemeData(
    style: ButtonStyle(
      iconColor: WidgetStateProperty.all(AppColors.blackColor),
      side: WidgetStateProperty.resolveWith<BorderSide>((_) {
        return BorderSide(color: AppColors.outLineGrayColor400);
      }),

      shape: WidgetStateProperty.resolveWith<OutlinedBorder>((_) {
        return RoundedRectangleBorder(borderRadius: BorderRadius.circular(8));
      }),
      backgroundColor: WidgetStateProperty.all(AppColors.whiteColor),
    ),
  ),

  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ButtonStyle(
      textStyle: WidgetStateProperty.resolveWith<TextStyle>((_) {
        return TextStyle(
          color: AppColors.blackColor,
          fontFamily: fontfamily,
          fontWeight: FontWeight.w500,
          fontSize: 18.0,
          overflow: TextOverflow.ellipsis,
        );
      }),
      foregroundColor: WidgetStateProperty.all(AppColors.whiteColor),
      side: WidgetStateProperty.resolveWith<BorderSide>((_) {
        return BorderSide(color: AppColors.whiteColor);
      }),

      shape: WidgetStateProperty.resolveWith<OutlinedBorder>((_) {
        return RoundedRectangleBorder(borderRadius: BorderRadius.circular(8));
      }),
      backgroundColor: WidgetStateProperty.all(AppColors.whiteColor),
    ),
  ),

  checkboxTheme: CheckboxThemeData(
    fillColor: WidgetStateProperty.all(AppColors.whiteColor),
    checkColor: WidgetStateProperty.all(AppColors.blackColor),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5.0)),
  ),
  switchTheme: SwitchThemeData(
    trackOutlineColor: WidgetStateColor.resolveWith((states) {
      if (states.contains(WidgetState.selected)) {
        return AppColors.transparentColor;
      }
      return AppColors.grayColor2;
    }),
    thumbColor: WidgetStateColor.resolveWith((states) {
      if (states.contains(WidgetState.selected)) {
        return AppColors.whiteColor;
      }
      return AppColors.grayColor2;
    }),
    // Customizing thumb color
    trackColor: WidgetStateColor.resolveWith((states) {
      if (states.contains(WidgetState.selected)) {
        return AppColors.greenColor;
      }
      return AppColors.whiteColor;
    }),
    // WidgetStateProperty.all(
    //     AppColors.grayColor400), // Customizing track color
  ),
  radioTheme: RadioThemeData(
    fillColor: WidgetStateColor.resolveWith((states) {
      if (states.contains(WidgetState.selected)) {
        return AppColors.redColor;
      }
      return AppColors.charcoalGrayColor;
    }),
    overlayColor: WidgetStateColor.resolveWith((states) {
      if (states.contains(WidgetState.selected)) {
        return AppColors.redColor;
      }
      return AppColors.charcoalGrayColor;
    }),
  ),
  bottomNavigationBarTheme: BottomNavigationBarThemeData(
    // padding: EdgeInsets.zero,
    backgroundColor: Color(0xff121118),

    ///AppColors.darkGrayColor,
    selectedIconTheme: IconThemeData(color: AppColors.redColor),
    unselectedIconTheme: IconThemeData(color: AppColors.whiteColor),
    // elevation: 20,
    // height: 50,

    // shadowColor: Color(0xff000000),
  ),
  dividerTheme: DividerThemeData(color: AppColors.gray600Color, thickness: 0.5),

  dropdownMenuTheme: DropdownMenuThemeData(),
);

///WidgetStateColor.resolveWith((states) {
//       if (states.contains(WidgetState.selected)) {
//         return AppColors.whiteColor;
//       }
//       return AppColors.whiteColor;
//     }),
