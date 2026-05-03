import 'package:flutter/material.dart';

import 'app_colors.dart';

class KisanCurves extends StatelessWidget {
  const KisanCurves({
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Transform.translate(
          offset: const Offset(0, 20),
          child: ClipPath(
            clipper: CurveClipper(),
            child: Container(
              decoration: const BoxDecoration(
                  gradient: LinearGradient(
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                      colors: [
                    darkGreen,
                    green,
                  ])),
              height: 150.0,
            ),
          ),
        ),
        ClipPath(
          clipper: CurveClipper(),
          child: Container(
            color: darkGreen,
            height: 150.0,
          ),
        ),
      ],
    );
  }
}

class ConstroCurves extends StatelessWidget {
  const ConstroCurves({
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Transform.translate(
          offset: const Offset(0, 20),
          child: ClipPath(
            clipper: CurveClipper(),
            child: Container(
              decoration: const BoxDecoration(
                  gradient: LinearGradient(
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                      colors: [
                    Color(0xffEA2225),
                    Color(0xffFFCA04),
                  ])),
              height: 150.0,
            ),
          ),
        ),
        ClipPath(
          clipper: CurveClipper(),
          child: Container(
            color: green,
            height: 150.0,
          ),
        ),
      ],
    );
  }
}

class CurveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final w = size.width;

    Path path = Path()
      ..lineTo(0, 100)
      ..quadraticBezierTo(w / 4, 50, w / 2, 100)
      ..quadraticBezierTo(w * 0.75, 150, w, 100)
      ..lineTo(w, 0)
      ..close();

    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}
