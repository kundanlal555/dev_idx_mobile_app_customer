import '../AppUtils/app_export_file.dart';

class SelectReasonPage extends StatelessWidget {
  const SelectReasonPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.none,
      decoration: BoxDecoration(
        color: AppColors.whiteColor,

        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(15),
          topRight: Radius.circular(15),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(70),
            offset: Offset(0, -2),
            blurRadius: 4,
          ),
        ],
      ),
      padding: EdgeInsets.all(16),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              AppText(
                text: "Select reason of reject",
                style: AppTextStyle.medium,
                textSize: 20.0,
              ),
              Icon(Icons.close),
            ],
          ),

          ListView.builder(
            itemCount: reasonReject.length,
            padding: EdgeInsets.zero,
            shrinkWrap: true,
            physics: NeverScrollableScrollPhysics(),
            itemBuilder: (context, i) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  SizedBox(
                    width: 20,
                    child: Radio(
                      value: i,
                      groupValue: 0,
                      onChanged: (value) {},
                    ),
                  ),
                  commonHorizontalSpace(0.03),
                  AppText(
                    text: reasonReject[i][1],
                    textSize: 18.0,
                    style: AppTextStyle.regular,
                  ),
                ],
              );
            },
          ),
          AppText(
            text: "Other Reason",
            style: AppTextStyle.regular,
            textSize: 15.0,

          ),
          Container(

              width: MediaQuery.of(context).size.width,
              decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(9)
              ),
              child: TextField(

                keyboardType: TextInputType.multiline,

                maxLines: 6,
                minLines: 3,
                decoration: InputDecoration(
                  focusedBorder:InputBorder.none ,
                  enabledBorder: InputBorder.none,
                  fillColor: AppColors.backgroundColor,
                  hintText: "Reason",
                  filled: true,
                ),
              )
          ),

          Center(
            child: SizedBox(
              width: MediaQuery.of(context).size.width * 0.5,
              height: 53,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pushNamed(context, uploadDocumentRoute);
                },
                child: Text(
                  "Submit",
                  style:Theme.of(context).elevatedButtonTheme.style?.textStyle?.resolve({}),
                ),
              ),
            ),
          ),
          commonVerticalSpace(0.015),
        ],
      ),
    );
  }
}
