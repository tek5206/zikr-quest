import 'dart:math';

import 'package:flutter/material.dart';

import '../../models/quest_theme.dart';
import 'quest_character.dart';
import 'quest_platform.dart';

/// Sayaç ekranının arka planını oluşturan, dokunuşla ilerleyen "quest"
/// (görev) sahnesi: karakter platformdan platforma zıplayarak hedefe doğru
/// ilerler ve sonunda güzel bir manzaraya ulaşır.
///
/// Tamamen kod ile çizilir (video/resim asset'i gerekmez), bu yüzden hiçbir
/// dosya indirmeye gerek kalmadan çalışır.
class QuestScene extends StatefulWidget {
  final QuestType questType;

  /// 0.0 - 1.0 arası ilerleme (count / target).
  final double progress;

  /// Her dokunuşta bir artan sayaç; sahnenin yeni bir zıplama
  /// tetiklemesi için kullanılır.
  final int jumpTrigger;

  /// Üstte gösterilecek içerik (Arapça metin, sayaç halkası vb.).
  final Widget child;

  const QuestScene({
    super.key,
    required this.questType,
    required this.progress,
    required this.jumpTrigger,
    required this.child,
  });

  static const int platformCount = 10;

  @override
  State<QuestScene> createState() => _QuestSceneState();
}

class _QuestSceneState extends State<QuestScene>
    with TickerProviderStateMixin {
  late AnimationController _jumpCtrl;
  late AnimationController _idleCtrl;

  late int _currentIndex;
  late int _targetIndex;
  int _leavingIndex = -1;

  final Set<int> _broken = {};
  final Set<int> _justLanded = {};
  bool _revealed = false;

  @override
  void initState() {
    super.initState();
    _currentIndex = _checkpointIndex(widget.progress);
    _targetIndex = _currentIndex;
    _jumpCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
    );
    _idleCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);

    if (_currentIndex >= QuestScene.platformCount) {
      _revealed = true;
    }
  }

  @override
  void didUpdateWidget(covariant QuestScene oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.jumpTrigger != oldWidget.jumpTrigger) {
      _onTapAdvance();
    }
  }

  @override
  void dispose() {
    _jumpCtrl.dispose();
    _idleCtrl.dispose();
    super.dispose();
  }

  int _checkpointIndex(double progress) {
    final idx = (progress * QuestScene.platformCount).floor();
    return idx.clamp(0, QuestScene.platformCount);
  }

  bool get _breaksBehind =>
      widget.questType == QuestType.crumblingRocks ||
      widget.questType == QuestType.towerEscape;

  void _onTapAdvance() {
    final newCheckpoint = _checkpointIndex(widget.progress);
    _leavingIndex = _currentIndex;
    _targetIndex = newCheckpoint;
    _jumpCtrl.forward(from: 0).whenComplete(() {
      if (!mounted) return;
      final landedOn = _targetIndex;
      setState(() {
        _currentIndex = landedOn;
        _justLanded.add(landedOn);
      });
      if (_breaksBehind && _leavingIndex != landedOn && _leavingIndex >= 0) {
        final leaving = _leavingIndex;
        Future.delayed(const Duration(milliseconds: 320), () {
          if (mounted) setState(() => _broken.add(leaving));
        });
      }
      Future.delayed(const Duration(milliseconds: 420), () {
        if (mounted) setState(() => _justLanded.remove(landedOn));
      });
      if (landedOn >= QuestScene.platformCount && !_revealed) {
        Future.delayed(const Duration(milliseconds: 260), () {
          if (mounted) setState(() => _revealed = true);
        });
      }
    });
  }

  Offset _worldPos(int index) {
    switch (widget.questType) {
      case QuestType.bridge:
        return Offset(index * 70.0, 8 * sin(index * 0.9));
      case QuestType.stones:
        return Offset(index * 64.0, 10 * sin(index * 1.3));
      case QuestType.crumblingRocks:
        return Offset(index * 68.0, 10 * sin(index * 1.6));
      case QuestType.lilyPads:
        return Offset(index * 58.0, 16 * sin(index * 1.1));
      case QuestType.towerEscape:
        return Offset(22 * sin(index * 1.0), -index * 78.0);
      case QuestType.clouds:
        return Offset(index * 70.0, -6 * cos(index * 0.8) - index * 4.0);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = questThemes[widget.questType]!;
    final size = MediaQuery.of(context).size;
    final anchor = Offset(size.width * 0.32, size.height * 0.56);

    return Stack(
      fit: StackFit.expand,
      children: [
        _background(theme, size),
        AnimatedBuilder(
          animation: Listenable.merge([_jumpCtrl, _idleCtrl]),
          builder: (context, _) {
            final t = Curves.easeInOut.transform(_jumpCtrl.value);
            final fromWorld = _worldPos(_leavingIndex >= 0 ? _leavingIndex : _currentIndex);
            final toWorld = _worldPos(_targetIndex);
            final cameraWorld = Offset.lerp(fromWorld, toWorld, t)!;
            final arc = 46 * 4 * t * (1 - t);
            final idleBob = _jumpCtrl.isAnimating ? 0.0 : 3 * _idleCtrl.value;
            final stretch = sin(t * pi);

            final lo = (min(_currentIndex, _targetIndex) - 1)
                .clamp(0, QuestScene.platformCount);
            final hi = (max(_currentIndex, _targetIndex) + 3)
                .clamp(0, QuestScene.platformCount);

            final platforms = <Widget>[];
            for (var i = lo; i <= hi; i++) {
              if (_broken.contains(i)) continue;
              final pos = anchor + (_worldPos(i) - cameraWorld);
              platforms.add(Positioned(
                left: pos.dx - 34,
                top: pos.dy,
                child: QuestPlatform(
                  type: widget.questType,
                  size: 68,
                  justLanded: _justLanded.contains(i),
                  broken: _broken.contains(i),
                ),
              ));
            }

            final charPos = anchor - Offset(0, arc + idleBob);

            return Stack(
              children: [
                ...platforms,
                Positioned(
                  left: charPos.dx - 23,
                  top: charPos.dy - 44,
                  child: QuestCharacter(stretch: stretch),
                ),
              ],
            );
          },
        ),
        if (widget.questType == QuestType.towerEscape)
          _fireGlow(size),
        // Üst katman (Arapça metin, sayaç halkası vb.)
        widget.child,
        _completionReveal(theme),
      ],
    );
  }

  Widget _background(QuestThemeData theme, Size size) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [...theme.skyTop, ...theme.skyBottom],
        ),
      ),
    );
  }

  Widget _fireGlow(Size size) {
    final h = size.height * (0.12 + 0.22 * widget.progress.clamp(0, 1));
    return Positioned(
      left: 0,
      right: 0,
      bottom: 0,
      child: IgnorePointer(
        child: Container(
          height: h,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.bottomCenter,
              end: Alignment.topCenter,
              colors: [
                const Color(0xFFFF6A3D).withAlpha(200),
                const Color(0xFFFF6A3D).withAlpha(0),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _completionReveal(QuestThemeData theme) {
    return IgnorePointer(
      child: AnimatedOpacity(
        opacity: _revealed ? 1.0 : 0.0,
        duration: const Duration(milliseconds: 700),
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color.lerp(theme.skyTop.first, Colors.white, 0.3)!,
                Color.lerp(theme.skyBottom.last, Colors.white, 0.1)!,
              ],
            ),
          ),
          alignment: Alignment.center,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Text(
              theme.completionMessage,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.w600,
                shadows: [Shadow(blurRadius: 10, color: Colors.black45)],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
