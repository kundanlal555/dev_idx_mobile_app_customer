import '../AppUtils/app_export_file.dart';
import '../call_notification_service.dart';

class ThemePage extends StatelessWidget {
  const ThemePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.onSecondaryFixed,
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(kToolbarHeight),
        child: Container(
          width: double.infinity,

          decoration: BoxDecoration(
            color:
                Theme.of(
                  navigatorGlobalKey.currentState!.context,
                ).appBarTheme.backgroundColor,
            // boxShadow: [
            //   BoxShadow(
            //     color: AppColors.charcoalGrayColor.withAlpha(35),
            //     offset: Offset(0, 4),
            //     blurRadius: 4.0,
            //   ),
            // ],
          ),

          child: Padding(
            padding: const EdgeInsets.only(left: 15),
            child: AppBar(
              centerTitle: true,
              leadingWidth: 35,
              leading: Consumer<ThemeModeController>(
                builder: (context, provider, child) {
                  return GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      curve: Curves.easeInOut,
                      padding: const EdgeInsets.only(left: 5),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color:
                            provider.index == 1
                                ? AppColors.blackColor
                                : Colors.transparent,
                      ),
                      child: Icon(
                        Icons.arrow_back_ios,
                        size: 16,
                        color: Theme.of(context).iconTheme.color,
                      ),
                    ),
                  );
                },
              ),

              // leading: Consumer<ThemeModeController>(
              //   builder: (context, provider, child) {
              //     return GestureDetector(
              //       onTap: () => Navigator.pop(context),
              //       child: TweenAnimationBuilder<Color?>(
              //         duration: const Duration(milliseconds: 200),
              //         curve:Curves.elasticInOut ,
              //         tween: ColorTween(
              //           end: provider.index != 1
              //               ? Colors.transparent
              //               : AppColors.blackColor,
              //         ),
              //         builder: (context, color, child) {
              //           return Container(
              //             padding: const EdgeInsets.only(left: 5),
              //             decoration: BoxDecoration(
              //               shape: BoxShape.circle,
              //               color: color,
              //             ),
              //             child: child,
              //           );
              //         },
              //         child: Icon(
              //           Icons.arrow_back_ios,
              //           size: 15,
              //           color: Theme.of(context).iconTheme.color,
              //         ),
              //       ),
              //     );
              //   },
              // ),
              elevation: 0,
              title: Padding(
                padding: const EdgeInsets.only(right: 15),
                child: AppText(
                  text: "Theme",
                  style: AppTextStyle.medium,
                  textSize: 18.0,
                  color:
                      Theme.of(
                        navigatorGlobalKey.currentState!.context,
                      ).appBarTheme.titleTextStyle!.color,
                ),
              ),
            ),
          ),
        ),
      ),

      body: Padding(
        padding: EdgeInsets.all(14),

        child: Center(
          child: Consumer<ThemeModeController>(
            builder:
                (context, provider, child) => Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: ListView.separated(
                        padding: EdgeInsets.zero,
                        itemCount: 3,
                        itemBuilder: (BuildContext context, int index) {
                          return ListTile(
                            contentPadding: EdgeInsets.zero,
                            onTap: () {},
                            leading: Container(
                              width: 38,
                              height: 38,
                              margin: EdgeInsets.only(left: 10, right: 10),
                              decoration: BoxDecoration(
                                shape: BoxShape.rectangle,
                                // color: Theme.of(context).primaryColor,
                                borderRadius: BorderRadius.circular(12),
                              ),

                              child: Icon(
                                provider.themeIcons[index],
                                color: Theme.of(context).iconTheme.color,
                              ),
                            ),
                            title: AppText(
                              text: provider.themeTitles[index],

                              textSize: 16.0,
                              style: AppTextStyle.regular,
                              lineHeight: 1.5,
                            ),
                            trailing: SizedBox(
                              width: 100,
                              height: 100,
                              child: AnimatedSwitcher(
                                duration: Duration(microseconds: 500),
                                child: Switch(
                                  // key: ValueKey<bool>(provider.themeValue),
                                  // A key to trigger animation on state change
                                  value: index == provider.index ? true : false,
                                  onChanged: (value) {
                                    provider.setIndex(index);
                                  },
                                ),
                              ),
                            ),
                          );
                        },
                        separatorBuilder: (BuildContext context, int index) {
                          return Divider();
                        },
                      ),
                    ),

                    // commonVerticalSpace(0.01),
                    // Divider(thickness: 2.0),
                    // commonVerticalSpace(0.01),
                    // Row(
                    //   mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    //   children: [
                    //     Expanded(
                    //       child: Column(
                    //         crossAxisAlignment: CrossAxisAlignment.start,
                    //         children: [
                    //           AppText(
                    //             text: "Use device settings",
                    //             textSize: 16.0,
                    //             style: AppTextStyle.regular,
                    //             lineHeight: 1.5,
                    //           ),
                    //           commonVerticalSpace(0.004),
                    //           AppText(
                    //             text:
                    //                 "Using device settings will automatically set as per the the,me of the device",
                    //             textSize: 12.0,
                    //             lineHeight: 1.4,
                    //             color: Color(0xff9A9A9A),
                    //           ),
                    //         ],
                    //       ),
                    //     ),
                    //
                    //     Switch(value: provider.userDeviceSettings, onChanged: (value) {
                    //
                    //       provider.setDeviceSettings(value);
                    //     }),
                    //   ],
                    // ),
                    // commonVerticalSpace(0.01),
                  ],
                ),
          ),
        ),
      ),
    );
  }
}
