import '../AppUtils/app_export_file.dart';

class MediaLinkDocPage extends StatelessWidget {
  const MediaLinkDocPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        foregroundColor: AppColors.whiteColor,
        elevation: 1,
        title: AppText(
          text: "Media, Links & Docs",
          style: AppTextStyle.medium,
          textSize: 18.0,
        ),
      ),

      body: Column(
        children: [
          // SizedBox(
          //   height: 40,
          //   child:   ListView.builder(
          //     itemCount: 3,
          //     scrollDirection: Axis.horizontal,
          //     itemBuilder: (context, index) {
          //       return Padding(padding:EdgeInsets.only(left: 10,right: 10) ,child:Container(
          //         padding: EdgeInsets.all(10),
          //         child: AppText(
          //           text: "Media",
          //           style: AppTextStyle.regular,
          //           textSize: 12.0,
          //           lineHeight: 1.5,
          //         ),
          //         decoration: BoxDecoration(
          //             borderRadius: BorderRadius.circular(25),
          //             border: Border.all(color: AppColors.charcoalGrayColor)
          //         ),
          //       ));
          //     },
          //   ),
          // )
       Padding(padding: EdgeInsets.all(15),
       child:    GridView.count(
         crossAxisCount: 4,
         crossAxisSpacing: 8,
         padding: EdgeInsets.zero,
         mainAxisSpacing: 8,
         shrinkWrap: true,
         physics: NeverScrollableScrollPhysics(),
         childAspectRatio: 0.9, // smaller value increases cell height
         children: List.generate(20, (index) {
           return  SizedBox(
               width: 90,
               height: 90,
               child:  Image.asset(
                 AssetsImage.imageIcon,
                 fit: BoxFit.cover,
               ),

           );
         }),
       ),
       )
        ],
      ),
    );
  }
}

// Padding(
// padding: EdgeInsets.all(15),
// child: ListView.builder(
// itemCount: 5,
// shrinkWrap: true,
// physics: NeverScrollableScrollPhysics(),
// itemBuilder: (BuildContext context, int index) {
// return Padding(
// padding: EdgeInsets.all(8),
// child: Container(
// padding: EdgeInsets.all(14),
// child: Row(
// children: [
// Image.asset(AssetsImage.documentIcon),
// commonHorizontalSpace(0.03),
// Expanded(
// child: Column(
// crossAxisAlignment: CrossAxisAlignment.start,
// children: [
// Row(
// mainAxisAlignment:
// MainAxisAlignment.spaceBetween,
// children: [
// AppText(
// text: "PAN card.pdf",
// style: AppTextStyle.regular,
// textSize: 14.0,
// lineHeight: 1.4,
// ),
//
// AppText(
// text: "08:53 AM",
// style: AppTextStyle.regular,
// textSize: 14.0,
// lineHeight: 1.4,
// ),
// ],
// ),
// commonVerticalSpace(0.009),
// AppText(
// text: "PAN card.pdf",
// style: AppTextStyle.regular,
// textSize: 14.0,
// lineHeight: 1.4,
// ),
// ],
// ),
// ),
// ],
// ),
// decoration: BoxDecoration(
// borderRadius: BorderRadius.circular(5),
// color: AppColors.charcoalGrayColor.withAlpha(20),
// ),
// ),
// );
// },
// ),
// ),
//// Docs
////       Padding(
//             padding: EdgeInsets.all(15),
//             child: ListView.builder(
//               itemCount: 5,
//               shrinkWrap: true,
//               physics: NeverScrollableScrollPhysics(),
//               itemBuilder: (BuildContext context, int index) {
//                 return Padding(
//                   padding: EdgeInsets.all(8),
//                   child: Container(
//                     padding: EdgeInsets.all(14),
//                     child: Row(
//                       children: [
//                         Image.asset(AssetsImage.documentIcon),
//                         commonHorizontalSpace(0.04),
//                         Expanded(
//                           child: Column(
//                             crossAxisAlignment: CrossAxisAlignment.start,
//                             children: [
//                               Row(
//                                 mainAxisAlignment:
//                                     MainAxisAlignment.spaceBetween,
//                                 children: [
//                                   AppText(
//                                     text: "PAN card.pdf",
//                                     style: AppTextStyle.regular,
//                                     textSize: 14.0,
//                                     lineHeight: 1.4,
//                                   ),
//
//                                   AppText(
//                                     text: "08:53 AM",
//                                     style: AppTextStyle.regular,
//                                     textSize: 14.0,
//                                     lineHeight: 1.4,
//                                   ),
//                                 ],
//                               ),
//                               commonVerticalSpace(0.004),
//                               AppText(
//                                 text: "400 KB",
//                                 style: AppTextStyle.regular,
//                                 textSize: 12.0,
//                                 lineHeight: 1.4,
//                               ),
//                             ],
//                           ),
//                         ),
//                       ],
//                     ),
//                     decoration: BoxDecoration(
//                       borderRadius: BorderRadius.circular(5),
//                       color: AppColors.charcoalGrayColor.withAlpha(15),
//                     ),
//                   ),
//                 );
//               },
//             ),
//           ),

////Link
//          Padding(
//             padding: EdgeInsets.all(15),
//             child: ListView.builder(
//               itemCount: 5,
//               shrinkWrap: true,
//               physics: NeverScrollableScrollPhysics(),
//               itemBuilder: (BuildContext context, int index) {
//                 return Padding(
//                   padding: EdgeInsets.all(8),
//                   child: Container(
//                     padding: EdgeInsets.all(14),
//                     child: AppText(
//                       text:
//                           "https://www.figma.com/design/HGYlssAycmH9avBxjWldeN/Mobile-Application-IDX?node-id=1139-7621&t=j0GaL0P92TJSFAhk-0",
//                       style: AppTextStyle.regular,
//                       textSize: 14.0,
//                       color: Colors.blue,
//                       lineHeight: 1.4,
//                     ),
//                     decoration: BoxDecoration(
//                       borderRadius: BorderRadius.circular(5),
//                       color: AppColors.charcoalGrayColor.withAlpha(15),
//                     ),
//                   ),
//                 );
//               },
//             ),
//           ),
//starrred
//       Padding(padding: EdgeInsets.all(15),
//        child:    GridView.count(
//          crossAxisCount: 4,
//          crossAxisSpacing: 8,
//          padding: EdgeInsets.zero,
//          mainAxisSpacing: 8,
//          shrinkWrap: true,
//          physics: NeverScrollableScrollPhysics(),
//          childAspectRatio: 0.9, // smaller value increases cell height
//          children: List.generate(20, (index) {
//            return  Container(
//                width: 90,
//                height: 90,
//                child:  Image.asset(
//                  AssetsImage.imageIcon,
//                  fit: BoxFit.cover,
//                ),
//
//            );
//          }),
//        ),
//        )