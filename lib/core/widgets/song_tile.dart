import 'package:flutter/material.dart';

import '../models/song.dart';
import '../theme/theme.dart';
import '../utils/format.dart';
import 'artwork.dart';
import 'pressable.dart';

class SongTile extends StatelessWidget {
  const SongTile({
    super.key,
    required this.song,
    required this.onTap,
    this.isActive = false,
    this.subtitle,
    this.trailing,
  });

  final Song song;
  final VoidCallback onTap;

  /// Lagu ini yang sedang diputar.
  final bool isActive;

  /// Default: "Artis · 3:20".
  final String? subtitle;
  final Widget? trailing;

  // Dipakai bersama oleh artwork dan overlay "sedang diputar" supaya ukurannya selalu sama.
  static const _artworkSize = 52.0;
  static const _artworkRadius = 10.0;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    return Pressable(
      onTap: onTap,
      scale: 0.98,
      // Tinggi minimal 64, seperti minTileHeight pada ListTile.
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 64),
        child: Padding(
          // Tanpa trailing, sisi kanan diberi jarak lebih lebar.
          padding: EdgeInsets.fromLTRB(20, 6, trailing == null ? 20 : 8, 6),
          // Row: artwork di kiri, teks mengisi tengah (Expanded), trailing di kanan.
          child: Row(
            children: [
              Stack(
                alignment: Alignment.center,
                children: [
                  Artwork(
                    song.artwork,
                    size: _artworkSize,
                    radius: _artworkRadius,
                  ),
                  if (isActive)
                    Container(
                      width: _artworkSize,
                      height: _artworkSize,
                      decoration: BoxDecoration(
                        color: AppColors.neutral950.withValues(alpha: 0.45),
                        borderRadius: BorderRadius.circular(_artworkRadius),
                      ),
                      child: const Icon(
                        Icons.graphic_eq_rounded,
                        color: AppColors.neutral50,
                        size: 22,
                      ),
                    ),
                ],
              ),
              const SizedBox(width: 14),
              Expanded(
                // Column: judul di atas, subjudul di bawah.
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      song.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.labelLarge?.copyWith(
                        color: isActive ? colors.textLink : colors.textPrimary,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text(
                        subtitle ??
                            '${song.artist} · ${formatDuration(song.duration)}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.bodySmall?.copyWith(
                          color: colors.textTertiary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (trailing != null) trailing!,
            ],
          ),
        ),
      ),
    );
  }
}
