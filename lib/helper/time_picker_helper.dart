import '../AppUtils/app_export_file.dart';

abstract class TimeOnCompleteListener {
  void onTimeSelected(dynamic pickedTime);
}

class TimeHelper {
  BuildContext context = navigatorGlobalKey.currentState!.context;
  late TimeOnCompleteListener callback;

  TimeHelper(this.callback);

  Future<void> openTimePick({TimeOfDay? initialTime}) async {
    TimeOfDay initial = initialTime ?? TimeOfDay.now();

    TimeOfDay? pickedTime = await showTimePicker(
      context: context,
      initialTime: initial,
      builder: (BuildContext context, Widget? child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: Theme.of(context).colorScheme.copyWith(
              onSurface: Theme.of(context).textTheme.titleLarge!.color,
            ),
          ),
          child: child!,
        );
      },
    );

    if (pickedTime != null) {
      callback.onTimeSelected(pickedTime);
    } else {
      callback.onTimeSelected(null);
    }
  }
}
