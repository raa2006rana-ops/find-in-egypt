import 'package:flutter/material.dart';
import '../services/profile_service.dart';
import '../theme.dart';

/// دايرة صورة المستخدم، ولو مفيش صورة بتعرض أول حرف من اسمه
class UserAvatar extends StatelessWidget {
  final UserProfile p;
  final double radius;
  const UserAvatar(this.p, {super.key, this.radius = 40});
  @override
  Widget build(BuildContext context) {
    final bytes = p.photoBytes;
    final initial = p.name.trim().isEmpty ? 'U' : p.name.trim().characters.first.toUpperCase();
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: const BoxDecoration(shape: BoxShape.circle, color: Colors.white),
      child: CircleAvatar(
        radius: radius,
        backgroundColor: AppColors.gold,
        backgroundImage: bytes == null ? null : MemoryImage(bytes),
        child: bytes == null ? Text(initial, style: TextStyle(fontSize: radius * .85, fontWeight: FontWeight.w800, color: Colors.white)) : null,
      ),
    );
  }
}
