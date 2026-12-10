import 'package:flutter/material.dart';

import '../models/song.dart';
import '../theme/theme.dart';
import 'artwork.dart';
import 'pressable.dart';

/// Kartu lagu untuk grid 2 kolom: sampul persegi, judul, artis, dan [favorite].
class SongCard extends StatelessWidget {
  const SongCard({
    super.key,
    required this.song,
    required this.isActive,
    required this.onTap,
    required this.favorite,
  });

  final Song song;
  final bool isActive;
  final VoidCallback onTap;

  /// Tombol favorit di pojok kanan bawah kartu.
  final Widget favorite;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    return Pressable(
      onTap: onTap,
      scale: 0.98,
      borderRadius: BorderRadius.circular(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AspectRatio(
            aspectRatio: 1,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Artwork(song.artwork, radius: 14),
                if (isActive)
                  Container(
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: AppColors.neutral950.withValues(alpha: 0.45),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(
                      Icons.graphic_eq_rounded,
                      color: AppColors.neutral50,
                      size: 28,
                    ),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        song.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.labelLarge?.copyWith(
                          color: isActive
                              ? colors.textLink
                              : colors.textPrimary,
                        ),
                      ),
                      Text(
                        song.artist,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.bodySmall?.copyWith(
                          color: colors.textTertiary,
                        ),
                      ),
                    ],
                  ),
                ),
                favorite,
              ],
            ),
          ),
        ],
      ),
    );
  }
}
