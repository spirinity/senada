import 'package:flutter/material.dart';
import 'package:just_audio_media_kit/just_audio_media_kit.dart';

import 'app/app.dart';

void main() {
  // just_audio_windows tidak bisa memutar apa pun di sini; libmpv hanya aktif di Windows/Linux.
  JustAudioMediaKit.ensureInitialized();
  runApp(const MyApp());
}
