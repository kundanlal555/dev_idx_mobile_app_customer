
import '../../AppUtils/app_export_file.dart';
import '../../Model/property_list_model_response.dart';

class RecentlyController extends ChangeNotifier {
  final _myRepo = PropertyProviderAPI();
  bool _loading = false;
  bool _hasMore = true;
  bool _isLoadingMore = false;
   int _page = 1;
  List<PropertyModel> propertyList = [];
  int count = 100;

  bool get loading => _loading;

  bool get hasMore => _hasMore;

  bool get isLoadingMore => _isLoadingMore;
  var scrollController = ScrollController();

  int pageNo = 1;
  int _pageSize = 20;




  RecentlyController() {
    propertyFavourite(refresh: true);
    _setupScrollListener();
  }


  ///_____________________Call Requested  Api____________________///
  Future<void> propertyFavourite({required bool refresh}) async {
    if (refresh) {
      _page = 1;
      propertyList.clear();
      _hasMore = true;
    }

    if (!_hasMore && !refresh) return;

    if (refresh) {
      _loading = true;
    } else {
      _isLoadingMore = true;
    }
    notifyListeners();
    ApiResponse<PropertyListModelResponse?> response = await _myRepo
        .recentlyPropertyDetail(_page);

    if (response.success == false) {
      showValidationDialog(
        response.message,
        onClick: () {
          propertyFavourite(refresh: true);
        },
      );
    } else {
      // Update pageSize from meta if available; fallback to 20
      //   // Adjust based on your model
      // ✅ CORRECT: Use actual per_page from meta (10 from your API)
      final actualPageSize = response.data?.meta?.total ?? 20;

   
      final newItems = response.data?.data ?? [];
      final perPage = response.data?.meta?.total; // Use per_page (10)

      propertyList.addAll(newItems); // Only ONCE!

      // Update pageSize from meta if available; fallback to 20
      // _pageSize = response.data?.meta?.perPage ?? 20;  // Adjust based on your model

      if (propertyList.length < perPage!) {
        _hasMore = true;
      }
      else
        {
          _hasMore = false;
        }

      if (_hasMore) _page++;
    }

    _isLoadingMore = false;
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

    await propertyFavourite(
      refresh: false
    );

    _isLoadingMore = false;
    notifyListeners();
  }



  refresh() => propertyFavourite(refresh: true);





  Future<void> setLikeAPI(String id, int index) async {
    if (propertyList[index].like ?? false) {
      propertyList[index].like = false;
    } else {
      propertyList[index].like = true;
    }
    hitLikeAPI(index, propertyList[index].id.toString());

    notifyListeners();
  }

  Future<void> hitLikeAPI(int index, String id) async {
    ApiResponse<Response?> response = await _myRepo.getLikePropertyAPI(id);

    if (response.success == false) {
      showValidationDialog(response.message,
          onClick: ()
          {
            hitLikeAPI( index, id);
          });
      if (propertyList[index].like ?? false) {
        propertyList[index].like = false;
      }
    }

    final homeModel = PrefUtils().getHomeModel();
    if (homeModel != null) {
      final targetId = propertyList[index].id;
      final elementIndex = homeModel.indexWhere(
        (element) => element.id == targetId,
      );
      if (elementIndex != -1) {
        homeModel[elementIndex].like = propertyList[index].like;
      }
    }

    notifyListeners();
  }
}
