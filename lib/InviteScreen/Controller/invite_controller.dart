import 'dart:async';
import 'dart:convert';
import 'dart:developer' as developer;
import 'package:flutter_contacts/flutter_contacts.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../RepositoryApi/chat_api_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../../AppUtils/app_export_file.dart';
import '../../Model/share_contact_response_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

class InviteController extends ChangeNotifier {
  // Controllers
  final TextEditingController searchController = TextEditingController();
  final FocusNode phoneFocusNode = FocusNode();
  final ScrollController scrollController = ScrollController();

  // Loading states
  bool _isLoading = false;
  bool _isLoadingMore = false;
  bool _hasMore = false;

  bool get isLoading => _isLoading;
  bool get isLoadingMore => _isLoadingMore;
  bool get hasMore => _hasMore;
  bool get isLoadingOrLoadingMore => _isLoading || _isLoadingMore;

  // Pagination
  int _page = 1;
  static const int _pageSize = 20;
  static const int _uploadChunkSize = 100;
  static const Duration _syncExpiry = Duration(hours: 24);

  // Data
  String encryptedUrl = "";
  List<Contact> _contacts = [];
  final List<ContactModel> _contactList = [];
  List<ContactModel> get contactList => List.unmodifiable(_contactList);
  List<ContactModel> selectContact = [];

  // Services
  late final PrefUtils _prefs;
  final _myRepo = ChatProviderAPI();
  final _myRepoAuth = AuthProviderAPI();

  InviteController() {
    _prefs = PrefUtils();
    _setupScrollListener();
    init();
  }

  @override
  void dispose() {
    searchController.dispose();
    scrollController.dispose();
    super.dispose();
  }

