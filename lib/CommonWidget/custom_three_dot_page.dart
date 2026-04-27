import '../AppUtils/app_export_file.dart';

class CustomThreeDotPage extends StatefulWidget {
  final Color unselectColor, selectColor;
  int selectPage = -1, itemLength;
  double height;
  PageController  pageController;
  CustomThreeDotPage({
    required this.unselectColor,
    required this.height,
    required this.itemLength,
    required this.selectColor,
    required this.selectPage,
    required this.pageController,
    super.key,
  });

  @override
  State<CustomThreeDotPage> createState() => _CustomThreeDotPageState();
}

class _CustomThreeDotPageState extends State<CustomThreeDotPage> {


  final double _itemHeight = 50.0; // Set this to your item height

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SmoothPageIndicator(
        controller: widget.pageController,
        count: widget.itemLength,
        effect: ScrollingDotsEffect(

          activeDotColor:widget.selectColor,
          dotColor:widget.unselectColor,
          dotHeight: widget.height,
          dotWidth:10,
          spacing: 6,
          fixedCenter: true,
        ),
      ),
    );
  }
}
