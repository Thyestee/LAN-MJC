# LAN MJC : quêtes secrètes pour vos soirées en LAN

Petit logiciel de LAN qui distribue automatiquement des **missions secrètes** aux joueurs, en plus du jeu auquel ils jouent. On s'allie, on se trahit, on manigance… et à la fin, le Jugement révèle qui avait quelle quête.

| Jeu | Quêtes | Joueurs dans le salon |
|---|---|---|
| Warcraft III (alliance libre) | 93 | 2 à 24 |
| Rocket League | 46 | 2 à 16 |
| SpeedRunners | 54 | 2 à 16 |
| Strikers Club | 45 | 2 à 16 |
| BAPBAP | 44 | 2 à 16 |
| Meccha Chameleon | 45 | 2 à 16 |

Si le jeu accueille moins de monde que le salon, on tourne à chaque match ou à chaque manche.

- **Un menu pour choisir le jeu**, avec un habillage propre à chacun. L'hôte peut en changer depuis le salon : tous les écrans suivent.
- **Un niveau par joueur** (Débutant, Confirmé, Expert), retenu pour chaque jeu : les objectifs s'adaptent, les points restent les mêmes.
- **Application Windows** avec un **lanceur** qui installe le jeu et le tient à jour tout seul.
- **Réseau local** : chaque joueur lance LAN MJC sur son PC. L'un héberge, les autres rejoignent.
- **Secret garanti** : chacun ne voit que ses propres quêtes, **l'organisateur compris**. Personne ne sait qui a quoi avant le Jugement.
- **Des quêtes** simples et drôles : trahisons, alliances, chasses, manigances, pactes secrets à deux et défis amusants. Beaucoup demandent une **annonce publique** (un serment, une prime, une fausse quête, une chanson…). Chaque cible est désignée par sa couleur.
- **Coups du destin** pendant la partie, affichés en grand sur tous les écrans avec une **notification sonore** (volume réglable avec le bouton *Son*) : alliances forcées, primes, ordres secrets…
- **Jugement** à la fin : les quêtes sont révélées une par une, tout le monde vote, puis le Poignard d'or récompense la plus belle trahison. Les points s'accumulent dans le **Panthéon de la LAN**.
- **Suivi automatique sur SpeedRunners** : un overlay montre l'avancement de tes quêtes pendant la course, et celles qui se jouent entièrement en jeu sont vérifiées sans vote.
- **Mode animateur** hors ligne, sur un seul PC, où l'animateur voit toutes les quêtes.
- **Mode test** pour simuler une partie seul, avec plusieurs clients sur le même PC.

## Installation

### Avec le lanceur (recommandé)

1. Ouvre la page **Releases** de ce dépôt (colonne de droite sur GitHub) et télécharge **`LAN-MJC-Launcher.exe`**.
2. Range-le où tu veux (le Bureau convient très bien) et lance-le.
3. Le lanceur télécharge la dernière version du jeu, puis clique sur **JOUER**.

À chaque démarrage, le lanceur vérifie s'il existe une nouvelle version et l'installe : quand l'organisateur publie une mise à jour, tout le monde la reçoit en relançant le lanceur. Le lanceur se met lui-même à jour si besoin. Le jeu est installé dans `%LOCALAPPDATA%\LAN-MJC`.

### Sans le lanceur

Télécharge `LAN-MJC-<version>-windows.zip`, décompresse-le et lance `LAN-MJC.exe`. Il faudra refaire cette manipulation à chaque nouvelle version.

### Avertissements de Windows

- **SmartScreen** peut afficher « Windows a protégé votre ordinateur », car les exe ne sont pas signés. Clique sur **Informations complémentaires**, puis **Exécuter quand même**.
- Au premier salon hébergé, le **pare-feu Windows** demande l'autorisation : coche **Réseaux privés** et valide. Sans cette autorisation, les autres joueurs ne pourront pas rejoindre ce PC.

## Jouer en réseau

1. **Tous les joueurs** lancent LAN MJC, sur le même réseau local (même box, même switch).
2. **Un joueur héberge** : il entre son pseudo et clique sur *Héberger un salon*. S'il veut seulement arbitrer, il décoche *Je joue aussi* et ne reçoit alors aucune quête.
3. **Les autres** entrent leur pseudo et cliquent sur *Rejoindre une partie* : le salon apparaît tout seul. Sinon, tapez l'adresse affichée en haut à gauche de l'écran de l'hôte (par exemple `192.168.1.20`). Deux joueurs ne peuvent pas avoir le même pseudo dans un salon.
4. **Chacun choisit sa couleur** (pour Warcraft III, la même que dans le jeu) **et son niveau**. Une couleur déjà prise est barrée.
5. L'hôte règle la partie (quête secondaire, pactes, nombre de changements de quête par joueur, fréquence du destin) et clique sur **Distribuer les quêtes**.
6. Chacun lit ses quêtes **sur son propre écran**, peut en changer autant de fois que l'hôte l'a réglé (de 0 à 5 changements), puis clique sur *J'ai lu*.
7. L'hôte lance la partie, puis **lance l'horloge** au moment où la partie commence dans le jeu.
8. À la fin de la partie, l'hôte ouvre **le Jugement**.

