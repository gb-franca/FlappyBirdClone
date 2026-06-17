import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../controllers/game_controller.dart';
import '../components/bird.dart';
import '../components/pipe.dart';
import 'menu_view.dart';
import 'game_over_view.dart';

/// O palco principal (Stage) onde o jogo é renderizado e atualizado.
class GameView extends StatefulWidget {
  const GameView({super.key});

  @override
  State<GameView> createState() => _GameViewState();
}

class _GameViewState extends State<GameView> with TickerProviderStateMixin {
  late Ticker _ticker;
  double _groundOffset = 0.0;
  double _bgOffset = 0.0;
  double _cloudOffset = 0.0;
  Duration _lastElapsed = Duration.zero;

  @override
  void initState() {
    super.initState();
    // Inicializa o Ticker do game loop principal
    _ticker = createTicker(_onTick);
    _ticker.start();
  }

  /// O batimento cardíaco (game loop) executado a cada frame (~60fps).
  /// Atualiza a física do jogo e as animações do cenário proporcionalmente ao delta time (dt).
  void _onTick(Duration elapsed) {
    final dt = (elapsed.inMicroseconds - _lastElapsed.inMicroseconds) / 1000000.0;
    _lastElapsed = elapsed;

    final gameController = Provider.of<GameController>(context, listen: false);

    if (gameController.gameState == GameState.playing) {
      // Avança a simulação de física do controle
      gameController.updatePhysics(dt);

      final screenWidth = MediaQuery.of(context).size.width;

      setState(() {
        // Deslocamento do chão sincronizado com a velocidade dos canos (200 px/s)
        _groundOffset = (_groundOffset - 200.0 * dt) % 300;
        // Deslocamento do fundo lento para profundidade parallax (30 px/s)
        _bgOffset = (_bgOffset - 30.0 * dt) % screenWidth;
        // Deslocamento lento das nuvens extras (15 px/s)
        _cloudOffset = (_cloudOffset - 15.0 * dt) % 400;
      });
    } else {
      // Evita acúmulo de tempo de frame quando o jogo está pausado
      _lastElapsed = elapsed;
    }
  }

  /// Gerencia os toques na tela para fazer o pássaro pular
  void _handleTap(GameController controller) {
    if (controller.gameState == GameState.playing) {
      controller.jump();
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = Provider.of<GameController>(context);
    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      body: GestureDetector(
        onTap: () => _handleTap(controller),
        behavior: HitTestBehavior.opaque,
        child: Container(
          // Fundo azul padrão para o céu caso o asset falhe ao carregar
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Color(0xFF3F82C6),
                Color(0xFF74B4E8),
                Color(0xFFBFE3F9),
              ],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          child: Stack(
            children: [
              // 1. FUNDO SCROLLING PARALLAX (Céu, Cidade, Montanhas)
              Positioned(
                top: 0,
                bottom: 120, // acima do chão
                left: _bgOffset,
                width: screenWidth,
                child: Image.asset(
                  'assets/images/background.png',
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Container(), // Caso falhe, usa o gradiente padrão
                ),
              ),
              Positioned(
                top: 0,
                bottom: 120,
                left: _bgOffset + screenWidth - 1, // Evita linha de emenda entre as imagens
                width: screenWidth,
                child: Image.asset(
                  'assets/images/background.png',
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Container(),
                ),
              ),

              // 2. NUVENS ADICIONAIS DE AMBIENTE
              Positioned(
                bottom: 180,
                left: _cloudOffset,
                child: Row(
                  children: List.generate(
                    4,
                    (index) => Padding(
                      padding: const EdgeInsets.only(right: 180.0),
                      child: Icon(
                        Icons.cloud,
                        size: 90,
                        color: Colors.white.withOpacity(0.35),
                      ),
                    ),
                  ),
                ),
              ),

              // Nuvens distantes
              Positioned(
                bottom: 240,
                left: _cloudOffset * 0.5 - 100,
                child: Row(
                  children: List.generate(
                    4,
                    (index) => Padding(
                      padding: const EdgeInsets.only(right: 220.0),
                      child: Icon(
                        Icons.cloud,
                        size: 60,
                        color: Colors.white.withOpacity(0.2),
                      ),
                    ),
                  ),
                ),
              ),

              // 3. CAMADA DE CANOS DINÂMICOS
              if (controller.gameState != GameState.menu)
                ...controller.pipes.map(
                  (pipeState) => Pipe(
                    x: pipeState.x,
                    gapY: pipeState.gapY,
                    gapHeight: pipeState.gapHeight,
                    screenHeight: MediaQuery.of(context).size.height,
                    groundHeight: 120.0,
                  ),
                ),

              // 4. CAMADA DO ATOR: Pássaro
              if (controller.gameState != GameState.menu)
                Positioned(
                  left: screenWidth * 0.3 - 25.0,
                  top: controller.birdY - 25.0,
                  child: Transform.rotate(
                    angle: controller.birdRotation,
                    child: const Bird(
                      size: 50,
                    ),
                  ),
                ),

              // 5. CAMADA DO CHÃO (Deslocamento na mesma velocidade dos canos)
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                height: 120,
                child: Container(
                  decoration: const BoxDecoration(
                    color: Color(0xFFD2B48C), // Fallback marrom terra
                  ),
                  child: Stack(
                    children: [
                      // Grama superior
                      Container(
                        height: 16,
                        color: const Color(0xFF5CA232),
                      ),
                      // Corpo do solo
                      Positioned(
                        top: 16,
                        bottom: 0,
                        left: 0,
                        right: 0,
                        child: Container(
                          decoration: const BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                Color(0xFFD2B48C),
                                Color(0xFF8B5A2B),
                              ],
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                            ),
                          ),
                        ),
                      ),
                      // Linhas de textura que se movem a 200 px/s
                      Positioned(
                        top: 0,
                        bottom: 0,
                        left: _groundOffset - 300,
                        child: Row(
                          children: List.generate(
                            20,
                            (index) => Container(
                              width: 15,
                              height: 120,
                              margin: const EdgeInsets.only(right: 40),
                              transform: Matrix4.skewX(-0.2),
                              decoration: BoxDecoration(
                                color: Colors.black.withOpacity(0.06),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // 6. HUD: Pontuação em tempo real
              if (controller.gameState == GameState.playing)
                Positioned(
                  top: 60,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: Text(
                      '${controller.score}',
                      style: GoogleFonts.pressStart2p(
                        fontSize: 40,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        shadows: [
                          const Shadow(
                            color: Colors.black,
                            offset: Offset(3, 3),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

              // 7. TELAS DE INTERFACE: Menu & Game Over
              if (controller.gameState == GameState.menu)
                const ColoredBox(
                  color: Colors.black12,
                  child: MenuView(),
                ),

              if (controller.gameState == GameState.gameOver)
                ColoredBox(
                  color: Colors.black.withOpacity(0.4),
                  child: const GameOverView(),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
