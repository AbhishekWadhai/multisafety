import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:multisafety/app_constants/app_strings.dart';
import 'package:multisafety/controllers/dynamic_form_contoller.dart';
import 'package:multisafety/model/form_data_model.dart';
import 'package:multisafety/services/location_service.dart';

import 'form_extras.dart';

Widget buildGeolocation(
  PageField field,
  bool isEditable,
  DynamicFormController controller,
) {
  // Ensure the observable exists
  controller.formData.putIfAbsent(field.headers, () => Rx<dynamic>(""));

  // Create a persistent TextEditingController for display
  final textController = TextEditingController();

  return Obx(() {
    final value = controller.formData[field.headers]!.value as String? ?? "";
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (textController.text != value) {
        textController.text = value;
      }
    });
    // keep text field in sync

    double? latitude, longitude;
    final regex = RegExp(r'\(([^,]+),\s*([^)]+)\)');
    final match = regex.firstMatch(value);

    if (match != null) {
      latitude = double.tryParse(match.group(1)!);
      longitude = double.tryParse(match.group(2)!);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          field.title,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
        TextFormField(
          controller: textController,
          readOnly: true,
          decoration: kTextFieldDecoration("Location").copyWith(),
          validator: isEditable ? controller.validateTextField : null,
          onTap: isEditable
              ? () async {
                  if (!controller.isOnline.value) {
                    Get.snackbar(
                      "Offline",
                      "Map requires internet.",
                      backgroundColor: Colors.red,
                      colorText: Colors.white,
                    );
                    return;
                  }

                  // If already has value → use it, else fetch first
                  String value =
                      controller.formData[field.headers]!.value as String? ??
                      "";

                  if (value.isEmpty) {
                    Get.snackbar(
                      "No Location Selected",
                      "Select location to view on map.",
                      backgroundColor: Colors.red,
                      colorText: Colors.white,
                    );
                    return;
                  }

                  final match = RegExp(
                    r'\(([^,]+),\s*([^)]+)\)',
                  ).firstMatch(value);

                  double lat = 0, lng = 0;

                  if (match != null) {
                    lat = double.tryParse(match.group(1)!) ?? 0;
                    lng = double.tryParse(match.group(2)!) ?? 0;
                  }

                  showGeolocationDialog(
                    latitude: lat,
                    longitude: lng,
                    onLocationSelected: (newPos) {
                      final newValue =
                          "(${newPos.latitude}, ${newPos.longitude})";

                      controller.formData[field.headers]!.value = newValue;

                      // ✅ Save to recents
                      if (!Strings.savedLocations.contains(newValue)) {
                        Strings.savedLocations.add(newValue);
                      }
                    },
                  );
                }
              : null,
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: ElevatedButton.icon(
                icon: const Icon(Icons.my_location),
                label: const Text("Live"),
                onPressed: isEditable
                    ? () async {
                        if (!controller.isOnline.value) {
                          Get.snackbar(
                            "Offline",
                            "Live location requires internet.",
                            backgroundColor: Colors.red,
                            colorText: Colors.white,
                          );
                          return;
                        }

                        await controller.fetchGeolocation(field.headers);

                        // final value =
                        //     controller.formData[field.headers]!.value as String;

                        // final match =
                        //     RegExp(r'\(([^,]+),\s*([^)]+)\)').firstMatch(value);
                      }
                    : null,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: ElevatedButton.icon(
                icon: const Icon(Icons.history),
                label: const Text("Saved"),
                onPressed: isEditable
                    ? () {
                        _showSavedLocationsBottomSheet(
                          controller,
                          field.headers,
                        );
                      }
                    : null,
              ),
            ),
          ],
        ),
        if (!isEditable)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 10.0),
            child: Text(
              "Location is read-only.",
              style: TextStyle(color: Colors.grey),
            ),
          ),
        const SizedBox(height: 10),
      ],
    );
  });
}

void _showSavedLocationsBottomSheet(
  DynamicFormController controller,
  String fieldKey,
) {
  final savedLocations = Strings.savedLocations;

  if (savedLocations.isEmpty) {
    Get.snackbar(
      "No Locations",
      "No saved locations available.",
      backgroundColor: Colors.orange,
      colorText: Colors.white,
    );
    return;
  }

  Get.bottomSheet(
    Container(
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: ListView.builder(
        shrinkWrap: true,
        itemCount: savedLocations.length,
        itemBuilder: (context, index) {
          final loc = savedLocations[index];

          return ListTile(
            leading: const Icon(Icons.location_on),
            title: Text(loc),
            onTap: () {
              controller.updateFormData(fieldKey, loc);
              //controller.formData[fieldKey]!.value = loc;
              Get.back();
            },
          );
        },
      ),
    ),
  );
}
