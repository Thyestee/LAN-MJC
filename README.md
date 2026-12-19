# LAN MJC : quêtes secrètes pour Warcraft III

Petit logiciel de LAN qui distribue automatiquement des **missions secrètes** aux joueurs d'une partie de **Warcraft III** en **alliance libre**. On s'allie, on se trahit, on manigance… et à la fin, le Jugement révèle qui avait quelle quête.

- **Application Windows** : un seul `.exe`, sans installation ni navigateur.
- **Réseau local** : chaque joueur lance LAN MJC sur son PC. L'un héberge, les autres rejoignent.
- **Secret garanti** : chacun ne voit que ses propres quêtes, **l'organisateur compris**. Personne ne sait qui a quoi avant le Jugement.
- **De 2 à 24 joueurs**, le maximum de Warcraft III Reforged, avec les 24 couleurs du jeu.
- **78 quêtes** : trahisons, alliances, chasses, manigances, pactes secrets à deux et défis amusants. Chaque cible est désignée par sa couleur.
- **Coups du destin** pendant la partie, annoncés par un son et un narrateur vocal : alliances forcées, primes, ordres secrets…
- **Jugement** à la fin : les quêtes sont révélées une par une, tout le monde vote, puis le Poignard d'or récompense la plus belle trahison. Les points s'accumulent dans le **Panthéon de la LAN**.

## Installation

1. Ouvre la page **Releases** de ce dépôt (colonne de droite sur GitHub).
2. Télécharge `LAN-MJC-<version>-windows.zip` et décompresse-le où tu veux.
3. Lance `LAN-MJC.exe`.

Windows SmartScreen peut afficher « Windows a protégé votre ordinateur », car l'exe n'est pas signé. Clique sur **Informations complémentaires**, puis **Exécuter quand même**.

Au premier lancement d'un salon, le **pare-feu Windows** demande l'autorisation : coche **Réseaux privés** et valide. Sans cette autorisation, les autres joueurs ne pourront pas rejoindre ce PC.

## Jouer

1. **Tous les joueurs** lancent LAN MJC, sur le même réseau local (même box, même switch).
2. **Un joueur héberge** : il entre son pseudo et clique sur *Héberger un salon*. S'il veut seulement arbitrer, il décoche *Je joue aussi* et ne reçoit alors aucune quête.
3. **Les autres** entrent leur pseudo et cliquent sur *Rejoindre une partie* : le salon apparaît tout seul. Sinon, tapez l'adresse affichée en haut à gauche de l'écran de l'hôte (par exemple `192.168.1.20`).
4. **Chacun choisit sa couleur**, la même que dans Warcraft III. Une couleur déjà prise est barrée.
5. L'hôte règle la partie (quête secondaire, pactes, changement de quête, fréquence du destin) et clique sur **Distribuer les quêtes**.
6. Chacun lit ses quêtes **sur son propre écran**, peut en changer une fois si l'option est active, puis clique sur *J'ai lu*.
7. L'hôte lance la partie, puis **lance l'horloge** au moment où la partie démarre dans Warcraft III.
8. À la fin de la partie, l'hôte ouvre **le Jugement**.

### Réglages dans Warcraft III

- Créez une partie personnalisée en **chacun pour soi**, avec les équipes **non verrouillées**, pour pouvoir changer d'alliance en cours de partie.
- Les alliances, la vision partagée et l'envoi de ressources se font dans le menu **Alliés** (F11).
- Le chat général s'ouvre avec **Maj+Entrée**. Plusieurs quêtes demandent d'y écrire.
- *Bâtiment principal* : hôtel de ville, donjon, château, grande salle, bastion, forteresse, nécropole, salles des morts, citadelle noire, arbre de vie, des âges, de l'éternité.

### Points

| Source | Points |
|---|---|
| Quête accomplie (vote des joueurs, l'égalité compte comme réussie) | valeur de la quête (1 à 3) |
| Vainqueur de la partie Warcraft III | +1 |
| Bonus gagnés pendant les coups du destin | selon l'événement |
| Poignard d'or (plus belle trahison, élue par tous) | +1 |

## Comment le secret est gardé

- Les quêtes sont tirées sur le PC de l'hôte, et chacune est envoyée **uniquement** au PC de son propriétaire. L'interface de l'hôte reçoit les mêmes messages que celle des autres joueurs : elle n'affiche que ses propres quêtes.
- La partie en cours est sauvegardée **chiffrée** sur le PC de l'hôte. Si son PC plante, il relance LAN MJC et choisit *Reprendre la partie interrompue* ; chaque joueur retrouve ses quêtes en se reconnectant.
- Le Grimoire, où l'hôte peut désactiver des quêtes, exige qu'au moins 8 quêtes de chaque sorte restent actives, et au moins autant que de joueurs. Ainsi, personne ne peut deviner les quêtes des autres en réduisant la liste.
- Ce secret tient face aux regards et aux curieux, pas face à quelqu'un qui décortiquerait la mémoire du PC hôte avec des outils de programmeur. Entre amis, c'est largement suffisant.

## Réseau

- Port de jeu : **UDP 41235**. Découverte automatique des salons : **UDP 41234** (diffusion sur le réseau local).
- Tous les joueurs doivent avoir **la même version** de LAN MJC.
- Un joueur déconnecté peut relancer le logiciel et rejoindre le salon : il retrouve sa couleur et ses quêtes, car son PC est reconnu.

## Pour les développeurs

Projet [Godot 4.7](https://godotengine.org) en GDScript. L'interface est entièrement construite par le code, et les sons sont synthétisés au démarrage.

- `scripts/serveur.gd` : logique de la partie, côté hôte uniquement.
- `scripts/reseau.gd` : connexion ENet, découverte des salons, messages.
- `scripts/donnees.gd` : quêtes, coups du destin, couleurs.
- `tests/auto.gd` : pilote de test qui joue une partie complète (exclu de l'export). Par exemple :
  `godot --path . -- --local --profil=hote --auto=hote --sortie=DOSSIER --joueurs=3`, puis la même commande avec `--profil=c1 --auto=client1`, etc.
- Export : `godot --headless --path . --export-release "Windows Desktop" build/LAN-MJC.exe`.
