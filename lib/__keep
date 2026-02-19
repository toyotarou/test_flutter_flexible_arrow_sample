import 'dart:math' as math;
import 'package:flutter/material.dart';

/////////////////////////////////////////////////////////////////////////

void main() => runApp(const MyApp());

/////////////////////////////////////////////////////////////////////////

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  ///
  @override
  Widget build(BuildContext context) {
    return const MaterialApp(debugShowCheckedModeBanner: false, home: ArrowNumberInputSamplePage());
  }
}

/////////////////////////////////////////////////////////////////////////

class ArrowNumberInputSamplePage extends StatefulWidget {
  const ArrowNumberInputSamplePage({super.key});

  @override
  State<ArrowNumberInputSamplePage> createState() => _ArrowNumberInputSamplePageState();
}

class _ArrowNumberInputSamplePageState extends State<ArrowNumberInputSamplePage> {
  final GlobalKey _stackKey = GlobalKey();

  final List<int> _fromOrder = const <int>[1, 4, 5, 3, 2];
  final List<int> _toOrder = const <int>[5, 3, 4, 2, 1];

  late final Map<int, GlobalKey> _fromKeys = <int, GlobalKey<State<StatefulWidget>>>{
    for (final int n in _fromOrder) n: GlobalKey(debugLabel: 'from_$n'),
  };
  late final Map<int, GlobalKey> _toKeys = <int, GlobalKey<State<StatefulWidget>>>{
    for (final int n in _toOrder) n: GlobalKey(debugLabel: 'to_$n'),
  };

  final Set<int> _selected = <int>{};

  final Map<int, Offset> _fromPoints = <int, Offset>{};
  final Map<int, Offset> _toPoints = <int, Offset>{};

