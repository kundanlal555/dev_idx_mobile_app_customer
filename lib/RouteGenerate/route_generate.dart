import 'dart:io';

import 'package:idx_client_app/NotificationScreen/notification_controller.dart';
import 'package:idx_client_app/ParticipateMemberScreen/Controller/participate_member_controller.dart';
import 'package:idx_client_app/ParticipateMemberScreen/participate_member_page.dart';
import 'package:idx_client_app/ReferralProgramScreen/Referral_controller.dart';
import 'package:idx_client_app/SwitchAccountScreen/account_switch_page.dart';
import 'package:idx_client_app/SwitchAccountScreen/forgot_account_switch.dart';

import '../../BuildingOnMapScreen/Controller/filter_building_controller.dart';
import '../../BuildingOnMapScreen/filter_building_page.dart';
import '../../ChatScreen/ArchiveListScreen/archived_page.dart';
import '../../ChatScreen/Controller/select_member_controller.dart';
import '../../ChatScreen/Controller/star_controller.dart';
import '../../ChatScreen/MediaScreen/media_page.dart';
import '../../ChatScreen/MessageCompoment/preview_document_widget.dart';
import '../../ChatScreen/ShareContactPage/Controller/share_contact_controller.dart';
import '../../ChatScreen/ShareContactPage/share_contact_page.dart';
import '../../ChatScreen/group_member_list_page.dart';
import '../../ChatScreen/select_member_page.dart';
import '../../HomeScreen/dashboard_detail_item_page.dart';
import '../../InviteScreen/Controller/invite_controller.dart';
import '../../InviteScreen/invite_page.dart';
import '../../ManageNeighborhoodScreen/Controller/apple_place_controller.dart';
import '../../ManageNeighborhoodScreen/Controller/google_map_controller.dart';
import '../../ManageNeighborhoodScreen/google_map_component.dart';
import '../../ProfileScreen/Controller/profile_controller.dart';
import '../../ProfileScreen/Controller/verify_otp_controller.dart';
import '../../ReminderScreen/Controller/set_reminder_controller.dart';
import '../AlarmScreen/alarm_screen.dart';
import '../reminder_alarm_scheduler.dart';
import '../../full_media_page.dart';
import '../AppUtils/app_export_file.dart';
import '../AppointmentScreen/Controller/craete_apointment_controller.dart';
import '../AppointmentScreen/Controller/view_attendees_controller.dart';
import '../ChatScreen/ArchiveListScreen/Controller/archived_controller.dart';
import '../ChatScreen/Controller/chat_profile_controller.dart';
import '../ChatScreen/ConversationScreen/conversation_page.dart';
import '../ChatScreen/ConversationScreen/full_image_message_component.dart';
import '../ChatScreen/MediaScreen/Controller/media_controller.dart';
import '../ChatScreen/UploadDocumentScreen/Controller/upload_document_controller.dart';
import '../ChatScreen/UploadDocumentScreen/group_name_list_page.dart';
import '../ChatScreen/star_list_page.dart';
import '../GroupChatScreen/Controller/add_member_list_controller.dart';
import '../GroupChatScreen/Controller/create_group_controller.dart';
import '../HomeScreen/Controller/favourite_item_controller.dart';
import '../HomeScreen/Controller/recently_controller.dart';
import '../ManageNeighborhoodScreen/manage_neighborhood_page.dart';
import '../Model/ChatModel/message_response_model.dart';
import '../RequestedCallScreen/Controller/google_set_location_controller.dart';
import '../RequestedCallScreen/google_set_location_map.dart';
import '../SwitchAccountScreen/Controller/account_switch_controller.dart';
import '../VideoCallScreen/Controller/video_call_controller.dart';
import '../VideoCallScreen/video_call_page.dart' hide VideoCallController;
import '../property_detail_Screen.dart';

class RouteGenerator {
  static bool _isSessionExpired = true;

