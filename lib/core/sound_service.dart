import 'package:audioplayers/audioplayers.dart';

/// Gère les effets sonores locaux sans rendre le quiz dépendant du lecteur.
class SoundService {
  final AudioPlayer _feedbackPlayer = AudioPlayer();
  final AudioPlayer _countdownPlayer = AudioPlayer();

  Future<void> playCorrect() => _safeFeedback('audio/applause.wav', 0.72);

  Future<void> playWrong() => _safeFeedback('audio/wrong_hooo.wav', 0.72);

  Future<void> playCountdown() async {
    try {
      await _countdownPlayer.stop();
      await _countdownPlayer.play(
        AssetSource('audio/countdown.wav'),
        volume: 0.62,
      );
    } catch (_) {
      // Le quiz reste utilisable même si un appareil refuse la sortie audio.
    }
  }

  Future<void> stopCountdown() async {
    try {
      await _countdownPlayer.stop();
    } catch (_) {
      // Aucun son à arrêter ou sortie audio indisponible.
    }
  }

  Future<void> _safeFeedback(String asset, double volume) async {
    try {
      await _feedbackPlayer.stop();
      await _feedbackPlayer.play(AssetSource(asset), volume: volume);
    } catch (_) {
      // Une erreur audio ne doit jamais interrompre une partie.
    }
  }

  Future<void> dispose() async {
    try {
      await Future.wait([
        _feedbackPlayer.dispose(),
        _countdownPlayer.dispose(),
      ]);
    } catch (_) {
      // Les lecteurs peuvent déjà avoir été libérés par la plateforme.
    }
  }
}
