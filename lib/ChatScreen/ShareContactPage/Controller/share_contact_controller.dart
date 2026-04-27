import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_contacts/flutter_contacts.dart';

import '../../../CommonWidget/common_loading.dart';
import '../../../Model/share_contact_response_model.dart';
import '../../../NetworkingScreen/generic_response.dart';
import '../../../RepositoryApi/chat_api_provider.dart';

class ShareContactController extends ChangeNotifier {
  List<Contact> _contacts = [];
  bool _isLoading = false;
  List<Contact> selectContacts = [];
  final _myRepo = ChatProviderAPI();
  bool _loading = false;

  bool get loading => _loading;
  bool _hasMore = false;
  bool get hasMore => _hasMore;
  ScrollController scrollController = ScrollController();
  final List<ContactModel> _contactList = [];
  int pageNo = 1;
  static const int _pageSize = 15;
  bool _isLoadingMore = false;
  bool get isLoadingMore => _isLoadingMore;
  List<ContactModel> get contactList => _contactList;

  bool get isLoading => _isLoading;

  // Pagination loader at the bottom of the list shows whenever we're
  // appending a fresh page — used by the page's `itemCount` math to
  // reserve a slot for a CircularProgressIndicator row.
  bool get pagination => _isLoadingMore;

  // Debounced search — the text field fires `setSearch` on every
  // keystroke; we wait 350ms of quiet before hitting the server so
  // a 7-char query doesn't fire 7 list-replace requests.
  String _searchQuery = "";
  String get searchQuery => _searchQuery;
  Timer? _searchDebounce;

  ShareContactController() {
    init();
  }

  Future<void> init() async {
    _setupScrollListener();
    await Future.wait([fetchContacts(), contactListAPI(refresh: true)]);
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    scrollController.dispose();
    super.dispose();
  }

  /// Bound to the search field's `onChanged`. Debounces 350ms so a
  /// fast typer doesn't flood the server with list-replace queries.
  /// Calling with the same value is a no-op.
  void setSearch(String value) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 350), () {
      if (_searchQuery == value) return;
      _searchQuery = value;
      contactListAPI(refresh: true);
    });
  }

  // Future<void> fetchContacts() async {
  //   _isLoading = true;
  //   notifyListeners();
  //
  //   if (await FlutterContacts.requestPermission()) {
  //     _contacts = await FlutterContacts.getContacts(withProperties: true);
  //   } else {
  //     _contacts = [];
  //     // Optionally: openAppSettings() from permission_handler if permanently denied
  //   }
  //   if (_contacts.isNotEmpty) {
  //     shareContactList();
  //   }
  //   "Contacts: ${_contacts.length}");
  //   _isLoading = false;
  //
  //   notifyListeners();
  // }
  // ///_____________________Share Contact Api____________________///
  // Future<void> shareContactList() async {
  //   var contactDataList = [];
  //   _contacts.forEach((element) {
  //     contactDataList.add({
  //       "client_local_id": element.id,
  //       "name": "${element.name.first} ${element.name.last}",
  //       "email": element.emails.isEmpty ? "" : element.emails[0].address,
  //       "phone_number": element.phones[0].number,
  //       "country_code": element.phones[0].normalizedNumber,
  //     });
  //   });
  //
  //   contactDataList.toList().toString());
  //   ApiResponse<Response?> response = await _myRepo.sendContactAPI({
  //     "contacts": contactDataList,
  //   });
  //
  //   if (response.success == false) {
  //     showValidationDialog(response.message);
  //   } else {}
  //
  //   notifyListeners();
  // }
  ///_____________________Fetch Contact in Phone  Api____________________///
  Future<void> fetchContacts() async {
    _isLoading = true;
    _contacts=[];
    notifyListeners();

    try {
      final permissionGranted = await FlutterContacts.requestPermission();
      List<Contact> contacts = [];

      if (permissionGranted) {
        contacts = await FlutterContacts.getContacts(withProperties: true);
      }


      _contacts.addAll(contacts);

      if (_contacts.isNotEmpty) {
        await shareContactList();
      }
      notifyListeners();
    } catch (e) {

      _contacts = [];
    }
  }

  ///_____________________Send to backend Contact Api____________________///
  Future<void> shareContactList() async {
    if (_contacts.isEmpty) return;

    final contactDataList =
        _contacts .take(50) .map((element) {
          // Handle possible missing phones/emails
          final phone =
              element.phones.isNotEmpty ? element.phones[0].number : "";
          final countryCode =
              element.phones.isNotEmpty
                  ? element.phones[0].normalizedNumber
                  : "";
          final email =
              element.emails.isNotEmpty ? element.emails[0].address : "";

          return {
            "client_local_id": element.id,
            "name": "${element.name.first} ${element.name.last}".trim(),
            "email": email,
            "phone_number": phone,
            "country_code": countryCode,
          };
        }).toList();

    final response = await _myRepo.sendContactAPI({
      "contacts": contactDataList,
    });

    if (!(response.success ?? false)) {
      showValidationDialog(response.message);
    }

    notifyListeners();
  }

  ///_____________________Get List Contact Api____________________///
  Future<void> contactListAPI({required bool refresh}) async {
    // Refresh = first page (initial load OR new search query). Else
    // = pagination append. Guard against re-entrant pagination calls.
    if (refresh) {
      pageNo = 1;
      _contactList.clear();
      _hasMore = true;
      _isLoading = true;
    } else {
      if (!_hasMore || _isLoadingMore || _isLoading) return;
      _isLoadingMore = true;
    }
    notifyListeners();

    try {
      final response =
          await _myRepo.shareContactAPI(pageNo, _pageSize, _searchQuery);

      if (response.success != true || response.data == null) {
        if (refresh) showValidationDialog(response.message);
        return;
      }

      _contactList.addAll(response.data!.data);

      final total = response.data?.meta?.total ?? _contactList.length;
      _hasMore = _contactList.length < total;
      if (_hasMore) pageNo++;
    } catch (e) {
      debugPrint("contactListAPI error: $e");
    } finally {
      _isLoading = false;
      _isLoadingMore = false;
      notifyListeners();
    }
  }

  void setValueContactList(bool value, Contact contacts) {
    if (value == true) {
      selectContacts.add(contacts);
    } else {
      selectContacts.remove(contacts);
    }

    notifyListeners();
  }

  void _setupScrollListener() {
    scrollController.addListener(() {
      if (!scrollController.hasClients) return;

      final maxExtent = scrollController.position.maxScrollExtent;
      final current = scrollController.position.pixels;

      if (current >= maxExtent * 0.9 &&
          _hasMore &&
          !_isLoadingMore &&
          !_isLoading) {
        contactListAPI(refresh: false);
      }
    });
  }
}
