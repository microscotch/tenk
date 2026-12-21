import 'package:flutter/material.dart';
import '../theme.dart';

import '../../game/avatar_catalog.dart';
import '../../game/player.dart';
import '../../game/score_radar.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../state/player_providers.dart';
import 'emotes.dart';
import 'player_avatar.dart';

class ScoreSheet extends StatelessWidget {
  final List<Player> players;
  final int currentPlayerIndex;

  /// Le joueur depuis lequel le radar se lit : sa ligne montre son total
  /// potentiel, celles des autres leur écart avec lui. En partie locale c'est le
  /// joueur courant (le téléphone passe de main en main) ; en ligne c'est moi,
  /// qui reste devant mon téléphone quel que soit celui dont c'est le tour. Nul :
  /// le joueur courant.
  final int? referenceIndex;

  /// Appelé avec le joueur concerné quand on clique sur sa ligne (ouvre sa
  /// grille de score complète). Aucune ligne n'est cliquable si null.
  final ValueChanged<Player>? onTapPlayer;

  /// Noms à afficher, par nom en jeu (voir `displayNamesProvider`). Un joueur
  /// absent de la table garde son nom. La lettre de la pastille vient de ce nom
  /// affiché (voir [looks]).
  final Map<String, String> displayNames;

  /// Les bulles à montrer, par index de joueur : ce qu'il vient d'exprimer en
  /// ligne (voir `EmoteBar`). Une bulle part de la pastille du joueur et s'étend à
  /// sa droite, sur plusieurs lignes s'il le faut (voir [AvatarWithBubble]).
  final Map<int, String> bubbles;

  /// Le total qu'aurait le joueur de référence s'il s'arrêtait maintenant (son
  /// score + sa main courante si c'est son tour, sélection de 5 comprise) : c'est depuis lui que se lit
  /// l'écart affiché sur les lignes des autres joueurs (voir
  /// [radarDifference]). Nul : son score seul.
  final int? potentialTotal;

  /// Quand le joueur dont c'est le tour n'est pas le joueur de référence (en
  /// ligne, c'est un autre qui joue) : le total qu'il aurait en s'arrêtant, que
  /// sa ligne montre en direct à chaque lancer et chaque sélection, sur tous les
  /// écrans. Nul : sa ligne reste celle d'un adversaire (score et écart).
  final int? currentPotentialTotal;

  /// Vrai quand les dés de la main courante sont montrés : alors seulement le
  /// score d'un adversaire que le joueur courant barrerait en s'arrêtant passe
  /// en rouge (sinon la couleur trahirait le lancer avant qu'on l'ait vu).
  final bool handRevealed;

  /// Vrai quand le joueur de référence peut s'arrêter sur [potentialTotal] (sa main
  /// peut être encaissée telle quelle, ou ce n'est pas son tour) : faux, il devra
  /// relancer, et une ligne d'adversaire égale à ce total n'est pas atteignable —
  /// ni rouge, ni visée par l'écart (voir [radarDifference]).
  final bool canStop;

  /// Les joueurs (index) d'une partie en ligne partis en cours de partie, dont
  /// un bot du serveur a repris le siège : leur ligne porte une icône de robot.
  final Set<int> botIndices;

  /// Apparence des pastilles, par nom en jeu (voir `avatarLooksProvider`).
  final Map<String, AvatarLook> looks;

  /// Des clés à poser sur certaines lignes (par index de joueur) : là où une
  /// bulle du tutoriel peut pointer.
  final Map<int, Key> rowKeys;

  const ScoreSheet({
    super.key,
    required this.players,
    required this.currentPlayerIndex,
    this.referenceIndex,
    this.onTapPlayer,
    this.displayNames = const {},
    this.looks = const {},
    this.bubbles = const {},
    this.potentialTotal,
    this.currentPotentialTotal,
    this.handRevealed = true,
    this.canStop = true,
    this.botIndices = const {},
    this.rowKeys = const {},
  });

