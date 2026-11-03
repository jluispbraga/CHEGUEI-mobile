import 'package:flutter/material.dart';
import '../app_config.dart';

/// Cartão branco com borda suave usado nas telas de ponto e espelho.
class InfoCard extends StatelessWidget {
  final Widget child; final EdgeInsetsGeometry padding;
  const InfoCard({super.key, required this.child, this.padding = const EdgeInsets.all(18)});
  @override Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(color: kColorCard, borderRadius: BorderRadius.circular(18), border: Border.all(color: kColorBorder)),
      child: child,
    );
  }
}

/// Ícone dentro de um círculo com fundo na cor do ícone, bem clarinho.
class IconBadge extends StatelessWidget {
  final IconData icon; final Color color; final double size;
  const IconBadge({super.key, required this.icon, this.color = kColorPrimary, this.size = 44});
  @override Widget build(BuildContext context) {
    return Container(
      width: size, height: size,
      decoration: BoxDecoration(color: color.withValues(alpha: 0.12), shape: BoxShape.circle),
      child: Icon(icon, color: color, size: size * 0.5),
    );
  }
}
