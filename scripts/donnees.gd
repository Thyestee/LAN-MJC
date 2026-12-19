## Données du jeu : couleurs des joueurs, quêtes, coups du destin.
## {A} et {B} : joueurs tirés au sort ; {P} : partenaire d'un pacte ; {X}, {Y} : joueurs visés par le destin.
## role "nuire" : la cible est menacée ; les quêtes "proteger" visent de préférence un joueur menacé.
## duo : la même quête est donnée à deux joueurs liés par un pacte.
## Destin : duree en minutes ; revele dévoile la catégorie de la quête de {X} ; secret = ordre privé pour {X}.
extends RefCounted

const COULEURS = [
  { "id": 0, "nom": "Rouge", "hex": "#FF0303" },
  { "id": 1, "nom": "Bleu", "hex": "#0042FF" },
  { "id": 2, "nom": "Turquoise", "hex": "#1CE6B9" },
  { "id": 3, "nom": "Violet", "hex": "#540081" },
  { "id": 4, "nom": "Jaune", "hex": "#FFFC00" },
  { "id": 5, "nom": "Orange", "hex": "#FE8A0E" },
  { "id": 6, "nom": "Vert", "hex": "#20C000" },
  { "id": 7, "nom": "Rose", "hex": "#E55BB0" },
  { "id": 8, "nom": "Gris", "hex": "#959697" },
  { "id": 9, "nom": "Bleu clair", "hex": "#7EBFF1" },
  { "id": 10, "nom": "Vert foncé", "hex": "#106246" },
  { "id": 11, "nom": "Marron", "hex": "#4E2A04" },
  { "id": 12, "nom": "Bordeaux", "hex": "#9B0000" },
  { "id": 13, "nom": "Bleu marine", "hex": "#0000C3" },
  { "id": 14, "nom": "Cyan", "hex": "#00EAFF" },
  { "id": 15, "nom": "Magenta", "hex": "#BE00FE" },
  { "id": 16, "nom": "Blé", "hex": "#EBCD87" },
  { "id": 17, "nom": "Pêche", "hex": "#F8A48B" },
  { "id": 18, "nom": "Menthe", "hex": "#BFFF80" },
  { "id": 19, "nom": "Lavande", "hex": "#DCB9EB" },
  { "id": 20, "nom": "Charbon", "hex": "#282828" },
  { "id": 21, "nom": "Neige", "hex": "#EBF0FF" },
  { "id": 22, "nom": "Émeraude", "hex": "#00781E" },
  { "id": 23, "nom": "Noisette", "hex": "#A46F33" },
]

const CATEGORIES = {
  "trahison": { "nom": "Trahison", "icone": "dague" },
  "alliance": { "nom": "Alliance", "icone": "anneaux" },
  "chasse": { "nom": "Chasse", "icone": "epees" },
  "manigance": { "nom": "Manigance", "icone": "oeil" },
  "pacte": { "nom": "Pacte secret", "icone": "goutte" },
  "defi": { "nom": "Défi", "icone": "etoile" },
}

