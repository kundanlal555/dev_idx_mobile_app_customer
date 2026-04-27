import '../AppUtils/app_export_file.dart';

class CommonCourseGridView extends StatelessWidget {
  final int itemCount;
  final Widget Function(BuildContext, int) itemBuilder;
  final double? childAspectRatio;
  ScrollPhysics? scrollPhysics;
  bool? shrinkWrap;

  CommonCourseGridView({
    super.key,
    required this.itemCount,
    required this.itemBuilder,
    this.scrollPhysics,
    this.shrinkWrap,
    this.childAspectRatio = 0.78,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        int crossAxisCount = 2;
        if (constraints.maxWidth >= 600) {
          crossAxisCount = 3;
        }
        if (constraints.maxWidth >= 900) {
          crossAxisCount = 4;
        }
        return GridView.builder(
          itemCount: itemCount,
          shrinkWrap: shrinkWrap ?? false,
          physics: scrollPhysics,
          padding:EdgeInsets.zero,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            crossAxisSpacing:5.0,
            mainAxisSpacing: 5.0,
            childAspectRatio: childAspectRatio!,
          ),
          itemBuilder: itemBuilder,
        );
      },
    );
  }
}