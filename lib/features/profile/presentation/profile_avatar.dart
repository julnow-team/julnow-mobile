import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';

// Round profile photo, or a person when there is none
class ProfileAvatar extends StatelessWidget {
  const ProfileAvatar({super.key, required this.url, required this.radius});

  final String? url;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final url = this.url;
    return CircleAvatar(
      radius: radius,
      foregroundImage: url != null && url.startsWith('http')
          ? NetworkImage(url)
          : null,
      child: Icon(CupertinoIcons.person_fill, size: radius),
    );
  }
}