  ///
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _recalcAllPoints());
  }

  ///
  void _recalcAllPoints() {
    final Map<int, Offset> newFrom = <int, Offset>{};
    final Map<int, Offset> newTo = <int, Offset>{};

    for (int n = 1; n <= 5; n++) {
      final Offset? from = _anchorInStack(_fromKeys[n]!, anchor: const Offset(1.0, 0.5));
      final Offset? to = _anchorInStack(_toKeys[n]!, anchor: const Offset(0.0, 0.5));
      if (from != null) {
        newFrom[n] = from;
      }
      if (to != null) {
        newTo[n] = to;
      }
    }

    setState(() {
      _fromPoints
        ..clear()
        ..addAll(newFrom);
      _toPoints
        ..clear()
        ..addAll(newTo);
    });
  }

  ///
  Offset? _anchorInStack(GlobalKey key, {Offset anchor = const Offset(0.5, 0.5)}) {
    final BuildContext? targetCtx = key.currentContext;
    final BuildContext? stackCtx = _stackKey.currentContext;
    if (targetCtx == null || stackCtx == null) {
      return null;
    }

    final RenderObject? targetRo = targetCtx.findRenderObject();
    final RenderObject? stackRo = stackCtx.findRenderObject();
    if (targetRo is! RenderBox || stackRo is! RenderBox) {
      return null;
    }

    final Size size = targetRo.size;
    final Offset global = targetRo.localToGlobal(Offset(size.width * anchor.dx, size.height * anchor.dy));
    final Offset local = stackRo.globalToLocal(global);
    return local;
  }

  ///
  void _onTapNumber(int n) {
    WidgetsBinding.instance.addPostFrameCallback((_) => _recalcAllPoints());

    setState(() {
      if (_selected.contains(n)) {
        _selected.remove(n);
      } else {
        _selected.add(n);
      }
    });
  }

  ///
  void _clearAll() {
    setState(() => _selected.clear());
  }

  ///
  @override
  Widget build(BuildContext context) {
    // 画面サイズ変化にも追従
    WidgetsBinding.instance.addPostFrameCallback((_) => _recalcAllPoints());

    final List<int> selectedList = _selected.toList()..sort();

    return Scaffold(
      appBar: AppBar(
        title: const Text('番号タップ → 複数矢印描画'),
        actions: <Widget>[
          IconButton(
            tooltip: '座標を再計算',
            onPressed: () => WidgetsBinding.instance.addPostFrameCallback((_) => _recalcAllPoints()),
            icon: const Icon(Icons.refresh),
          ),
          IconButton(
            tooltip: '全解除',
            onPressed: _selected.isEmpty ? null : _clearAll,
            icon: const Icon(Icons.clear_all),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
              child: SizedBox(
                height: 52,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: 5,
                  separatorBuilder: (_, __) => const SizedBox(width: 12),
                  itemBuilder: (BuildContext context, int index) {
                    final int n = index + 1;
                    final bool selected = _selected.contains(n);

                    return InkWell(
                      onTap: () => _onTapNumber(n),
                      borderRadius: BorderRadius.circular(999),
                      child: CircleAvatar(
                        radius: 24,
                        backgroundColor: selected ? Colors.yellow : Colors.black,
                        child: Text(
                          '$n',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: selected ? Colors.black : Colors.white,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),

            // 描画領域（Expanded + スクロールで overflow 根絶）
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Stack(
                    key: _stackKey,
                    children: <Widget>[
                      Positioned.fill(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: const Color(0xFFF7F7FB),
                            border: Border.all(color: Colors.black12),
                          ),
                        ),
                      ),
                      Positioned.fill(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Expanded(child: _buildFromColumn()),
                              const SizedBox(width: 40),
                              SizedBox(width: 150, child: _buildToColumn()),
                            ],
                          ),
                        ),
                      ),

                      // 矢印（複数）
                      IgnorePointer(
                        child: CustomPaint(
                          size: Size.infinite,
                          painter: _StraightArrowMultiPainter(
                            numbers: selectedList,
                            fromPoints: _fromPoints,
                            toPoints: _toPoints,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  selectedList.isNotEmpty ? '表示中: ${selectedList.join(", ")}' : '非表示',
                  style: const TextStyle(color: Colors.black54),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  ///
  Widget _buildFromColumn() {
    return Column(
      // ignore: always_specify_types
      children: List.generate(_fromOrder.length, (int i) {
        final int n = _fromOrder[i];
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: _Box(key: _fromKeys[n], label: '$n', height: 70, width: double.infinity),
        );
      }),
    );
  }

  ///
  Widget _buildToColumn() {
    return Column(
      // ignore: always_specify_types
      children: List.generate(_toOrder.length, (int i) {
        final int n = _toOrder[i];
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: _Box(key: _toKeys[n], label: '$n', height: 70, width: 150),
        );
      }),
    );
  }
}

/////////////////////////////////////////////////////////////////////////

class _Box extends StatelessWidget {
  const _Box({super.key, required this.label, required this.height, required this.width});

  final String label;
  final double height;
  final double width;

  ///
  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      width: width.isInfinite ? null : width,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: Colors.white, border: Border.all(width: 3)),
      child: Text(label, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w600)),
    );
  }
}

/////////////////////////////////////////////////////////////////////////

class _StraightArrowMultiPainter extends CustomPainter {
  _StraightArrowMultiPainter({required this.numbers, required this.fromPoints, required this.toPoints});

  final List<int> numbers;
  final Map<int, Offset> fromPoints;
  final Map<int, Offset> toPoints;

  ///
  @override
  void paint(Canvas canvas, Size size) {
    for (final int n in numbers) {
      _drawArrow(canvas, n);
    }
  }

  ///
  void _drawArrow(Canvas canvas, int n) {
    final Offset? from = fromPoints[n];
    final Offset? to = toPoints[n];
    if (from == null || to == null) {
      return;
    }

    final Paint border = Paint()
      ..color = Colors.black87
      ..style = PaintingStyle.stroke
      ..strokeWidth = 12
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final Paint stroke = Paint()
      ..color = const Color(0xFF146A8A)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    canvas.drawLine(from, to, border);
    canvas.drawLine(from, to, stroke);

    _drawArrowHead(canvas, border, from: from, to: to);
    _drawArrowHead(canvas, stroke, from: from, to: to);
  }

  ///
  void _drawArrowHead(Canvas canvas, Paint paint, {required Offset from, required Offset to}) {
    final double angle = math.atan2(to.dy - from.dy, to.dx - from.dx);
    const double headLen = 22.0;
    const double headAngle = 0.65;

    final Offset p1 = Offset(
      to.dx - headLen * math.cos(angle - headAngle),
      to.dy - headLen * math.sin(angle - headAngle),
    );
    final Offset p2 = Offset(
      to.dx - headLen * math.cos(angle + headAngle),
      to.dy - headLen * math.sin(angle + headAngle),
    );

    canvas.drawLine(to, p1, paint);
    canvas.drawLine(to, p2, paint);
  }

  ///
  @override
  bool shouldRepaint(covariant _StraightArrowMultiPainter oldDelegate) {
    return oldDelegate.numbers != numbers || oldDelegate.fromPoints != fromPoints || oldDelegate.toPoints != toPoints;
  }
}
