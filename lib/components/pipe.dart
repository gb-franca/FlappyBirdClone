import 'package:flutter/material.dart';

/// O componente Pipe representa um par de canos de obstáculo (superior e inferior)
/// com um vão vertical livre para a passagem do pássaro.
class Pipe extends StatelessWidget {
  final double x;
  final double gapY;
  final double gapHeight;
  final double screenHeight;
  final double groundHeight;
  final double width;

  const Pipe({
    super.key,
    required this.x,
    required this.gapY,
    required this.gapHeight,
    required this.screenHeight,
    required this.groundHeight,
    this.width = 70.0,
  });

  @override
  Widget build(BuildContext context) {
    const lipHeight = 30.0;

    // Calcula as alturas individuais dos canos com base na posição do vão livre
    final topPipeHeight = gapY;
    final bottomPipeHeight = screenHeight - groundHeight - gapY - gapHeight;

    return Positioned(
      left: x,
      top: 0,
      width: width,
      height: screenHeight - groundHeight,
      child: Stack(
        children: [
          // 1. CANO SUPERIOR (descendo do teto, virado para baixo)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: topPipeHeight,
            child: Transform.scale(
              scaleY: -1.0,
              child: Image.asset(
                'assets/images/pipe.png',
                fit: BoxFit.fill,
                errorBuilder: (context, error, stackTrace) {
                  // Fallback vetorial caso a imagem falhe ao carregar
                  return _buildVectorTopPipe(topPipeHeight, lipHeight);
                },
              ),
            ),
          ),

          // 2. CANO INFERIOR (subindo do chão)
          Positioned(
            top: gapY + gapHeight,
            left: 0,
            right: 0,
            height: bottomPipeHeight,
            child: Image.asset(
              'assets/images/pipe.png',
              fit: BoxFit.fill,
              errorBuilder: (context, error, stackTrace) {
                // Fallback vetorial caso a imagem falhe ao carregar
                return _buildVectorBottomPipe(bottomPipeHeight, lipHeight);
              },
            ),
          ),
        ],
      ),
    );
  }

  /// Constrói o cano superior usando gradientes vetoriais de fallback
  Widget _buildVectorTopPipe(double topPipeHeight, double lipHeight) {
    const pipeColorLight = Color(0xFF73C741);
    const pipeColorMedium = Color(0xFF539C24);
    const pipeColorDark = Color(0xFF2C5C10);

    return Stack(
      children: [
        // Corpo do cano superior
        Positioned(
          top: 0,
          bottom: lipHeight,
          left: 5,
          right: 5,
          child: Container(
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [pipeColorLight, pipeColorMedium, pipeColorDark],
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                stops: [0.1, 0.6, 1.0],
              ),
              border: Border.symmetric(
                vertical: BorderSide(color: Colors.black.withOpacity(0.4), width: 2.5),
              ),
            ),
          ),
        ),
        // Borda do cano superior
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          height: lipHeight,
          child: Container(
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [pipeColorLight, pipeColorMedium, pipeColorDark],
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                stops: [0.1, 0.6, 1.0],
              ),
              border: Border.all(
                color: Colors.black.withOpacity(0.5),
                width: 2.5,
              ),
              borderRadius: BorderRadius.circular(4),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.3),
                  blurRadius: 4,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  /// Constrói o cano inferior usando gradientes vetoriais de fallback
  Widget _buildVectorBottomPipe(double bottomPipeHeight, double lipHeight) {
    const pipeColorLight = Color(0xFF73C741);
    const pipeColorMedium = Color(0xFF539C24);
    const pipeColorDark = Color(0xFF2C5C10);

    return Stack(
      children: [
        // Corpo do cano inferior
        Positioned(
          top: lipHeight,
          bottom: 0,
          left: 5,
          right: 5,
          child: Container(
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [pipeColorLight, pipeColorMedium, pipeColorDark],
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                stops: [0.1, 0.6, 1.0],
              ),
              border: Border.symmetric(
                vertical: BorderSide(color: Colors.black.withOpacity(0.4), width: 2.5),
              ),
            ),
          ),
        ),
        // Borda do cano inferior
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          height: lipHeight,
          child: Container(
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [pipeColorLight, pipeColorMedium, pipeColorDark],
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                stops: [0.1, 0.6, 1.0],
              ),
              border: Border.all(
                color: Colors.black.withOpacity(0.5),
                width: 2.5,
              ),
              borderRadius: BorderRadius.circular(4),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.3),
                  blurRadius: 4,
                  offset: const Offset(0, -3),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
