import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import 'experiment_kit.dart';
import '../../l10n/experiment_l10n.dart';

/// 三视图联动器（高中 · 立体几何 · 变换）。
class Senior02ThreeViewLinker extends StatefulWidget {
  const Senior02ThreeViewLinker({super.key});

  @override
  State<Senior02ThreeViewLinker> createState() =>
      _Senior02ThreeViewLinkerState();
}

class _ShapeDef {
  const _ShapeDef({
    required this.verts,
    required this.edges,
    required this.desc,
  });

  final List<List<double>>? verts;
  final List<List<int>>? edges;
  final String desc;
}

List<List<double>> _scaledVerts(List<List<double>> raw, double k) {
  return raw.map((v) => [v[0] * k, v[1] * k, v[2] * k]).toList(growable: false);
}

final Map<String, _ShapeDef> _shapes = () {
  final cubeVerts = <List<double>>[
    [-1, -1, -1],
    [-1, -1, 1],
    [-1, 1, -1],
    [-1, 1, 1],
    [1, -1, -1],
    [1, -1, 1],
    [1, 1, -1],
    [1, 1, 1],
  ];
  final rectVerts = <List<double>>[
    [-1.5, -0.7, -1],
    [-1.5, -0.7, 1],
    [-1.5, 0.7, -1],
    [-1.5, 0.7, 1],
    [1.5, -0.7, -1],
    [1.5, -0.7, 1],
    [1.5, 0.7, -1],
    [1.5, 0.7, 1],
  ];
  final boxEdges = <List<int>>[
    [0, 1],
    [0, 2],
    [0, 4],
    [1, 3],
    [1, 5],
    [2, 3],
    [2, 6],
    [3, 7],
    [4, 5],
    [4, 6],
    [5, 7],
    [6, 7],
  ];
  const h = 1.2;
  final s3 = math.sqrt(3) / 3;
  final prismVerts = _scaledVerts(<List<double>>[
    [-1, -h, -s3],
    [0.5, -h, 2 * s3],
    [1.5, -h, -s3],
    [-1, h, -s3],
    [0.5, h, 2 * s3],
    [1.5, h, -s3],
  ], 0.8);
  final prismEdges = <List<int>>[
    [0, 1],
    [1, 2],
    [2, 0],
    [3, 4],
    [4, 5],
    [5, 3],
    [0, 3],
    [1, 4],
    [2, 5],
  ];
  final pyramidVerts = <List<double>>[
    [-1, -1, -1],
    [-1, -1, 1],
    [1, -1, -1],
    [1, -1, 1],
    [0, 1, 0],
  ];
  final pyramidEdges = <List<int>>[
    [0, 1],
    [0, 2],
    [1, 3],
    [2, 3],
    [0, 4],
    [1, 4],
    [2, 4],
    [3, 4],
  ];
  return {
    'cube': _ShapeDef(
      verts: cubeVerts,
      edges: boxEdges,
      desc: expTr('正方体：六个面都是正方形，三视图都是正方形。'),
    ),
    'rect': _ShapeDef(
      verts: rectVerts,
      edges: boxEdges,
      desc: expTr('长方体：三视图分别是不同尺寸的矩形，反映三个方向的尺寸。'),
    ),
    'prism': _ShapeDef(
      verts: prismVerts,
      edges: prismEdges,
      desc: expTr('三棱柱：正视图是矩形，侧视图是矩形，俯视图是三角形。'),
    ),
    'pyramid': _ShapeDef(
      verts: pyramidVerts,
      edges: pyramidEdges,
      desc: expTr('四棱锥：正视图是三角形，侧视图是三角形，俯视图是带对角线的正方形。'),
    ),
    'cylinder': _ShapeDef(
      verts: null,
      edges: null,
      desc: expTr('圆柱：正视图和侧视图是矩形，俯视图是圆形。'),
    ),
    'cone': _ShapeDef(
      verts: null,
      edges: null,
      desc: expTr('圆锥：正视图和侧视图是三角形，俯视图是带圆心的圆。'),
    ),
  };
}();

final _shapeButtons = <(String, String)>[
  ('cube', expTr('正方体')),
  ('rect', expTr('长方体')),
  ('prism', expTr('三棱柱')),
  ('pyramid', expTr('四棱锥')),
  ('cylinder', expTr('圆柱')),
  ('cone', expTr('圆锥')),
];