## Mode animateur (hors ligne)

Pour jouer sans que chacun ait LAN MJC, ou quand le réseau fait des siennes : un seul PC, et un animateur qui mène la partie.

1. Sur l'accueil, clique sur **Animer une partie hors ligne**.
2. Ajoute les joueurs, avec leur couleur, leur pseudo et leur niveau. La liste est gardée pour la prochaine fois.
3. Distribue les quêtes, puis fais **le tour de table** : clique sur chaque joueur pour afficher ses quêtes en grand, rien que pour lui. Il peut en changer autant de fois que la règle le permet.
4. Pendant la partie, l'animateur voit **les quêtes de tous** et les ordres secrets du destin, qu'il transmet discrètement.
5. Au Jugement, l'animateur tranche chaque quête (*Accomplie* ou *Échouée*) et décerne le Poignard d'or.

Dans ce mode, l'animateur connaît tous les secrets : choisissez quelqu'un qui ne joue pas.

## Mode test

Pour essayer LAN MJC seul : sur l'accueil, clique sur **Simuler une partie** et choisis le nombre de clients de test. Chacun s'ouvre dans sa propre fenêtre, comme le PC d'un autre joueur, et rejoint ton salon tout seul. Tu peux les jouer à tour de rôle et en ouvrir d'autres depuis le salon. Ils se ferment avec le salon. Ce mode reste sur ton PC et ne déclenche pas le pare-feu.

## Organiser une partie sur les jeux à manches

- Une partie LAN MJC est une **série** : 4 à 6 matchs de Rocket League, 3 à 6 courses de SpeedRunners, 3 à 5 matchs de Strikers Club, une bagarre complète de BAPBAP, 4 à 8 manches de Meccha Chameleon.
- **Mélangez les équipes** (ou les chasseurs) à chaque fois : certaines quêtes attendent que ta cible soit ton coéquipier, d'autres ton adversaire.
- Les détails de chaque jeu sont dans le bouton *Règles*.

## Le suivi de SpeedRunners

Quand la partie est lancée sur SpeedRunners, un petit overlay affiche tes quêtes par-dessus le jeu. Il ne prend ni le clavier ni la souris.

1. Sur l'écran de jeu de LAN MJC, chacun clique sur **sa place (1 à 4)** dans le bandeau en haut de SpeedRunners. Sans cela, les manches ne peuvent pas être attribuées. À plus de quatre, changez de place à chaque rotation, *entre deux manches* ; celui qui attend clique sur *Je ne cours pas*.
2. L'overlay a trois modes : *Complet*, *Discret* (seulement l'avancement, pour que les voisins n'apprennent rien) et *Masqué*. On choisit aussi son coin et son écran.
3. Au Jugement, les quêtes entièrement jouables en jeu portent la mention **Vérifiée par le jeu**. Celles qui ont une part de vraie vie (défi à voix haute, politesse, chanson…) passent au vote, avec le relevé du jeu en appui quand il existe.
4. Si le suivi s'est trompé, l'hôte clique sur **Contester** et tout le monde vote. Une quête que le suivi n'a pas pu observer passe aussi au vote.

Comment ça marche : LAN MJC lit le bandeau affiché à l'écran (éliminés et points) et les compteurs que SpeedRunners confie à Steam (objets, dépassements, tacles…). Il ne touche ni au jeu ni à sa mémoire. À savoir :

- Les compteurs ne sont écrits qu'**à la fin de chaque match** : ces quêtes avancent d'un coup, pas en direct. Terminez le match avant d'ouvrir le Jugement.
- Il faut SpeedRunners sur Steam, en **fenêtré sans bordure ou plein écran 16:9**, bandeau visible. Le suivi a été réglé en 1920 × 1080.
- En entraînement (*Practice*), SpeedRunners n'enregistre pas toujours ses compteurs. Si ceux d'un match manquent, un échec n'est jamais prononcé d'office : la quête passe au vote.
- Rien ne doit cacher le bandeau (fenêtre flottante, autre overlay). Si une case est cachée, le vainqueur de la manche peut rester inconnu.
- Le suivi ne fonctionne pas en mode animateur.

## Le niveau

Chacun règle son niveau dans le salon ; en mode animateur, l'animateur clique sur le niveau du joueur. Une même quête demande par exemple 1, 2 ou 4 arrêts. Un pacte secret se joue au niveau du moins expérimenté des deux.

## Réglages dans Warcraft III