  @override
  Widget build(BuildContext context) {
    final avatars = AvatarSet.resolve(players.map((p) => p.name), looks);
    final ranks = podiumRanks(players);
    final reference = referenceIndex ?? currentPlayerIndex;
    final potential = potentialTotal ?? players[reference].totalScore;
    // Les écarts de 200 se lisent sur ce que chacun vaut maintenant : le total
    // potentiel (score + main en cours) pour moi et pour celui qui joue, le score
    // pour les autres.
    final effectiveScores = [
      for (var i = 0; i < players.length; i++)
        i == reference
            ? potential
            : (i == currentPlayerIndex ? (currentPotentialTotal ?? players[i].totalScore) : players[i].totalScore),
    ];
    // La liste est statique : les joueurs restent à leur place, dans l'ordre de
    // la partie. Chaque ligne est clée par son joueur, pour que son état (la
    // bulle d'émotion en cours) lui reste attaché.
    return Column(
      children: [
        for (var i = 0; i < players.length; i++)
          KeyedSubtree(
            key: rowKeys[i] ?? ValueKey('row-${players[i].name}'),
            child: _PlayerRow(
              key: ValueKey(players[i].name),
              displayName: displayNameOf(displayNames, players[i].name),
              player: players[i],
              isCurrent: i == currentPlayerIndex,
              isReference: i == reference,
              gaps: _scoreGaps(effectiveScores, i),
              potentialTotal: potential,
              ownPotentialTotal: i == reference
                  ? potential
                  : (i == currentPlayerIndex ? currentPotentialTotal : null),
              handRevealed: handRevealed,
              canStop: canStop,
              onTap: onTapPlayer == null ? null : () => onTapPlayer!(players[i]),
              avatar: avatars.of(players[i].name, size: 32),
              podiumRank: ranks[i],
              bubble: bubbles[i],
              isBot: botIndices.contains(i),
            ),
          ),
      ],
    );
  }
}

/// Teintes des trois médailles, assez saturées pour rester lisibles sur le
/// fond sombre des lignes de joueur.
Color _medalColor(int podiumRank) => switch (podiumRank) {
  // Or volontairement clair : la ligne du joueur courant a un fond ambré,
  // sur lequel un or plus sombre passait à ~2,9:1 de contraste. Cette
  // teinte tient au-dessus de 5:1 sur les deux fonds de ligne.
  1 => const Color(0xFFF2C94C), // or
  2 => const Color(0xFFC0C0C0), // argent
  _ => const Color(0xFFCD7F32), // bronze
};

/// Rang sur le podium (1 = or, 2 = argent, 3 = bronze, null = pas de
/// médaille) de chaque joueur, dans l'ordre de [players].
///
/// Deux règles volontaires :
/// - un score de 0 ne vaut jamais de médaille, sinon toute la table en
///   arborerait une au premier tour, avant que quiconque ait marqué ;
/// - à égalité, les joueurs concernés partagent la même médaille sans
///   consommer le rang suivant (deux premiers ex æquo, puis un argent). La
///   règle de collision de score empêche de toute façon deux joueurs de
///   partager durablement un total non nul.
List<int?> podiumRanks(List<Player> players) {
  final scoresDescending = players.map((p) => p.totalScore).where((s) => s > 0).toSet().toList()
    ..sort((a, b) => b.compareTo(a));
  return [for (final player in players) _podiumRankOf(player.totalScore, scoresDescending)];
}

int? _podiumRankOf(int score, List<int> scoresDescending) {
  if (score <= 0) return null;
  final index = scoresDescending.indexOf(score);
  return index >= 0 && index < 3 ? index + 1 : null;
}

/// Écart entre le score d'un joueur et ceux de ses adversaires les plus
/// proches, un cran en dessous et un cran au-dessus (null si personne n'est
/// de ce côté-là).
class _ScoreGaps {
  final int? below;
  final int? above;
  const _ScoreGaps({this.below, this.above});
}

_ScoreGaps _scoreGaps(List<int> scores, int index) {
  final score = scores[index];
  int? nearestBelow;
  int? nearestAbove;
  for (var i = 0; i < scores.length; i++) {
    if (i == index) continue;
    final other = scores[i];
    if (other < score && (nearestBelow == null || other > nearestBelow)) nearestBelow = other;
    if (other > score && (nearestAbove == null || other < nearestAbove)) nearestAbove = other;
  }
  return _ScoreGaps(
    below: nearestBelow != null ? score - nearestBelow : null,
    above: nearestAbove != null ? nearestAbove - score : null,
  );
}

/// Les chiffres d'une ligne : le score (première ligne), la valeur du radar
/// dessous, et le tiret qui qualifie cette valeur.
class _RowParts {
  final Widget score;
  final Widget? second;
  final Widget? tiret;
  const _RowParts({required this.score, this.second, this.tiret});
}

class _PlayerRow extends StatelessWidget {
  final Player player;
  final bool isCurrent;

  /// Voir [ScoreSheet.referenceIndex] : la ligne qui montre le total potentiel
  /// plutôt qu'un écart.
  final bool isReference;
  final _ScoreGaps gaps;
  final VoidCallback? onTap;
  final Widget avatar;

