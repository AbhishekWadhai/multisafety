import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:multisafety/app_constants/app_strings.dart';
import 'package:multisafety/services/update_stats.dart';
import 'package:syncfusion_flutter_datepicker/datepicker.dart';

class UserDetailsDataController extends GetxController {
  List<dynamic> users = List<dynamic>.from(Strings.endpointToList["user"]);
  List<dynamic> workPermits = Strings.workpermit;
  List<dynamic> tbtMeetings = Strings.meetings;
  List<dynamic> uaucs = Strings.uauc;
  List<dynamic> specificTrainings = Strings.specific;
  List<dynamic> inductions = Strings.induction;
  List<dynamic> unresolvedUauc = [];
  Rx<DateTimeRange?> selectedRange = Rx<DateTimeRange?>(null);
  RxBool isLoading = false.obs;
  final RxBool isSearching = false.obs;
  final groupedUserData = <Map<String, dynamic>>[].obs;
  final RxString searchQuery = ''.obs;

  @override
  void onInit() {
    super.onInit();
    groupDataByUser();
  }

  void groupDataByUser() {
    final grouped = users
        .where((user) {
          final roleName = user['role']?['roleName'];
          final userProjects = user['project'] as List<dynamic>?;

          return (roleName == 'Safety' || roleName == 'Execution') &&
              (userProjects?.any(
                    (proj) =>
                        proj['_id'] ==
                        Strings.endpointToList['project']?['_id'],
                  ) ??
                  false);
        })
        .map((user) {
          final userId = user['_id'];

          return {
            "user": user,
            "workPermits": workPermits
                .where((wp) => wp['createdby']?['_id'] == userId)
                .toList(),
            "tbts": tbtMeetings
                .where((tbt) => tbt['createdby']?['_id'] == userId)
                .toList(),
            "uaucs": uaucs
                .where((uauc) => uauc['createdby']?['_id'] == userId)
                .toList(),
            "specific": specificTrainings
                .where((spec) => spec['createdby']?['_id'] == userId)
                .toList(),
            "inductions": inductions
                .where((induction) => induction['createdby']?['_id'] == userId)
                .toList(),
            "unresolvedUaucs": uaucs
                .where(
                  (unresolved) =>
                      unresolved['assignedTo'].any((e) => e['_id'] == userId) &&
                      unresolved['status'] == "Open",
                )
                .toList(),
          };
        })
        .toList();

    groupedUserData.assignAll(grouped);
  }

  /// Filtered data based on search
  List<Map<String, dynamic>> get filteredUserData {
    if (searchQuery.value.trim().isEmpty) return groupedUserData;
    final query = searchQuery.value.toLowerCase();
    return groupedUserData.where((entry) {
      final name = entry['user']?['name']?.toString().toLowerCase() ?? '';
      return name.contains(query);
    }).toList();
  }

  /// Totals (based on all data, not filtered)
  int get totalWorkPermits {
    return groupedUserData.fold(
      0,
      (sum, entry) => sum + (entry['workPermits'] as List).length,
    );
  }

  int get totalTBTs {
    return groupedUserData.fold(
      0,
      (sum, entry) => sum + (entry['tbts'] as List).length,
    );
  }

  int get totalUAUCs {
    return groupedUserData.fold(
      0,
      (sum, entry) => sum + (entry['uaucs'] as List).length,
    );
  }

  int get totalSpecificTrainings {
    return groupedUserData.fold(
      0,
      (sum, entry) => sum + (entry['specific'] as List).length,
    );
  }

  int get totalInductions {
    return groupedUserData.fold(
      0,
      (sum, entry) => sum + (entry['inductions'] as List).length,
    );
  }

  int get totalUnresolved {
    return groupedUserData.fold(
      0,
      (sum, entry) => sum + (entry['unresolvedUaucs'] as List).length,
    );
  }

  int get totalAllItems {
    return totalWorkPermits +
        totalTBTs +
        totalUAUCs +
        totalSpecificTrainings +
        totalInductions;
  }

  String _format(DateTime date) => DateFormat('yyyy-MM-dd').format(date);
  Future<void> pickDateRange(BuildContext context) async {
    PickerDateRange? range;

    await Get.dialog(
      AlertDialog(
        title: const Text("Select Date Range"),
        content: SizedBox(
          height: 350,
          width: 320,
          child: SfDateRangePicker(
            selectionMode: DateRangePickerSelectionMode.range,
            showActionButtons: true,
            onSubmit: (Object? value) {
              if (value is PickerDateRange) {
                range = value;
                Get.back();
              }
            },
            onCancel: () => Get.back(),
          ),
        ),
      ),
    );
    print("checking null");
    if (range == null) return;
    print("checking null not returned");
    selectedRange.value = DateTimeRange(
      start: range!.startDate!,
      end: range!.endDate ?? range!.startDate!,
    );

    isLoading.value = true;

    await loadDateRangeData(
      from: _format(range!.startDate!),
      to: _format(range!.endDate ?? range!.startDate!),
      commonParams: {"page": 1, "list": 50},
    );
    reloadFromStrings();
    groupDataByUser();
    isLoading.value = false;

    update();
  }

  // Future<void> pickDateRange(BuildContext context) async {
  //   final DateTimeRange? range = await showDateRangePicker(
  //     context: context,
  //     firstDate: DateTime(2020),
  //     lastDate: DateTime.now(),
  //     initialDateRange: selectedRange.value,
  //   );

  //   if (range == null) return;

  //   selectedRange.value = range;
  //   isLoading.value = true;

  //   await loadDateRangeData(
  //     from: _format(range.start),
  //     to: _format(range.end),
  //     commonParams: {
  //       "page": 1,
  //       "list": 50,
  //     },
  //   );
  //   reloadFromStrings();
  //   groupDataByUser();
  //   isLoading.value = false;

  //   update();
  // }

  String get rangeLabel {
    final range = selectedRange.value;
    if (range == null) return "Select Date Range";
    return "${_format(range.start)} → ${_format(range.end)}";
  }

  void reloadFromStrings() {
    users = List<dynamic>.from(Strings.endpointToList["user"]);
    workPermits = Strings.workpermit;
    tbtMeetings = Strings.meetings;
    uaucs = Strings.uauc;
    specificTrainings = Strings.specific;
    inductions = Strings.induction;
  }
}
