import 'dart:io';

import 'package:flutter/material.dart';

class SmartAvatar extends StatelessWidget {
  const SmartAvatar({
    super.key,
    required this.image,
    required this.label,
    this.radius = 28,
  });

  final String? image;
  final String label;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final source = image?.trim();
    ImageProvider<Object>? provider;
    if (source != null && source.isNotEmpty) {
      if (source.startsWith('http')) {
        provider = NetworkImage(source);
      } else {
        provider = FileImage(File(source));
      }
    }

    return CircleAvatar(
      radius: radius,
      backgroundColor: Theme.of(context).colorScheme.primaryContainer,
      backgroundImage: provider,
      child: provider == null
          ? Text(
              label.isEmpty ? 'P' : label[0].toUpperCase(),
              style: TextStyle(
                fontSize: radius * 0.8,
                fontWeight: FontWeight.w800,
              ),
            )
          : null,
    );
  }
}
