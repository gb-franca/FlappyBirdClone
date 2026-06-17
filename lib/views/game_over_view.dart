import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../controllers/game_controller.dart';

/// A tela de Fim de Jogo (Game Over View Overlay).
class GameOverView extends StatelessWidget {
  const GameOverView({super.key});

  @override
  Widget build(BuildContext context) {
    final gameController = Provider.of<GameController>(context);
    final isNewRecord = gameController.score >= gameController.highScore && gameController.score > 0;

    // Transição suave de fade-in e subida (slide-up) na exibição da tela de Fim de Jogo
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeOut,
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, (1 - value) * 30),
            child: child,
          ),
        );
      },
      child: Center(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Título de Game Over com Sombra Retro
                Text(
                  'FIM DE JOGO',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.pressStart2p(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFFE57373),
                    shadows: [
                      const Shadow(
                        color: Color(0xFF5A1E1E),
                        offset: Offset(3, 3),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 30),

                // Painel de Pontuação (Glassmorphic)
                Container(
                  width: double.infinity,
                  constraints: const BoxConstraints(maxWidth: 320, maxHeight: 240),
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.4),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: Colors.white.withOpacity(0.15),
                      width: 2,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'PONTUAÇÃO',
                        style: GoogleFonts.pressStart2p(
                          fontSize: 10,
                          color: Colors.grey[400],
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        '${gameController.score}',
                        style: GoogleFonts.pressStart2p(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Divider(color: Colors.white24, height: 1, thickness: 1),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'MELHOR:',
                            style: GoogleFonts.pressStart2p(
                              fontSize: 9,
                              color: Colors.white70,
                            ),
                          ),
                          Row(
                            children: [
                              if (isNewRecord) ...[
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 3),
                                  margin: const EdgeInsets.only(right: 6),
                                  decoration: BoxDecoration(
                                    color: Colors.amber,
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    'NOVO',
                                    style: GoogleFonts.pressStart2p(
                                      fontSize: 7,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black,
                                    ),
                                  ),
                                ),
                              ],
                              Text(
                                '${gameController.highScore}',
                                style: GoogleFonts.pressStart2p(
                                  fontSize: 11,
                                  color: isNewRecord ? Colors.amber : Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 40),

                // Botões de Ação
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Botão Jogar de Novo
                    MouseRegion(
                      cursor: SystemMouseCursors.click,
                      child: GestureDetector(
                        onTap: () {
                          final media = MediaQuery.of(context).size;
                          gameController.initGame(media.height, 120.0, media.width);
                          gameController.startGame();
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                          decoration: BoxDecoration(
                            color: Colors.amber,
                            borderRadius: BorderRadius.circular(25),
                            border: Border.all(color: Colors.white, width: 2.5),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.orange[800]!.withOpacity(0.5),
                                offset: const Offset(0, 5),
                                blurRadius: 0,
                              ),
                            ],
                          ),
                          child: Text(
                            'DE NOVO',
                            style: GoogleFonts.pressStart2p(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: Colors.black87,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    // Botão Voltar ao Menu
                    MouseRegion(
                      cursor: SystemMouseCursors.click,
                      child: GestureDetector(
                        onTap: () {
                          gameController.resetToMenu();
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                          decoration: BoxDecoration(
                            color: Colors.grey[800],
                            borderRadius: BorderRadius.circular(25),
                            border: Border.all(color: Colors.white38, width: 2.5),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.4),
                                offset: const Offset(0, 5),
                                blurRadius: 0,
                              ),
                            ],
                          ),
                          child: Text(
                            'MENU',
                            style: GoogleFonts.pressStart2p(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
