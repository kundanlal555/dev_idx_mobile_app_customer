import 'package:idx_client_app/ShinnerLoader/shimmer_widget.dart';

import '../AppUtils/app_export_file.dart';

class ConversationLoadingItem extends StatelessWidget {
  const ConversationLoadingItem({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: 20,
      padding: EdgeInsets.only(left: 20, right: 20),
      itemBuilder: (context, index) {
        if (index % 3 == 0) {
          return OwnMessageCardShimmer();

        } else {
          return ReplyCardShimmer();
        }
      },
    );
  }
}

class ReplyCardShimmer extends StatelessWidget {
  const ReplyCardShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [

        Expanded(

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ✅ Top row shimmer (pin/star/time)
              Padding(
                padding: EdgeInsets.only(right: 12, top: 5, bottom: 5),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ShimmerWidget.rectangular(width: 40, height: 10), // Time
                    SizedBox(width: 5),
                    ShimmerWidget.circular(height: 12, width: 12), // Pin icon
                    SizedBox(width: 2),
                    ShimmerWidget.circular(height: 12, width: 12), // Star icon
                  ],
                ),
              ),
              // ✅ Main message bubble
              Padding(
                padding: EdgeInsets.only(right: 8, bottom: 8),
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    // Message bubble background
                    Container(
                      width: MediaQuery.of(context).size.width * 0.8,
                      decoration: BoxDecoration(
                        color: Colors.grey[300],
                        borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(8),
                          topRight: Radius.circular(8),
                          bottomLeft: Radius.circular(8),
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // ✅ Reply shimmer (if exists)
                            ShimmerWidget.rectangular(
                              height: 12,
                              width: MediaQuery.of(context).size.width * 0.75,
                            ),

                            // ✅ Main message content
                            SizedBox(height: 4),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Message text lines
                                ShimmerWidget.rectangular(
                                  height: 12,
                                  width:
                                  MediaQuery.of(context).size.width * 0.55,
                                ),
                                SizedBox(height: 4),
                                ShimmerWidget.rectangular(
                                  height: 12,
                                  width:
                                  MediaQuery.of(context).size.width * 0.45,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    // ✅ Reactions shimmer (bottom right)
                    // Positioned(
                    //   bottom: -8,
                    //   right: 8,
                    //   child: ShimmerWidget.circular(height: 20, width: 20),
                    // ),
                  ],
                ),
              ),
            ],
          ),
        ),


      ],
    );
  }
}

class OwnMessageCardShimmer extends StatelessWidget {
  const OwnMessageCardShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        // ✅ Message bubble shimmer
        Expanded(
          flex: 5,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              // ✅ Top row shimmer (pin/star/time)
              Padding(
                padding: EdgeInsets.only(right: 12, top: 5, bottom: 5),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ShimmerWidget.rectangular(width: 40, height: 10), // Time
                    SizedBox(width: 5),
                    ShimmerWidget.circular(height: 12, width: 12), // Pin icon
                    SizedBox(width: 2),
                    ShimmerWidget.circular(height: 12, width: 12), // Star icon
                  ],
                ),
              ),
              // ✅ Main message bubble
              Padding(
                padding: EdgeInsets.only(right: 8, bottom: 8),
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    // Message bubble background
                    Container(
                      width: MediaQuery.of(context).size.width * 0.8,
                      decoration: BoxDecoration(
                        color: Colors.grey[300],
                        borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(8),
                          topRight: Radius.circular(8),
                          bottomLeft: Radius.circular(8),
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // ✅ Reply shimmer (if exists)
                            ShimmerWidget.rectangular(
                              height: 12,
                              width: MediaQuery.of(context).size.width * 0.75,
                            ),

                            // ✅ Main message content
                            SizedBox(height: 4),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Message text lines
                                ShimmerWidget.rectangular(
                                  height: 20,
                                  width:
                                      MediaQuery.of(context).size.width * 0.55,
                                ),
                                SizedBox(height: 4),
                                ShimmerWidget.rectangular(
                                  height: 12,
                                  width:
                                      MediaQuery.of(context).size.width * 0.45,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    // ✅ Reactions shimmer (bottom right)
                    // Positioned(
                    //   bottom: -8,
                    //   right: 8,
                    //   child: ShimmerWidget.circular(height: 20, width: 20),
                    // ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
