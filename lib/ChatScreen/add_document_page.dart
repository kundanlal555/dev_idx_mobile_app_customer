import '../AppUtils/app_export_file.dart';

class AddDocumentPage extends StatelessWidget {
  const AddDocumentPage({super.key});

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

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              AppText(
                text: "Add Documents",
                style: AppTextStyle.medium,
                textSize: 20.0,
              ),
              Icon(Icons.close),
            ],
          ),

          commonVerticalSpace(0.03),
          AppText(
            text: "Enter name of document",
            style: AppTextStyle.regular,
            textSize: 15.0,
          ),
          commonVerticalSpace(0.015),
          Container(
            clipBehavior: Clip.antiAliasWithSaveLayer,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(9),
            ),
            child:   CustomTextField(
              textInputAction: TextInputAction.done,

              cPadding: EdgeInsets.only(left: 10, top: 10),
              keyboardType: TextInputType.text,

              numberOfLines: 1,
              decorationBox: InputDecoration(
                  filled: true,
                  fillColor:     Theme.of(context).scaffoldBackgroundColor,
                  border: InputBorder.none,
                  enabledBorder:  InputBorder.none,
                  focusedBorder:  InputBorder.none,
                  hintText: "Enter name of document"

              ),

            ),
          )
          ,commonVerticalSpace(0.04),
          Center(
            child: SizedBox(
              width: MediaQuery.of(context).size.width * 0.5,
              height: 53,
              child: ElevatedButton(
                onPressed: () {

                },
                child: Text(
                  "Add",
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
    );
  }
}
