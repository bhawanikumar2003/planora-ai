import 'package:flutter/material.dart';

class PlanoraAiLogo extends StatelessWidget {
  const PlanoraAiLogo({
    super.key,
    this.size = 84,
    this.showWordmark = true,
    this.centered = false,
  });

  final double size;
  final bool showWordmark;
  final bool centered;

  @override
  Widget build(BuildContext context) {
    final label = Column(
      crossAxisAlignment: centered
          ? CrossAxisAlignment.center
          : CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        ShaderMask(
          blendMode: BlendMode.srcIn,
          shaderCallback: (bounds) => const LinearGradient(
            colors: [Color(0xFFF8FAFC), Color(0xFF7DD3FC), Color(0xFFC084FC)],
          ).createShader(bounds),
          child: Text(
            'Planora AI',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.w900,
              letterSpacing: -1.2,
              color: Colors.white,
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Event planning ka premium AI co-pilot',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: Colors.white70,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );

    final mark = SizedBox(
      width: size,
      height: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x5538BDF8),
                    blurRadius: 28,
                    spreadRadius: 2,
                  ),
                  BoxShadow(
                    color: Color(0x55C084FC),
                    blurRadius: 32,
                    spreadRadius: 3,
                  ),
                ],
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF7DD3FC), Color(0xFFC084FC)],
                ),
              ),
              child: ClipPath(
                clipper: _HexagonClipper(),
                child: Container(
                  margin: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xFF0C1222), Color(0xFF151E34)],
                    ),
                  ),
                ),
              ),
            ),
          ),
          Align(
            child: ShaderMask(
              blendMode: BlendMode.srcIn,
              shaderCallback: (bounds) => const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFFECFEFF),
                  Color(0xFF67E8F9),
                  Color(0xFF60A5FA),
                ],
              ).createShader(bounds),
              child: Icon(
                Icons.done_rounded,
                size: size * 0.62,
                color: Colors.white,
              ),
            ),
          ),
          Positioned(
            top: 8,
            right: 10,
            child: Icon(
              Icons.auto_awesome,
              color: const Color(0xFFBAE6FD),
              size: size * 0.15,
            ),
          ),
        ],
      ),
    );

    if (!showWordmark) return mark;

    return centered
        ? Column(
            mainAxisSize: MainAxisSize.min,
            children: [mark, const SizedBox(height: 22), label],
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              mark,
              const SizedBox(width: 18),
              Flexible(child: label),
            ],
          );
  }
}

class _HexagonClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    final width = size.width;
    final height = size.height;
    path.moveTo(width * 0.25, 0);
    path.lineTo(width * 0.75, 0);
    path.lineTo(width, height * 0.5);
    path.lineTo(width * 0.75, height);
    path.lineTo(width * 0.25, height);
    path.lineTo(0, height * 0.5);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}
