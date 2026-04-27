import 'package:idx_client_app/ShinnerLoader/shimmer_widget.dart';

import '../AppUtils/app_export_file.dart';

class ShareLoadingItem extends StatelessWidget {
  const ShareLoadingItem({super.key});

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 7 / 2, // Adjust for image height
        crossAxisSpacing: 8,
        mainAxisSpacing: 12,
      ),
      itemCount: 10,
      itemBuilder: (context, index) {
        return Row(
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                ShimmerWidget.circular(height: 50, width: 50),

              ],
            ),
            SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  commonVerticalSpace(0.005),
                  ShimmerWidget.rectangular(height: 20),
                  commonVerticalSpace(0.008),
                  ShimmerWidget.rectangular(height: 20),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}