  /// Initialize controller when the Invite page opens.
  ///
  /// Correct sequencing (previous impl ran all four tasks via
  /// `Future.wait`, so `contactListAPI` could finish before
  /// `fetchContacts` had uploaded — the page showed stale/empty
  /// server data):
  ///
  ///   1. Load cached device contacts — instant UI, no network.
  ///   2. Invite-link generation runs in background (independent).
  ///   3. Check contacts permission WITHOUT prompting. Asking blindly
  ///      on page open is poor UX — the user hasn't signalled intent
  ///      yet. If permission is already granted from a prior
  ///      session, auto-sync. Otherwise show the current server list
  ///      and wait for the user to explicitly opt in via
  ///      `requestContactsSync()` (bound to a UI CTA).
  ///   4. When syncing, the chain is: device-read → compact/dedupe →
  ///      chunked upload → server refresh — all awaited in order so
  ///      the list the user sees reflects the just-uploaded data.
  Future<void> init() async {
    _isLoading = true;
    notifyListeners();
    try {
      await _loadCachedData();

      unawaited(generateInviteLinks());

      final status = await Permission.contacts.status;
      if (status.isGranted) {
        await fetchContacts();
      } else {
      await contactListAPI(isLoadMore: false);
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Explicit entry point for the "Allow contacts" / "Sync contacts"
  /// CTA on the Invite page.S Prompts for permission (once), handles
  /// the permanently-denied path by routing to Settings, then runs
  /// the full sync-and-refresh chain. Called by the UI — not by
  /// [init] — so the page never pops a system permission prompt the
  /// moment it opens.
  Future<void> requestContactsSync() async {
    final status = await Permission.contacts.status;
    if (status.isPermanentlyDenied) {
      _showOpenSettingsDialog();
      return;
    }

    final granted = status.isGranted ||
        (await Permission.contacts.request()).isGranted;
    if (!granted) {
      _showPermissionDialog();
      return;
    }

    _isLoading = true;
    notifyListeners();
    try {
      await fetchContacts();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Load cached data immediately for fast UI
  Future<void> _loadCachedData() async {
    final cachedContacts = _prefs.getCachedContacts();
    if (cachedContacts != null && cachedContacts.isNotEmpty) {
      _contacts = cachedContacts.map((data) => Contact.fromJson(data)).toList();
      developer.log("Loaded ${_contacts.length} contacts from cache");
    }
  }

  /// Fetch phone contacts with smart caching.
  ///
  /// Defensive: expects callers to have already gated on permission
  /// (via [init] or [requestContactsSync]). If called in a state
  /// where permission is not granted, returns silently instead of
  /// popping a system prompt — so the invite page never produces an
  /// unexpected permission dialog mid-flow.
  Future<void> fetchContacts() async {
    try {
      final status = await Permission.contacts.status;
      if (!status.isGranted) {
        developer.log("fetchContacts: contacts permission not granted");
        return;
      }

      final contacts = await FlutterContacts.getContacts(withProperties: true);
      final compactContacts = _buildCompactContacts(contacts);
      final hash = _generateHash(compactContacts);

      final needsSync = _needsFreshSync(hash);

      _contacts = contacts;

      if (needsSync) {
        // Awaited so the server-list refresh (fired inside
        // `_uploadContactsInChunks`) reflects the just-uploaded data.
        await _cacheAndUploadContacts(compactContacts, hash);
      } else {
        developer.log("Contacts up to date - hash matches");
        // Still refresh the server list — it may have changed
        // server-side (new members who joined using our uploaded data).
        await contactListAPI(isLoadMore: false);
      }

      developer.log("Total contacts: ${contacts.length}");
    } catch (e) {
      developer.log("Contacts fetch error: $e", error: e);
      _showErrorDialog("Failed to load contacts");
    }
  }

  List<Map<String, dynamic>> _buildCompactContacts(List<Contact> contacts) {
    final seen = <String>{};
    final result = <Map<String, dynamic>>[];

    for (final contact in contacts) {

      final phone = contact.phones.isNotEmpty ? contact.phones.first.number.trim() : "";
      final normalized = contact.phones.isNotEmpty ? contact.phones.first.normalizedNumber ?? "" : "";
      final email = contact.emails.isNotEmpty ? contact.emails.first.address.trim() : "";
      final name = "${contact.name.first} ${contact.name.last}".trim().isEmpty
          ? contact.displayName
          : "${contact.name.first} ${contact.name.last}".trim();

      if (phone.isEmpty && email.isEmpty) continue;

      final uniqueKey =normalized!=null && normalized.isNotEmpty ? normalized : email.toLowerCase();
      if (uniqueKey.isEmpty || seen.contains(uniqueKey)) continue;

      seen.add(uniqueKey);
      result.add({
        "client_local_id": contact.id,
        "name": name,
        "email": email,
        "phone_number": phone,
        "country_code": normalized,
      });
    }
    return result;
  }

  String _generateHash(List<Map<String, dynamic>> contacts) {
    final jsonString = jsonEncode(contacts.take(50).toList()); // Sample first 50
    return jsonString.hashCode.toString();
  }

  bool _needsFreshSync(String currentHash) {
    final cachedHash = _prefs.getContactsHash();
    if (cachedHash != currentHash) return true;

    final lastSync = _prefs.getLastSync();
    if (lastSync == null) return true;

    return DateTime.now().difference(lastSync) > _syncExpiry;
  }

  Future<void> _cacheAndUploadContacts(
      List<Map<String, dynamic>> contacts,
      String hash
      ) async {
    // Cache first for offline resilience.
    await _prefs.saveContactsCache(
      contacts: contacts,
      hash: hash,
      total: contacts.length,
      synced: 0,
    );

    // Awaited — previously fire-and-forget, which raced
    // `contactListAPI()` from the old parallel `Future.wait` in
    // `init()`. Sequential awaiting guarantees the server-list
    // refresh at the tail of the upload chain shows the newly-
    // uploaded contacts.
    await _uploadContactsInChunks(contacts);
  }

  Future<void> _uploadContactsInChunks(List<Map<String, dynamic>> contacts) async {
    int synced = _prefs.getContactsSynced();

    for (int i = 0; i < contacts.length; i += _uploadChunkSize) {
      final chunkEnd = (i + _uploadChunkSize < contacts.length)
          ? i + _uploadChunkSize
          : contacts.length;
      final chunk = contacts.sublist(i, chunkEnd);

      try {
        final response = await _myRepo.sendContactAPI({"contacts": chunk});
        if (!(response.success ?? false)) {
          developer.log("Chunk upload failed: ${response.message}");
          break;
        }

        synced += chunk.length;
        await _prefs.saveContactsSynced(synced);
        notifyListeners();
      } catch (e) {
        developer.log("Chunk upload error: $e");
        break;
      }
    }

    // Refresh server contact list so newly uploaded contacts appear
    await contactListAPI(isLoadMore: false);
  }
  /// API: Get server contacts list
  Future<void> contactListAPI({bool isLoadMore = false, String search = ""}) async {
    if (!isLoadMore) {
      _contactList.clear();
      _page = 1;
    }

    final wasEmpty = _contactList.isEmpty;
    if (!wasEmpty) _isLoadingMore = true;
    notifyListeners();

    try {
      final response = await _myRepo.shareContactAPI(_page, _pageSize, search);

      if (response.success != true || response.data?.data == null) {
        _showApiError(response.message ?? "Failed to load contacts");
        return;
      }

      final newItems = response.data!.data!;
      _contactList.addAll(newItems);
int totalCount= response.data?.meta?.total??0;

         if(_contactList.length<totalCount)
           {
             _hasMore=true;
           }
         else
           {
             _hasMore=false;
           }

      if ( _hasMore) _page++;
    } catch (e) {
      developer.log("Contacts API error: $e");

    } finally {
   _isLoading = false;  // Only clear initial loading
      _isLoadingMore = false;
      notifyListeners();
    }
  }

  /// Toggle contact selection
  void toggleContact(int index) {
    final contact = _contactList[index];
    if (contact.isSelectValue) {
      contact.isSelectValue = false;
      selectContact.remove(contact);
    } else {
      contact.isSelectValue = true;
      selectContact.add(contact);
    }
    notifyListeners();
  }

  /// Send invites to selected contacts
  Future<void> sendInvites() async {
    if (selectContact.isEmpty) {
      _showApiError("No contacts selected");
      return;
    }

    final contactIds = selectContact
        .where((c) => c.isSelectValue)
        .map((c) => c.id.toString())
        .toList();

    try {
      final response = await _myRepoAuth.inviteMember({"contact_ids": contactIds});

      if (response.success != true) {
        _showApiError(response.message ?? "Invite failed");
        return;
      }

      // Clear selection
      for (final contact in _contactList) {
        contact.isSelectValue = false;
      }
      selectContact.clear();

      _showSuccess("Invites sent successfully!");
    } catch (e) {
      _showApiError("Invite failed");
    }

    notifyListeners();
  }

  /// Generate invite link
  Future<void> generateInviteLinks() async {
    try {
      final response = await _myRepoAuth.generateInviteLink("", "");
      if (response.success == true) {
        encryptedUrl = response.data?.data.encryptedUrl ?? "";
      }
    } catch (e) {
      developer.log("Invite link error: $e");
    }
    notifyListeners();
  }

  /// Share invite link
  Future<void> shareInvite(BuildContext context) async {
    if (encryptedUrl.isEmpty) {
      _showApiError("No invite link available");
      return;
    }
    await Share.share(
      encryptedUrl,
      sharePositionOrigin: Rect.fromLTRB(0, 0, 10, 10),
    );
  }

  /// Reset search
  void resetSearch() {
    searchController.clear();
    _contactList.clear();
    _page = 1;
    _hasMore = true;
    notifyListeners();
    contactListAPI(isLoadMore: false);
  }

  /// Scroll listener for infinite scroll
  void _setupScrollListener() {
    scrollController.addListener(() {
      if (!scrollController.hasClients) return;

      final maxExtent = scrollController.position.maxScrollExtent;
      final current = scrollController.position.pixels;

      if (current >= maxExtent * 0.9 && !_isLoadingMore && _hasMore) {
        contactListAPI(isLoadMore: true);
      }
    });
  }

  /// Computed properties for UI
  double get syncProgress {
    final total = _prefs.getContactsTotal();
    final synced = _prefs.getContactsSynced();
    return total > 0 ? synced / total : 0.0;
  }

  bool get isSyncComplete => syncProgress >= 1.0;
  int get totalContacts => _contacts.length;
  int get selectedCount => selectContact.length;

  // UI Helpers
  void _showPermissionDialog() {
    DialogUtils.showMyDialog(
      title: "Contacts Access",
      subTitle:
          "Allow access to your contacts to invite friends and sync "
          "your address book.",
      submitButtonName: "Allow",
      cancelButtonName: "Not Now",
      onDoneTap: () async {
        Navigator.pop(navigatorGlobalKey.currentState!.context);
        // Route through `requestContactsSync` so we share one
        // code path for prompt → fetch → upload → refresh. Previously
        // this inlined its own `FlutterContacts.requestPermission` +
        // `fetchContacts` + `contactListAPI` sequence, which drifted
        // away from the canonical flow after the refactor.
        await requestContactsSync();
      },
      onCancelTap: () {
        Navigator.pop(navigatorGlobalKey.currentState!.context);
      },
    );
  }

  /// Shown when contacts permission was permanently denied by the user
  /// (iOS "Don't Allow" on a re-prompt, or Android "Don't ask again").
  /// System won't re-prompt automatically, so route to app settings.
  void _showOpenSettingsDialog() {
    DialogUtils.showMyDialog(
      title: "Contacts Access",
      subTitle:
          "Contacts access was denied. Please enable it in Settings to "
          "sync your contacts and invite friends.",
      submitButtonName: "Open Settings",
      cancelButtonName: "Cancel",
      onDoneTap: () {
        Navigator.pop(navigatorGlobalKey.currentState!.context);
        openAppSettings();
      },
      onCancelTap: () {
        Navigator.pop(navigatorGlobalKey.currentState!.context);
      },
    );
  }

  void _showApiError(String message) => showValidationDialog(message);
  void _showSuccess(String message) => getSuccessMessage(message);
  void _showErrorDialog(String message) => showValidationDialog(message);
}