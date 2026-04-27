import 'package:flutter_contacts/flutter_contacts.dart';
import '../../RepositoryApi/chat_api_provider.dart';

import '../../AppUtils/app_export_file.dart';
import '../../Model/share_contact_response_model.dart';

class ContactController with ChangeNotifier {
  List<Contact> _contacts = [];
  bool _isLoading = false;
  List<Contact> selectContacts = [];
  final _myRepo = ChatProviderAPI();
  final List<ContactModel> _contactList = [];

  List<ContactModel> get contactList => _contactList;
int pageNo=1;
  bool get isLoading => _isLoading;

  ContactController() {
    init();
  }

  Future<void> init() async {
    await Future.wait([fetchContacts(), contactListAPI(),]);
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
    notifyListeners();

    try {
      final permissionGranted = await FlutterContacts.requestPermission();
      List<Contact> contacts = [];

      if (permissionGranted) {
        contacts = await FlutterContacts.getContacts(withProperties: true);
      }
      _contacts = contacts;

      if (_contacts.isNotEmpty) {
        await shareContactList();
      }


    } catch (e) {

      _contacts = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  ///_____________________Send to backend Contact Api____________________///
  Future<void> shareContactList() async {
    if (_contacts.isEmpty) return;

    final contactDataList =
        _contacts.map((element) {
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
  Future<void> contactListAPI() async {
    _contactList.clear();
    ApiResponse<ContactModelResponse?> response =
        await _myRepo.shareContactAPI(pageNo,20,"");

    if (response.success == false) {
      showValidationDialog(response.message);
    } else {
      var chatUserModel = response.data!.data;
      _contactList.addAll(response.data!.data);
    }

    notifyListeners();
  }

  void setValueContactList(bool value, Contact contacts) {
    if (value == true) {
      selectContacts.add(contacts);
    } else {
      selectContacts.remove(contacts);
    }

    notifyListeners();
  }
}
