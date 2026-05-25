import 'package:flutter/material.dart';
import '../../app_config.dart';
import '../../models/employee_beat.dart';

class BeatTimelineItem extends StatelessWidget {
  final EmployeeBeat beat;
  final bool isLast;

  const BeatTimelineItem({super.key, required this.beat, this.isLast = false});

  @override
  Widget build(BuildContext context) {
    final isEntry = beat.isEntry;
    final color   = isEntry ? kColorSuccess : kColorError;
    final icon    = isEntry ? Icons.login_rounded : Icons.logout_rounded;
    final label   = beat.beat.typeDisplay.isNotEmpty
        ? beat.beat.typeDisplay
        : (isEntry ? 'Entrada' : 'Saída');

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Timeline column
          SizedBox(
            width: 32,
            child: Column(
              children: [
                Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                  ),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 2,
                      color: const Color(0xFFE2E8F0),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          // Beat card
          Expanded(
            child: Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.12),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(icon, size: 18, color: color),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          label,
                          style: const TextStyle(
                            fontFamily: kFontFamily,
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                            color: kColorTextPrimary,
                          ),
                        ),
                        Text(
                          beat.timeDisplay,
                          style: const TextStyle(
                            fontFamily: kFontFamily,
                            fontSize: 13,
                            color: kColorTextSecond,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (beat.hasLocation)
                    Icon(Icons.location_on_outlined, size: 18, color: kColorPrimary.withOpacity(0.7)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
