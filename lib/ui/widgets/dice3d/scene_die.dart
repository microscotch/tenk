import 'dart:math' as math;

import 'package:flutter/widgets.dart' hide Matrix4;
import 'package:flutter_scene/scene.dart';
import 'package:vector_math/vector_math.dart' show Matrix4, Vector3, Vector4;

import '../die_widget.dart' show DieBounce, DieRollMotion, DieVisualState, DieWidget, dieFaceValues;
import 'dice_face_texture.dart';


/// Placement (rotation seule, sans translation) de chaque face d'un cube
/// construit à partir de [PlaneGeometry] : face par défaut orientée +Y, image
/// de gauche à droite sur +X et de haut en bas sur +Z.
///
/// La caméra de flutter_scene est à gauche (droite = haut × avant) : elle est
/// en (0,0,-3.2) et regarde +Z, l'écran a donc +X à droite et +Y en haut, et
/// la face "avant" a besoin d'une normale -Z. Une rotation ne peut pas, avec
/// cette géométrie, à la fois mettre l'image « de haut en bas » sur le bas de
/// la face et « de gauche à droite » sur sa droite : elle tourne toujours le
/// plan en image miroir. On choisit donc, pour chaque face, la rotation qui
/// pose le bas de l'image vers le bas de la face, et les textures sont
/// dessinées en miroir horizontal (voir `DiceFaceTextures`) pour que la
/// double inversion les remette à l'endroit. Sans quoi, selon la face,
/// un 2 ou un 3 se retrouvait en miroir, un 6 couché sur le flanc, ou la
/// face à l'envers — le motif d'un même dé n'avait aucune orientation fixe.
///
/// [topQuarterTurns] fait en plus tourner la texture du dessus (voir
/// [DieRollMotion.topQuarterTurns]).
Matrix4 dieFacePlacement(String face, {int topQuarterTurns = 0}) {
  final (normal, down) = switch (face) {
    'top' => (Vector3(0, 1, 0), Vector3(0, 0, -1)),
    'bottom' => (Vector3(0, -1, 0), Vector3(0, 0, 1)),
    'front' => (Vector3(0, 0, -1), Vector3(0, -1, 0)),
    'back' => (Vector3(0, 0, 1), Vector3(0, -1, 0)),
    'right' => (Vector3(1, 0, 0), Vector3(0, -1, 0)),
    'left' => (Vector3(-1, 0, 0), Vector3(0, -1, 0)),
    _ => throw ArgumentError('face inconnue : $face'),
  };
  final across = normal.cross(down);
  final basis = Matrix4.columns(
    Vector4(across.x, across.y, across.z, 0),
    Vector4(normal.x, normal.y, normal.z, 0),
    Vector4(down.x, down.y, down.z, 0),
    Vector4(0, 0, 0, 1),
  );
  if (face == 'top' && topQuarterTurns != 0) basis.rotateY(-topQuarterTurns * math.pi / 2);
  return basis;
}

/// Un dé rendu comme un vrai cube 3D via flutter_scene (Impeller/Flutter
/// GPU), avec une texture par face (fond + pips) générée à la volée et mise
/// en cache par (valeur, état visuel). Utilisé uniquement quand [isSupported]
/// est vrai ; sinon [DieWidget] retombe sur un rendu Matrix4/Transform.
///
/// La scène n'est redessinée à chaque image que pendant un lancer : au repos,
/// son ticker est coupé (`autoTick`) et elle ne se redessine que quand le dé
/// change (valeur, état, couleur). Un ticker permanent par dé gardait l'écran
/// à 60-90 images/s même immobile — une dizaine de rendus 3D par image, qui
/// vidaient la batterie des téléphones modestes.
class Scene3DDie extends StatefulWidget {
  final int value;
  final DieVisualState state;
  final VoidCallback? onTap;
  final Object? rollToken;

  /// Appelé quand le lancer déclenché par [rollToken] se termine : le dé est immobile.
  final VoidCallback? onRollEnd;
  final Color? bodyColor;
  final double size;
  final int? restSeed;

  const Scene3DDie({
    super.key,
    required this.value,
    required this.state,
    this.onTap,
    this.rollToken,
    this.onRollEnd,
    this.bodyColor,
    required this.size,
    this.restSeed,
  });

  /// Vrai si Flutter GPU/Impeller est disponible sur ce moteur, calculé une
  /// seule fois par processus (les tests widgets tournent sans backend GPU,
  /// où construire une [Scene] lève systématiquement une exception).
  static bool get isSupported {
    if (_isSupported != null) return _isSupported!;
    try {
      Scene();
      _isSupported = true;
    } catch (_) {
      _isSupported = false;
    }
    return _isSupported!;
  }

  static bool? _isSupported;

  @override
  State<Scene3DDie> createState() => _Scene3DDieState();
}

