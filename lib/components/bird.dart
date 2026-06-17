import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/game_controller.dart';

/// O componente Bird representa o personagem principal do jogador.
/// Ele renderiza o pássaro animado com base nos sprites carregados ou desenho vetorial como fallback.
class Bird extends StatefulWidget {
  final double size;

  const Bird({
    super.key,
    this.size = 50.0,
  });

  @override
  State<Bird> createState() => _BirdState();
}

class _BirdState extends State<Bird> {
  int _frameIndex = 0;
  Timer? _animTimer;

  @override
  void initState() {
    super.initState();
    _startAnimation();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Reinicia a animação para registrar as mudanças de dependência corretas
    _startAnimation();
  }

  @override
  void dispose() {
    _animTimer?.cancel();
    super.dispose();
  }

  /// Inicia o timer da animação de bater asas
  void _startAnimation() {
    _animTimer?.cancel();
    _animTimer = Timer.periodic(const Duration(milliseconds: 150), (timer) {
      if (!mounted) return;
      final controller = Provider.of<GameController>(context, listen: false);
      if (controller.gameState == GameState.playing) {
        setState(() {
          _frameIndex = (_frameIndex + 1) % 2;
        });
      } else {
        // No menu ou fim de jogo, mantém as asas neutras (frame 0)
        if (_frameIndex != 0) {
          setState(() {
            _frameIndex = 0;
          });
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    // Define os caminhos dos sprites das asas batendo
    final spritePath = _frameIndex == 0 
        ? 'assets/images/bird_up.png' 
        : 'assets/images/bird_down.png';

    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: Image.asset(
        spritePath,
        width: widget.size,
        height: widget.size,
        fit: BoxFit.contain,
        errorBuilder: (context, error, stackTrace) {
          // Renderiza o fallback vetorial caso ocorra algum erro no carregamento da imagem
          return _buildVectorFallback(widget.size);
        },
      ),
    );
  }

  /// Desenha a representação vetorial do pássaro caso os assets de imagem falhem
  Widget _buildVectorFallback(double size) {
    return Stack(
      alignment: Alignment.center,
      children: [
        // Cauda / Asa de fundo
        Positioned(
          right: size * 0.55,
          top: size * 0.35,
          child: Container(
            width: size * 0.35,
            height: size * 0.25,
            decoration: BoxDecoration(
              color: Colors.amber[700],
              borderRadius: BorderRadius.circular(size * 0.1),
            ),
          ),
        ),
        // Corpo principal do pássaro
        Container(
          width: size * 0.8,
          height: size * 0.8,
          decoration: BoxDecoration(
            gradient: RadialGradient(
              colors: [
                Colors.yellow[300]!,
                Colors.amber[600]!,
              ],
              center: const Alignment(-0.2, -0.2),
              radius: 0.8,
            ),
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.2),
                blurRadius: 4,
                offset: const Offset(0, 3),
              ),
            ],
          ),
        ),
        // Olho (Esclera branca + Pupila preta)
        Positioned(
          left: size * 0.45,
          top: size * 0.25,
          child: Container(
            width: size * 0.22,
            height: size * 0.22,
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Container(
              width: size * 0.1,
              height: size * 0.1,
              decoration: const BoxDecoration(
                color: Colors.black,
                shape: BoxShape.circle,
              ),
            ),
          ),
        ),
        // Bico (Laranja)
        Positioned(
          left: size * 0.65,
          top: size * 0.4,
          child: Container(
            width: size * 0.25,
            height: size * 0.2,
            decoration: BoxDecoration(
              color: Colors.deepOrange,
              borderRadius: BorderRadius.only(
                topRight: Radius.circular(size * 0.15),
                bottomRight: Radius.circular(size * 0.15),
                bottomLeft: Radius.circular(size * 0.05),
                topLeft: Radius.circular(size * 0.05),
              ),
            ),
          ),
        ),
        // Asa animada de primeiro plano
        Positioned(
          left: size * 0.15,
          top: _frameIndex == 0 ? size * 0.35 : size * 0.45,
          child: Container(
            width: size * 0.35,
            height: size * 0.25,
            decoration: BoxDecoration(
              color: Colors.yellow[100],
              borderRadius: BorderRadius.circular(size * 0.12),
              border: Border.all(color: Colors.amber[800]!, width: 1.5),
            ),
          ),
        ),
      ],
    );
  }
}
