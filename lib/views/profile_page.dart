import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lottie/lottie.dart';
import 'package:multisafety/app_constants/app_strings.dart';
import 'package:multisafety/controllers/profile_page_controller.dart';
import 'package:multisafety/services/forgot_password.dart';

import 'package:multisafety/views/location_picker_page.dart';
import 'package:signature/signature.dart';

class ProfilePage extends StatelessWidget {
  final controller = Get.put(ProfileController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_none),
            onPressed: () {},
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Obx(
              () => Row(
                children: [
                  CircleAvatar(
                    radius: 30,
                    backgroundImage: NetworkImage(
                      controller.profileImage.value,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        Strings.userName,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        Strings.roleName,
                        style: TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            _buildExpandableSettingsTile(
              icon: Icons.person,
              title: 'Personal information',
              subItems: [
                "${Strings.endpointToList["userDetails"]["emailId"]}",
                "${Strings.endpointToList["userDetails"]["phone"]}",
                "${Strings.endpointToList["userDetails"]["address"]}",
              ],
            ),
            const SizedBox(height: 24),
            const Text(
              "Settings",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            _buildSettingsTile(
              Icons.lock_open_sharp,
              'Change Password',
              context,
            ),
            // _buildSettingsTile(
            //     Icons.admin_panel_settings_rounded, 'Signatures'),
            _buildLocationsExpansionTile(controller),
            _buildSignatureExpansionTile(controller),
          ],
        ),
      ),
    );
  }

  Widget _buildSettingsTile(IconData icon, String title, BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: Colors.black),
      title: Text(title),
      onTap: () {
        showModalBottomSheet(
          enableDrag: false,
          isDismissible: false,
          context: context,
          isScrollControlled: true,
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          builder: (context) {
            final viewInsets = MediaQuery.of(context).viewInsets;

            return WillPopScope(
              onWillPop: () async {
                return await showCloseConfirmation(context);
              },
              child: Padding(
                padding: EdgeInsets.only(bottom: viewInsets.bottom),
                child: FractionallySizedBox(
                  heightFactor: 0.5,
                  child: ForgotPasswordDialog(title: "Change Password"),
                ),
              ),
            );
          },
        ).whenComplete(() {
          if (Get.isRegistered<ForgotPasswordController>()) {
            Get.delete<ForgotPasswordController>();
          }
        });
      },
    );
  }

  Widget _buildExpandableSettingsTile({
    required IconData icon,
    required String title,
    required List<String> subItems,
  }) {
    return ExpansionTile(
      expansionAnimationStyle: AnimationStyle(
        curve: Curves.easeIn, // Smooth easing
        reverseCurve: Curves.easeInOut, // Smooth collapse
        duration: Duration(milliseconds: 200), // Slow and smooth
        reverseDuration: Duration(milliseconds: 200),
      ),
      leading: Icon(icon, color: Colors.black),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w500)),
      trailing: const Icon(Icons.keyboard_arrow_down),
      children: subItems
          .map(
            (item) => ListTile(
              title: Text(item),
              onTap: () {
                // You can use Get.to(...) to navigate
                // Example: Get.to(() => PersonalInfoPage());
              },
            ),
          )
          .toList(),
    );
  }

  Widget _buildSignatureExpansionTile(ProfileController controller) {
    return Obx(
      () => ExpansionTile(
        leading: const Icon(
          Icons.admin_panel_settings_rounded,
          color: Colors.black,
        ),
        title: const Text(
          'Signatures',
          style: TextStyle(fontWeight: FontWeight.w500),
        ),
        trailing: const Icon(Icons.keyboard_arrow_down),
        children: [
          ...controller.savedSignatures.asMap().entries.map((entry) {
            int index = entry.key;
            Uint8List signature = entry.value.imageBytes;
            return ListTile(
              leading: Image.memory(signature, height: 30),
              trailing: IconButton(
                icon: const Icon(Icons.delete, color: Colors.red),
                onPressed: () => controller.removeSignature(index),
              ),
            );
          }).toList(),
          ListTile(
            leading: const Icon(Icons.add),
            title: const Text('Add Signature'),
            onTap: () async {
              final data = await Get.bottomSheet(SignaturePage());
              if (data != null && data is SignatureController) {
                controller.addSignature(data);
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _buildLocationsExpansionTile(ProfileController controller) {
    return Obx(
      () => ExpansionTile(
        leading: const Icon(Icons.location_on, color: Colors.black),
        title: const Text(
          'Locations',
          style: TextStyle(fontWeight: FontWeight.w500),
        ),
        trailing: const Icon(Icons.keyboard_arrow_down),
        children: [
          ...controller.savedLocations.asMap().entries.map((entry) {
            int index = entry.key;
            String location = entry.value;
            return ListTile(
              title: Text(location),
              trailing: IconButton(
                icon: const Icon(Icons.delete, color: Colors.red),
                onPressed: () => controller.removeLocation(index),
              ),
            );
          }).toList(),
          ListTile(
            leading: const Icon(Icons.add),
            title: const Text('Add Location'),
            onTap: () async {
              String? selectedLocation = await Get.to(
                () => LocationPickerPage(),
              );
              if (selectedLocation != null &&
                  selectedLocation.trim().isNotEmpty) {
                controller.addLocation(selectedLocation.trim());
              }
            },
          ),
        ],
      ),
    );
  }
}

class SignaturePage extends StatelessWidget {
  final SignatureController controller = SignatureController(
    penStrokeWidth: 3,
    penColor: Colors.black,
    exportBackgroundColor: Colors.white,
  );

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
        color: Colors.white,
      ),
      child: Column(
        children: [
          const SizedBox(height: 10),
          Text(
            "Signature",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(18.0),
              child: Signature(
                controller: controller,
                backgroundColor: Colors.grey[200]!,
              ),
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              ElevatedButton.icon(
                icon: const Icon(Icons.clear),
                label: const Text("Clear"),
                onPressed: () => controller.clear(),
              ),
              ElevatedButton.icon(
                icon: const Icon(Icons.save),
                label: const Text("Save"),
                onPressed: () async {
                  if (controller.isNotEmpty) {
                    final SignatureController data = await controller;

                    Get.back(result: data);
                  }
                },
              ),
            ],
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}

Widget _locationInputDialog() {
  final TextEditingController locationController = TextEditingController();
  return AlertDialog(
    title: const Text('Add Location'),
    content: TextField(
      controller: locationController,
      decoration: const InputDecoration(hintText: "Enter location"),
    ),
    actions: [
      TextButton(onPressed: () => Get.back(), child: const Text('Cancel')),
      TextButton(
        onPressed: () => Get.back(result: locationController.text),
        child: const Text('Add'),
      ),
    ],
  );
}
