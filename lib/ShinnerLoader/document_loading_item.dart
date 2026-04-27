import 'package:idx_client_app/ShinnerLoader/shimmer_widget.dart';

import '../AppUtils/app_export_file.dart';

class DocumentLoadingItem extends StatelessWidget {
  const DocumentLoadingItem({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.only(left: 15, right: 15),
      itemCount: 20,
      // Number of items to display in the list.
      // Builds each item in the list dynamically based on the index.
      itemBuilder: (BuildContext context, int index) {
        return Container(
          padding: const EdgeInsets.only(left: 10,right: 10,top: 10,bottom: 10),

          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.primaryContainer,
          ),
          child: Column(

            children: [
              Row(
                  spacing: 15,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    ShimmerWidget.circular(height: 50, width: 50), // Pin icon

                    ShimmerWidget.rectangular(

                      height: 25,
                      width: MediaQuery.of(context).size.width/1.51,
                    ),

                    commonHorizontalSpace(0.01),

                  ]
              ),
              Align(
                alignment: Alignment.bottomRight,
                child:      ShimmerWidget.rectangular(
                  height: 25,
                  width: MediaQuery.of(context).size.width/5 ,
                ),
              ),



            ],
          ),
        );
      },
      separatorBuilder: (BuildContext context, int index) {
        return Padding(padding: EdgeInsets.all(5));
      },
    );
  }
}
