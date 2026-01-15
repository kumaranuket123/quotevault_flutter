import 'package:flutter/material.dart';

import 'package:quotevault/core/models/quote.dart';

/// Available visual styles for shareable quote cards.
enum QuoteCardStyle {
  classic,
  gradient,
  minimal,
}

/// A reusable, stylable quote card widget used for generating shareable images.
class QuoteCard extends StatelessWidget {
  const QuoteCard({
    super.key,
    required this.quote,
    this.style = QuoteCardStyle.classic,
  });

  final Quote quote;
  final QuoteCardStyle style;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    Color? backgroundColor;
    Color textColor;
    Gradient? gradient;

    switch (style) {
      case QuoteCardStyle.classic:
        backgroundColor = theme.cardColor;
        textColor = theme.colorScheme.onSurface;
        break;
      case QuoteCardStyle.gradient:
        backgroundColor = null;
        textColor = Colors.white;
        gradient = const LinearGradient(
          colors: [Color(0xFF4A148C), Color(0xFF880E4F)],
        );
        break;
      case QuoteCardStyle.minimal:
        backgroundColor = theme.scaffoldBackgroundColor;
        textColor = theme.colorScheme.onBackground;
        break;
    }

    final card = Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: backgroundColor,
        gradient: gradient,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '"${quote.text}"',
            style: theme.textTheme.headlineSmall?.copyWith(
              color: textColor,
              height: 1.3,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            '— ${quote.author}',
            style: theme.textTheme.titleMedium?.copyWith(
              fontStyle: FontStyle.italic,
              color: textColor.withOpacity(0.9),
            ),
          ),
          if (quote.category != null) ...[
            const SizedBox(height: 8),
            Text(
              quote.category!,
              style: theme.textTheme.labelSmall?.copyWith(
                color: textColor.withOpacity(0.8),
                letterSpacing: 0.5,
              ),
            ),
          ],
        ],
      ),
    );

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 600),
        child: card,
      ),
    );
  }
}
