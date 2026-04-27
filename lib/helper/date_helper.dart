import 'package:intl/intl.dart';

import '../AppUtils/app_export_file.dart';

class DateHelper {
  static final _dateFormatLog = DateFormat("MM/dd/yyyy");
  static final _dateFormatEEEMMD = DateFormat("EEE MMM d");
  static final _dateYYYMMDDHMMA = DateFormat("MMM dd, yyyy h:mm a");
  static final _24dateYYYMMDDHMMA = DateFormat("yyyy-MM-dd HH:mm");
  static final _dateFormatYYYYMMDD = DateFormat('yyyy-MM-dd');
  static final _dateFormatDDMMYYYY = DateFormat('dd/MM/yyyy');
  static final _dateFormatMMddyyyy = DateFormat('MM-dd-yyyy');
  static final _dateFormatddMMYYYY = DateFormat('MMM dd, yyyy');
  static final _onlyTimehhmma = DateFormat('hh:mm a');
  static final _dateFormatYMMMM = DateFormat.yMMMM();

  ///static final _dateFormatYYYYMMDDSSS = DateFormat('yyyy-MM-dd HH:mm:ss.SSSSSS');

  static String getDate(String date) {
    if (date == "" || date == "null") {
      return "";
    } else {
      return _dateFormatLog.format(DateTime.parse(date));
    }
  }

  static String getDateYYDDMM(String date) {
    return _dateFormatYYYYMMDD.format(DateTime.parse(date));
  }

  static String getDateDDMMYYYY(String date) {
    return _dateFormatDDMMYYYY.format(DateTime.parse(date));
  }

  static String getDateMMddyyyy(String date) {
    return _dateFormatMMddyyyy.format(DateTime.parse(date));
  }

  static String getDateEEEMMD(String date) {
    return _dateFormatEEEMMD.format(DateTime.parse(date));
  }

  static String getTimeHHMMA(DateTime date) {
    return _onlyTimehhmma.format(date);
  }
  static String getDateYYYMMDDHMMA(DateTime date) {
    return _dateYYYMMDDHMMA.format(date);
  }

  static String getDate24YYYMMDDHMMA(DateTime date) {
    return _24dateYYYMMDDHMMA.format(date);
  }

  static String formatTimeOfDay(TimeOfDay tod) {
    final now = DateTime.now();
    final dt = DateTime(now.year, now.month, now.day, tod.hour, tod.minute);
    final format = DateFormat('hh:mm a'); // or 'HH:mm' for 24-hour
    return format.format(dt);
  }

  static String getMonthYearName(DateTime date) {
    return _dateFormatYMMMM.format(date);
  }

  static String getDateddMMYYYY(String date) {
    return _dateFormatddMMYYYY.format(DateTime.parse(date));
  }

  static DateTime convertStringToDateTime(String date) {
    String newDateString = convertDateFormat(
      date,
      'MM/dd/yyyy',
      'yyyy-MM-dd HH:mm:ss.SSSSSS',
    );

    return DateFormat('yyyy-MM-dd HH:mm:ss.SSSSSS').parse(newDateString);
  }

static  String combineDateTimeToIso(String date, String time) {
    // Example inputs:
    // date = "2025-10-16"
    // time = "6:30 PM" or "18:30"

    try {
      DateTime dateTime;

      // Detect if time is in 12-hour (AM/PM) or 24-hour format
      if (time.toLowerCase().contains('am') || time.toLowerCase().contains('pm')) {
        // Parse 12-hour format (e.g., "6:30 PM")
        final format = DateFormat("yyyy-MM-dd h:mm a");
        dateTime = format.parse("$date $time");
      } else {
        // Parse 24-hour format (e.g., "18:30")
        dateTime = DateTime.parse("$date $time:00");
      }

      // Convert to UTC and return ISO string
      return dateTime.toLocal().toIso8601String();
    } catch (e) {
      // Handle parsing errors
      printLog("Error combining date and time:","$e");
      return "";
    }
  }
}

String convertDateFormat(
  String originalDateString,
  String originalFormat,
  String newFormat,
) {
  DateTime originalDate = DateFormat(originalFormat).parse(originalDateString);
  return DateFormat(newFormat).format(originalDate);
}
