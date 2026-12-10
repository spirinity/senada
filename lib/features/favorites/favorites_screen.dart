import 'package:flutter/material.dart';

import '../../app/app_scope.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/screen_header.dart';
import '../../core/widgets/song_card.dart';
import '../../core/widgets/song_tile.dart';
import 'widgets/favorite_button.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  bool _gridView = true;

  @override
  Widget build(BuildContext context) {
    final scope = AppScope.of(context);

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListenableBuilder(
          listenable: Listenable.merge([scope.favorites, scope.player]),
          builder: (context, _) {
            final songs = scope.favorites.songs;
            final bottom = MediaQuery.paddingOf(context).bottom + 16;

            return CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: ScreenHeader(
                    title: 'Favorit',
                    trailing: songs.isEmpty
                        ? null
                        : Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                tooltip: _gridView
                                    ? 'Tampilkan sebagai daftar'
                                    : 'Tampilkan sebagai grid',
                                onPressed: () =>
                                    setState(() => _gridView = !_gridView),
                                icon: Icon(
                                  _gridView
                                      ? Icons.view_list_rounded
                                      : Icons.grid_view_rounded,
                                ),
                              ),
                              FilledButton.icon(
                                onPressed: () => scope.player.play(
                                  songs.first,
                                  queue: songs,
                                ),
                                icon: const Icon(Icons.play_arrow_rounded),
                                label: const Text('Putar'),
                              ),
                            ],
                          ),
                  ),
                ),
                if (songs.isEmpty)
                  const SliverFillRemaining(
                    hasScrollBody: false,
                    child: EmptyState(
                      icon: Icons.favorite_outline_rounded,
                      title: 'Belum ada favorit',
                      message:
                          'Ketuk ikon hati pada lagu untuk menyimpannya di sini.',
                    ),
                  )
                else if (_gridView)
                  SliverPadding(
                    padding: EdgeInsets.fromLTRB(20, 8, 20, bottom),
                    sliver: SliverGrid.builder(
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            mainAxisSpacing: 16,
                            crossAxisSpacing: 14,
                            childAspectRatio: 0.7,
                          ),
                      itemCount: songs.length,
                      itemBuilder: (context, i) => SongCard(
                        key: ValueKey(songs[i].id),
                        song: songs[i],
                        isActive: scope.player.current?.id == songs[i].id,
                        onTap: () => scope.player.play(songs[i], queue: songs),
                        favorite: FavoriteButton(song: songs[i], size: 20),
                      ),
                    ),
                  )
                else
                  SliverPadding(
                    padding: EdgeInsets.only(bottom: bottom),
                    sliver: SliverList.builder(
                      itemCount: songs.length,
                      itemBuilder: (context, i) => SongTile(
                        key: ValueKey(songs[i].id),
                        song: songs[i],
                        isActive: scope.player.current?.id == songs[i].id,
                        onTap: () => scope.player.play(songs[i], queue: songs),
                        trailing: FavoriteButton(song: songs[i]),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}
