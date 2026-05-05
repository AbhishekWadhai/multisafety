import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:path_provider/path_provider.dart';
import 'package:multisafety/app_constants/app_strings.dart';
import 'package:multisafety/model/signature_model.dart';
import 'package:multisafety/services/image_service.dart';
import 'package:multisafety/services/shared_preferences.dart';
import 'package:multisafety/widgets/progress_indicators.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:signature/signature.dart';

class ProfileController extends GetxController {
  RxList<SignatureData> savedSignatures = <SignatureData>[].obs;
  var profileImage =
      "https://static.vecteezy.com/system/resources/thumbnails/020/765/399/small/default-profile-account-unknown-icon-black-silhouette-free-vector.jpg"
          .obs;

  /// Store multiple signatures
  //RxList<Uint8List> savedSignatures = <Uint8List>[].obs;

  @override
  void onInit() {
    // TODO: implement onInit
    super.onInit();
    loadSavedSignatures();
    loadSavedLocations();
  }

  // NEW: Store saved locations
  var savedLocations = <String>[].obs;

  void addLocation(String location) async {
    if (location.isNotEmpty) {
      savedLocations.add(location);
      await saveLocationToPrefs(savedLocations);
    }
  }

  void removeLocation(int index) {
    savedLocations.removeAt(index);
  }

  void addSignature(SignatureController signature) async {
    try {
      // Uint8List? bytes = await signature.toPngBytes();
      String? uploadedUrl = await uploadSignature(
        "signature",
        "specific/image",
        signature,
      );

      if (uploadedUrl != null && uploadedUrl.isNotEmpty) {
        final imageBytes = await signature.toPngBytes();
        if (imageBytes != null) {
          final newSignature = SignatureData(
            imageBytes: imageBytes,
            imageUrl: uploadedUrl,
          );

          savedSignatures.add(newSignature);
          await saveSignaturesToPrefs(savedSignatures.toList());
        }
      }
    } catch (e) {
      print(e);
    }
  }

  void removeSignature(int index) async {
    savedSignatures.removeAt(index);
    await saveSignaturesToPrefs(savedSignatures.toList());
  }

  Future<List<SignatureData>> loadSignaturesFromPrefs() async {
    final prefs = await SharedPreferences.getInstance();

    final jsonList = prefs.getStringList('signatures');

    if (jsonList == null) return [];

    return jsonList
        .map((item) => SignatureData.fromJson(jsonDecode(item)))
        .toList();
  }

  Future<void> loadSavedSignatures() async {
    final loaded = await loadSignaturesFromPrefs();
    savedSignatures.assignAll(loaded);
  }

  Future<void> loadSavedLocations() async {
    final loadedLocations = await SharedPrefService().getStringList(
      'locations',
    );
    savedLocations.value = loadedLocations ?? [];
  }

  Future<String?> uploadSignature(
    String key,
    String endpoint,
    SignatureController controller,
  ) async {
    File? imageFile;

    if (controller != null && controller.isNotEmpty) {
      // Show the loading dialog
      Get.dialog(
        const Center(child: ImageProgressIndicator()),
        barrierDismissible: false, // Prevent dismissing the dialog
      );

      try {
        // Convert the signature to bytes
        final bytes = await controller.toPngBytes();
        final directory = await getApplicationDocumentsDirectory();
        final fileName =
            'signature_${DateTime.now().millisecondsSinceEpoch}.png';
        imageFile = File('${directory.path}/$fileName');

        // Save the bytes to the file
        await imageFile.writeAsBytes(bytes!);

        if (imageFile != null) {
          // Upload the image and get the URL
          String? imageUrl = await CameraService().uploadImage(
            imageFile,
            endpoint,
            true,
          );

          if (imageUrl != null) {
            // Save the image URL in the formData
            print('Image uploaded successfully: $imageUrl');
            return imageUrl;
          } else {
            print('Image upload failed.');
            return "";
          }
        } else {
          print('No image selected.');
        }
      } catch (e) {
        print("Error: $e");
        return "";
      } finally {
        // Close the loading dialog
        Get.back();
      }
    } else {
      throw Exception("Signature is empty");
    }
    return null; // Ensures all code paths return a value
  }
}

Future<void> saveSignaturesToPrefs(List<SignatureData> signatures) async {
  Strings.savedSignatures = signatures;
  final jsonList = signatures.map((s) => jsonEncode(s.toJson())).toList();
  await SharedPrefService().saveStringList('signatures', jsonList);
}

Future<void> saveLocationToPrefs(List<String> locations) async {
  Strings.savedLocations = locations;
  await SharedPrefService().saveStringList('locations', locations);
}
