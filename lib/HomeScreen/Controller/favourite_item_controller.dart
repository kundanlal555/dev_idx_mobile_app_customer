// import '../../AppUtils/app_export_file.dart';
// import '../../Model/property_list_model_response.dart';
//
// class FavouriteItemController extends ChangeNotifier {
//   final _myRepo = PropertyProviderAPI();
//   bool _loading = false;
//
//   bool get loading => _loading;
//   final List<PropertyModel> _favouriteList = [];
// int pageNo=1;
//   List<PropertyModel> get favouriteList => _favouriteList;
//
//   FavouriteItemController() {
//     propertyFavourite();
//   }
//
//   Future<void> propertyFavourite() async {
//     _loading = true;
//     notifyListeners();
//     ApiResponse<PropertyListModelResponse?> response =
//         await _myRepo.getFavouriteAPI(pageNo);
//
//     if (response.success == false) {
//       showValidationDialog(
//         response.message,
//         onClick: () {
//           propertyFavourite();
//         },
//       );
//     } else {
//       _favouriteList.addAll(response.data!.data!);
//     }
//
//     _loading = false;
//     notifyListeners();
//   }
//
//   Future<void> setLikeAPI(String id, int index) async {
//     notifyListeners();
//     ApiResponse<Response?> response = await _myRepo.getLikePropertyAPI(id);
//
//     if (response.success == false) {
//       showValidationDialog(
//         response.message,
//         onClick: () {
//           setLikeAPI(id, index);
//         },
//       );
//       showValidationDialog(response.message);
//     } else {
//       final homeModel = PrefUtils().getHomeModel();
//       if (homeModel != null) {
//         final targetId = favouriteList[index].id;
//         final elementIndex = homeModel.indexWhere(
//           (element) => element.id == targetId,
//         );
//         if (elementIndex != -1) {
//           homeModel[elementIndex].like = false;
//           PrefUtils().homeDetailClear();
//           PrefUtils().saveHomeModel(homeModel);
//         }
//       }
//
//       favouriteList.removeAt(index);
//       notifyListeners();
//     }
//   }
// }
import '../../AppUtils/app_export_file.dart';
import '../../Model/property_list_model_response.dart';

class FavouriteItemController extends ChangeNotifier {
  final _myRepo = PropertyProviderAPI();
  bool _loading = false;
  bool _hasMore = true;
  bool _isLoadingMore = false;

  bool get loading => _loading;

  bool get hasMore => _hasMore;

  bool get isLoadingMore => _isLoadingMore;
  var scrollController = ScrollController();
  final List<PropertyModel> _favouriteList = [];
  int pageNo = 1;
  int _pageSize = 20;

  List<PropertyModel> get favouriteList => _favouriteList;

  FavouriteItemController() {
    propertyFavourite();
    _setupScrollListener();
  }

  Future<void> propertyFavourite({bool refresh = false}) async {
    if (refresh) {
      pageNo = 1;
      _favouriteList.clear();
      _hasMore = true;
    }

    if (!_hasMore && !refresh) return;

    _loading = true;
    notifyListeners();

    ApiResponse<PropertyListModelResponse?> response = await _myRepo
        .getFavouriteAPI(pageNo);

    if (response.success == false) {
      showValidationDialog(
        response.message,
        onClick: () => propertyFavourite(refresh: refresh),
      );
    } else {
      final newItems = response.data?.data ?? [];
      _favouriteList.addAll(newItems);
      _pageSize = response.data?.meta?.total ?? 0;
      if (favouriteList.length < _pageSize) {
        _hasMore = true;
      } else {
        _hasMore=false;
      }

      if (_hasMore) pageNo++;
    }

    _loading = false;
    notifyListeners();
  }

  void _setupScrollListener() {
    scrollController.addListener(() {
      if (scrollController.position.pixels >=
          scrollController.position.maxScrollExtent * 0.9) {
        if (!_isLoadingMore && _hasMore) {
          loadMore();
        }
      }
    });
  }

  Future<void> loadMore() async {
    if (_isLoadingMore || !_hasMore) return;

    _isLoadingMore = true;

    await propertyFavourite();

    _isLoadingMore = false;
    notifyListeners();
  }

  Future<void> setLikeAPI(String id, int index) async {
    if (index >= _favouriteList.length) return;

    notifyListeners();
    ApiResponse<Response?> response = await _myRepo.getLikePropertyAPI(id);

    if (response.success == false) {
      showValidationDialog(response.message);
    } else {
      // Update home model
      final homeModel = PrefUtils().getHomeModel();
      if (homeModel != null) {
        final targetId = favouriteList[index].id;
        final elementIndex = homeModel.indexWhere(
          (element) => element.id == targetId,
        );
        if (elementIndex != -1) {
          homeModel[elementIndex].like = false;
          PrefUtils().homeDetailClear();
          PrefUtils().saveHomeModel(homeModel);
        }
      }

      _favouriteList.removeAt(index);
      notifyListeners();
    }
  }

  refresh() => propertyFavourite(refresh: true);
}
