import 'dart:typed_data';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:photo_view/photo_view.dart';
import 'package:gallery_saver/gallery_saver.dart';
import 'dart:html' as html; // Web download support

class FullScreenImageView extends StatelessWidget {
  final String imageUrl;

  const FullScreenImageView({super.key, required this.imageUrl});

  Future<void> _downloadImage(BuildContext context) async {
    try {
      if (kIsWeb) {
        // ✅ Fetch image bytes
        final response = await html.HttpRequest.request(
          imageUrl,
          responseType: 'arraybuffer',
        );

        // ✅ Convert to blob
        final bytes = response.response as ByteBuffer;
        final blob = html.Blob([bytes]);

        // ✅ Create a download link
        final url = html.Url.createObjectUrlFromBlob(blob);
        final anchor = html.AnchorElement(href: url)
          ..download = imageUrl.split('/').last
          ..click();

        // ✅ Cleanup
        html.Url.revokeObjectUrl(url);

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Image download started!")),
        );
      } else {
        // ✅ Mobile: save to gallery
        final success = await GallerySaver.saveImage(imageUrl);
        if (success == true) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Image saved to gallery!")),
          );
        } else {
          throw Exception("Save failed");
        }
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Failed to save image: $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          Center(
            child: PhotoView(
              imageProvider: NetworkImage(imageUrl),
            ),
          ),
          Positioned(
            top: 40,
            left: 16,
            child: IconButton(
              icon: const Icon(Icons.close, color: Colors.red, size: 30),
              onPressed: () => Navigator.pop(context),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.black.withOpacity(0.7),
        onPressed: () => _downloadImage(context),
        child: const Icon(Icons.download, color: Colors.green, size: 30),
      ),
    );
  }
}
