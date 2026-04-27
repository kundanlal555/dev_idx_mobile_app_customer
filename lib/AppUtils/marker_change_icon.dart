import 'dart:ui' as ui;
import 'package:flutter/services.dart';





  Future<Uint8List> getBytesFromAsset(String path, int width) async {
    ByteData data = await rootBundle.load(path);
    ui.Codec codec = await ui.instantiateImageCodec(data.buffer.asUint8List(),
        targetWidth: width);
    ui.FrameInfo fi = await codec.getNextFrame();
    return (await fi.image.toByteData(format: ui.ImageByteFormat.png))!
        .buffer
        .asUint8List();
  }



// Future<BitmapDescriptor> bitmapDescriptorFromSvgAsset(
//     BuildContext context, String assetName) async {
//   String svgString = await DefaultAssetBundle.of(context).loadString(assetName);
//   svg.DrawableRoot svgDrawableRoot = await svg.fromSvgString(
//       svgString, "null");
//
//   MediaQueryData queryData = MediaQuery.of(context);
//   double devicePixelRatio = queryData.devicePixelRatio;
//   double width = 32 * devicePixelRatio;
//   double height = 32 * devicePixelRatio;
//
//   ui.Picture picture = svgDrawableRoot.toPicture(size: Size(width, height));
//   ui.Image image = await picture.toImage(width.toInt(), height.toInt());
//   ByteData? bytes = await image.toByteData(format: ui.ImageByteFormat.png);
//   return BitmapDescriptor.fromBytes(bytes!.buffer.asUint8List());
// }