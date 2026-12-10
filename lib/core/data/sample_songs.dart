import '../models/song.dart';

// shortcut: data dummy lokal untuk UTS, ganti dengan repository + API saat backend dibuat.
// Id tiap lagu adalah videoId YouTube asli (dari Muzo), supaya bisa langsung diputar.
// Lirik tidak disimpan di sini; diambil dari LRCLIB saat lagu diputar.

const sampleSongs = <Song>[
  Song(
    id: 'J7p4bzqLvCw',
    title: 'Blinding Lights',
    artist: 'The Weeknd',
    album: 'After Hours',
    artwork: 'assets/albums/the_weeknd_after_hours.jpg',
    duration: Duration(minutes: 3, seconds: 20),
  ),
  Song(
    id: 'WKZO-CWeOVA',
    title: 'BIRDS OF A FEATHER',
    artist: 'Billie Eilish',
    album: 'HIT ME HARD AND SOFT',
    artwork: 'assets/albums/billie_eilish_hit_me_hard_and_soft.jpg',
    duration: Duration(minutes: 3, seconds: 30),
  ),
  Song(
    id: 'AdEKgwUqPKI',
    title: 'Kill Bill',
    artist: 'SZA',
    album: 'SOS',
    artwork: 'assets/albums/sza_sos.jpg',
    duration: Duration(minutes: 2, seconds: 33),
  ),
  Song(
    id: 'nujn6wbr-e8',
    title: 'As It Was',
    artist: 'Harry Styles',
    album: "Harry's House",
    artwork: 'assets/albums/harry_styles_harrys_house.jpg',
    duration: Duration(minutes: 2, seconds: 47),
  ),
  Song(
    id: 'OsfAnsMY21M',
    title: 'Levitating',
    artist: 'Dua Lipa',
    album: 'Future Nostalgia',
    artwork: 'assets/albums/dua_lipa_future_nostalgia.jpg',
    duration: Duration(minutes: 3, seconds: 23),
  ),
  Song(
    id: '-MtKC5wXqdQ',
    title: 'Blank Space',
    artist: 'Taylor Swift',
    album: '1989',
    artwork: 'assets/albums/taylor_swift_1989.jpg',
    duration: Duration(minutes: 3, seconds: 51),
  ),
  Song(
    id: 'KNtJGQkC-WI',
    title: "we can't be friends",
    artist: 'Ariana Grande',
    album: 'eternal sunshine',
    artwork: 'assets/albums/ariana_grande_eternal_sunshine.jpg',
    duration: Duration(minutes: 3, seconds: 48),
  ),
  Song(
    id: 'Bc9ijogGmtU',
    title: 'good 4 u',
    artist: 'Olivia Rodrigo',
    album: 'SOUR',
    artwork: 'assets/albums/olivia_rodrigo_sour.jpg',
    duration: Duration(minutes: 2, seconds: 58),
  ),
  Song(
    id: 'IYFqc9gk4qI',
    title: 'Leave the Door Open',
    artist: 'Silk Sonic',
    album: 'An Evening with Silk Sonic',
    artwork: 'assets/albums/silk_sonic.jpg',
    duration: Duration(minutes: 4, seconds: 2),
  ),
  Song(
    id: '9cHbvRUALrc',
    title: 'Pink + White',
    artist: 'Frank Ocean',
    album: 'Blonde',
    artwork: 'assets/albums/frank_ocean_blonde.jpg',
    duration: Duration(minutes: 3, seconds: 4),
  ),
  Song(
    id: 'H4RELGc9su8',
    title: 'HUMBLE.',
    artist: 'Kendrick Lamar',
    album: 'DAMN.',
    artwork: 'assets/albums/kendrick_lamar_damn.jpg',
    duration: Duration(minutes: 2, seconds: 57),
  ),
  Song(
    id: 'NQbkGDoD7B0',
    title: 'SICKO MODE',
    artist: 'Travis Scott',
    album: 'ASTROWORLD',
    artwork: 'assets/albums/travis_scott_astroworld.jpg',
    duration: Duration(minutes: 5, seconds: 12),
  ),
];