class _Scene3DDieState extends State<Scene3DDie> with SingleTickerProviderStateMixin {
  double get _size => widget.size;
  static const _half = 0.5;
  static const _cameraDistance = 3.2;

  final _random = math.Random();
  final Scene _scene = Scene();
  final Node _dieNode = Node();

  Object? _lastRollToken;
  late DieRollMotion _motion = DieRollMotion.resting(_random, restSeed: widget.restSeed);

  /// Progression du lancer (0 → 1), qui pilote la rotation (lue à chaque tick
  /// de la scène) et le rebond (qui redessine le widget).
  late final AnimationController _controller = AnimationController(vsync: this, value: 1);
  bool _facesReady = false;
  int _loadGeneration = 0;

  @override
  void initState() {
    super.initState();
    _scene.add(_dieNode);
    _controller.addStatusListener(_reportRollEnd);
    if (widget.rollToken != null) _startRoll();
    // Un dé neuf dont les textures sont déjà en cache (c'est le cas d'un dé qui
    // passe de la piste à la main courante) se construit tout de suite : sinon
    // il restait invisible le temps d'un tour de boucle, d'où un « flick » à
    // chaque lancer sur les dés déjà gardés.
    if (!_buildFacesNow()) _buildFaces();
  }

  @override
  void didUpdateWidget(covariant Scene3DDie oldWidget) {
    super.didUpdateWidget(oldWidget);
    final newRoll = widget.rollToken != null && widget.rollToken != _lastRollToken;
    if (newRoll) _startRoll();
    // Un nouveau lancer peut changer l'orientation d'arrêt (quarterTurns),
    // donc la répartition des faces latérales, même à valeur égale.
    if (newRoll ||
        widget.value != oldWidget.value ||
        widget.state != oldWidget.state ||
        widget.bodyColor != oldWidget.bodyColor) {
      _buildFaces();
    }
  }

  /// Tire le mouvement du lancer (les faces en dépendent) et le lance.
  void _startRoll() {
    _lastRollToken = widget.rollToken;
    _motion = DieRollMotion.random(_random, restSeed: widget.restSeed);
    _rolling = true;
    _controller
      ..duration = _motion.duration
      ..forward(from: 0);
  }

  bool _rolling = false;

  void _reportRollEnd(AnimationStatus status) {
    if (status != AnimationStatus.completed || !_rolling) return;
    // Pose finale avant de couper le ticker de la scène : le dernier tick a pu
    // passer avant que la progression n'atteigne 1.
    _onTick(Duration.zero, 0);
    setState(() => _rolling = false);
    widget.onRollEnd?.call();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// Construit le dé sans attendre, si les six textures sont déjà prêtes.
  bool _buildFacesNow() {
    // Sans ticker au repos, une scène dessinée avant que le moteur soit prêt
    // resterait vide jusqu'au prochain changement : on passe alors par
    // [_buildFaces], qui l'attend.
    if (!Scene.isReadyToRender) return false;
    final values = dieFaceValues(widget.value, quarterTurns: _motion.quarterTurns);
    final textures = <MapEntry<String, Texture2D>>[];
    for (final e in values.entries) {
      final texture = DiceFaceTextures.peek(e.value, widget.state, widget.bodyColor);
      if (texture == null) return false;
      textures.add(MapEntry(e.key, texture));
    }
    _loadGeneration++;
    _applyFaces(textures);
    _facesReady = true;
    return true;
  }

  Future<void> _buildFaces() async {
    final generation = ++_loadGeneration;
    final values = dieFaceValues(widget.value, quarterTurns: _motion.quarterTurns);
    final textures = await Future.wait(
      values.entries
          .map((e) async => MapEntry(e.key, await DiceFaceTextures.get(e.value, widget.state, widget.bodyColor))),
    );
    await Scene.initializeStaticResources();
    if (!mounted || generation != _loadGeneration) return;
    _applyFaces(textures);
    setState(() => _facesReady = true);
  }

  void _applyFaces(List<MapEntry<String, Texture2D>> textures) {
    _dieNode.removeAll();
    // Orientation déjà posée avant le premier tick de la scène : sans elle, le
    // dé apparaîtrait un instant droit, avant de prendre son orientation.
    _onTick(Duration.zero, 0);
    for (final entry in textures) {
      final placement = dieFacePlacement(entry.key, topQuarterTurns: _motion.topQuarterTurns);
      // Fini plastique mat (dé physique) plutôt que le défaut métallique
      // brillant de PhysicallyBasedMaterial, qui donnait un aspect artificiel.
      final material = PhysicallyBasedMaterial(baseColorTexture: entry.value)
        ..metallicFactor = 0.0
        ..roughnessFactor = 0.45;
      _dieNode.add(Node(
        localTransform: Matrix4.copy(placement)..translateByDouble(0.0, _half, 0.0, 1.0),
        mesh: Mesh(PlaneGeometry(), material),
      ));
    }
  }

  void _onTick(Duration elapsed, double deltaSeconds) {
    final angles = _motion.anglesAt(_controller.value);
    _dieNode.localTransform = Matrix4.identity()
      ..rotateX(angles.x)
      ..rotateY(angles.y)
      ..rotateZ(angles.z);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      child: Container(
        // Doit rester identique à la marge du rendu de repli
        // ([DieWidget.margin]) : la rangée de 5 dés est dimensionnée sur cette
        // valeur, et les deux rendus sont interchangeables à l'exécution.
        margin: const EdgeInsets.all(DieWidget.margin),
        width: _size,
        height: _size,
        child: _facesReady
            ? AnimatedBuilder(
                animation: _controller,
                builder: (context, child) => DieBounce(hop: _motion.hopAt(_controller.value), size: _size, child: child!),
                // Silhouette arrondie comme celle des dés du menu : le contour du
                // cube tel que la caméra le voit, dont chaque coin est adouci.
                // Isolé : un redessin voisin (fondu, défilement, anneau du
                // popup de craque) ne refait pas le rendu 3D du dé.
                child: RepaintBoundary(
                  child: ClipPath(
                    clipper: _DieSilhouetteClipper(_motion, _controller, _size),
                    child: SceneView(
                      _scene,
                      camera: PerspectiveCamera(position: Vector3(0, 0, -_cameraDistance)),
                      onTick: _onTick,
                      // Redessin à chaque image pendant le lancer seulement.
                      autoTick: _rolling,
                    ),
                  ),
                ),
              )
            : const SizedBox.shrink(),
      ),
    );
  }
}

