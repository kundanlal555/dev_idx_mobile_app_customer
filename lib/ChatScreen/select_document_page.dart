import '../AppUtils/app_export_file.dart';

class SelectDocumentPage extends StatelessWidget {
  const SelectDocumentPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.none,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.onPrimaryContainer,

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
          Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  AppText(
                    text: "Select Documents",
                    textSize: 20.0,
                    style: AppTextStyle.medium,
                  ),
                  Icon(Icons.close),
                ],
              ),
              commonVerticalSpace(0.02),
              ListView.builder(
                shrinkWrap: true,

                padding: EdgeInsets.zero,
                physics: NeverScrollableScrollPhysics(),
                itemCount: 6,
                itemBuilder: (context, i) {
                  return Padding(
                    padding: EdgeInsets.only(bottom: 8),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            SizedBox(
                              height: 30.0,
                              width: 30.0,
                              child: Checkbox(
                                materialTapTargetSize:
                                    MaterialTapTargetSize.shrinkWrap,

                                value: false,
                                onChanged: (value) {},
                              ),
                            ),
                            commonHorizontalSpace(0.03),
                            AppText(
                              text: "PAN card",
                              style: AppTextStyle.regular,
                              textSize: 16.0,
                            ),
                          ],
                        ),
                        Image.asset(AssetsImage.deleteIcon),
                      ],
                    ),
                  );
                },
              ),
              commonVerticalSpace(0.01),
              InkWell(
                onTap: () {
                  showDynamicBottomSheet( context,AddDocumentPage(),0.2);

                },
                child: Row(
                  children: [
                    Icon(Icons.add),
                    commonHorizontalSpace(0.02),
                    AppText(
                      text: "Add another document",
                      style: AppTextStyle.regular,
                      textSize: 18.0,
                    ),
                  ],
                ),
              ),
            ],
          ),

          Column(
            children: [
              Center(
                child: SizedBox(
                  width: MediaQuery.of(context).size.width * 0.6,
                  height: 53,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pushNamed(context, uploadDocumentRoute);
                    },
                    child: Text(
                      "Request Document",
                      style: Theme.of(
                        context,
                      ).elevatedButtonTheme.style?.textStyle?.resolve({}),
                    ),
                  ),
                ),
              ),
              commonVerticalSpace(0.015),
            ],
          ),
        ],
      ),
    );
  }
}