class _Senior02ThreeViewLinkerState extends State<Senior02ThreeViewLinker> {
  static const _blue = Color(0xFF2A5C8F);
  static const _teal = Color(0xFF0F6E56);
  static const _ink2 = Color(0xFF6B6860);
  static const _border = Color(0xFFE4E2DA);

  String _shape = 'cube';
  double _rotX = 0.4;
  double _rotY = 0.6;
  bool _dragging = false;

  TextSpan _bold(String text) => TextSpan(
    text: text,
    style: const TextStyle(fontWeight: FontWeight.w700),
  );

  Widget _viewCell(String title, _ViewKind kind) {
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: _border),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: _ink2,
            ),
          ),
          const SizedBox(height: 4),
          SizedBox(
            height: 140,
            width: double.infinity,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return CustomPaint(
                    size: Size(constraints.maxWidth, 140),
                    painter: _FlatViewPainter(shape: _shape, kind: kind),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final def = _shapes[_shape]!;
    return ExperimentLayout(
      children: [
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final item in _shapeButtons)
              GestureDetector(
                onTap: () => setState(() => _shape = item.$1),
                behavior: HitTestBehavior.opaque,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: _shape == item.$1 ? _blue : AppColors.surface,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: _shape == item.$1 ? _blue : _border,
                      width: 2,
                    ),
                  ),
                  child: Text(
                    item.$2,
                    style: TextStyle(
                      fontSize: 12,
                      color: _shape == item.$1 ? Colors.white : _ink2,
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                children: [
                  SizedBox(
                    height: 220,
                    width: double.infinity,
                    child: MouseRegion(
                      cursor: _dragging
                          ? SystemMouseCursors.grabbing
                          : SystemMouseCursors.grab,
                      child: Listener(
                        behavior: HitTestBehavior.opaque,
                        onPointerDown: (_) => setState(() => _dragging = true),
                        onPointerMove: (event) {
                          if (!_dragging) return;
                          setState(() {
                            _rotY += event.delta.dx * 0.01;
                            _rotX += event.delta.dy * 0.01;
                          });
                        },
                        onPointerUp: (_) => setState(() => _dragging = false),
                        onPointerCancel: (_) =>
                            setState(() => _dragging = false),
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            return CustomPaint(
                              size: Size(constraints.maxWidth, 220),
                              painter: _Solid3DPainter(
                                shape: _shape,
                                rotX: _rotX,
                                rotY: _rotY,
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    expTr('拖动旋转'),
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 11, color: _ink2),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Expanded(child: _viewCell(expTr('正视图（从正面看）'), _ViewKind.front)),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: _viewCell(expTr('侧视图（从右侧看）'), _ViewKind.side)),
            const SizedBox(width: 8),
            Expanded(child: _viewCell(expTr('俯视图（从上方看）'), _ViewKind.top)),
          ],
        ),
        const SizedBox(height: 10),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: ColoredBox(
            color: const Color(0xFFE1F5EE),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(width: 4, child: ColoredBox(color: _teal)),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      child: Text.rich(
                        TextSpan(
                          style: const TextStyle(
                            fontSize: 13,
                            height: 1.7,
                            color: Color(0xFF1A1814),
                          ),
                          children: [
                            _bold(expTr('三视图')),
                            TextSpan(
                              text: expTr('：正视图（从正面沿y轴方向投影）、侧视图（从右侧沿x轴方向投影）、俯视图（从上方沿z轴方向投影）。\n'),
                            ),
                            TextSpan(text: '${def.desc}\n'),
                            TextSpan(text: expTr('拖动3D图形旋转，三视图会实时更新以帮助理解投影关系。')),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

enum _ViewKind { front, side, top }

List<double> _rotVec(List<double> v, double rotX, double rotY) {
  var x = v[0];
  final y = v[1];
  var z = v[2];
  final nx = x * math.cos(rotY) + z * math.sin(rotY);
  final nz = -x * math.sin(rotY) + z * math.cos(rotY);
  x = nx;
  z = nz;
  final ny = y * math.cos(rotX) - z * math.sin(rotX);
  final nz2 = y * math.sin(rotX) + z * math.cos(rotX);
  return [x, ny, nz2];
}

class _Solid3DPainter extends CustomPainter {
  const _Solid3DPainter({
    required this.shape,
    required this.rotX,
    required this.rotY,
  });

  final String shape;
  final double rotX;
  final double rotY;

  static const _ink = Color(0xFF1A1814);
  static const _blue = Color(0xFF2A5C8F);
  static const _backColor = Color(0x88C8C5BE);
  static const _dashColor = Color(0xFFC8C5BE);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    const h = 220.0;
    canvas.clipRect(Offset.zero & size);
    final def = _shapes[shape]!;
    if (def.verts != null) {
      _project3D(canvas, w, h, def.verts!, def.edges!);
    } else {
      _drawCircleShape(canvas, w, h);
    }
  }

  void _project3D(
    Canvas canvas,
    double w,
    double h,
    List<List<double>> verts,
    List<List<int>> edges,
  ) {
    final cx = w / 2;
    final cy = h / 2;
    final s = math.min(w, h) * 0.28;
    final proj = <List<double>>[];
    for (final v in verts) {
      final r = _rotVec(v, rotX, rotY);
      proj.add([cx + r[0] * s, cy - r[1] * s, r[2]]);
    }
    final sorted = List<List<int>>.from(edges);
    sorted.sort((a, b) {
      final za = (proj[a[0]][2] + proj[a[1]][2]) / 2;
      final zb = (proj[b[0]][2] + proj[b[1]][2]) / 2;
      return za.compareTo(zb);
    });
    for (final e in sorted) {
      final i = e[0];
      final j = e[1];
      final avgZ = (proj[i][2] + proj[j][2]) / 2;
      final isBack = avgZ < -0.1;
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = isBack ? 1 : 2
        ..color = isBack ? _backColor : _ink;
      final p1 = Offset(proj[i][0], proj[i][1]);
      final p2 = Offset(proj[j][0], proj[j][1]);
      if (isBack) {
        _dashedLine(canvas, p1, p2, paint, 3, 3);
      } else {
        canvas.drawLine(p1, p2, paint);
      }
    }
    final dotPaint = Paint()..color = _blue;
    for (final p in proj) {
      canvas.drawCircle(Offset(p[0], p[1]), 2.5, dotPaint);
    }
  }

  void _drawCircleShape(Canvas canvas, double w, double h) {
    final cx = w / 2;
    final cy = h / 2;
    final r = h * 0.3;
    final shapeH = r * 1.5;
    final top = cy - shapeH / 2;
    final bot = cy + shapeH / 2;
    final ry = r * 0.35;
    final inkPaint = Paint()
      ..color = _ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    final backPaint = Paint()
      ..color = _dashColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    if (shape == 'cylinder') {
      final topRect = Rect.fromCenter(
        center: Offset(cx, top),
        width: r * 2,
        height: ry * 2,
      );
      canvas.drawOval(topRect, inkPaint);
      canvas.drawOval(
        topRect,
        Paint()
          ..color = const Color(0x222A5C8F)
          ..style = PaintingStyle.fill,
      );
      final upper = Path()
        ..addArc(
          Rect.fromCenter(
            center: Offset(cx, bot),
            width: r * 2,
            height: ry * 2,
          ),
          math.pi,
          math.pi,
        );
      _dashedPath(canvas, upper, backPaint, 3, 3);
      final lower = Path()
        ..addArc(
          Rect.fromCenter(
            center: Offset(cx, bot),
            width: r * 2,
            height: ry * 2,
          ),
          0,
          math.pi,
        );
      canvas.drawPath(lower, inkPaint);
      canvas.drawLine(Offset(cx - r, top), Offset(cx - r, bot), inkPaint);
      canvas.drawLine(Offset(cx + r, top), Offset(cx + r, bot), inkPaint);
    } else {
      final backArc = Path()
        ..addArc(
          Rect.fromCenter(
            center: Offset(cx, bot),
            width: r * 2,
            height: ry * 2,
          ),
          math.pi,
          math.pi,
        );
      _dashedPath(canvas, backArc, backPaint, 3, 3);
      final frontArc = Path()
        ..addArc(
          Rect.fromCenter(
            center: Offset(cx, bot),
            width: r * 2,
            height: ry * 2,
          ),
          0,
          math.pi,
        );
      canvas.drawPath(frontArc, inkPaint);
      final side = Path()
        ..moveTo(cx - r, bot)
        ..lineTo(cx, top)
        ..lineTo(cx + r, bot);
      canvas.drawPath(side, inkPaint);
      canvas.drawCircle(Offset(cx, top), 4, Paint()..color = _blue);
    }
  }

  void _dashedLine(
    Canvas canvas,
    Offset p1,
    Offset p2,
    Paint paint,
    double dash,
    double gap,
  ) {
    final dx = p2.dx - p1.dx;
    final dy = p2.dy - p1.dy;
    final len = math.sqrt(dx * dx + dy * dy);
    if (len <= 0) return;
    var t = 0.0;
    while (t < len) {
      final t2 = math.min(t + dash, len);
      canvas.drawLine(
        Offset(p1.dx + dx / len * t, p1.dy + dy / len * t),
        Offset(p1.dx + dx / len * t2, p1.dy + dy / len * t2),
        paint,
      );
      t += dash + gap;
    }
  }

  void _dashedPath(
    Canvas canvas,
    Path path,
    Paint paint,
    double dash,
    double gap,
  ) {
    for (final metric in path.computeMetrics()) {
      var dist = 0.0;
      while (dist < metric.length) {
        final end = math.min(dist + dash, metric.length);
        canvas.drawPath(metric.extractPath(dist, end), paint);
        dist += dash + gap;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _Solid3DPainter oldDelegate) =>
      oldDelegate.shape != shape ||
      oldDelegate.rotX != rotX ||
      oldDelegate.rotY != rotY;
}

class _FlatViewPainter extends CustomPainter {
  const _FlatViewPainter({required this.shape, required this.kind});

  final String shape;
  final _ViewKind kind;

  static const _ink = Color(0xFF1A1814);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    const h = 140.0;
    canvas.clipRect(Offset.zero & size);
    final def = _shapes[shape]!;
    if (def.verts != null) {
      _drawFlatView(canvas, w, h, def.verts!, def.edges!);
    } else {
      _drawCircleView(canvas, w, h);
    }
  }

  void _drawFlatView(
    Canvas canvas,
    double w,
    double h,
    List<List<double>> verts,
    List<List<int>> edges,
  ) {
    final scl = math.min(w, h) * 0.35;
    final cx = w / 2;
    final cy = h / 2;
    List<double> project(List<double> v) {
      switch (kind) {
        case _ViewKind.front:
          return [cx + v[0] * scl, cy - v[2] * scl];
        case _ViewKind.side:
          return [cx + v[1] * scl, cy - v[2] * scl];
        case _ViewKind.top:
          return [cx + v[0] * scl, cy - v[1] * scl];
      }
    }

    final proj2d = verts.map(project).toList(growable: false);
    final paint = Paint()
      ..color = _ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    for (final e in edges) {
      canvas.drawLine(
        Offset(proj2d[e[0]][0], proj2d[e[0]][1]),
        Offset(proj2d[e[1]][0], proj2d[e[1]][1]),
        paint,
      );
    }
  }

  void _drawCircleView(Canvas canvas, double w, double h) {
    final r = h * 0.3;
    final cx = w / 2;
    final cy = h / 2;
    final paint = Paint()
      ..color = _ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    if (kind == _ViewKind.top) {
      canvas.drawCircle(Offset(cx, cy), r, paint);
      if (shape == 'cone') {
        canvas.drawCircle(Offset(cx, cy), 3, Paint()..color = _blue);
      }
      return;
    }
    if (shape == 'cylinder') {
      canvas.drawRect(
        Rect.fromCenter(center: Offset(cx, cy), width: 2 * r, height: 2.8 * r),
        paint,
      );
    } else {
      final path = Path()
        ..moveTo(cx - r, cy + r * 1.4)
        ..lineTo(cx, cy - r * 1.4)
        ..lineTo(cx + r, cy + r * 1.4)
        ..close();
      canvas.drawPath(path, paint);
    }
  }

  static const _blue = Color(0xFF2A5C8F);

  @override
  bool shouldRepaint(covariant _FlatViewPainter oldDelegate) =>
      oldDelegate.shape != shape || oldDelegate.kind != kind;
}
