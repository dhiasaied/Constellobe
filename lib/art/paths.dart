import 'dart:ui';

final _cache = <String, Path>{};

/// Reads the absolute M, L, C, Q and Z commands of SVG path data.
Path svgPath(String d) => _cache.putIfAbsent(d, () {
      final path = Path();
      final tokens = RegExp(r'[MLCQZ]|-?\d*\.?\d+')
          .allMatches(d)
          .map((m) => m[0]!)
          .toList();
      var i = 0;
      var command = '';
      double n() => double.parse(tokens[i++]);
      while (i < tokens.length) {
        if (RegExp('[MLCQZ]').hasMatch(tokens[i])) command = tokens[i++];
        switch (command) {
          case 'M':
            path.moveTo(n(), n());
            command = 'L';
          case 'L':
            path.lineTo(n(), n());
          case 'C':
            path.cubicTo(n(), n(), n(), n(), n(), n());
          case 'Q':
            path.quadraticBezierTo(n(), n(), n(), n());
          case 'Z':
            path.close();
        }
      }
      return path;
    });

/// The four-pointed star that marks a place on the constellation.
Path starPath(Offset c, double r) => Path()
  ..moveTo(c.dx, c.dy - r)
  ..quadraticBezierTo(c.dx + r * .16, c.dy - r * .16, c.dx + r, c.dy)
  ..quadraticBezierTo(c.dx + r * .16, c.dy + r * .16, c.dx, c.dy + r)
  ..quadraticBezierTo(c.dx - r * .16, c.dy + r * .16, c.dx - r, c.dy)
  ..quadraticBezierTo(c.dx - r * .16, c.dy - r * .16, c.dx, c.dy - r)
  ..close();
