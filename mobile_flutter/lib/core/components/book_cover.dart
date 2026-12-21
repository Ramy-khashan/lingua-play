import 'package:flutter/material.dart';

import 'package:lingua_play/config/theme/app_theme.dart';

/// A book that looks like a book: 2:3 cover, a shaded spine on the
/// binding side, page edges on the other, and a soft drop shadow.
/// Books without a cover image get a classic cloth-bound cover instead.
class BookCover extends StatelessWidget {
  const BookCover(
      {super.key, required this.title, this.author, this.url, this.progress});
  final String title;
  final String? author;
  final String? url;

  /// 0..1: shows a reading ribbon along the bottom when set.
  final double? progress;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return AspectRatio(
      aspectRatio: 2 / 3,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: const BorderRadius.horizontal(
              left: Radius.circular(3), right: Radius.circular(7)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: dark ? 0.5 : 0.22),
              blurRadius: 14,
              offset: const Offset(3, 7),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: const BorderRadius.horizontal(
              left: Radius.circular(3), right: Radius.circular(7)),
          child: Directionality(
            textDirection: TextDirection.ltr, // books bind on the left
            child: Stack(fit: StackFit.expand, children: [
              url == null
                  ? _ClothCover(title: title, author: author)
                  : Image.network(
                      url!,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) =>
                          _ClothCover(title: title, author: author),
                      frameBuilder: (_, child, frame, sync) => AnimatedOpacity(
                        opacity: frame == null && !sync ? 0 : 1,
                        duration: const Duration(milliseconds: 220),
                        child: child,
                      ),
                    ),
              // Spine: a crease and shading where the cover bends.
              Positioned(
                left: 0,
                top: 0,
                bottom: 0,
                width: 14,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(colors: [
                      Colors.black.withValues(alpha: 0.38),
                      Colors.white.withValues(alpha: 0.10),
                      Colors.black.withValues(alpha: 0.12),
                      Colors.transparent,
                    ], stops: const [
                      0,
                      0.35,
                      0.55,
                      1
                    ]),
                  ),
                ),
              ),
              // Page edges peeking out on the right.
              Positioned(
                right: 0,
                top: 3,
                bottom: 3,
                width: 3,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                      colors: [
                        Colors.black.withValues(alpha: 0.18),
                        const Color(0xFFF3EEDF)
                      ],
                    ),
                  ),
                ),
              ),
              if (progress != null)
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: LinearProgressIndicator(
                    value: progress!.clamp(0.0, 1.0),
                    minHeight: 4,
                    backgroundColor: Colors.black.withValues(alpha: 0.35),
                  ),
                ),
            ]),
          ),
        ),
      ),
    );
  }
}

/// A classic cloth-bound cover for books without a cover image.
class _ClothCover extends StatelessWidget {
  const _ClothCover({required this.title, this.author});
  final String title;
  final String? author;

  /// Deep cloth colours for generated covers (picked from the title).
  static const _cloth = [
    (Color(0xFF233A6B), Color(0xFFE7C873)), // navy + gold
    (Color(0xFF6B2331), Color(0xFFF0D9A8)), // oxblood + cream
    (Color(0xFF1F5547), Color(0xFFE9D9A6)), // bottle green + parchment
    (Color(0xFF4A3466), Color(0xFFEAD7F0)), // plum + lilac
    (Color(0xFF7A4A1E), Color(0xFFF4E1C1)), // tan leather + cream
    (Color(0xFF2E3440), Color(0xFF9FD3C7)), // slate + sea glass
  ];

  @override
  Widget build(BuildContext context) {
    final (cloth, ink) = _cloth[title.hashCode.abs() % _cloth.length];
    return Container(
      color: cloth,
      padding: const EdgeInsets.fromLTRB(16, 12, 9, 12),
      child: LayoutBuilder(builder: (context, c) {
        final small = c.maxWidth < 90;
        return Container(
          // The double gilt frame of an old cloth binding.
          decoration: BoxDecoration(
              border: Border.all(color: ink.withValues(alpha: 0.75), width: 1)),
          padding: const EdgeInsets.all(2.5),
          child: Container(
            decoration: BoxDecoration(
                border:
                    Border.all(color: ink.withValues(alpha: 0.4), width: 0.6)),
            padding: EdgeInsets.symmetric(
                horizontal: small ? 4 : 8, vertical: small ? 6 : 10),
            child:
                Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Flexible(
                child: Text(
                  title,
                  textAlign: TextAlign.center,
                  maxLines: small ? 4 : 5,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: ink,
                    fontFamily: Brand.readingFont,
                    fontWeight: FontWeight.w700,
                    fontSize: small ? 10.5 : 13,
                    height: 1.2,
                  ),
                ),
              ),
              if (author != null && !small) ...[
                Container(
                  margin: const EdgeInsets.symmetric(vertical: 7),
                  width: 18,
                  height: 1,
                  color: ink.withValues(alpha: 0.7),
                ),
                Text(
                  author!,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                      color: ink.withValues(alpha: 0.85),
                      fontSize: 9.5,
                      fontStyle: FontStyle.italic),
                ),
              ],
            ]),
          ),
        );
      }),
    );
  }
}
