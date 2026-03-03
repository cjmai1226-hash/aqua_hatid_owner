import 'package:flutter/material.dart';

class WaveHeader extends StatelessWidget {
  final double height;
  final Widget? child;
  final Color backgroundColor;
  final bool useWave;

  const WaveHeader({
    super.key,
    required this.height,
    this.child,
    this.backgroundColor = const Color(0xFF16A6B3),
    this.useWave = false,
  });

  @override
  Widget build(BuildContext context) {
    final content = Container(
      height: height,
      width: double.infinity,
      color: backgroundColor,
      child: child,
    );

    if (!useWave) {
      return content;
    }

    return ClipPath(clipper: const WaveClipper(), child: content);
  }
}

class WaveClipper extends CustomClipper<Path> {
  const WaveClipper();

  @override
  Path getClip(Size size) {
    var path = Path();
    path.lineTo(0, size.height - 50);

    var firstControlPoint = Offset(size.width / 4, size.height);
    var firstEndPoint = Offset(size.width / 2.25, size.height - 30);

    path.quadraticBezierTo(
      firstControlPoint.dx,
      firstControlPoint.dy,
      firstEndPoint.dx,
      firstEndPoint.dy,
    );

    var secondControlPoint = Offset(
      size.width - (size.width / 3.25),
      size.height - 65,
    );
    var secondEndPoint = Offset(size.width, size.height - 40);

    path.quadraticBezierTo(
      secondControlPoint.dx,
      secondControlPoint.dy,
      secondEndPoint.dx,
      secondEndPoint.dy,
    );

    path.lineTo(size.width, 0);
    path.close();

    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}