  /// 1/2/3 pour or/argent/bronze, null si le joueur n'est pas sur le podium
  /// (voir [podiumRanks]).
  final int? podiumRank;

  /// Nom déjà résolu par [ScoreSheet] : la ligne n'a pas à connaître la table
  /// de correspondance, juste ce qu'elle doit écrire.
  final String displayName;
  final String? bubble;

  /// Voir [ScoreSheet.potentialTotal] : sert au radar des lignes qui ne sont
  /// pas celle du joueur courant.
  final int potentialTotal;

  /// Le total potentiel que cette ligne montre elle-même, à la place d'un score
  /// et d'un écart : celui du joueur de référence, ou, en ligne, celui du joueur
  /// dont c'est le tour (voir [ScoreSheet.currentPotentialTotal]). Nul pour une
  /// ligne d'adversaire ordinaire.
  final int? ownPotentialTotal;

  /// Voir [ScoreSheet.handRevealed].
  final bool handRevealed;

  /// Voir [ScoreSheet.canStop].
  final bool canStop;

  /// Voir [ScoreSheet.botIndices].
  final bool isBot;

  const _PlayerRow({
    this.isBot = false,
    super.key,
    required this.player,
    required this.potentialTotal,
    this.ownPotentialTotal,
    required this.handRevealed,
    required this.canStop,
    required this.displayName,
    this.bubble,
    required this.isCurrent,
    required this.isReference,
    required this.gaps,
    required this.onTap,
    required this.avatar,
    required this.podiumRank,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final previousEntry = ownPotentialTotal == null ? null : firstEntryBelow(player, ownPotentialTotal!);
    final parts = isReference ? _currentParts(context, l10n, previousEntry) : _radarParts(context);

    final row = Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: isCurrent ? theme.colorScheme.primaryContainer : theme.colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(10),
            ),
            // La hauteur de la ligne est celle d'avant les deux lignes de texte : un
            // texte invisible (de la hauteur de l'ancien blason de 24, ou un score) la donne, et la pastille avec
            // ses deux lignes, centrés dessus, débordent dans la marge de 10.
            child: SizedBox(
              width: double.infinity,
              child: Stack(
                children: [
                  ExcludeSemantics(
                    child: Opacity(
                      opacity: 0,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        // 24 × 1,15 : la hauteur du blason de 24 de l'ancienne ligne.
                        children: [const SizedBox(height: 24 * 1.15), Text(' ', style: _scoreStyle)],
                      ),
                    ),
                  ),
                  Positioned.fill(
                    child: OverflowBox(
                      minHeight: 0,
                      maxHeight: double.infinity,
                      child: Row(
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(right: 10),
                            child: AvatarWithBubble(
                              bubble: bubble,
                              child: avatar,
                            ),
                          ),
                          // Deux lignes : le nom, la médaille et le robot, avec le score
                          // en face ; dessous, la valeur du radar.
                          Expanded(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                _nameLine(context, l10n, parts),
                                _radarLine(context, l10n, parts),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    return row;
  }

  static const _digits = [FontFeature.tabularFigures()];
  static const _scoreStyle = TextStyle(fontSize: 18, fontWeight: FontWeight.bold, fontFeatures: _digits);

  /// La première ligne : à gauche le nom (qui cède la place, points de
  /// suspension, au score, qui ne doit jamais être rogné) ; en face, les icônes
  /// d'alerte (écart de 200, tiret) puis le score. Les icônes
  /// viennent à gauche du chiffre : leur nombre change d'un tour à l'autre, mais
  /// elles ne décalent que le nom, jamais le score.
  Widget _nameLine(BuildContext context, AppLocalizations l10n, _RowParts parts) {
    final dangerBelow = gaps.below == 200;
    final opportunityAbove = gaps.above == 200;
    final scoreWidth = _textWidth(context, '10000', _scoreStyle);
    return Row(
      children: [
        Expanded(
          child: Text(
            displayName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontWeight: isCurrent ? FontWeight.bold : FontWeight.normal),
          ),
        ),
        const SizedBox(width: 8),
        if (isReference) ...[
          if (opportunityAbove)
            Padding(
              padding: const EdgeInsets.only(right: 6),
              child: Tooltip(
                message: l10n.opportunityTooltip,
                child: Icon(Icons.gps_fixed, size: 18, color: TableColors.of(context).positive),
              ),
            ),
          if (dangerBelow)
            Padding(
              padding: const EdgeInsets.only(right: 6),
              child: Tooltip(
                message: l10n.dangerTooltip,
                child: Icon(Icons.warning_amber_rounded, size: 18, color: TableColors.of(context).negative),
              ),
            ),
        ],
        if (player.hasTiret)
          Padding(
            padding: const EdgeInsets.only(right: 6),
            child: Tooltip(
              message: l10n.tiretTooltip,
              child: Icon(Icons.priority_high, size: 18, color: TableColors.of(context).warning),
            ),
          ),
        // Le score garde sa largeur, alignée à droite : même bord droit d'une ligne
        // à l'autre. Un contenu trop large (grande police système) est réduit.
        SizedBox(
          width: scoreWidth,
          child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerRight, child: parts.score),
        ),
        const SizedBox(width: _tiretSlot),
      ],
    );
  }

  /// La seconde ligne : la valeur du radar (l'écart d'un adversaire, ou le score
  /// précédent du joueur courant), alignée à droite sous le score ; à gauche, le
  /// robot, la médaille et la mention « pas encore entré » quand elles s'appliquent. Une valeur absente garde
  /// la hauteur de la ligne, et la case du tiret du score précédent (vide chez
  /// les adversaires) garde le bord droit des deux lignes aligné.
  Widget _radarLine(BuildContext context, AppLocalizations l10n, _RowParts parts) {
    final muted = _mutedStyle(context);
    return LayoutBuilder(
      builder: (context, constraints) => Row(
        children: [
          // À gauche : le robot (un bot a repris le siège), la médaille du podium, puis
          // « pas encore entré » ; le nom, au-dessus, garde toute sa place. Réduit si la
          // valeur du radar, à droite, ne laisse pas la place.
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (isBot)
                    Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: Tooltip(
                        message: l10n.botSeatTooltip,
                        child: Icon(Icons.smart_toy_outlined, size: 16, color: TableColors.of(context).muted),
                      ),
                    ),
                  if (podiumRank != null)
                    Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: Tooltip(
                        message: switch (podiumRank!) {
                          1 => l10n.rankFirstTooltip,
                          2 => l10n.rankSecondTooltip,
                          _ => l10n.rankThirdTooltip,
                        },
                        child: Icon(Icons.military_tech, size: 16, color: _medalColor(podiumRank!)),
                      ),
                    ),
                  if (!player.hasEntered)
                    Text(l10n.notEnteredLabel, style: TextStyle(fontSize: 11, color: TableColors.of(context).muted)),
                ],
              ),
            ),
          ),
          // La valeur du radar garde sa largeur, réduite seulement si elle dépasse la
          // ligne (grande police système).
          ConstrainedBox(
            constraints: BoxConstraints(maxWidth: (constraints.maxWidth - _tiretSlot).clamp(0.0, double.infinity)),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerRight,
              child: parts.second ?? Text(' ', style: muted),
            ),
          ),
          SizedBox(width: _tiretSlot, child: parts.tiret),
        ],
      ),
    );
  }

  /// Ce qu'une ligne d'adversaire montre : son score — en rouge et en gras quand
  /// s'arrêter sur le total potentiel du joueur courant le barrerait, une fois la
  /// main visible — et l'écart, écrit comme dans la grille de scores, précédé de
  /// celui de la ligne voisine quand sa grille en a une : « N+1, N devant » /
  /// « N, N-1 derrière » (voir [radarDifference]).
  _RowParts _radarParts(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    // Celui qui joue, vu depuis un autre siège : son total potentiel en direct à
    // la place de son score, et son écart avec moi.
    final shownScore = ownPotentialTotal ?? player.totalScore;
    final gap = radarDifference(player, potentialTotal, score: ownPotentialTotal, canStop: canStop);
    final barred = handRevealed && canStop && potentialTotal > 0 && potentialTotal == player.totalScore;
    final muted = _mutedStyle(context);
    return _RowParts(
      score: Text(
        '$shownScore',
        style: _scoreStyle.copyWith(
          fontWeight: barred ? FontWeight.bold : FontWeight.w600,
          color: barred ? TableColors.of(context).negative : null,
        ),
      ),
      second: gap == null
          ? null
          : Tooltip(
              message: l10n.radarGapTooltip,
              child: gap.near == 0 && ownPotentialTotal == null
                  // Écart nul : à la place, le score barrable lui-même, en rouge.
                  ? Text(
                      '${nextBarrableScore(player, potentialTotal)}',
                      style: muted.copyWith(color: TableColors.of(context).negative),
                    )
                  : Text(_gapText(l10n, gap), style: muted),
            ),
    );
  }

  /// « N+1, N devant » / « N, N-1 derrière » : le plus loin d'abord devant, le
  /// plus proche d'abord derrière ; un seul écart quand il n'y a pas de voisine.
  static String _gapText(AppLocalizations l10n, RadarGap gap) {
    final near = gap.near;
    final far = gap.far;
    if (near == 0) return '0';
    if (near > 0) return far == null ? l10n.gridGapAhead(near) : '$far, ${l10n.gridGapAhead(near)}';
    return far == null ? l10n.gridGapBehind(-near) : '${-near}, ${l10n.gridGapBehind(-far)}';
  }

  /// Ce que montre la ligne du joueur courant : le total potentiel, puis le
  /// dernier score non barré en dessous ([firstEntryBelow]).
  _RowParts _currentParts(BuildContext context, AppLocalizations l10n, ScoreEntry? previousEntry) {
    return _RowParts(
      score: Text('${ownPotentialTotal ?? potentialTotal}', style: _scoreStyle),
      second: Text('${previousEntry?.value ?? 0}', style: _mutedStyle(context)),
      // Le tiret est à droite de ce score précédent : il le qualifie lui, pas le
      // total potentiel qui le précède.
      tiret: (previousEntry?.hasTiret ?? false)
          ? Tooltip(
              message: l10n.previousScoreHadTiretTooltip,
              child: Icon(Icons.remove, size: 12, color: TableColors.of(context).warning),
            )
          : null,
    );
  }

  TextStyle _mutedStyle(BuildContext context) =>
      TextStyle(fontSize: 12, color: TableColors.of(context).muted, fontFeatures: _digits);

  static const _tiretSlot = 16.0;
  static double _textWidth(BuildContext context, String text, TextStyle style) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: TextDirection.ltr,
      textScaler: MediaQuery.textScalerOf(context),
    )..layout();
    return painter.width;
  }
}

