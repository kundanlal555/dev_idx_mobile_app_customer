class IncomingCallData {
  final int callId;
  final String roomName;
  final String callType;
  final bool isGroup;
  final int? chatId;
  final int? chatGroupId;
  final String? groupName;
  final CallerInfo caller;

  IncomingCallData({
    required this.callId,
    required this.roomName,
    required this.callType,
    required this.isGroup,
    this.chatId,
    this.chatGroupId,
    this.groupName,
    required this.caller,
  });

  factory IncomingCallData.fromJson(Map<String, dynamic> json) {
    return IncomingCallData(
      callId: json['call_id'] ?? 0,
      roomName: json['room_name'] ?? '',
      callType: json['call_type'] ?? 'video',
      isGroup: json['is_group'] ?? false,
      chatId: json['chat_id'],
      chatGroupId: json['chat_group_id'],
      groupName: json['group_name'],
      caller: CallerInfo.fromJson(json['caller'] ?? {}),
    );
  }
}

class CallerInfo {
  final int id;
  final String firstName;
  final String lastName;
  final String otherUserAvatar;

  CallerInfo({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.otherUserAvatar,
  });

  String get fullName => "$firstName $lastName".trim();

  factory CallerInfo.fromJson(Map<String, dynamic> json) {
    return CallerInfo(
      id: json['id'] ?? 0,
      firstName: json['first_name'] ?? '',
      lastName: json['last_name'] ?? '',
      otherUserAvatar: json["otherUserAvatar"] ?? "",
    );
  }
}

class CallInitiateResponse {
  final int callId;
  final String roomName;
  final String? jwt;
  final String? meetingUrl;

  CallInitiateResponse({
    required this.callId,
    required this.roomName,
    this.jwt,
    this.meetingUrl,
  });

  factory CallInitiateResponse.fromJson(Map<String, dynamic> json) {
    return CallInitiateResponse(
      callId: json['call_id'] ?? 0,
      roomName: json['room_name'] ?? '',
      jwt: json['jwt'],
      meetingUrl: json['meeting_url'],
    );
  }
}

class CallEndedData {
  final int callId;
  final String reason;
  final int? duration;

  CallEndedData({required this.callId, required this.reason, this.duration});

  factory CallEndedData.fromJson(Map<String, dynamic> json) {
    return CallEndedData(
      callId: json['call_id'] ?? 0,
      reason: json['reason'] ?? 'ended',
      duration: json['duration'],
    );
  }
}

class CallHistoryItem {
  final int callId;
  final String callType;
  final String status;
  final int? duration;
  final DateTime? createdAt;
  final CallerInfo? caller;
  final CallerInfo? receiver;

  CallHistoryItem({
    required this.callId,
    required this.callType,
    required this.status,
    this.duration,
    this.createdAt,
    this.caller,
    this.receiver,
  });

  factory CallHistoryItem.fromJson(Map<String, dynamic> json) {
    return CallHistoryItem(
      callId: json['call_id'] ?? json['id'] ?? 0,
      callType: json['call_type'] ?? 'video',
      status: json['status'] ?? '',
      duration: json['duration'],
      createdAt:
          json['created_at'] != null
              ? DateTime.tryParse(json['created_at'])
              : null,
      caller:
          json['caller'] != null ? CallerInfo.fromJson(json['caller']) : null,
      receiver:
          json['receiver'] != null
              ? CallerInfo.fromJson(json['receiver'])
              : null,
    );
  }
}
