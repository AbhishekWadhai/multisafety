import 'dart:convert';
import 'dart:typed_data';

class SignatureData {
  final Uint8List imageBytes;
  final String imageUrl;

  SignatureData({required this.imageBytes, required this.imageUrl});

  Map<String, dynamic> toJson() => {
        'imageUrl': imageUrl,
        'imageBytes': base64Encode(imageBytes),
      };

  factory SignatureData.fromJson(Map<String, dynamic> json) => SignatureData(
        imageUrl: json['imageUrl'],
        imageBytes: base64Decode(json['imageBytes']),
      );
}