const QUETES = [

  {
    "id": "poignard", "cat": "trahison", "points": 3, "cibles": 1, "role": "nuire",
    "titre": "Le Poignard dans le dos",
    "recit": "On ne frappe jamais aussi bien que ceux qui vous tournent le dos.",
    "objectifs": [
      "Sois allié avec {A} pendant au moins 10 minutes d’affilée.",
      "Romps ensuite l’alliance et, dans les 3 minutes qui suivent, tue un de ses héros ou rase un de ses bâtiments.",
    ],
  },
  {
    "id": "baiser-empoisonne", "cat": "trahison", "points": 3, "cibles": 1, "role": "nuire",
    "titre": "Le Baiser empoisonné",
    "recit": "Un présent ouvre toutes les portes… et endort toutes les méfiances.",
    "objectifs": [
      "Offre au moins 200 d’or à {A}.",
      "Tue ensuite un de ses héros dans les 5 minutes qui suivent ton cadeau.",
    ],
  },
  {
    "id": "loup-bergerie", "cat": "trahison", "points": 3, "cibles": 1, "role": "nuire",
    "titre": "Le Loup dans la bergerie",
    "recit": "Il t’a confié ses soldats. Quelle touchante naïveté.",
    "objectifs": [
      "Obtiens de {A} le contrôle partagé de ses unités (menu Alliés).",
      "Envoie au moins 5 de ses unités à la mort sous ton commandement.",
    ],
  },
  {
    "id": "agent-double", "cat": "trahison", "points": 3, "cibles": 2, "min": 4,
    "titre": "L’Agent double",
    "recit": "Servir deux maîtres, c’est toucher deux soldes.",
    "objectifs": [
      "Sois allié en même temps avec {A} et {B} pendant au moins 5 minutes, alors qu’ils ne sont pas alliés entre eux.",
      "Avant la fin de la partie, trahis l’un des deux : romps l’alliance et attaque sa base.",
    ],
  },
  {
    "id": "volte-face", "cat": "trahison", "points": 2,
    "titre": "La Volte-face",
    "recit": "Au cœur de la mêlée, change de bannière.",
    "objectifs": [
      "Pendant une bataille où tu combats aux côtés d’un allié, romps l’alliance en plein combat.",
      "Retourne tes troupes contre lui : il doit perdre un héros ou au moins 6 unités dans cette bataille.",
    ],
  },
  {
    "id": "taupe", "cat": "trahison", "points": 2, "cibles": 1, "role": "nuire", "min": 3,
    "titre": "La Taupe",
    "recit": "Les murs ont des oreilles. Les alliés ont des langues.",
    "objectifs": [
      "Deviens l’allié de {A}.",
      "Pendant l’alliance, souffle en secret (à l’oreille, pour de vrai) la position de son armée ou une faiblesse de sa base à l’un de ses ennemis.",
      "Cet ennemi doit attaquer {A} dans les 5 minutes.",
    ],
  },
  {
    "id": "girouette", "cat": "trahison", "points": 2, "min": 4,
    "titre": "La Girouette",
    "recit": "Tes serments ont l’espérance de vie d’un péon en première ligne.",
    "objectifs": [
      "Romps au moins 3 alliances, avec 3 joueurs différents.",
      "Chacune doit avoir duré au moins 2 minutes avant d’être rompue.",
    ],
  },
  {
    "id": "faux-serment", "cat": "trahison", "points": 3, "cibles": 1, "role": "nuire",
    "titre": "Le Faux Serment",
    "recit": "Jure sur ton honneur. De toute façon, tu n’en as pas.",
    "objectifs": [
      "Écris dans le chat général : « Je jure de ne jamais attaquer {A} ».",
      "Rase ensuite un de ses bâtiments principaux.",
    ],
  },
  {
    "id": "coup-etat", "cat": "trahison", "points": 3, "min": 4,
    "titre": "Le Coup d’État",
    "recit": "Les grandes coalitions finissent toujours au couteau.",
    "objectifs": [
      "Fais partie d’une alliance d’au moins 3 joueurs (toi compris) pendant au moins 5 minutes.",
      "Retourne-toi ensuite contre l’un de ces anciens alliés : tue deux de ses héros ou rase un de ses bâtiments principaux.",
    ],
  },
  {
    "id": "heritier", "cat": "trahison", "points": 2, "cibles": 1, "role": "nuire",
    "titre": "L’Héritier",
    "recit": "Quand ton allié tombera, son royaume te reviendra.",
    "objectifs": [
      "Sois allié avec {A} à un moment de la partie.",
      "Construis ensuite un bâtiment principal sur une mine d’or qui était à lui, une fois qu’il l’a perdue (peu importe comment).",
    ],
  },

  {
    "id": "garde-du-corps", "cat": "alliance", "points": 2, "cibles": 1, "role": "proteger",
    "titre": "Le Garde du corps",
    "recit": "Ta vie importe peu. La sienne, si.",
    "objectifs": [
      "{A} doit être encore en jeu à la fin de la partie.",
      "Ne lui révèle pas ta quête avant la 20e minute.",
    ],
  },
  {
    "id": "fidele", "cat": "alliance", "points": 3, "cibles": 1, "role": "proteger",
    "titre": "Fidèle jusqu’à la mort",
    "recit": "Il y a des serments qu’on ne brise pas. Même ici. Surtout ici.",
    "objectifs": [
      "Deviens l’allié de {A} avant la 10e minute.",
      "Ne romps jamais cette alliance. Si {A} la rompt, la quête échoue.",
    ],
  },
  {
    "id": "faiseur-rois", "cat": "alliance", "points": 2, "cibles": 1, "role": "proteger",
    "titre": "Le Faiseur de rois",
    "recit": "Qu’importe qui porte la couronne, pourvu que ce soit toi qui la poses.",
    "objectifs": [
      "{A} doit faire partie des vainqueurs de la partie.",
      "Toi, tu n’as pas besoin de gagner.",
    ],
  },
  {
    "id": "coalition", "cat": "alliance", "points": 2, "min": 4,
    "titre": "La Grande Coalition",
    "recit": "Seul, on survit. À plusieurs, on règne.",
    "objectifs": [
      "Forme une alliance d’au moins 3 joueurs (toi compris), tous alliés entre eux.",
      "Elle doit tenir au moins 10 minutes.",
    ],
  },
  {
    "id": "diplomate", "cat": "alliance", "points": 2, "min": 4,
    "titre": "Le Diplomate",
    "recit": "Tout le monde est ton ami. Au moins une fois.",
    "objectifs": [
      "Sois allié, au fil de la partie, avec au moins 3 joueurs différents.",
      "Chacune de ces alliances doit durer au moins 3 minutes.",
    ],
  },
  {
    "id": "entremetteur", "cat": "alliance", "points": 2, "cibles": 2, "min": 3,
    "titre": "L’Entremetteur",
    "recit": "Les mariages arrangés sont les plus solides. Ou les plus drôles.",
    "objectifs": [
      "Arrange une alliance entre {A} et {B} : ils doivent rester alliés au moins 5 minutes.",
      "Aucun des deux ne doit savoir que c’est ta quête.",
    ],
  },
  {
    "id": "protecteur", "cat": "alliance", "points": 2, "min": 3,
    "titre": "Le Protecteur des faibles",
    "recit": "Le premier à tomber aura besoin d’un ami. Ce sera toi.",
    "objectifs": [
      "Le premier joueur (autre que toi) à perdre un bâtiment principal devient ton protégé.",
      "Envoie-lui au moins 300 ressources (or et bois confondus).",
      "Il doit rester en jeu au moins 10 minutes de plus.",
    ],
  },
  {
    "id": "union-sacree", "cat": "alliance", "points": 3, "cibles": 1, "role": "nuire", "min": 4,
    "titre": "L’Union sacrée",
    "recit": "Rien ne rassemble mieux qu’un ennemi commun.",
    "objectifs": [
      "Monte une coalition d’au moins 3 joueurs (toi compris) contre {A}.",
      "Ensemble, rasez un de ses bâtiments principaux.",
    ],
  },
  {
    "id": "mecene", "cat": "alliance", "points": 1,
    "titre": "Le Mécène",
    "recit": "L’or n’a pas d’odeur. La gratitude, si.",
    "objectifs": [
      "Envoie au total au moins 500 ressources (or et bois confondus) à d’autres joueurs.",
      "Annonce chacun de tes dons dans le chat général.",
    ],
  },
  {
    "id": "freres-armes", "cat": "alliance", "points": 2, "cibles": 1, "role": "proteger", "min": 3,
    "titre": "Frères d’armes",
    "recit": "On ne connaît vraiment quelqu’un qu’après avoir pillé une ville avec lui.",
    "objectifs": [
      "Rase un bâtiment principal ennemi avec {A} : vos deux armées doivent participer à l’assaut.",
    ],
  },

  {
    "id": "contrat", "cat": "chasse", "points": 2, "cibles": 1, "role": "nuire",
    "titre": "Le Contrat",
    "recit": "Un nom, une bourse, aucune question.",
    "objectifs": [
      "Tue au moins 2 fois un héros de {A}.",
    ],
  },
  {
    "id": "vendetta", "cat": "chasse", "points": 3, "cibles": 1, "role": "nuire",
    "titre": "La Vendetta",
    "recit": "Sa famille a offensé la tienne. Il y a très, très longtemps.",
    "objectifs": [
      "Rase un bâtiment principal de {A}.",
      "C’est toi qui dois porter le coup final.",
    ],
  },
  {
    "id": "chasseur-primes", "cat": "chasse", "points": 2, "min": 4,
    "titre": "Le Chasseur de primes",
    "recit": "Chaque tête a son prix. Tu les veux toutes.",
    "objectifs": [
      "Tue un héros chez au moins 3 joueurs différents.",
    ],
  },
  {
    "id": "vautour", "cat": "chasse", "points": 2, "min": 3,
    "titre": "Le Vautour",
    "recit": "D’autres font le sale travail. Toi, tu ramasses la gloire.",
    "objectifs": [
      "Élimine un joueur : c’est toi qui dois détruire son dernier bâtiment.",
    ],
  },
  {
    "id": "revanche", "cat": "chasse", "points": 2,
    "titre": "La Revanche",
    "recit": "Le premier qui fait couler ton sang signe son arrêt de mort.",
    "objectifs": [
      "Le premier joueur qui tue un de tes héros devient ta cible.",
      "Tue à ton tour un de ses héros et rase un de ses bâtiments avant la fin.",
    ],
  },
  {
    "id": "regicide", "cat": "chasse", "points": 2,
    "titre": "Le Régicide",
    "recit": "Plus haut est le trône, plus belle est la chute.",
    "objectifs": [
      "Tue un héros ennemi de niveau 6 ou plus.",
    ],
  },
  {
    "id": "duel-honneur", "cat": "chasse", "points": 2, "cibles": 1, "role": "nuire",
    "titre": "Le Duel d’honneur",
    "recit": "Pas d’armée, pas d’excuses. Toi et lui.",
    "objectifs": [
      "Défie publiquement {A} en duel : un héros contre un héros, sans aucune unité.",
      "Remporte ce duel.",
    ],
  },
  {
    "id": "harceleur", "cat": "chasse", "points": 1, "cibles": 1, "role": "nuire",
    "titre": "Le Harceleur",
    "recit": "Pas besoin de gagner. Juste de ne jamais le laisser tranquille.",
    "objectifs": [
      "Attaque la base de {A} au moins 4 fois, avec au moins 5 unités à chaque fois.",
      "Laisse au moins 2 minutes entre deux attaques.",
    ],
  },
  {
    "id": "pas-de-quartier", "cat": "chasse", "points": 3, "cibles": 1, "role": "nuire",
    "titre": "Pas de quartier",
    "recit": "Son nom doit disparaître des chroniques.",
    "objectifs": [
      "{A} doit être éliminé avant la fin de la partie, par toi ou par n’importe qui d’autre.",
    ],
  },
  {
    "id": "tueur-heros", "cat": "chasse", "points": 3,
    "titre": "Le Tueur de héros",
    "recit": "Les héros aussi saignent. Tu vas le prouver.",
    "objectifs": [
      "Tue au moins 6 héros ennemis au cours de la partie.",
    ],
  },

  {
    "id": "bouc-emissaire", "cat": "manigance", "points": 2, "cibles": 1, "role": "nuire", "min": 4,
    "titre": "Le Bouc émissaire",
    "recit": "Il faut toujours un coupable. Autant que ce soit lui.",
    "objectifs": [
      "Convaincs au moins 2 autres joueurs d’attaquer {A}.",
      "Leurs attaques doivent avoir lieu dans les mêmes 5 minutes.",
    ],
  },
  {
    "id": "marionnettiste", "cat": "manigance", "points": 3, "cibles": 2, "min": 3,
    "titre": "Le Marionnettiste",
    "recit": "Tire sur les bons fils et regarde-les danser.",
    "objectifs": [
      "Pousse {A} et {B} à se faire la guerre : chacun doit tuer un héros ou raser un bâtiment de l’autre.",
      "Tu ne dois attaquer aucun des deux pendant ce temps.",
    ],
  },
  {
    "id": "menteur", "cat": "manigance", "points": 2,
    "titre": "Le Menteur",
    "recit": "La meilleure cachette pour un secret, c’est un faux secret.",
    "objectifs": [
      "Avant la 15e minute, révèle publiquement une fausse quête secrète, de façon crédible.",
      "Personne ne doit deviner ta vraie quête avant le Jugement.",
    ],
  },
  {
    "id": "espion", "cat": "manigance", "points": 2, "cibles": 1,
    "titre": "L’Espion",
    "recit": "Savoir, c’est déjà vaincre.",
    "objectifs": [
      "Découvre la quête secrète de {A}.",
      "Au Jugement, juste avant que son sceau soit brisé, annonce-la à voix haute. Si tu as vu juste (dans les grandes lignes), la quête est accomplie.",
    ],
  },
  {
    "id": "corrupteur", "cat": "manigance", "points": 2, "min": 3,
    "titre": "Le Corrupteur",
    "recit": "Tout le monde a un prix. Souvent, c’est 300 d’or.",
    "objectifs": [
      "Paie au moins 300 d’or à un joueur pour qu’il attaque l’un de ses propres alliés.",
      "Il doit passer à l’acte dans les 5 minutes.",
    ],
  },
  {
    "id": "rumeur", "cat": "manigance", "points": 2, "cibles": 1, "role": "nuire", "min": 3,
    "titre": "La Rumeur",
    "recit": "Une phrase bien placée vaut une armée.",
    "objectifs": [
      "Fais croire à tout le monde que {A} prépare une trahison.",
      "Au moins un de ses alliés doit rompre son alliance avec lui.",
    ],
  },
  {
    "id": "colombe", "cat": "manigance", "points": 2,
    "titre": "La Colombe",
    "recit": "Tu ne frappes jamais le premier. Tu frappes juste plus fort.",
    "objectifs": [
      "Ne sois jamais le premier à attaquer un joueur (riposter est permis).",
      "Sois encore en jeu à la fin de la partie.",
    ],
  },
  {
    "id": "confesseur", "cat": "manigance", "points": 1,
    "titre": "Le Confesseur",
    "recit": "Les âmes troublées se confient à qui sait écouter.",
    "objectifs": [
      "Fais-toi révéler en entier la quête secrète d’un autre joueur.",
      "Garde la tienne secrète jusqu’au Jugement.",
    ],
  },
  {
    "id": "semeur-chaos", "cat": "manigance", "points": 2, "min": 4,
    "titre": "Le Semeur de chaos",
    "recit": "L’ordre n’est qu’une illusion. Prouve-le.",
    "objectifs": [
      "Au moins 3 alliances doivent être rompues pendant la partie, entre n’importe quels joueurs.",
      "Tu dois avoir poussé à chacune de ces ruptures.",
    ],
  },
  {
    "id": "eminence-grise", "cat": "manigance", "points": 2, "cibles": 1, "role": "proteger",
    "titre": "L’Éminence grise",
    "recit": "Le vrai pouvoir ne porte jamais la couronne.",
    "objectifs": [
      "Aide {A} à accomplir sa quête principale, sans qu’il sache que c’est la tienne.",
      "Si sa quête principale est accomplie au Jugement, la tienne aussi.",
    ],
  },
  {
    "id": "ermite", "cat": "manigance", "points": 2,
    "titre": "L’Ermite",
    "recit": "Les querelles des autres ne te regardent pas.",
    "objectifs": [
      "Ne forme aucune alliance de toute la partie.",
      "Sois encore en jeu à la 30e minute.",
    ],
  },

  {
    "id": "pacte-sang", "cat": "pacte", "duo": true, "points": 2,
    "titre": "Le Pacte de sang",
    "recit": "Personne ne doit savoir. Personne.",
    "objectifs": [
      "Toi et {P} êtes liés par un pacte secret : vous devez être tous les deux encore en jeu à la fin.",
      "Interdiction d’être alliés officiellement (menu Alliés) avant la 15e minute : faites semblant de vous détester.",
    ],
  },
  {
    "id": "jumeaux", "cat": "pacte", "duo": true, "points": 3, "min": 3,
    "titre": "Les Jumeaux maléfiques",
    "recit": "Deux lames, une seule cible.",
    "objectifs": [
      "Avec {P}, éliminez ensemble un même joueur de votre choix : vos deux armées doivent participer à sa chute.",
      "Ne révélez votre pacte à personne avant d’avoir frappé.",
    ],
  },
  {
    "id": "rivaux", "cat": "pacte", "duo": true, "points": 2,
    "titre": "Les Rivaux éternels",
    "recit": "Il ne peut en rester qu’un. Et ce sera toi.",
    "objectifs": [
      "Toi et {P} êtes rivaux jurés : interdiction de vous allier.",
      "Le premier de vous deux qui rase un bâtiment principal de l’autre accomplit la quête ; l’autre l’échoue.",
    ],
  },
  {
    "id": "bourse-commune", "cat": "pacte", "duo": true, "points": 2,
    "titre": "La Bourse commune",
    "recit": "Une confiance absolue. Enfin… presque.",
    "objectifs": [
      "Toi et {P} devez vous envoyer mutuellement au moins 300 ressources chacun.",
      "Si l’un de vous trahit l’autre (rompt l’alliance et rase un de ses bâtiments), seul le traître accomplit la quête. Sinon, vous l’accomplissez tous les deux.",
    ],
  },
  {
    "id": "complices", "cat": "pacte", "duo": true, "points": 2, "min": 4,
    "titre": "Les Complices",
    "recit": "Un pour tous. Les autres, tant pis.",
    "objectifs": [
      "Toi et {P} devez finir la partie tous les deux dans le camp des vainqueurs.",
      "Jusqu’à la 10e minute, vous devez rester ennemis officiels (non alliés).",
    ],
  },

  {
    "id": "taverne", "cat": "defi", "points": 1,
    "titre": "Le Héros de taverne",
    "recit": "Les meilleurs héros boivent avant de se battre.",
    "objectifs": ["Ton premier héros doit être recruté à la taverne.", "Il doit atteindre le niveau 5."],
  },
  {
    "id": "paysan-heroique", "cat": "defi", "points": 3,
    "titre": "Le Paysan héroïque",
    "recit": "Les ballades oublient toujours les paysans. Change ça.",
    "objectifs": ["Le coup fatal sur un héros ennemi doit être porté par l’un de tes ouvriers (paysan, péon, goule…). Les elfes de la nuit peuvent utiliser une archère."],
  },
  {
    "id": "poete-funebre", "cat": "defi", "points": 1,
    "titre": "Le Poète funèbre",
    "recit": "Chaque mort mérite quelques vers.",
    "objectifs": ["Quand un héros meurt (le tien ou un autre), écris-lui une épitaphe rimée dans le chat général.", "Il en faut au moins 3 avant la fin de la partie."],
  },
  {
    "id": "heraut", "cat": "defi", "points": 1,
    "titre": "Le Héraut",
    "recit": "Une attaque sans annonce, c’est une attaque sans panache.",
    "objectifs": ["Avant chacune de tes attaques contre un joueur, annonce-la dans le chat général par une phrase épique.", "Au moins 3 annonces, dont une avant la 12e minute."],
  },
  {
    "id": "nettoyeur", "cat": "defi", "points": 2,
    "titre": "Le Nettoyeur",
    "recit": "Les monstres les plus redoutables gardent les plus beaux trésors.",
    "objectifs": ["Nettoie au moins 3 des camps de monstres neutres les plus redoutables de la carte."],
  },
  {
    "id": "maitre-ciel", "cat": "defi", "points": 2,
    "titre": "Le Maître du ciel",
    "recit": "La terre ferme, c’est pour les péons.",
    "objectifs": ["Possède au moins 10 unités volantes en même temps (héros non compris)."],
  },
  {
    "id": "paranoiaque", "cat": "defi", "points": 1,
    "titre": "Le Bâtisseur paranoïaque",
    "recit": "On n’a jamais trop de tours. Jamais.",
    "objectifs": ["Construis au moins 8 tours défensives au cours de la partie."],
  },
  {
    "id": "expansionniste", "cat": "defi", "points": 2,
    "titre": "L’Expansionniste",
    "recit": "Une mine, c’est un village. Trois, c’est un empire.",
    "objectifs": ["Exploite au moins 3 mines d’or en même temps."],
  },
  {
    "id": "recruteur", "cat": "defi", "points": 1,
    "titre": "Le Recruteur",
    "recit": "Pourquoi entraîner des soldats quand on peut les louer ?",
    "objectifs": ["Recrute au moins 4 unités dans des camps de mercenaires."],
  },
  {
    "id": "demolisseur", "cat": "defi", "points": 2,
    "titre": "Le Démolisseur",
    "recit": "Boum.",
    "objectifs": ["Fais exploser au moins 3 sapeurs gobelins sur des bâtiments ennemis."],
  },
  {
    "id": "debarquement", "cat": "defi", "points": 2,
    "titre": "Le Débarquement",
    "recit": "Ils surveillaient l’entrée. Pas le ciel.",
    "objectifs": ["Débarque d’un coup au moins 6 unités dans une base ennemie grâce à des zeppelins gobelins."],
  },
  {
    "id": "champion", "cat": "defi", "points": 2,
    "titre": "Le Champion",
    "recit": "Un seul héros. Mais quel héros.",
    "objectifs": ["Ne recrute qu’un seul héros de toute la partie.", "Il doit atteindre le niveau 7."],
  },
  {
    "id": "immortel", "cat": "defi", "points": 2,
    "titre": "L’Immortel",
    "recit": "La mort ? Connais pas.",
    "objectifs": ["Ton premier héros ne doit jamais mourir.", "Il doit atteindre au moins le niveau 5."],
  },
  {
    "id": "collectionneur", "cat": "defi", "points": 1,
    "titre": "Le Collectionneur",
    "recit": "Tout ce qui brille finit dans ta besace.",
    "objectifs": ["Remplis les 6 emplacements d’inventaire d’un de tes héros.", "Montre-le à un témoin."],
  },
  {
    "id": "prophete", "cat": "defi", "points": 2,
    "titre": "Le Prophète",
    "recit": "Tu l’avais dit. Tu l’avais même écrit.",
    "objectifs": ["Avant la 5e minute, écris une prophétie dans le chat général : la couleur du premier joueur qui perdra un bâtiment principal.", "Ta prophétie doit se réaliser (et rien ne t’interdit de l’y aider)."],
  },
  {
    "id": "squatteur", "cat": "defi", "points": 2,
    "titre": "Le Squatteur",
    "recit": "Bonjour, voisin !",
    "objectifs": ["Construis un avant-poste d’au moins 3 bâtiments, dont une tour, en vue de la base d’un autre joueur.", "Il doit tenir au moins 5 minutes."],
  },
  {
    "id": "charognard", "cat": "defi", "points": 1,
    "titre": "Le Charognard",
    "recit": "Un bâtiment à moitié détruit est un bâtiment à moitié à toi.",
    "objectifs": ["Porte le coup final à 2 bâtiments que d’autres joueurs avaient déjà bien entamés."],
  },
  {
    "id": "comedien", "cat": "defi", "points": 1,
    "titre": "Le Comédien",
    "recit": "Le monde entier est un théâtre. Le tien a des orcs.",
    "objectifs": ["Pendant toute la partie, parle à voix haute comme ton héros principal : voix, expressions, menaces.", "Au Jugement, la majorité des joueurs doit estimer que tu as tenu ton rôle."],
  },
  {
    "id": "cri-guerre", "cat": "defi", "points": 1,
    "titre": "Le Cri de guerre",
    "recit": "Que les murs tremblent !",
    "objectifs": ["Choisis un cri de guerre et pousse-le à voix haute chaque fois que tu tues un héros ou rases un bâtiment principal.", "Au moins 3 fois dans la partie."],
  },
  {
    "id": "tresorier", "cat": "defi", "points": 1,
    "titre": "Le Trésorier",
    "recit": "Un royaume sans or est un royaume sans avenir.",
    "objectifs": ["Accumule au moins 2 000 d’or en réserve à un moment de la partie.", "Montre-le à un témoin."],
  },
  {
    "id": "patient", "cat": "defi", "points": 1,
    "titre": "Le Patient",
    "recit": "Rien ne presse. Vraiment rien.",
    "objectifs": ["N’attaque aucun joueur avant la 12e minute (les monstres neutres sont permis).", "Rase ensuite un bâtiment ennemi avant la 25e minute."],
  },
  {
    "id": "eclaireur", "cat": "defi", "points": 1,
    "titre": "L’Éclaireur",
    "recit": "Connaître le terrain, c’est déjà gagner.",
    "objectifs": ["Avant la 6e minute, repère la base de chaque autre joueur.", "Annonce à voix haute chaque base trouvée."],
  },
  {
    "id": "troubadour", "cat": "defi", "points": 1,
    "titre": "Le Troubadour",
    "recit": "Chante, et le monde chantera avec toi.",
    "objectifs": ["Entonne un chant d’au moins 10 secondes à la gloire de ton peuple.", "Au moins 2 autres joueurs doivent reprendre en chœur."],
  },
  {
    "id": "mendiant", "cat": "defi", "points": 2,
    "titre": "Le Mendiant",
    "recit": "Une petite pièce pour un pauvre seigneur de guerre ?",
    "objectifs": ["Obtiens au moins 300 ressources (or ou bois) en dons d’autres joueurs, sans rien donner en échange."],
  },
  {
    "id": "architecte", "cat": "defi", "points": 1,
    "titre": "L’Architecte",
    "recit": "La guerre, oui. Mais avec goût.",
    "objectifs": ["Dessine une forme reconnaissable (lettre, cœur, visage…) avec tes bâtiments.", "Montre-la à un témoin."],
  },
  {
    "id": "imprenable", "cat": "defi", "points": 2,
    "titre": "La Forteresse imprenable",
    "recit": "Ces murs n’ont jamais cédé. Ils ne céderont pas aujourd’hui.",
    "objectifs": ["Ne perds aucun bâtiment avant la 20e minute."],
  },
  {
    "id": "legende", "cat": "defi", "points": 2,
    "titre": "La Légende",
    "recit": "On chantera ton nom dans les tavernes.",
    "objectifs": ["Fais monter un de tes héros au niveau 8."],
  },
  {
    "id": "martyr", "cat": "defi", "points": 1,
    "titre": "Le Martyr",
    "recit": "Mourir, oui. Mais pas seul.",
    "objectifs": ["Un de tes héros doit mourir dans un combat où il tue lui-même un héros ennemi."],
  },
  {
    "id": "ambassadeur", "cat": "defi", "points": 1, "cibles": 1,
    "titre": "L’Ambassadeur",
    "recit": "Une visite de courtoisie. Armée, mais courtoise.",
    "objectifs": ["Envoie une de tes unités dans la base de {A}.", "Elle doit y rester au moins 2 minutes sans mourir."],
  },
  {
    "id": "cadeau", "cat": "defi", "points": 1, "cibles": 1,
    "titre": "Le Cadeau",
    "recit": "Les petits présents entretiennent l’amitié. Ou la méfiance.",
    "objectifs": ["Offre un objet à {A} : dépose-le au sol devant l’un de ses héros pour qu’il le ramasse."],
  },
  {
    "id": "percepteur", "cat": "defi", "points": 2,
    "titre": "Le Percepteur",
    "recit": "Le passage est gratuit. La sécurité, non.",
    "objectifs": ["Fais payer à un joueur une « taxe » d’au moins 200 d’or en échange de ta protection ou de ta neutralité."],
  },
  {
    "id": "oeil-partage", "cat": "defi", "points": 1, "min": 4,
    "titre": "L’Œil partagé",
    "recit": "Ce que voit l’un, l’autre le voit aussi.",
    "objectifs": ["Partage ta vision avec au moins 3 joueurs différents au cours de la partie."],
  },
]

