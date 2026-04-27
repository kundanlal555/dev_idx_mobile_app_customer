
import '../AppUtils/app_export_file.dart';

abstract class CalendarOnCompleteListener {
  void onCalendarSuccessFile(dynamic startDate);
}

class CalendarHelper {
  DateTime? startDate;
  DateTime? endDate;
  BuildContext context = navigatorGlobalKey.currentState!.context;
  late CalendarOnCompleteListener callback;

  CalendarHelper(this.callback);

  Future<void> openDatePick(
      DateTime? initialDatee,
      ) async {
    DateTime firstDate = DateTime.now();

    DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: initialDatee,
      firstDate: DateTime(1950),
      lastDate: DateTime.now(),
      builder: (BuildContext context, Widget? child) {
        return Theme(
            data: Theme.of(context).copyWith(
                colorScheme: Theme.of(context).colorScheme.copyWith(
                    onSurface: Theme.of(context).textTheme.titleLarge!.color)),
            child: child!);
      },
    );

    if (pickedDate != null) {
      callback.onCalendarSuccessFile(pickedDate);
    } else {
      callback.onCalendarSuccessFile(null);
    }
  }
  Future<void> openEnableDatePick(
      DateTime? initialDatee,
      ) async {
    DateTime firstDate = DateTime.now();

    DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: initialDatee,
      firstDate: DateTime.now(),
      lastDate: DateTime(2050),
      builder: (BuildContext context, Widget? child) {
        return Theme(
            data: Theme.of(context).copyWith(
                colorScheme: Theme.of(context).colorScheme.copyWith(
                    onSurface: Theme.of(context).textTheme.titleLarge!.color)),
            child: child!);
      },
    );

    if (pickedDate != null) {
      callback.onCalendarSuccessFile(pickedDate);
    } else {
      callback.onCalendarSuccessFile(null);
    }
  }

  Future<void> openExpiryDatePick(
      DateTime? initialDatee,
      ) async {
    DateTime now = DateTime.now();
    DateTime firstDate = DateTime.now();

    DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: initialDatee,
      firstDate: DateTime(1950),
      lastDate: DateTime(2050),
      builder: (BuildContext context, Widget? child) {
        return Theme(
            data: Theme.of(context).copyWith(
                colorScheme: Theme.of(context).colorScheme.copyWith(
                    onSurface: Theme.of(context)
                        .textTheme
                        .titleLarge!
                        .color)), //change to your desired color

            child: child!);
      },
    ) ??
        initialDatee;

    if (pickedDate != null) {
      callback.onCalendarSuccessFile(pickedDate);
    } else {
      callback.onCalendarSuccessFile(null);
    }
  }
}

DateTime getPreviousMonday(DateTime currentDate) {
  int daysUntilMonday = currentDate.weekday - 1;
  return currentDate.subtract(Duration(days: daysUntilMonday));
}
