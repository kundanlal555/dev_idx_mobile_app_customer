// ignore_for_file: unnecessary_null_comparison

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../AppUtils/app_colors.dart';
import 'custom_text_page.dart';

class NetworkImageWidget extends StatefulWidget {
  final String? imageUrl;
  final Widget? loadingWidget;
  final Widget? errorWidget;
  final BoxFit fit;
  final Alignment alignment;
  final String firstName, lastName;
  final double? textSize;

  const NetworkImageWidget({
    super.key,
    required this.imageUrl,
    this.loadingWidget,
    this.errorWidget,
    this.fit = BoxFit.cover,
    this.alignment = Alignment.center,
    required this.firstName,
    required this.lastName,
    this.textSize,
  });

  @override
  State<NetworkImageWidget> createState() => _NetworkImageWidgetState();
}

class _NetworkImageWidgetState extends State<NetworkImageWidget> {
  @override
  Widget build(BuildContext context) {
    if (widget.imageUrl == null ||
        widget.imageUrl == "" ||
        widget.imageUrl == "N/A") {
      /// Handle the case where imageUrl is null or empty
      return widget.errorWidget ??
          Center(
            child: AppText(
              text:
                  widget.firstName == null || widget.firstName == ""
                      ? "N"
                      :
                  widget.lastName!=""?  "${widget.firstName.substring(0, 1).toUpperCase()}${widget.lastName.substring(0, 1).toUpperCase()}":
                  widget.firstName.substring(0, 1).toUpperCase(),
              textSize: widget.textSize ?? 50.0,
              textAlign: TextAlign.center,

              fontWeight: FontWeight.w500,

              // shadow: const [
              //   BoxShadow(
              //       color: Colors.black12, offset: Offset(0, 5), blurRadius: 20)
              // ],
            ),
          );
    }

    return CachedNetworkImage(
      imageUrl: widget.imageUrl!,
      key: ValueKey(widget.imageUrl),
      imageBuilder:
          (context, imageProvider) =>  Container(
            width: double.infinity,
            height: double.infinity,
            decoration: BoxDecoration(
              image: DecorationImage(
                image: imageProvider,
                fit: widget.fit,
                alignment: widget.alignment,
              ),
            ),
          ),
      // key: ValueKey(imageUrl),
      errorWidget: (context, url, error) {
        // Custom error handling logic
        return widget.errorWidget ??
            Center(
              child: AppText(
                text:
                    widget.firstName == null || widget.firstName == ""
                        ? "Error"
                        : widget.firstName.substring(0, 1).toUpperCase(),
                textSize: widget.textSize ?? 50.0,
                color: AppColors.whiteColor,
                fontWeight: FontWeight.w500,
                // shadow: const [
                //   BoxShadow(
                //       color: Colors.black12, offset: Offset(0, 5), blurRadius: 20)
                // ],
              ),
            );
      },
      fit: widget.fit,
      alignment: widget.alignment,
      progressIndicatorBuilder: (context, url, DownloadProgress progress) {
        return progress == null
            ? const Icon(Icons.error, color: Colors.red)
            : widget.loadingWidget ??
                Center(child: CircularProgressIndicator());
      },
    );
  }
}
