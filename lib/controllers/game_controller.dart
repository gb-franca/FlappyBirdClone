import 'dart:math';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Representa os possíveis estados do jogo.
enum GameState {
  menu,
  playing,
  gameOver,
}

/// Modelo que armazena a posição e dimensões de um par de canos de obstáculo.
class PipeModel {
  double x;
  final double gapY;
  final double gapHeight;
  bool passed;

  PipeModel({
    required this.x,
    required this.gapY,
    required this.gapHeight,
    this.passed = false,
  });
}

/// Controlador responsável pela lógica de negócios, transições de estado, pontuação e física do jogo.
class GameController extends ChangeNotifier {
  GameState _gameState = GameState.menu;
  int _score = 0;
  int _highScore = 0;

  // --- CONSTANTES DE FÍSICA E SCROLL (Calibráveis) ---
  static const double gravity = 900.0;     // Aceleração da gravidade (pixels por segundo ao quadrado)
  static const double jumpForce = -350.0;   // Velocidade aplicada para cima ao bater asas (pixels por segundo)
  static const double maxFallSpeed = 480.0; // Velocidade terminal para limitar a velocidade de queda (pixels por segundo)
  static const double pipeSpeed = 200.0;    // Velocidade horizontal dos canos (pixels por segundo)
  static const double spawnInterval = 1.8;  // Intervalo de tempo entre geração de canos (segundos)
  static const double pipeWidth = 70.0;     // Largura dos canos de obstáculo (pixels)

  // --- VARIÁVEIS DE ESTADO ---
  double _screenHeight = 0.0;
  double _screenWidth = 0.0;
  double _groundHeight = 120.0;

  double _birdY = 0.0;         // Posição vertical do pássaro em pixels lógicos
  double _birdVelocity = 0.0;  // Velocidade vertical atual do pássaro
  double _birdRotation = 0.0;  // Rotação em radianos para polimento visual (inclinação)

  final List<PipeModel> _pipes = []; // Lista de canos ativos na tela
  double _timeSinceLastSpawn = 0.0;   // Acumulador de tempo para geração

  final Random _random = Random();

  // --- GETTERS ---
  GameState get gameState => _gameState;
  int get score => _score;
  int get highScore => _highScore;
  double get birdY => _birdY;
  double get birdRotation => _birdRotation;
  List<PipeModel> get pipes => _pipes;

  GameController() {
    _loadHighScore();
  }