/// La pastille d'un joueur, et la bulle de ce qu'il vient d'exprimer, quand il y
/// en a une : pointe sur le bord droit de la pastille, centrée sur lui.
///
/// La bulle est dessinée dans l'overlay de la page, accrochée à la pastille (un
/// [CompositedTransformFollower] suit son [CompositedTransformTarget]) : elle
/// peut ainsi dépasser la hauteur de la ligne, sans être rognée par la zone qui
/// défile, tout en suivant la ligne quand elle défile.
class AvatarWithBubble extends StatefulWidget {
  final String? bubble;
  final Widget child;

  const AvatarWithBubble({super.key, required this.bubble, required this.child});

  @override
  State<AvatarWithBubble> createState() => AvatarWithBubbleState();
}

class AvatarWithBubbleState extends State<AvatarWithBubble> {
  final _link = LayerLink();
  final _portal = OverlayPortalController();

  /// La dernière bulle montrée, gardée le temps qu'elle s'efface.
  String? _shown;

  @override
  void initState() {
    super.initState();
    _sync();
  }

  @override
  void didUpdateWidget(AvatarWithBubble oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sync();
  }

  void _sync() {
    if (widget.bubble == null) return;
    _shown = widget.bubble;
    if (_portal.isShowing) return;
    // Pas pendant la construction de l'arbre, que `show` refuse : juste après.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && widget.bubble != null && !_portal.isShowing) _portal.show();
    });
  }

  @override
  Widget build(BuildContext context) {
    final visible = widget.bubble != null;
    return CompositedTransformTarget(
      link: _link,
      child: OverlayPortal(
        controller: _portal,
        // Un `Positioned` sans taille : le suiveur prend celle de la bulle, que
        // `followerAnchor` peut alors centrer sur la pastille (sans lui, il
        // prendrait tout l'overlay).
        overlayChildBuilder: (_) => Positioned(
          left: 0,
          top: 0,
          child: CompositedTransformFollower(
            link: _link,
            targetAnchor: Alignment.centerRight,
            followerAnchor: Alignment.centerLeft,
            offset: const Offset(2, 0),
            child: IgnorePointer(
              child: AnimatedScale(
                scale: visible ? 1 : 0.6,
                alignment: Alignment.centerLeft,
                duration: const Duration(milliseconds: 180),
                curve: Curves.easeOutBack,
                child: AnimatedOpacity(
                  opacity: visible ? 1 : 0,
                  duration: const Duration(milliseconds: 180),
                  onEnd: () {
                    if (!visible && mounted) _portal.hide();
                  },
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 240),
                    child: SpeechBubble(text: _shown ?? ''),
                  ),
                ),
              ),
            ),
          ),
        ),
        child: widget.child,
      ),
    );
  }
}
