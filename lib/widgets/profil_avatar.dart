import 'package:flutter/material.dart';

/// Kullanıcı avatar widget'ı
/// Kullanıcının baş harflerini veya placeholder gösterir
class ProfilAvatar extends StatelessWidget {
  final String? basHarfler; // Kullanıcının baş harfleri (örn: "YK")
  final String? imageUrl; // Avatar resmi URL'i (gelecekte kullanılabilir)
  final double size; // Avatar boyutu
  final Color? backgroundColor; // Arka plan rengi

  const ProfilAvatar({
    super.key,
    this.basHarfler,
    this.imageUrl,
    this.size = 80,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    final bgColor = backgroundColor ??
        Theme.of(context).colorScheme.primaryContainer;

    if (imageUrl != null && imageUrl!.isNotEmpty) {
      // Gelecekte resim URL'i varsa gösterilebilir
      return CircleAvatar(
        radius: size / 2,
        backgroundColor: bgColor,
        backgroundImage: NetworkImage(imageUrl!),
        onBackgroundImageError: (_, __) {
          // Resim yüklenemezse baş harfleri göster
        },
        child: imageUrl == null || imageUrl!.isEmpty
            ? _buildInitials(context, bgColor)
            : null,
      );
    }

    return CircleAvatar(
      radius: size / 2,
      backgroundColor: bgColor,
      child: _buildInitials(context, bgColor),
    );
  }

  Widget _buildInitials(BuildContext context, Color bgColor) {
    if (basHarfler != null && basHarfler!.isNotEmpty) {
      return Text(
        basHarfler!,
        style: TextStyle(
          color: Theme.of(context).colorScheme.onPrimaryContainer,
          fontSize: size * 0.4,
          fontWeight: FontWeight.bold,
        ),
      );
    }

    // Baş harfler yoksa varsayılan ikon göster
    return Icon(
      Icons.person,
      size: size * 0.6,
      color: Theme.of(context).colorScheme.onPrimaryContainer,
    );
  }
}