- Créez une partie personnalisée en **chacun pour soi**, avec les équipes **non verrouillées**, pour pouvoir changer d'alliance en cours de partie.
- Les alliances, la vision partagée et l'envoi de ressources se font dans le menu **Alliés** (F11).
- Le chat général s'ouvre avec **Maj+Entrée**. Mais à une LAN, rien ne vaut une annonce à voix haute : beaucoup de quêtes le demandent.
- *Bâtiment principal* : hôtel de ville, donjon, château, grande salle, bastion, forteresse, nécropole, salles des morts, citadelle noire, arbre de vie, des âges, de l'éternité.

## Points

| Source | Points |
|---|---|
| Quête accomplie (vote des joueurs ou, sur SpeedRunners, vérification par le jeu ; l'égalité compte comme réussie) | valeur de la quête (1 à 3) |
| Vainqueur de la partie | +1 |
| Bonus gagnés pendant les coups du destin | selon l'événement |
| Poignard d'or (plus belle trahison, élue par tous) | +1 |
| Dette impayée à L'Usurier (le prêteur désigne son débiteur au Jugement, si sa quête échoue) | −2 |

## Comment le secret est gardé

- Les quêtes sont tirées sur le PC de l'hôte, et chacune est envoyée **uniquement** au PC de son propriétaire. L'interface de l'hôte reçoit les mêmes messages que celle des autres joueurs : elle n'affiche que ses propres quêtes.
- La partie en cours est sauvegardée **chiffrée** sur le PC de l'hôte. Si son PC plante, il relance LAN MJC et choisit *Reprendre la partie interrompue* ; chaque joueur retrouve ses quêtes en se reconnectant.
- Le Grimoire, où l'hôte peut désactiver des quêtes, exige qu'au moins 8 quêtes de chaque sorte restent actives, et au moins autant que de joueurs. Ainsi, personne ne peut deviner les quêtes des autres en réduisant la liste.
- Ce secret tient face aux regards et aux curieux, pas face à quelqu'un qui décortiquerait la mémoire du PC hôte avec des outils de programmeur. Entre amis, c'est largement suffisant.
- Seul le mode animateur, hors ligne et annoncé comme tel, montre toutes les quêtes.

## Réseau

- Port de jeu : **UDP 41235**. Découverte automatique des salons : **UDP 41234** (diffusion sur le réseau local).
- Tous les joueurs doivent avoir **la même version** de LAN MJC : le lanceur s'en charge.
- Un joueur déconnecté peut relancer le logiciel et rejoindre le salon : il retrouve sa couleur et ses quêtes, car son PC est reconnu.

## Publier une mise à jour (organisateur)

1. Augmente `config/version` dans `project.godot`, ainsi que `file_version` et `product_version` dans `export_presets.cfg`.
2. Exporte : `godot --headless --path . --export-release "Windows Desktop" build/LAN-MJC.exe`.
3. Zippe `LAN-MJC.exe` et `LISEZ-MOI.txt` à la racine d'une archive nommée **`LAN-MJC-<version>-windows.zip`** : le lanceur ne reconnaît que ce nom.
4. Si le lanceur a changé, augmente `Program.Version` dans `launcher/LanMjcLauncher.cs`, puis lance `launcher/build.ps1`.
5. Publie une release GitHub avec le zip et `LAN-MJC-Launcher.exe`. Les lanceurs installent la nouvelle version au prochain démarrage.

## Pour les développeurs

Projet [Godot 4.7](https://godotengine.org) en GDScript. L'interface est entièrement construite par le code.

- `scripts/serveur.gd` : logique de la partie, côté hôte uniquement (et mode animateur).
- `scripts/reseau.gd` : connexion ENet, découverte des salons, messages, clients de test.
- `scripts/donnees.gd` : catalogue des jeux (textes, nombre de joueurs), couleurs et niveaux.
- `scripts/jeux/` : les quêtes et coups du destin de chaque jeu ; `communes.gd` sert à tous sauf Warcraft III. Dans un objectif, `<1|2|4>` donne le texte pour débutant, confirmé et expert.
- `scripts/theme_jeu.gd` : l'habillage de chaque jeu (créé pour LAN MJC, sans image ni logo des jeux).
- `launcher/` : le lanceur en C# (WinForms, .NET Framework 4.8), compilé par `build.ps1` avec le compilateur fourni avec Windows.
- `tests/auto.gd` : pilote de test qui joue des parties complètes (exclu de l'export). Rôles `hote`, `clientN`, `animateur`, `test` et `vitrine` (captures de tous les jeux), option `--jeu=ID`, par exemple :
  `godot --path . -- --local --profil=hote --auto=hote --sortie=DOSSIER --joueurs=3`, puis la même commande avec `--profil=c1 --auto=client1`, etc.
- `tests/verifier_quetes.gd` : vérifie les textes de toutes les quêtes et la distribution, sans fenêtre :
  `godot --headless --path . --script res://tests/verifier_quetes.gd`.

LAN MJC est un projet personnel, sans lien avec les éditeurs des jeux cités.
