import '../../AppUtils/app_export_file.dart';

class SingleFamilyRoomsItemPage extends StatelessWidget {
  final HomeDetailProvider detailProvider;

  const SingleFamilyRoomsItemPage({required this.detailProvider, super.key});

  @override
  Widget build(BuildContext context) {
    final roomKeys = detailProvider.propertyRoomsElement.keys.toList();

    return Padding(padding:EdgeInsets.only(left: 10,right: 10),

      child: ListView.builder(
      shrinkWrap: true,
      padding: EdgeInsets.zero,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: roomKeys.length,
      itemBuilder: (context, index) {
        final key = roomKeys[index];
        final roomList = detailProvider.propertyRoomsElement[key]!;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            displayHeading(key),
            _buildRoomList(roomList),
            commonVerticalSpace(0.02),
          ],
        );
      },
    ));
  }

  Widget _buildRoomList(List<Room> rooms) {
    return ListView.builder(
      shrinkWrap: true,
      padding: EdgeInsets.zero,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: rooms.length,
      itemBuilder: (context, index) {
        return displayShowText(
          rooms[index].level,
          rooms[index].length,
        );
      },
    );
  }
}
