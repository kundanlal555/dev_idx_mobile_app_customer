

import '../AppUtils/app_export_file.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  HomePageController? _homeProvider;

  @override
  Widget build(BuildContext context) {
    _homeProvider = context.read<HomePageController>();

    return Scaffold(
      bottomNavigationBar: Consumer<HomePageController>(
        builder: (context, provider, child) {
          final selectValueNavigation = provider.bottomNavigation;

          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              provider.bottomNavigation == "Add"
                  ? _buildAddActionButtons(context)
                  // : provider.bottomNavigation == "Chat" &&
                  //     provider.buttonShow != ""
                  // ? _buildActionButtons(context)
                  : SizedBox(),
              BottomAppBar(
                color:
                    Theme.of(
                      navigatorGlobalKey.currentState!.context,
                    ).appBarTheme.backgroundColor,

                padding: EdgeInsets.zero,
                // surfaceTintColor: Colors.white,
                // elevation: 20,
                height: 50,

                // shadowColor: Colors.white30
                // padding: EdgeInsets.zero,
                // surfaceTintColor: Colors.white,
                elevation: 0,
                // height: 50,
                //
                // shadowColor: Colors.white30,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    _displayTextIcon(
                      bottomTaberHeading[1]!,
                      AssetsImage.homeIconSVG,
                      () {
                        provider.setValueBottomNavigation(
                          bottomTaberHeading[1]!,
                        );
                      },
                      selectValueNavigation,
                    ),
                    _displayTextIcon(
                      bottomTaberHeading[2]!,
                      AssetsImage.searchIconSVG,
                      () {
                        provider.setValueBottomNavigation(
                          bottomTaberHeading[2]!,
                        );
                      },
                      selectValueNavigation,
                    ),
                    _displayTextIcon(
                      bottomTaberHeading[3]!,
                      AssetsImage.addIconSvg,
                      () {
                        provider.setValueBottomNavigation(
                          bottomTaberHeading[3]!,
                        );
                      },
                      selectValueNavigation,
                    ),
                    _displayTextIcon(
                      bottomTaberHeading[4]!,
                      AssetsImage.chatIconSVG,
                      () {
                        provider.setValueBottomNavigation(
                          bottomTaberHeading[4]!,
                        );
                      },
                      selectValueNavigation,
                    ),
                    _displayTextIcon(
                      bottomTaberHeading[5]!,
                      AssetsImage.personBottomTab,
                      () {
                        provider.setValueBottomNavigation(
                          bottomTaberHeading[5]!,
                        );
                      },
                      selectValueNavigation,
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),

      body: Selector<HomePageController, String>(
        selector: (_, provider) => provider.bottomNavigation,
        builder: (context, selectValueNavigation, child) {
          return _homeProvider!.openPage(selectValueNavigation);
        },
      ),
    );
  }
}

Widget _buildActionButtons(BuildContext context) {
  return SizedBox(
    width: double.maxFinite,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: MediaQuery.of(context).size.width * 0.5,
          height: 54,
          child: ElevatedButton(
            onPressed: () {
              Navigator.pushNamed(context, createAppointmentRoute);
            },
            child: Text(
              "Create Meet",
              style: Theme.of(
                context,
              ).elevatedButtonTheme.style?.textStyle?.resolve({}),
            ),
          ),
        ),
        commonVerticalSpace(0.03),
      ],
    ),
  );
}

Widget _buildAddActionButtons(BuildContext context) {
  return Padding(
    padding: const EdgeInsets.all(8.0),
    child: SizedBox(
      width: MediaQuery.of(context).size.width * 0.9,
      height: 50,
      child: Consumer<RequestedCallController>(
        builder:
            (context, controller, child) => ElevatedButton(
              onPressed: () {
                controller.initListeners();

                if (controller.isFormValid) {
                  print("object");
                  controller.requestedCall();
                  printLog(
                    "controller.isFormValid after call",
                    controller.isFormValid.toString(),
                  );
                }
              },
              child: Text(
                "Submit",
                style: Theme.of(
                  context,
                ).elevatedButtonTheme.style?.textStyle?.resolve({}),
              ),
            ),
      ),
    ),
  );
}

GestureDetector _displayTextIcon(
  String name,
  String image,
  VoidCallback onPressed,
  String heading,
) {
  printLog("image", image.toString());
  return GestureDetector(
    onTap: () => onPressed(),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: <Widget>[
        commonVerticalSpace(0.005),

        SvgPicture.asset(
          width: 25,
          height: 25,
          image,
          color:
              name.contains(heading)
                  ? Theme.of(
                    navigatorGlobalKey.currentState!.context,
                  ).bottomNavigationBarTheme.selectedIconTheme!.color
                  : Theme.of(
                    navigatorGlobalKey.currentState!.context,
                  ).bottomNavigationBarTheme.unselectedIconTheme!.color,
        ),
      ],
    ),
  );
}
