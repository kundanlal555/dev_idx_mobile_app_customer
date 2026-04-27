// app_utils/cluster_marker.dart
import '../../AppUtils/app_export_file.dart';

class ClusterMarker extends StatelessWidget {
  final int count;
  final Color color;

  const ClusterMarker({super.key, required this.count, this.color = Colors.blue});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 50,
      height: 50,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(color: Colors.black26, blurRadius: 6, offset: Offset(0, 2)),
        ],
      ),
      child: Center(
        child: AppText(text: count > 99 ? '${count ~/ 10}+' : '$count'

        ),
      ),
    );
  }
}
