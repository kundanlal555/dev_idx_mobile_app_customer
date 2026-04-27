import '../AppUtils/app_export_file.dart';









class MapMarker extends StatefulWidget {
   String  price;
   String  propertyType;

  MapMarker( {super.key, required this.price,required this.propertyType});

  @override
  _MapMarkerState createState() => _MapMarkerState();
}

class _MapMarkerState extends State<MapMarker> {
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 160.0,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: <Widget>[
          Container(
            height: 40.0,
            decoration: BoxDecoration(
              color: Colors.white,

              borderRadius: BorderRadius.circular(20),
            ),
            child: Center(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(0.0, 8.0, 0.0, 8.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [

                    SvgPicture.asset(
                   getPropertyTypeIcon(widget.propertyType),
                      height: 30.0,
                      width: 30.0,
                      allowDrawingOutsideViewBox: true,
                      color: AppColors.blackColor,
                    ),
                    AppText(
                      text: "\$${widget.price}",
                      textSize: 15.0,
                      style: AppTextStyle.medium,
                      color: AppColors.blackColor,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
