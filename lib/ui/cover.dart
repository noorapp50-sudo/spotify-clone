import 'package:flutter/material.dart';

/// A network cover at a fixed size and radius. The design pack draws covers
/// from bundled assets; the app's catalogue artwork comes over the network.
Widget idCover(String url, {double? width, double? height, double radius = 8}) {
  return ClipRRect(
    borderRadius: BorderRadius.circular(radius),
    child: url.isEmpty
        ? Container(width: width, height: height, color: const Color(0xFF1B1B20))
        : Image.network(
            url,
            width: width,
            height: height,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) =>
                Container(width: width, height: height, color: const Color(0xFF1B1B20)),
          ),
  );
}
