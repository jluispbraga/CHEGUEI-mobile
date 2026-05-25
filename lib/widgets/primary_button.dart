import 'package:flutter/material.dart';
import '../../app_config.dart';

class PrimaryButton extends StatelessWidget {
  final String label; final VoidCallback? onTap; final bool loading; final IconData? icon;
  const PrimaryButton({super.key, required this.label, this.onTap, this.loading = false, this.icon});
  @override Widget build(BuildContext context) {
    return SizedBox(width: double.infinity, height: 56, child: DecoratedBox(
      decoration: BoxDecoration(gradient: onTap == null || loading ? null : const LinearGradient(colors: [kColorPrimary, kColorPrimaryDark]), color: (onTap == null || loading) ? const Color(0xFFCBD5E1) : null, borderRadius: BorderRadius.circular(28)),
      child: Material(color: Colors.transparent, child: InkWell(borderRadius: BorderRadius.circular(28), onTap: (loading || onTap == null) ? null : onTap,
        child: Center(child: loading ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.5, valueColor: AlwaysStoppedAnimation(Colors.white))) : Row(mainAxisSize: MainAxisSize.min, children: [if (icon != null) ...[Icon(icon, color: Colors.white, size: 20), const SizedBox(width: 8)], Text(label, style: const TextStyle(fontFamily: kFontFamily, fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white))])))),
    ));
  }
}
