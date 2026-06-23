import 'package:flutter/material.dart';

class KaraokeText extends StatelessWidget {
  final String text;
  final int? startHighlight;
  final int? endHighlight;

  const KaraokeText({
    super.key,
    required this.text,
    this.startHighlight,
    this.endHighlight,
  });

  @override
  Widget build(BuildContext context) {
    if (startHighlight == null || endHighlight == null || startHighlight! >= endHighlight! || endHighlight! > text.length) {
      return Text(
        text,
        style: const TextStyle(
          fontSize: 22,
          height: 1.6,
          color: Colors.black87,
          fontFamily: 'Nunito',
        ),
        textAlign: TextAlign.center,
      );
    }

    final before = text.substring(0, startHighlight!);
    final highlighted = text.substring(startHighlight!, endHighlight!);
    final after = text.substring(endHighlight!);

    return RichText(
      textAlign: TextAlign.center,
      text: TextSpan(
        style: const TextStyle(
          fontSize: 22,
          height: 1.6,
          color: Colors.black87,
          fontFamily: 'Nunito',
        ),
        children: [
          TextSpan(text: before),
          TextSpan(
            text: highlighted,
            style: TextStyle(
              backgroundColor: Theme.of(context).colorScheme.secondary.withValues(alpha: 0.3),
              color: Theme.of(context).colorScheme.primary,
              fontWeight: FontWeight.bold,
            ),
          ),
          TextSpan(text: after),
        ],
      ),
    );
  }
}