const DESTIN = [
  {
    "id": "treve", "titre": "La Trêve sacrée", "duree": 3,
    "texte": "Les dieux exigent la paix ! Pendant 3 minutes, aucune attaque contre un joueur. Les monstres neutres restent permis.",
    "fin": "La trêve est terminée. Que la guerre reprenne !",
  },
  {
    "id": "prime", "titre": "Une prime sur une tête", "duree": 5, "joueurs": 1,
    "texte": "Une prime est offerte pour la tête de {X} ! Le premier qui tue l’un de ses héros dans les 5 minutes gagne 1 point bonus.",
    "fin": "La prime sur la tête de {X} est retirée.",
  },
  {
    "id": "rupture", "titre": "La Grande Rupture", "duree": 1,
    "texte": "Toutes les alliances sont dissoutes ! Chacun annule immédiatement ses alliances (menu Alliés, F11). Interdit d’en reformer pendant 1 minute.",
    "fin": "Les alliances sont de nouveau permises.",
  },
  {
    "id": "confession", "titre": "La Confession",
    "texte": "Chaque joueur doit écrire dans le chat général un indice vrai sur sa quête secrète. Un ou deux mots suffisent.",
  },
  {
    "id": "impot", "titre": "L’Impôt du roi", "duree": 5, "joueurs": 1,
    "texte": "{X} est couronné pour 5 minutes ! Chaque joueur doit lui verser 50 d’or. Ceux qui refusent sont hors-la-loi : tuer l’un de leurs héros rapporte 1 point bonus.",
    "fin": "Le règne de {X} s’achève.",
  },
  {
    "id": "duel", "titre": "Le Duel des champions", "duree": 5, "joueurs": 2,
    "texte": "{X} et {Y} doivent s’affronter en duel dans les 5 minutes : héros contre héros, sans aucune unité. Le vainqueur gagne 1 point bonus, celui qui se dérobe en perd un.",
    "fin": "Le temps du duel entre {X} et {Y} est écoulé.",
  },
  {
    "id": "mariage", "titre": "Le Mariage forcé", "duree": 5, "joueurs": 2,
    "texte": "Les dieux unissent {X} et {Y} : ils doivent être alliés pendant les 5 prochaines minutes. Celui qui rompt perd 1 point.",
    "fin": "{X} et {Y} sont libres de divorcer.",
  },
  {
    "id": "lune-sang", "titre": "La Lune de sang", "duree": 3,
    "texte": "La lune saigne… Pendant 3 minutes, chaque héros tué rapporte 1 point bonus à son tueur.",
    "fin": "La lune de sang se couche.",
  },
  {
    "id": "silence", "titre": "Le Vœu de silence", "duree": 3,
    "texte": "Plus un mot ! Pendant 3 minutes, personne ne parle, ni à voix haute ni dans le chat. Le premier qui craque perd 1 point.",
    "fin": "Le vœu de silence est levé. Vous pouvez parler.",
  },
  {
    "id": "conseil", "titre": "Le Conseil de guerre", "duree": 3,
    "texte": "Votez à main levée pour désigner le tyran ! Pendant 3 minutes, tous les autres joueurs doivent l’attaquer.",
    "fin": "Le conseil de guerre est dissous.",
  },
  {
    "id": "epee-louer", "titre": "L’Épée à louer", "duree": 5, "joueurs": 1,
    "texte": "{X} vend ses services ! Le premier joueur qui lui envoie 200 d’or obtient son alliance, obligatoire pendant 5 minutes.",
    "fin": "Le contrat de {X} prend fin.",
  },
  {
    "id": "ruee", "titre": "La Ruée vers l’or", "duree": 4,
    "texte": "Le premier joueur qui bâtit un nouveau bâtiment principal sur une mine libre dans les 4 minutes gagne 1 point bonus.",
    "fin": "La ruée vers l’or est terminée.",
  },
  {
    "id": "colline", "titre": "Le Roi de la colline", "duree": 4,
    "texte": "Dans 4 minutes, le joueur dont l’armée tient le centre de la carte gagnera 1 point bonus. En avant !",
    "fin": "Qui tient le centre de la carte ? Celui-là gagne 1 point bonus !",
  },
  {
    "id": "paris", "titre": "Les Paris sont ouverts",
    "texte": "Chacun annonce à voix haute qui perdra le prochain héros. Les bons parieurs gagnent 1 point bonus.",
  },
  {
    "id": "amnistie", "titre": "L’Amnistie", "duree": 3,
    "texte": "Pendant 3 minutes, rompre une alliance coûte 1 point. Profitez-en pour vous faire des amis.",
    "fin": "L’amnistie est levée. Les couteaux peuvent ressortir.",
  },
  {
    "id": "comedie", "titre": "La Grande Comédie", "duree": 5,
    "texte": "Pendant 5 minutes, chacun parle comme son héros principal. À la fin, le plus convaincant (vote) gagne 1 point bonus.",
    "fin": "Rideau ! Votez pour le meilleur comédien.",
  },
  {
    "id": "heure-traitres", "titre": "L’Heure des traîtres", "duree": 2,
    "texte": "Pendant 2 minutes, chaque alliance rompue suivie d’une attaque contre l’ancien allié rapporte 1 point bonus au traître.",
    "fin": "L’heure des traîtres est passée.",
  },
  {
    "id": "otages", "titre": "L’Échange d’otages", "duree": 3, "joueurs": 2,
    "texte": "{X} et {Y} doivent s’allier et se partager le contrôle de leurs unités pendant 3 minutes.",
    "fin": "{X} et {Y} récupèrent leurs otages.",
  },
  {
    "id": "masque", "titre": "Le Masque tombe", "joueurs": 1, "revele": true,
    "texte": "Le destin lève un coin du voile : la quête principale de {X} est de type « {CAT} ».",
  },
  {
    "id": "dime", "titre": "La Dîme",
    "texte": "Désignez ensemble le joueur le plus mal en point. Chaque autre joueur doit lui envoyer 50 d’or.",
  },
  {
    "id": "ordre", "titre": "Un Ordre secret", "joueurs": 1, "secret": true,
    "texte": "{X} reçoit un ordre secret, visible sur son seul écran. Méfiez-vous de ses prochains gestes…",
    "ordres": [
      "Romps ton alliance la plus ancienne dans les 3 minutes. Récompense : 1 point bonus.",
      "Envoie 150 d’or au joueur de ton choix, sans dire pourquoi. Récompense : 1 point bonus.",
      "Attaque le joueur le plus proche de ta base dans les 3 minutes. Récompense : 1 point bonus.",
      "Persuade un joueur de rompre l’une de ses alliances dans les 3 minutes. Récompense : 1 point bonus.",
      "Accuse publiquement quelqu’un d’être un traître, avec conviction. Récompense : 1 point bonus.",
      "Fais-toi offrir au moins 100 d’or par un autre joueur dans les 3 minutes. Récompense : 1 point bonus.",
      "Propose une alliance au joueur de ton choix, puis romps-la dans les 3 minutes. Récompense : 1 point bonus.",
    ],
  },
]