  /// Carrega o recorde (High Score) salvo localmente de forma assíncrona.
  Future<void> _loadHighScore() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _highScore = prefs.getInt('high_score') ?? 0;
      notifyListeners();
    } catch (_) {
      // Falha silenciosa para garantir que o jogo continue funcionando sem travamentos
    }
  }

  /// Inicializa os parâmetros do jogo com base nas dimensões atuais da tela.
  void initGame(double screenHeight, double groundHeight, double screenWidth) {
    _screenHeight = screenHeight;
    _groundHeight = groundHeight;
    _screenWidth = screenWidth;
    
    // Limpa os canos e o timer de geração
    _pipes.clear();
    _timeSinceLastSpawn = 0.0;

    // Posiciona o pássaro no centro da área jogável
    _birdY = (screenHeight - groundHeight) / 2;
    _birdVelocity = 0.0;
    _birdRotation = 0.0;
    notifyListeners();
  }

  /// Inicia a sessão de jogo.
  void startGame() {
    _gameState = GameState.playing;
    _score = 0;
    notifyListeners();
  }

  /// Dispara o estado de fim de jogo e verifica recordes.
  void triggerGameOver() {
    _gameState = GameState.gameOver;
    if (_score > _highScore) {
      _highScore = _score;
      // Salva o novo recorde localmente
      SharedPreferences.getInstance().then((prefs) {
        prefs.setInt('high_score', _highScore);
      }).catchError((_) {
        // Falha silenciosa ao salvar
      });
    }
    notifyListeners();
  }

  /// Redefine o jogo de volta para o menu principal.
  void resetToMenu() {
    _gameState = GameState.menu;
    _score = 0;
    _pipes.clear();
    notifyListeners();
  }

  /// Incrementa a pontuação atual.
  void incrementScore() {
    if (_gameState == GameState.playing) {
      _score++;
      notifyListeners();
    }
  }

  /// Faz o pássaro pular, aplicando uma força instantânea para cima.
  void jump() {
    if (_gameState == GameState.playing) {
      _birdVelocity = jumpForce;
      notifyListeners();
    }
  }

  /// Gera um novo par de canos com um vão de altura aleatória.
  void _spawnPipe() {
    final playableHeight = _screenHeight - _groundHeight;
    const gapHeight = 160.0; // Altura do vão livre
    const minPipeHeight = 80.0; // Altura visual mínima para os canos superior e inferior

    final minGapY = minPipeHeight;
    final maxGapY = playableHeight - gapHeight - minPipeHeight;

    // Gera uma posição vertical aleatória para o vão
    final gapY = minGapY + _random.nextDouble() * (maxGapY - minGapY);

    _pipes.add(
      PipeModel(
        x: _screenWidth, // Inicia exatamente fora do limite direito da tela
        gapY: gapY,
        gapHeight: gapHeight,
      ),
    );
  }

  /// Avança a simulação de física por [dt] segundos.
  /// Chamado pelo Ticker na View do jogo a ~60fps.
  void updatePhysics(double dt) {
    if (_gameState != GameState.playing) return;

    // 1. Aplica gravidade à velocidade vertical
    _birdVelocity += gravity * dt;
    if (_birdVelocity > maxFallSpeed) {
      _birdVelocity = maxFallSpeed;
    }

    // 2. Aplica velocidade à posição vertical
    _birdY += _birdVelocity * dt;

    // 3. Calcula a rotação com base na velocidade
    if (_birdVelocity < 0) {
      _birdRotation = -0.3; 
    } else {
      double ratio = _birdVelocity / maxFallSpeed;
      _birdRotation = ratio * 0.8;
    }

    // 4. Verificação de colisão com o chão
    const birdRadius = 25.0;
    final groundLimit = _screenHeight - _groundHeight - birdRadius;

    if (_birdY >= groundLimit) {
      _birdY = groundLimit;
      _birdVelocity = 0.0;
      triggerGameOver();
      return;
    }

    // 5. Verificação de colisão com o teto
    const topLimit = birdRadius;
    if (_birdY <= topLimit) {
      _birdY = topLimit;
      _birdVelocity = 0.0;
    }

    // 6. Atualiza os obstáculos (Canos)
    // Move os canos existentes para a esquerda
    for (var pipe in _pipes) {
      pipe.x -= pipeSpeed * dt;
    }

    // 7. Verificação de colisão com os canos (AABB - Axis-Aligned Bounding Box)
    final birdLeft = (_screenWidth * 0.3) - birdRadius;
    final birdRight = (_screenWidth * 0.3) + birdRadius;
    final birdTop = _birdY - birdRadius;
    final birdBottom = _birdY + birdRadius;

    for (var pipe in _pipes) {
      final pipeLeft = pipe.x;
      final pipeRight = pipe.x + pipeWidth;

      // Colisão com Cano Superior (do Y=0 até o Y=pipe.gapY)
      if (birdLeft < pipeRight &&
          birdRight > pipeLeft &&
          birdTop < pipe.gapY) {
        triggerGameOver();
        return;
      }

      // Colisão com Cano Inferior (do Y=pipe.gapY+pipe.gapHeight até o chão)
      final bottomPipeTop = pipe.gapY + pipe.gapHeight;
      if (birdLeft < pipeRight &&
          birdRight > pipeLeft &&
          birdBottom > bottomPipeTop) {
        triggerGameOver();
        return;
      }
    }

    // 8. Verifica se o pássaro cruzou o cano com sucesso para pontuar
    final birdCenterX = _screenWidth * 0.3;
    for (var pipe in _pipes) {
      if (!pipe.passed && (pipe.x + pipeWidth) < birdCenterX) {
        pipe.passed = true;
        incrementScore();
      }
    }

    // 9. Remove canos fora da tela para evitar vazamentos de memória (Despawn)
    _pipes.removeWhere((pipe) => pipe.x < -pipeWidth);

    // 10. Acumula o tempo e gera novos canos
    _timeSinceLastSpawn += dt;
    if (_timeSinceLastSpawn >= spawnInterval) {
      _spawnPipe();
      _timeSinceLastSpawn = 0.0;
    }

    notifyListeners();
  }

  /// Redefine o recorde se necessário.
  void resetHighScore() {
    _highScore = 0;
    SharedPreferences.getInstance().then((prefs) {
      prefs.remove('high_score');
    }).catchError((_) {});
    notifyListeners();
  }
}