  static Route<dynamic> generateRoute(RouteSettings settings) {
    dynamic args = settings.arguments;
    final routeName = settings.name ?? '/';

    // HANDLE DEEP LINKS — check saved link first, then route name as fallback
    final savedLink = PrefUtils().getDeepUrl();
    printLog("savedLink", savedLink.toString());
    final deepLinkUrl = savedLink!.isNotEmpty ? savedLink : routeName;

    // Parse as URI to check if it's a deep link path
    final uri = Uri.tryParse(deepLinkUrl);
    if (uri != null && uri.path != '/') {
      if (uri.path.startsWith('/register')) {
        final token = uri.queryParameters['token'] ?? '';
        final referralCode = uri.queryParameters['referralCode'] ?? '';

        return MaterialPageRoute(
          builder:
              (_) => ChangeNotifierProvider(
                create: (_) => SignUpController(token, referralCode),
                child: SignupPage(),
              ),
        );
      }

      if (uri.path.startsWith('/property')) {
        final propertyId =
            uri.pathSegments.length > 1 ? uri.pathSegments[1] : '';
        final token = uri.queryParameters['token'] ?? '';
        return MaterialPageRoute(
          builder:
              (_) => PropertyDetailScreen(
                propertyId: propertyId,
                inviteToken: token,
              ),
        );
      }
    }

    switch (settings.name) {
      case '/':
        // return MaterialPageRoute(builder: (_) => AccountSwitchPage());
        return PrefUtils().getUserModel() == null
            ? MaterialPageRoute(
              builder:
                  (_) => ChangeNotifierProvider(
                    create: (_) => loginController(),
                    child: LoginPage(),
                  ),
            )
            : MaterialPageRoute(
              builder:
                  (_) => ChangeNotifierProvider(
                    create: (_) => HomePageController("Home"),
                    // child: ManageNeighborhoodPage(),
                    child: HomePage(),
                  ),
            );

      case loginRoute:
        return MaterialPageRoute(
          builder:
              (_) => ChangeNotifierProvider(
                create: (_) => loginController(),
                child: LoginPage(),
              ),
        );

      case '/register':
        final uri = Uri.tryParse(settings.name ?? '');
        final token = uri?.queryParameters['token'] ?? '';
        final referralCode = uri?.queryParameters['referralCode'] ?? '';
        return MaterialPageRoute(
          builder:
              (_) => ChangeNotifierProvider(
                create: (_) => SignUpController(token, referralCode),
                child: SignupPage(),
              ),
        );
      case forgotPasswordRoute:
        return MaterialPageRoute(
          builder:
              (_) => ChangeNotifierProvider(
                create: (_) => ForgotPasswordController(),
                child: ForgotPasswordPage(),
              ),
        );
      case otpRoute:
        return MaterialPageRoute(
          builder:
              (_) => ChangeNotifierProvider(
                create:
                    (_) => OTPController(
                      args["email"],
                      args["isEmail"],

                      args["countryCode"],
                      args["phone"],
                    ),
                child: OtpPage(),
              ),
        );

      case resetPasswordRoute:
        return MaterialPageRoute(
          builder:
              (_) => ChangeNotifierProvider(
                create:
                    (_) => ResetPasswordController(
                      args["otp"],
                      args["isEmail"],
                      args["Email"],
                      args["phone"],
                      args["country_code"],
                      args["password_reset_token"],
                    ),
                child: ResetPasswordPage(),
              ),
        );

      case signupRoute:
        return MaterialPageRoute(
          builder:
              (_) => ChangeNotifierProvider(
                create:
                    (_) => SignUpController(
                      args["token"]?.toString() ?? "",
                      args["referralCode"]?.toString() ?? "",
                    ),
                // ✅ Convert to String safely
                child: SignupPage(),
              ),
        );
      case HomeRoute:
        // return MaterialPageRoute(builder: (_) => SendFeedBackPage());
        return MaterialPageRoute(
          builder:
              (_) => ChangeNotifierProvider(
                create:
                    (_) => HomePageController(args["selectTable"] ?? "Home"),
                // child: ManageNeighborhoodPage(),
                child: HomePage(),
              ),
        );
      case themeRoute:
        return MaterialPageRoute(builder: (_) => ThemePage());

      case referralProgramRoute:
        return MaterialPageRoute(
          builder:
              (_) => ChangeNotifierProvider(
                create: (_) => ReferralController(),
                child: ReferralProgramPage(),
              ),
        );

      case profileRoute:
        return MaterialPageRoute(
          builder:
              (_) => ChangeNotifierProvider(
                create: (_) => ProfileController(),
                child: ProfilePage(),
              ),
        );
      case sendFeedBackRoute:
        return MaterialPageRoute(builder: (_) => SendFeedBackPage());
      case changePasswordRoute:
        return MaterialPageRoute(
          builder:
              (_) => ChangeNotifierProvider(
                create: (_) => ChangePasswordController(),
                // child: ManageNeighborhoodPage(),
                child: ChangePasswordPage(),
              ),
        );

      case settingProfileRoute:
        return MaterialPageRoute(builder: (_) => SettingPage());
      case recentViewRoute:
        return MaterialPageRoute(
          builder:
              (_) => ChangeNotifierProvider(
                create: (_) => RecentlyController(),
                child: RecentViewPage(),
              ),
        );
      case verifyOtpRoute:
        return MaterialPageRoute(
          builder:
              (_) => VerifyOtpPage(
                subtitle: args["subTitle"],
                text: args["text"],
                title: args["title"],
              ),
        );

      case accountSwitchRoute:
        return MaterialPageRoute(
          builder:
              (_) => ChangeNotifierProvider(
                create:
                    (_) => AccountSwitchController(
                      args["tab"],
                      args["email"],
                      args["phone"],
                      args["countryCode"],
                    ),

                child: AccountSwitchPage(
                  accountSwitchModel: args["switchModel"],
                ),
              ),
        );
      case forgotAccountSwitchRoute:
        return MaterialPageRoute(
          builder:
              (_) =>
                  ForgotAccountSwitch(accountSwitchModel: args["switchModel"]),
        );
      case dashboardItemDetailRoute:
        return MaterialPageRoute(
          builder:
              (_) => ChangeNotifierProvider(
                create:
                    (_) => HomeDetailProvider(
                      args["propertyId"],
                      args["index"],
                      args["isLike"],
                      args["propertyList"],
                    ),

                child: DashboardDetailItemPage(
                  threeViewMedia: args["threeViewMedia"] ?? [],
                  videoMedia: args["videoMedia"] ?? [],
                  propertyType: args["propertyType"] ?? "",
                  buildingPrice: args["buildingPrice"] ?? "0",
                  // "${dashBoardController.propertyList[index].leaseAmount} ${dashBoardController.propertyList[index].leasePerUnit}"}",
                  numberOfBathRoom: args["numberOfBathRoom"] ?? "0",
                  numberOfBedRoom: args["numberOfBedRoom"] ?? "0",
                  index: args["index"],
                  address: args["address"],
                  postTime: args["postTime"],
                  buildingMedia: args["buildingMedia"],
                  isLike: args["isLike"],
                  description: args["description"],
                  onCLick: () {},
                  onCLickLike: () {},
                  numberOfArea: args["numberOfArea"],
                  mlmNumber: args["mls"],
                  status: args["status"],
                ),
              ),
        );

      // case homeDetailRoute:
      //   return ;
      // return MaterialPageRoute(
      //   builder:
      //       (_) => ChangeNotifierProvider(
      //         create:
      //             (_) => HomeDetailProvider(
      //               args["propertyId"],
      //               args["heroTag"],
      //               false,
      //             ),
      //
      //         child: HomeDetailPage(),
      //       ),
      // );
      case galleryViewRoute:
        return MaterialPageRoute(
          builder:
              (_) => ChangeNotifierProvider(
                create:
                    (_) => GalleryViewController(
                      args["imageUrl"],

                      args["videoUrl"],
                      args["threeViewUrl"],
                    ),
                child: GalleryViewPage(),
              ),
        );
      case favouriteItemRoute:
        return MaterialPageRoute(
          builder:
              (_) => ChangeNotifierProvider(
                create: (_) => FavouriteItemController(),
                child: FavouriteItemPage(),
              ),
        );
      //

      case setNeighborHoodRoute:
        return MaterialPageRoute(
          builder:
              (_) => MultiProvider(
                providers: [
                  ChangeNotifierProvider(create: (_) => PlaceProvider()),
                  ChangeNotifierProvider(create: (_) => ApplePlaceController()),
                  ChangeNotifierProvider(
                    create: (_) => GooglePlaceController(),
                  ),
                ],
                child: SetNeighborhoodPage(),
              ),
        );

      case addGroupChatRoute:
        return MaterialPageRoute(builder: (_) => AddGroupMemberPage());
      case medianLinkDocRoute:
        return MaterialPageRoute(builder: (_) => MediaLinkDocPage());
      case chatProfileRoute:
        return MaterialPageRoute(
          builder:
              (_) => ChangeNotifierProvider(
                create:
                    (_) => ChatProfileController(
                      args["chatId"].toString(),
                      args["otherUserId"].toString(),
                      args["isMessagePage"],
                    ),
                child: ChatProfilePage(),
              ),
        );

      case createAppointmentRoute:
        //CreateAppointmentController
        return MaterialPageRoute(
          builder:
              (_) => ChangeNotifierProvider(
                create: (_) => CreateAppointmentController(),
                child: CreateAppointmentPage(),
              ),
        );

      case setReminderRoute:
        return MaterialPageRoute(builder: (_) => SetReminderPage());
      case createChatGroupRoute:
        return MaterialPageRoute(
          builder:
              (_) => ChangeNotifierProvider(
                create: (_) => CreateGroupController(),
                child: CreateChatGroupPage(),
              ),
        );

      case addMemberRoute:
        return MaterialPageRoute(
          builder:
              (_) => ChangeNotifierProvider(
                create:
                    (_) => AddMemberListController(args["selectMemberList"]),
                child: AddMemberPage(),
              ),
        );
      case setLocationMapRoute:
        if (Platform.isIOS) {
          return MaterialPageRoute(
            builder:
                (_) => ChangeNotifierProvider(
                  create: (_) => SetLocationPageController(),
                  child: SetLocationMapPage(
                    location: args["location"] ?? "",
                    address: args["address"] ?? "",
                  ),
                ),
          );
        } else {
          return MaterialPageRoute(
            builder:
                (_) => ChangeNotifierProvider(
                  create: (_) => GoogleSetLocationController(),
                  child: GoogleSetLocationMapPage(
                    location: args["location"] ?? "",
                    address: args["address"] ?? "",
                  ),
                ),
          );
        }

      // case selectDocumentRoute:
      //   return MaterialPageRoute(builder: (_) => SelectDocumentPage());
      case verifyProfileRoute:
        return MaterialPageRoute(
          builder:
              (_) => ChangeNotifierProvider(
                create:
                    (_) => VerifyOTPController(
                      args["email"],
                      args["phone"],
                      args["countryCode"],
                      args["profileRoute"],
                    ),
                child: VerifyProfilePage(
                  titleAppBar: args["titleAppBar"],
                  title: args["title"],
                  titleOtp: args["titleOtp"],
                ),
              ),
        );
      case conversationRoute:
        return MaterialPageRoute(
          builder:
              (_) => ConversationPage(
                chatId: args["chatId"],
                groupId: args["chatGroupId"],
                chatModel: args["chatModel"],
                isGroup: args["isGroup"],
                isOnline:
                    args["isOnline"].toString().toLowerCase() == "online"
                        ? true
                        : false,
                block: args["block"] ?? false,
                isLeftGroup: args["isLeft"] ?? 0,
                // Optional deep-link target: callers (notifications,
                // search results, shared links) can pass a message ID
                // to scroll-to + highlight after the chat loads.
                // Accepts String / int — normalised to String or null.
                highlightMessageId: args["highlightMessageId"]?.toString(),
              ),
        );
      case uploadDocumentRoute:
        return MaterialPageRoute(
          builder:
              (_) => ChangeNotifierProvider(
                create:
                    (_) => UploadDocumentController(
                      chatId: args["chatId"],
                      messageId: args["messageId"],
                      userRequestDocumentList: args["documentList"],
                    ),
                child: UploadDocumentPage(),
              ),
        );
      case chatMessageListRoute:
        return MaterialPageRoute(
          builder:
              (_) => ChangeNotifierProvider(
                create: (_) => ChatProvider(),
                child: ChatListPage(count: 0),
              ),
        );

      case requestedSubmitRoute:
        return MaterialPageRoute(builder: (_) => RequestSubmitPage());
      case manageNeighborhoodRoute:
        if (Platform.isAndroid) {
          return MaterialPageRoute(
            // Returns Route ✅
            builder:
                (_) => MultiProvider(
                  // MultiProvider is Widget ✅
                  providers: [
                    ChangeNotifierProvider(create: (_) => PlaceProvider()),
                    ChangeNotifierProvider(
                      create: (_) => GoogleMapComponentController(),
                    ),
                  ],
                  child: GoogleMapComponent(), // Final widget ✅
                ),
          );
          // return MaterialPageRoute(
          //   builder:
          //       (_) => ChangeNotifierProvider(
          //         create: (_) => GoogleMapComponentController(),
          //         child: GoogleMapComponent(),
          //       ),
          // );
        } else {
          return MaterialPageRoute(
            builder:
                (_) => ChangeNotifierProvider(
                  create: (_) => NeighborhoodProvider(),
                  child: ManageNeighborhoodPage(),
                ),
          );
        }

      case filterBuildingRoute:
        return MaterialPageRoute(
          builder:
              (_) => ChangeNotifierProvider(
                create:
                    (_) => FilterBuildingController(
                      filter: args["filter"],
                      userFilter: args["filterValue"],
                    ),
                child: FilterBuildingPage(),
              ),
        );

      case notificationRoute:
        return MaterialPageRoute(
          builder:
              (_) => ChangeNotifierProvider(
                create: (_) => NotificationController(),
                child: NotificationPage(),
              ),
        );

      case viewAttendeeListRoute:
        return MaterialPageRoute(
          builder:
              (_) => ChangeNotifierProvider(
                create: (_) => ViewAttendeesController(args["attendees"]),
                child: ViewAttendeeListPage(),
              ),
        );
      case memberListRoute:
        return MaterialPageRoute(
          builder:
              (_) => ChangeNotifierProvider(
                create: (_) => MemberController(),
                child: MemberPage(),
              ),
        );
      case fullViewMediaRoute:
        return MaterialPageRoute(
          builder:
              (_) => FullImageMessageComponent(
                imageUrl: args["imageUrl"],
                name: args["name"],
              ),
        );

      case fullMediaRoute:
        return MaterialPageRoute(
          builder:
              (_) => FullMediaPage<Media>(
                imageUrl: args["media"],
                selectIndex: args["index"],
                name: args["name"],
                getImageUrl: (p1) => p1.mediaUrl,
              ),
        );

      case viewFullMediaRoute:
        return MaterialPageRoute(
          builder:
              (_) => FullMediaPage<MessageModel>(
                imageUrl: args["media"]!,
                selectIndex: args["index"] as int,
                name: args["name"] as String,
                getImageUrl:
                    (p1) => p1.fileData!.fileUrl, // ✅ Matches MessageModel
              ),
        );

      case fullMediaDashboardRoute:
        return MaterialPageRoute(
          builder:
              (_) => FullMediaPage<Media>(
                imageUrl: args["media"],
                selectIndex: args["index"],
                name: args["name"],
                getImageUrl: (p1) => p1.mediaUrl ?? "",
              ),
        );
      case contactListRoute:
        return MaterialPageRoute(
          builder:
              (_) => ChangeNotifierProvider(
                create: (_) => ContactController(),
                child: ContactListPage(),
              ),
        );
      case selectMemberRoute:
        return MaterialPageRoute(
          builder:
              (_) => ChangeNotifierProvider(
                create: (_) => SelectMemberController(),
                child: SelectMemberPage(),
              ),
        );
      case starListRoute:
        return MaterialPageRoute(
          builder:
              (_) => ChangeNotifierProvider(
                create: (_) => StarController(args["chatId"]),
                child: StarListPage(
                  chatId: args["chatId"],
                  groupMember: args["groupMember"],
                ),
              ),
        );
      case inviteMemberRoute:
        return MaterialPageRoute(
          builder:
              (_) => ChangeNotifierProvider(
                create: (_) => InviteController(),
                child: InvitePage(),
              ),
        );
      case archivedRoute:
        return MaterialPageRoute(
          builder:
              (_) => ChangeNotifierProvider(
                create: (_) => ArchivedController(),
                child: ArchivedPage(),
              ),
        );
      case shareContactRoute:
        return MaterialPageRoute(
          builder:
              (_) => ChangeNotifierProvider(
                create: (_) => ShareContactController(),
                child: ShareContactPage(),
              ),
        );
      case mediaPageRoute:
        return MaterialPageRoute(
          builder:
              (_) => ChangeNotifierProvider(
                create: (_) => MediaController(args["chatId"]),
                child: MediaPage(),
              ),
        );
      case previewPhotoPage:
        return MaterialPageRoute(
          builder:
              (_) => PreviewDocumentWidget(
                urlFile: args["urlFile"],
                fileType: args["filetype"] ?? "",
                reason: args["reason"] ?? "",
                fileName:  args["fileName"] ?? "",

              ),
        );

      case reminderRoutePage:
        return MaterialPageRoute(
          builder:
              (_) => ChangeNotifierProvider(
                create:
                    (_) => SetReminderController(args["chatId"], args["edit"]),
                child: SetReminderPage(),
              ),
        );

      case groupMemberListRoutePage:
        return MaterialPageRoute(
          builder:
              (_) => GroupMemberListPage(
                groupMember: args["groupMemberList"],
                chatId: args["chatId"],
                otherUserId: args["otherUserId"],
              ),
        );
      case groupNameListRoute:
        return MaterialPageRoute(
          builder:
              (_) => GroupNameListPage(
                groupMember: args["groupMemberList"],
                chatId: args["chatId"] ?? "",
                otherUserId: args["otherUserId"] ?? "",
              ),
        );
      // case videoCallRoute:
      //   return MaterialPageRoute(
      //     builder:
      //         (_) =>
      //         // ChangeNotifierProvider(
      //         //             create:
      //         //                 (_) => VideoCallController(
      //         //
      //         //                   otherUserId: args["otherUserId"],
      //         //
      //         //
      //         //
      //         //                   isIncoming: args["isIncoming"] ?? false,
      //         //
      //         //
      //         //
      //         //                   chatGroupId: args["chatGroupId"],
      //         //                   groupUserIds:
      //         //                       args["groupUserIds"] != null
      //         //                           ? List<int>.from(args["groupUserIds"])
      //         //                           : null,
      //         //
      //         //
      //         //
      //         //                 ),
      //         VideoCallPage(
      //           otherUserAvatar: args["otherUserAvatar"],
      //           callId: args["callId"],
      //           chatGroupId: args["chatGroupId"],
      //           chatId: args["chatId"],
      //           groupUserIds:
      //               args["groupUserIds"] != null
      //                   ? List<int>.from(args["groupUserIds"])
      //                   : null,
      //           jwt: args["jwt"],
      //           meetingUrl: args["meetingUrl"],
      //           otherUserId: args["otherUserId"],
      //           roomName: args["roomName"],
      //           isIncoming: args["isIncoming"],
      //           otherUserName: args["otherUserName"] ?? "",
      //           audioOnly: args["audioOnly"] ?? false,
      //         ),
      //   );
      case participateMemberRoute:
        return MaterialPageRoute(
          builder:
              (_) => ChangeNotifierProvider(
                create: (_) => ParticipateMemberController(args["chatId"]),
                child: ParticipateMemberPage(),
              ),
        );
      case alarmScreenRoute:
        return MaterialPageRoute(
          fullscreenDialog: true,
          builder: (_) => AlarmScreen(payload: args as AlarmPayload),
        );
      default:
        return MaterialPageRoute(
          builder:
              (_) => Scaffold(
                body: Center(
                  child: Text('No route defined for ${settings.name}'),
                ),
              ),
        );
    }
  }
}
