import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import 'package:provider/provider.dart';
import '../AppUtils/app_colors.dart';

import '../CommonWidget/common_vertical_spacer.dart';
import '../CommonWidget/custom_text_field.dart';
import '../RouteGenerate/route_name.dart';
import 'Controller/google_requested_call_controller.dart';


class GoogleRequestedCallPage extends StatefulWidget {
  const GoogleRequestedCallPage({super.key});

  @override
  State<GoogleRequestedCallPage> createState() =>
      _GoogleRequestedCallPageState();
}

class _GoogleRequestedCallPageState extends State<GoogleRequestedCallPage> {
  GoogleRequestedCallController? _requestedCallController;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _requestedCallController = context.read<GoogleRequestedCallController>();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<GoogleRequestedCallController>(
      builder:
          (context, controller, child) =>
              locationWidegt(context, controller),
    );
  }

  Column locationWidegt(
    BuildContext context,
    GoogleRequestedCallController controller,
  ) {
    return Column(
      children: [
        commonVerticalSpace(0.01),
        CustomTextField(
          onCLick: () {
            Navigator.pushNamed(
              context,
              setLocationMapRoute,
              arguments: {

                "location": controller.currentPosition,
                "address": controller.messageController.text,
              },
            ).then((value) {
              if (value != null) {

                final list =
                value as List<dynamic>; // or List<Map<String, dynamic>>
                final currentLocation = list[0]["CurrentLocation"];
                final address = list[0]["address"];

                if(address=="")
                {
                  _requestedCallController!.setCurrentLocation(
                    LatLng(0.0, 0.0),
                    "",
                  );
                }
                else
                {
                  _requestedCallController!.setCurrentLocation(
                    currentLocation,
                    address,
                  );
                }
              }
            });
          },
          controller: controller.messageController,

          readOnly: true,
          fillColor: Theme
              .of(context)
              .colorScheme
              .onSurfaceVariant,
          cPadding: EdgeInsets.only(left: 10, top: 10),
          hintText: "Search your Address",

          keyboardType: TextInputType.text,
          isValidation:

          controller.validationMap["address"] != ""
              ? true
              : false,
          error: controller.validationMap["address"],
          disableBorderColor: AppColors.transparentColor,

          numberOfLines: 1,
        ),
        // Container(
        //   clipBehavior: Clip.antiAliasWithSaveLayer,
        //   decoration: BoxDecoration(borderRadius: BorderRadius.circular(100)),
        //   child: CustomTextField(
        //     readOnly: true,
        //     controller: _requestedCallController!.messageController,
        //     onCLick: () {
        //       Navigator.pushNamed(
        //         context,
        //         setLocationMapRoute,
        //         arguments: {
        //           "location": controller.currentPosition,
        //           "address": controller.messageController.text,
        //         },
        //       ).then((value) {
        //         if (value != null) {
        //           final list = value as List<dynamic>;
        //           final currentLocation = list[0]["CurrentLocation"];
        //           final address = list[0]["address"];
        //           _requestedCallController!.setCurrentLocation(
        //             currentLocation,
        //             address,
        //           );
        //         }
        //       });
        //     },
        //     decorationBox: InputDecoration(
        //
        //       focusedBorder: InputBorder.none,
        //       prefixIcon: Image.asset(
        //         AssetsImage.searchIcon,
        //         color: Color(0xff909090),
        //       ),
        //       border: InputBorder.none,
        //       enabledBorder: InputBorder.none,
        //       hintText: "Search your Address",
        //       hintStyle: TextStyle(
        //         color: Color(0xff909090),
        //         fontFamily: fontfamily,
        //         fontSize: 14.0,
        //         fontStyle: FontStyle.normal,
        //       ),
        //       fillColor: Theme.of(context).colorScheme.surfaceContainer,
        //       filled: true,
        //     ),
        //     preffixicon: Image.asset(AssetsImage.searchIcon),
        //   ),
        // ),
        commonVerticalSpace(0.01),
        IgnorePointer(
          ignoring: true,
          child: Container(
            clipBehavior: Clip.antiAliasWithSaveLayer,
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(10)),
            width: double.infinity,
            height: 150,
            child: Consumer<GoogleRequestedCallController>(
              builder:
                  (context, mapProvider, child) => GoogleMap(
                    initialCameraPosition: CameraPosition(
                      target: mapProvider.currentPosition,
                      zoom: 14.0,
                    ),
                    markers: mapProvider.markers,
                    onMapCreated: mapProvider.setMapController,
                    myLocationEnabled: false,
                    zoomControlsEnabled: false,
                    // Other map options as needed...
                  ),
            ),
          ),
        ),
        commonVerticalSpace(0.01),
      ],
    );
  }



}
