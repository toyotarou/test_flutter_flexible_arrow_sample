import 'dart:math' as math;
import 'package:flutter/material.dart';

void main() => runApp(const MyApp());

/////////////////////////////////////////////////////////////////////////

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  ///
  @override
  Widget build(BuildContext context) {
    return const MaterialApp(debugShowCheckedModeBanner: false, home: ArrowHorizontalRandomSamplePage());
  }
}

/////////////////////////////////////////////////////////////////////////

class ArrowHorizontalRandomSamplePage extends StatefulWidget {
  const ArrowHorizontalRandomSamplePage({super.key});

  ///
  @override
  State<ArrowHorizontalRandomSamplePage> createState() => _ArrowHorizontalRandomSamplePageState();
}

class _ArrowHorizontalRandomSamplePageState extends State<ArrowHorizontalRandomSamplePage> {
  final GlobalKey _stackKey = GlobalKey();

  // ★「面白み」：上(From)と下(To)で並び順が違う（ランダム）
  //   ※固定値にしておくと動作確認しやすい（毎回shuffleだと比較しづらいので）
  final List<int> _fromOrder = const <int>[1, 4, 5, 3, 2];
  final List<int> _toOrder = const <int>[5, 3, 4, 2, 1];

  late final Map<int, GlobalKey> _fromKeys = <int, GlobalKey<State<StatefulWidget>>>{
    for (final int n in _fromOrder) n: GlobalKey(debugLabel: 'from_$n'),
  };

  late final Map<int, GlobalKey> _toKeys = <int, GlobalKey<State<StatefulWidget>>>{
    for (final int n in _toOrder) n: GlobalKey(debugLabel: 'to_$n'),
  };

  // 横スクロール追従
  final ScrollController _scrollController = ScrollController();
  bool _scheduled = false;

  int? _selectedNumber;

  Offset? _fromPoint;
  Offset? _toPoint;

  ///
  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _updatePoints(_selectedNumber);
    });
  }

  ///
  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  ///
  // スクロール中も矢印がズレないように、1フレームに1回だけ座標を更新
  void _onScroll() {
    if (_selectedNumber == null) {
      return;
    }

    if (_scheduled) {
      return;
    }
    _scheduled = true;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scheduled = false;
      if (!mounted) {
        return;
      }
      _updatePoints(_selectedNumber);
    });
  }

  ///
  // ★番号を引数で受け取って、その番号のfrom/toの座標を計算
  void _updatePoints(int? number) {
    if (number == null) {
      setState(() {
        _fromPoint = null;
        _toPoint = null;
      });
      return;
    }

    // FROM: 下辺中央 (0.5, 1.0)
    // TO  : 上辺中央 (0.5, 0.0)
    final Offset? from = _anchorInStack(_fromKeys[number]!, anchor: const Offset(0.5, 1.0));
    final Offset? to = _anchorInStack(_toKeys[number]!, anchor: const Offset(0.5, 0.0));

    setState(() {
      _fromPoint = from;
      _toPoint = to;
    });
  }

  ///
  Offset? _anchorInStack(GlobalKey key, {required Offset anchor}) {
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
    return stackRo.globalToLocal(global);
  }

  ///
  void _onTapFrom(int n) {
    setState(() {
      _selectedNumber = (_selectedNumber == n) ? null : n;
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _updatePoints(_selectedNumber);
    });
  }

  ///
  void _clear() {
    setState(() {
      _selectedNumber = null;
      _fromPoint = null;
      _toPoint = null;
    });
  }

  ///
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('FROM(上) → TO(下) / 横スクロール / ランダム配置'),
        actions: <Widget>[
          IconButton(
            tooltip: '座標を再計算',
            icon: const Icon(Icons.refresh),
            onPressed: () => _updatePoints(_selectedNumber),
          ),
          IconButton(tooltip: '解除', icon: const Icon(Icons.clear), onPressed: _clear),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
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

                // ★横スクロール領域（FROM行 + TO行）
                Positioned.fill(child: _content()),

                // ★矢印（スクロールでズレないように座標を追従更新）
                IgnorePointer(
                  child: CustomPaint(
                    size: Size.infinite,
                    painter: _StraightArrowPainter(fromPoint: _fromPoint, toPoint: _toPoint),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  ///
  Widget _content() {
    return SingleChildScrollView(
      controller: _scrollController,
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          // FROM（上）
          Row(
            children: _fromOrder.map((int n) {
              final bool selected = _selectedNumber == n;

              return Padding(
                padding: const EdgeInsets.only(right: 24),
                child: GestureDetector(
                  onTap: () => _onTapFrom(n),
                  child: _Box(key: _fromKeys[n], label: 'FROM $n', width: 140, height: 120, selected: selected),
                ),
              );
            }).toList(),
          ),

          const SizedBox(height: 140), // 上下の距離（矢印が見やすい）
          // TO（下） ※並び順が別（ランダム）
          Row(
            children: _toOrder.map((int n) {
              return Padding(
                padding: const EdgeInsets.only(right: 24),
                child: _Box(key: _toKeys[n], label: 'TO $n', width: 140, height: 120, selected: false),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

/////////////////////////////////////////////////////////////////////////

class _Box extends StatelessWidget {
  const _Box({super.key, required this.label, required this.width, required this.height, required this.selected});

  final String label;
  final double width;
  final double height;
  final bool selected;

  ///
  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(width: 3, color: selected ? Colors.orange : Colors.black),
      ),
      child: Text(label, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
    );
  }
}

/////////////////////////////////////////////////////////////////////////

class _StraightArrowPainter extends CustomPainter {
  _StraightArrowPainter({required this.fromPoint, required this.toPoint});

  final Offset? fromPoint;
  final Offset? toPoint;

  ///
  @override
  void paint(Canvas canvas, Size size) {
    if (fromPoint == null || toPoint == null) {
      return;
    }

    final Paint border = Paint()
      ..color = Colors.black87
      ..strokeWidth = 12
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final Paint stroke = Paint()
      ..color = const Color(0xFF146A8A)
      ..strokeWidth = 8
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    // 直線
    canvas.drawLine(fromPoint!, toPoint!, border);
    canvas.drawLine(fromPoint!, toPoint!, stroke);

    // ヘッド
    _drawHead(canvas, stroke);
    _drawHead(canvas, border);
  }

  ///
  void _drawHead(Canvas canvas, Paint paint) {
    final double angle = math.atan2(toPoint!.dy - fromPoint!.dy, toPoint!.dx - fromPoint!.dx);
    const double len = 22.0;
    const double ang = 0.65;

    final Offset p1 = Offset(toPoint!.dx - len * math.cos(angle - ang), toPoint!.dy - len * math.sin(angle - ang));
    final Offset p2 = Offset(toPoint!.dx - len * math.cos(angle + ang), toPoint!.dy - len * math.sin(angle + ang));

    canvas.drawLine(toPoint!, p1, paint);
    canvas.drawLine(toPoint!, p2, paint);
  }

  ///
  @override
  bool shouldRepaint(covariant _StraightArrowPainter oldDelegate) {
    return oldDelegate.fromPoint != fromPoint || oldDelegate.toPoint != toPoint;
  }
}
