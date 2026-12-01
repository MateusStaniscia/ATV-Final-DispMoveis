import 'package:flutter/material.dart';
import 'ifpr_symbol.dart';

class CampusBrand extends StatelessWidget {
  final bool compact;
  const CampusBrand({super.key, this.compact = false});
  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      IfprSymbol(size: compact ? 34 : 48),
      const SizedBox(width: 10),
      Flexible(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'IFPR',
              style: TextStyle(
                fontWeight: FontWeight.w900,
                fontSize: compact ? 18 : 22,
                letterSpacing: 1,
              ),
            ),
            Text(
              'Campus Paranaguá',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: compact ? 10 : 12,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    ],
  );
}

class CampusBanner extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  const CampusBanner({
    super.key,
    required this.title,
    required this.subtitle,
    this.icon = Icons.groups_2_outlined,
  });
  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(22),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(22),
      gradient: const LinearGradient(
        colors: [Color(0xFF174E2A), Color(0xFF2C8541)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: const Color(0xFFBCE6BE), size: 22),
            const SizedBox(width: 8),
            const Expanded(
              child: Text(
                'CONEXÕES DO CAMPUS',
                style: TextStyle(
                  color: Color(0xFFD6EFD7),
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.5,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 25,
            height: 1.15,
            fontWeight: FontWeight.w800,
            letterSpacing: -.6,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          subtitle,
          style: const TextStyle(
            color: Color(0xFFE1F0E3),
            fontSize: 13,
            height: 1.5,
          ),
        ),
      ],
    ),
  );
}