/// Le contour du dé à l'écran : l'enveloppe convexe de ses huit sommets, vus
/// par la caméra de [Scene3DDie] (perspective de 45° à 3,2 de l'origine), dont
/// chaque coin est arrondi. Se recalcule à chaque pas de [motion], donc de la
/// rotation du dé. [side] : le côté de la vue, en pixels.
class _DieSilhouetteClipper extends CustomClipper<Path> {
  final DieRollMotion motion;
  final AnimationController progress;
  final double side;

  _DieSilhouetteClipper(this.motion, this.progress, this.side) : super(reclip: progress);

  @override
  Path getClip(Size size) {
    final angles = motion.anglesAt(progress.value);
    final spin = Matrix4.identity()
      ..rotateX(angles.x)
      ..rotateY(angles.y)
      ..rotateZ(angles.z);
    final focal = 1 / math.tan(45 * math.pi / 180 / 2);
    final points = <Offset>[];
    for (final x in const [-0.5, 0.5]) {
      for (final y in const [-0.5, 0.5]) {
        for (final z in const [-0.5, 0.5]) {
          final v = spin.transformed3(Vector3(x, y, z));
          final depth = _Scene3DDieState._cameraDistance + v.z;
          points.add(Offset(
            size.width / 2 + v.x * focal / depth * size.width / 2,
            size.height / 2 - v.y * focal / depth * size.height / 2,
          ));
        }
      }
    }
    return _roundedPolygon(_convexHull(points), side * 0.07);
  }

  @override
  bool shouldReclip(_DieSilhouetteClipper old) => old.motion != motion || old.side != side;

  static List<Offset> _convexHull(List<Offset> points) {
    final sorted = [...points]..sort((a, b) => a.dx != b.dx ? a.dx.compareTo(b.dx) : a.dy.compareTo(b.dy));
    double cross(Offset o, Offset a, Offset b) => (a.dx - o.dx) * (b.dy - o.dy) - (a.dy - o.dy) * (b.dx - o.dx);
    final lower = <Offset>[];
    for (final p in sorted) {
      while (lower.length >= 2 && cross(lower[lower.length - 2], lower.last, p) <= 1e-6) {
        lower.removeLast();
      }
      lower.add(p);
    }
    final upper = <Offset>[];
    for (final p in sorted.reversed) {
      while (upper.length >= 2 && cross(upper[upper.length - 2], upper.last, p) <= 1e-6) {
        upper.removeLast();
      }
      upper.add(p);
    }
    return [...lower..removeLast(), ...upper..removeLast()];
  }

  /// Le polygone [points] dont chaque coin est arrondi sur [radius] de chaque côté.
  static Path _roundedPolygon(List<Offset> points, double radius) {
    final path = Path();
    final n = points.length;
    for (var i = 0; i < n; i++) {
      final prev = points[(i + n - 1) % n];
      final p = points[i];
      final next = points[(i + 1) % n];
      final enter = p + (prev - p) / (prev - p).distance * radius;
      final leave = p + (next - p) / (next - p).distance * radius;
      if (i == 0) {
        path.moveTo(enter.dx, enter.dy);
      } else {
        path.lineTo(enter.dx, enter.dy);
      }
      path.quadraticBezierTo(p.dx, p.dy, leave.dx, leave.dy);
    }
    return path..close();
  }
}
