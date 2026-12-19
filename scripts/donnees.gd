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

  # ---------------------------------------------------------------- Trahison

  {
    "id": "poignard", "cat": "trahison", "points": 3, "cibles": 1, "role": "nuire",
    "titre": "Le Poignard dans le dos",
    "recit": "On ne frappe jamais aussi bien que ceux qui vous tournent le dos.",
    "objectifs": [
      "Sois allié avec {A} pendant au moins 8 minutes d’affilée.",
      "Romps l’alliance et, dans les 2 minutes qui suivent, tue un de ses héros.",
      "Puis déclare à voix haute, devant tout le monde : « Rien de personnel, {A}. »",
    ],
  },
  {
    "id": "baiser-empoisonne", "cat": "trahison", "points": 3, "cibles": 1, "role": "nuire",
    "titre": "Le Baiser empoisonné",
    "recit": "Un présent ouvre toutes les portes… et endort toutes les méfiances.",
    "objectifs": [
      "Offre au moins 200 d’or à {A} en lui annonçant à voix haute que c’est « un gage d’amitié éternelle ».",
      "Tue un de ses héros dans les 5 minutes qui suivent ton cadeau.",
    ],
  },
  {
    "id": "loup-bergerie", "cat": "trahison", "points": 3, "cibles": 1, "role": "nuire",
    "titre": "Le Loup dans la bergerie",
    "recit": "Il t’a confié ses soldats. Quelle touchante naïveté.",
    "objectifs": [
      "Obtiens de {A} le contrôle partagé de ses unités (menu Alliés, F11).",
      "Envoie au moins 6 de ses unités à la mort sous ton commandement, en jurant que c’était « pour la bonne cause ».",
    ],
  },
  {
    "id": "agent-double", "cat": "trahison", "points": 3, "cibles": 2, "min": 4,
    "titre": "L’Agent double",
    "recit": "Servir deux maîtres, c’est toucher deux soldes.",
    "objectifs": [
      "Sois allié en même temps avec {A} et {B} pendant au moins 5 minutes, alors qu’eux ne sont pas alliés entre eux.",
      "Convaincs ensuite l’un des deux de t’aider à attaquer l’autre : vous devez combattre côte à côte dans sa base.",
    ],
  },
  {
    "id": "volte-face", "cat": "trahison", "points": 2, "min": 3,
    "titre": "La Volte-face",
    "recit": "Au cœur de la mêlée, change de bannière.",
    "objectifs": [
      "Pendant une bataille où tu combats aux côtés d’un allié, romps l’alliance en plein combat.",
      "Retourne tes troupes contre lui : il doit perdre un héros ou au moins 6 unités dans cette même bataille.",
    ],
  },
  {
    "id": "faux-serment", "cat": "trahison", "points": 3, "cibles": 1, "role": "nuire",
    "titre": "Le Faux Serment",
    "recit": "Jure sur ton honneur. De toute façon, tu n’en as pas.",
    "objectifs": [
      "Lève-toi et jure solennellement, main sur le cœur : « Jamais je ne lèverai la main sur {A} ! »",
      "Rase ensuite un de ses bâtiments principaux.",
    ],
  },
  {
    "id": "coup-etat", "cat": "trahison", "points": 3, "min": 4,
    "titre": "Le Coup d’État",
    "recit": "Les grandes coalitions finissent toujours au couteau.",
    "objectifs": [
      "Fais partie d’une alliance d’au moins 3 joueurs (toi compris) pendant au moins 5 minutes.",
      "Retourne-toi ensuite contre l’un de ces alliés : tue deux de ses héros ou rase un de ses bâtiments principaux.",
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
    "id": "judas", "cat": "trahison", "points": 3, "cibles": 1, "role": "nuire", "min": 3,
    "titre": "Le Judas",
    "recit": "Trente pièces d’argent, c’était le tarif d’avant l’inflation.",
    "objectifs": [
      "Deviens l’allié de {A}.",
      "Pendant l’alliance, mets aux enchères à voix haute la position de son armée : « Qui m’en donne 150 d’or ? »",
      "Un acheteur doit payer, puis attaquer {A} dans les 5 minutes.",
    ],
  },
  {
    "id": "traitre-annonce", "cat": "trahison", "points": 3, "min": 3,
    "titre": "Le Traître annoncé",
    "recit": "Le plus beau des mensonges, c’est la vérité que personne ne croit.",
    "objectifs": [
      "Avant la 5e minute, annonce à voix haute : « L’un d’entre vous sera trahi par moi. »",
      "Malgré cela, forme une alliance qui dure au moins 5 minutes.",
      "Romps-la et tue un héros de cet ex-allié dans les 3 minutes.",
    ],
  },

  # ---------------------------------------------------------------- Alliance

  {
    "id": "garde-du-corps", "cat": "alliance", "points": 2, "cibles": 1, "role": "proteger", "min": 3,
    "titre": "Le Garde du corps",
    "recit": "Ta lame est à son service. Ta vie aussi, s’il le faut.",
    "objectifs": [
      "Sois l’allié de {A} pendant au moins 10 minutes.",
      "Défends sa base au moins une fois : tes unités doivent y combattre ses assaillants.",
      "{A} doit encore être en jeu à la fin de la partie.",
    ],
  },
  {
    "id": "fidele", "cat": "alliance", "points": 3, "cibles": 1, "role": "proteger", "min": 3,
    "titre": "Fidèle jusqu’à la mort",
    "recit": "Dans un monde de traîtres, la loyauté est la plus folle des stratégies.",
    "objectifs": [
      "Sois allié avec {A} avant la 10e minute et ne romps jamais cette alliance.",
      "Vous devez être tous les deux encore en jeu à la fin de la partie.",
    ],
  },
  {
    "id": "faiseur-de-rois", "cat": "alliance", "points": 3, "cibles": 1, "role": "proteger", "min": 3,
    "titre": "Le Faiseur de rois",
    "recit": "Peu importe qui porte la couronne, tant que c’est toi qui l’as posée.",
    "objectifs": [
      "{A} doit gagner la partie, ou finir dans le camp des vainqueurs.",
      "Tu ne dois jamais attaquer {A}, pas même une seule unité.",
    ],
  },
  {
    "id": "grande-coalition", "cat": "alliance", "points": 2, "min": 4,
    "titre": "La Grande Coalition",
    "recit": "Seul, on va vite. À quatre, on écrase tout.",
    "objectifs": [
      "Lève-toi et appelle à voix haute à une coalition contre un joueur de ton choix.",
      "Au moins 3 joueurs (toi compris) doivent attaquer ce joueur en même temps dans les 5 minutes.",
    ],
  },
  {
    "id": "entremetteur", "cat": "alliance", "points": 2, "cibles": 2, "min": 3,
    "titre": "L’Entremetteur",
    "recit": "Tu as toujours eu le don de rapprocher les cœurs. Et les armées.",
    "objectifs": [
      "Convaincs {A} et {B} de s’allier. Ils doivent le rester au moins 5 minutes.",
      "Célèbre leur union à voix haute : « Par les pouvoirs qui me sont conférés, je vous déclare alliés ! »",
    ],
  },
  {
    "id": "bon-samaritain", "cat": "alliance", "points": 2, "min": 3,
    "titre": "Le Bon Samaritain",
    "recit": "Tendre la main à celui qui tombe, c’est s’acheter un ami pour la vie.",
    "objectifs": [
      "Quand un joueur perd un de ses bâtiments principaux, envoie-lui au moins 300 ressources dans les 2 minutes.",
      "Deviens son allié et reste-le au moins 10 minutes.",
    ],
  },
  {
    "id": "mecene", "cat": "alliance", "points": 1,
    "titre": "Le Mécène",
    "recit": "L’or n’a pas d’odeur. La gratitude, si.",
    "objectifs": [
      "Envoie au total au moins 600 ressources à d’autres joueurs.",
      "Annonce chacun de tes dons dans le chat général, avec emphase.",
    ],
  },
  {
    "id": "freres-armes", "cat": "alliance", "points": 2, "cibles": 1, "role": "proteger", "min": 3,
    "titre": "Frères d’armes",
    "recit": "Le sang versé ensemble scelle plus sûrement que les serments.",
    "objectifs": [
      "Combats aux côtés de {A} dans au moins 2 batailles : vos deux armées attaquent la même cible.",
      "Pendant l’une d’elles, sauve un de ses héros (il doit survivre au combat grâce à toi, selon lui).",
    ],
  },
  {
    "id": "demande-mariage", "cat": "alliance", "points": 2, "cibles": 1, "role": "proteger",
    "titre": "La Demande en mariage",
    "recit": "L’amour, c’est partager sa vision. Et son or.",
    "objectifs": [
      "Mets un genou à terre (pour de vrai) et demande {A} en alliance devant tout le monde.",
      "S’il accepte, restez alliés au moins 10 minutes et partagez la vision.",
      "S’il refuse, il te doit 100 d’or de dédommagement : il doit les payer pour que la quête compte.",
    ],
  },
  {
    "id": "ambassadeur", "cat": "alliance", "points": 2, "min": 4,
    "titre": "L’Ambassadeur",
    "recit": "Tu as serré plus de mains qu’un paysan n’a coupé d’arbres.",
    "objectifs": [
      "Sois allié, à un moment ou un autre, avec au moins 4 joueurs différents.",
      "Aucune de ces alliances ne doit s’être terminée par une attaque de ta part.",
    ],
  },

  # ---------------------------------------------------------------- Chasse

  {
    "id": "vendetta", "cat": "chasse", "points": 2, "cibles": 1, "role": "nuire",
    "titre": "La Vendetta",
    "recit": "Tu ne te souviens plus de l’offense. Seulement de la rancune.",
    "objectifs": [
      "Tue au moins 3 héros de {A} (le même héros plusieurs fois compte).",
      "À chaque fois, annonce à voix haute le score : « {A} : 1, 2, 3… »",
    ],
  },
  {
    "id": "chasseur-primes", "cat": "chasse", "points": 2, "cibles": 1, "role": "nuire", "min": 3,
    "titre": "Le Commanditaire",
    "recit": "Pourquoi se salir les mains quand d’autres le font pour de l’or ?",
    "objectifs": [
      "Annonce à voix haute une prime : « 200 d’or à qui tuera un héros de {A} ! »",
      "Un autre joueur doit tuer un héros de {A}, et tu dois lui payer la prime.",
    ],
  },
  {
    "id": "vautour", "cat": "chasse", "points": 2, "min": 3,
    "titre": "Le Vautour",
    "recit": "Laisse les autres se battre. Ramasse les restes.",
    "objectifs": [
      "Tue au moins 3 héros qui étaient en train de combattre un autre joueur que toi.",
      "Ou rase un bâtiment principal qu’un autre joueur était en train d’attaquer.",
    ],
  },
  {
    "id": "revanche", "cat": "chasse", "points": 2,
    "titre": "La Revanche",
    "recit": "Le premier qui fait couler ton sang signe son arrêt de mort.",
    "objectifs": [
      "Le premier joueur qui tue un de tes héros devient ta cible : désigne-le à voix haute en le pointant du doigt.",
      "Tue ensuite deux de ses héros ou rase un de ses bâtiments principaux.",
    ],
  },
  {
    "id": "regicide", "cat": "chasse", "points": 3, "min": 3,
    "titre": "Le Régicide",
    "recit": "Plus haute est la couronne, plus belle est la chute.",
    "objectifs": [
      "À la 20e minute, demande à voix haute qui a le héros de plus haut niveau : ce joueur devient ta cible.",
      "Rase un de ses bâtiments principaux avant la fin de la partie.",
    ],
  },
  {
    "id": "duel-honneur", "cat": "chasse", "points": 2, "cibles": 1, "role": "nuire",
    "titre": "Le Duel d’honneur",
    "recit": "Héros contre héros, au soleil, devant témoins.",
    "objectifs": [
      "Défie {A} à voix haute en duel de héros, sans aucune unité, à un endroit que tu choisis.",
      "Gagne ce duel. S’il refuse, tue deux de ses héros, par n’importe quel moyen.",
    ],
  },
  {
    "id": "harceleur", "cat": "chasse", "points": 1, "cibles": 1, "role": "nuire",
    "titre": "Le Harceleur",
    "recit": "Pas de bataille rangée. Juste mille petites piqûres.",
    "objectifs": [
      "Tue au moins 15 ouvriers de {A} (péons, paysans, acolytes ou feux follets).",
    ],
  },
  {
    "id": "sans-quartier", "cat": "chasse", "points": 3, "cibles": 1, "role": "nuire",
    "titre": "Pas de quartier",
    "recit": "Il n’y aura pas de traité. Il n’y aura pas de survivant.",
    "objectifs": [
      "Élimine {A} de la partie, ou rase tous ses bâtiments principaux.",
    ],
  },
  {
    "id": "tueur-heros", "cat": "chasse", "points": 3,
    "titre": "Le Tueur de héros",
    "recit": "Les héros aussi saignent. Tu vas le prouver.",
    "objectifs": [
      "Tue au moins 8 héros ennemis au cours de la partie.",
    ],
  },
  {
    "id": "trophees", "cat": "chasse", "points": 2, "min": 4,
    "titre": "Le Chasseur de trophées",
    "recit": "Une tête de chaque couleur, pour orner ton trône.",
    "objectifs": [
      "Tue un héros d’au moins 3 joueurs différents.",
      "Garde une trace : récite ta collection à voix haute au Jugement.",
    ],
  },

  # ---------------------------------------------------------------- Manigance

  {
    "id": "bouc-emissaire", "cat": "manigance", "points": 3, "cibles": 2, "role": "nuire", "min": 3,
    "titre": "Le Bouc émissaire",
    "recit": "Un incendie, deux voisins, et toi qui tiens l’allumette.",
    "objectifs": [
      "Pousse {A} à attaquer {B} : l’un des deux doit perdre un héros ou un bâtiment contre l’autre.",
      "Tu ne dois jamais attaquer {B} toi-même.",
    ],
  },
  {
    "id": "marionnettiste", "cat": "manigance", "points": 3, "cibles": 1, "min": 3,
    "titre": "Le Marionnettiste",
    "recit": "Il croit décider. Toi, tu tires les fils.",
    "objectifs": [
      "Convaincs {A} de rompre une alliance avec un autre joueur.",
      "Puis convaincs-le de s’allier avec toi.",
    ],
  },
  {
    "id": "bluffeur", "cat": "manigance", "points": 2,
    "titre": "Le Bluffeur",
    "recit": "Le meilleur endroit pour cacher un secret, c’est sous un faux secret.",
    "objectifs": [
      "Avant la 10e minute, annonce à voix haute ta « quête secrète » : une fausse, inventée mais crédible.",
      "Agis au moins une fois de façon cohérente avec ta fausse quête.",
      "Au Jugement, avant que ton sceau soit brisé, chacun devine ta vraie catégorie : personne ne doit trouver.",
    ],
  },
  {
    "id": "espion", "cat": "manigance", "points": 2, "cibles": 1,
    "titre": "L’Espion",
    "recit": "Voir sans être vu. Savoir sans rien dire.",
    "objectifs": [
      "Obtiens la vision partagée de {A} et garde-la au moins 10 minutes.",
      "Pendant ce temps, révèle à voix haute à un autre joueur un renseignement précis sur {A}.",
    ],
  },
  {
    "id": "corrupteur", "cat": "manigance", "points": 2, "cibles": 1, "min": 3,
    "titre": "Le Corrupteur",
    "recit": "Tout homme a son prix. Le sien est raisonnable.",
    "objectifs": [
      "Paie {A} (au moins 200 d’or) pour qu’il attaque le joueur de ton choix.",
      "Il doit mener l’attaque dans les 5 minutes qui suivent le paiement.",
    ],
  },
  {
    "id": "rumeur", "cat": "manigance", "points": 2, "cibles": 1, "role": "nuire", "min": 3,
    "titre": "La Rumeur",
    "recit": "Une calomnie fait le tour d’Azeroth pendant que la vérité met ses bottes.",
    "objectifs": [
      "Annonce à voix haute que tu as « des preuves » que {A} prépare une trahison.",
      "Au moins un de ses alliés doit rompre son alliance avec lui dans les 10 minutes.",
    ],
  },
  {
    "id": "colombe", "cat": "manigance", "points": 2, "min": 3,
    "titre": "La Colombe",
    "recit": "Tu prêches la paix. Surtout quand la guerre arrange tes ennemis.",
    "objectifs": [
      "Lève-toi et proclame une trêve de 3 minutes entre deux joueurs qui se battent.",
      "Ils doivent l’accepter à voix haute et la respecter jusqu’au bout.",
    ],
  },
  {
    "id": "confesseur", "cat": "manigance", "points": 2, "min": 3,
    "titre": "Le Confesseur",
    "recit": "Les secrets pèsent lourd. Tu proposes de les porter.",
    "objectifs": [
      "Convaincs un autre joueur de te révéler sa quête principale.",
      "Au Jugement, cite-la avant que son sceau soit brisé : si tu as raison, ta quête est accomplie.",
    ],
  },
  {
    "id": "ermite", "cat": "manigance", "points": 2,
    "titre": "L’Ermite",
    "recit": "Les querelles des autres ne te regardent pas.",
    "objectifs": [
      "Ne forme aucune alliance de toute la partie, malgré toutes les offres.",
      "Sois encore en jeu à la 30e minute.",
    ],
  },
  {
    "id": "fausse-mort", "cat": "manigance", "points": 2,
    "titre": "La Fausse Agonie",
    "recit": "Rien n’attendrit un cœur comme un ennemi à genoux. Rien ne le surprend comme un ennemi qui se relève.",
    "objectifs": [
      "Joue la comédie : supplie à voix haute qu’on t’aide, tu serais « au bord de l’élimination ».",
      "Reçois au moins 300 ressources des autres joueurs après ta supplique.",
      "Rase ensuite un bâtiment d’un de tes généreux donateurs.",
    ],
  },
  {
    "id": "usurier", "cat": "manigance", "points": 2, "dette": 2,
    "titre": "L’Usurier",
    "recit": "Prêter, c’est donner. Avec intérêts.",
    "objectifs": [
      "Prête au moins 300 d’or à un joueur, en annonçant le contrat à voix haute : il te rendra 400 avant la fin de la partie, sinon il perdra 2 points.",
      "S’il te rembourse au moins 400, ta quête est accomplie.",
      "S’il ne rembourse pas, tu ne gagnes rien, mais au Jugement tu désignes ton débiteur : il perd 2 points.",
    ],
  },
  {
    "id": "parrain", "cat": "manigance", "points": 3, "min": 3,
    "titre": "Le Parrain",
    "recit": "Belle base. Ce serait dommage qu’il lui arrive malheur.",
    "objectifs": [
      "Propose ta « protection » à voix haute, contre un loyer.",
      "Au moins 2 joueurs différents doivent te payer chacun au moins 100 d’or pour cette protection.",
      "Tu ne dois attaquer aucun de tes clients tant qu’ils paient.",
    ],
  },
  {
    "id": "faux-prophete", "cat": "manigance", "points": 2, "min": 3,
    "titre": "Le Prophète",
    "recit": "L’avenir appartient à ceux qui le prédisent… et qui l’aident un peu.",
    "objectifs": [
      "Fais au moins 3 prophéties à voix haute sur la partie (« Bleu tombera avant la 20e minute ! »).",
      "Au moins 2 d’entre elles doivent se réaliser.",
    ],
  },
  {
    "id": "conseiller", "cat": "manigance", "points": 1, "cibles": 1, "role": "proteger",
    "titre": "Le Conseiller de l’ombre",
    "recit": "Les rois passent. Les conseillers restent.",
    "objectifs": [
      "Donne au moins 3 conseils stratégiques à {A}, à voix haute, au cours de la partie.",
      "Au Jugement, {A} doit reconnaître qu’il en a suivi au moins un.",
    ],
  },

  # ---------------------------------------------------------------- Pactes secrets (deux joueurs, la même quête)

  {
    "id": "pacte-sang", "cat": "pacte", "points": 3, "duo": true, "min": 4,
    "titre": "Le Pacte de sang",
    "recit": "Deux lames, un seul serment. Personne ne doit savoir.",
    "objectifs": [
      "Ne vous attaquez jamais, {P} et toi, et ne révélez pas votre pacte avant la 15e minute.",
      "Ensemble, rasez au moins un bâtiment principal ennemi.",
    ],
  },
  {
    "id": "jumeaux", "cat": "pacte", "points": 3, "duo": true, "min": 4,
    "titre": "Les Faux Ennemis",
    "recit": "Pour mieux tromper le monde, faites-lui croire que vous vous haïssez.",
    "objectifs": [
      "Jusqu’à la 15e minute, {P} et toi jouez les ennemis jurés : au moins une dispute publique à voix haute.",
      "Ensuite, alliez-vous soudainement et attaquez ensemble un troisième joueur.",
    ],
  },
  {
    "id": "rivaux", "cat": "pacte", "points": 3, "duo": true, "min": 4,
    "titre": "Les Rivaux éternels",
    "recit": "Vous avez la même quête. Un seul la réussira.",
    "objectifs": [
      "{P} a exactement la même quête que toi : celui de vous deux qui tue le plus de héros ennemis la réussit, l’autre échoue.",
      "Vous ne pouvez pas vous attaquer avant la 20e minute.",
    ],
  },
  {
    "id": "bourse", "cat": "pacte", "points": 2, "duo": true, "min": 4,
    "titre": "La Bourse commune",
    "recit": "Ce qui est à toi est à lui. Et réciproquement.",
    "objectifs": [
      "Échangez au moins 800 ressources au total entre {P} et toi.",
      "Ne soyez jamais en guerre l’un contre l’autre.",
    ],
  },
  {
    "id": "complices", "cat": "pacte", "points": 3, "duo": true, "min": 4,
    "titre": "Les Complices",
    "recit": "Un mot de passe, un regard, et le piège se referme.",
    "objectifs": [
      "Convenez en secret, {P} et toi, d’un mot de code.",
      "Un jour, criez-le ensemble à voix haute, puis attaquez ensemble un même joueur dans les 2 minutes.",
    ],
  },
  {
    "id": "secret-partage", "cat": "pacte", "points": 2, "duo": true, "min": 4,
    "titre": "Le Secret partagé",
    "recit": "Un secret à deux est un secret. À trois, c’est une rumeur.",
    "objectifs": [
      "{P} et toi devez être encore en jeu tous les deux à la fin de la partie.",
      "Au Jugement, avant votre sceau, chacun doit deviner votre partenaire : personne ne doit trouver.",
    ],
  },
  {
    "id": "pacte-traitre", "cat": "pacte", "points": 3, "duo": true, "min": 4,
    "titre": "Le Pacte des traîtres",
    "recit": "Vous vous faites confiance. C’est bien là le problème.",
    "objectifs": [
      "Alliez-vous, {P} et toi, avant la 10e minute.",
      "Le premier de vous deux qui trahit l’autre (rompre puis tuer un de ses héros) réussit seul la quête.",
      "Si personne ne trahit, vous la réussissez tous les deux.",
    ],
  },

  # ---------------------------------------------------------------- Défis (quête secondaire)

  {
    "id": "heros-taverne", "cat": "defi", "points": 1,
    "titre": "Le Héros de taverne",
    "recit": "Les meilleurs héros se recrutent entre deux chopes.",
    "objectifs": ["Recrute un héros de la taverne et fais-le monter au niveau 5."],
  },
  {
    "id": "paysan-heroique", "cat": "defi", "points": 2,
    "titre": "Le Paysan héroïque",
    "recit": "Il n’avait qu’une pioche. Ça a suffi.",
    "objectifs": ["Un de tes ouvriers doit porter le coup fatal à un héros ennemi.", "Célèbre l’exploit à voix haute en nommant ton ouvrier."],
  },
  {
    "id": "poete-funebre", "cat": "defi", "points": 1,
    "titre": "Le Poète funèbre",
    "recit": "Chaque héros mérite une oraison. Même les tiens.",
    "objectifs": ["Chaque fois qu’un de tes héros meurt, déclame à voix haute un poème de deux vers en son honneur.", "Au moins 2 poèmes."],
  },
  {
    "id": "heraut", "cat": "defi", "points": 1,
    "titre": "Le Héraut",
    "recit": "Une attaque sans annonce, c’est une attaque sans panache.",
    "objectifs": ["Avant chacune de tes attaques contre un joueur, annonce-la à voix haute par une phrase épique.", "Au moins 3 annonces."],
  },
  {
    "id": "nettoyeur", "cat": "defi", "points": 1,
    "titre": "Le Nettoyeur",
    "recit": "Ces monstres ne vont pas se chasser tout seuls.",
    "objectifs": ["Nettoie au moins 8 camps de monstres neutres."],
  },
  {
    "id": "maitre-ciel", "cat": "defi", "points": 2,
    "titre": "Le Maître du ciel",
    "recit": "Pourquoi marcher quand on peut voler ?",
    "objectifs": ["Possède au moins 10 unités volantes en même temps."],
  },
  {
    "id": "paranoiaque", "cat": "defi", "points": 1,
    "titre": "Le Bâtisseur paranoïaque",
    "recit": "Ce n’est pas de la peur. C’est de la prévoyance.",
    "objectifs": ["Construis au moins 8 tours défensives."],
  },
  {
    "id": "expansionniste", "cat": "defi", "points": 2,
    "titre": "L’Expansionniste",
    "recit": "Une mine, c’est un village. Trois, c’est un empire.",
    "objectifs": ["Exploite au moins 3 mines d’or en même temps."],
  },
  {
    "id": "demolisseur", "cat": "defi", "points": 2,
    "titre": "Le Démolisseur",
    "recit": "Tu ne construis rien. Tu démolis tout.",
    "objectifs": ["Rase au moins 10 bâtiments ennemis."],
  },
  {
    "id": "champion", "cat": "defi", "points": 2,
    "titre": "Le Champion",
    "recit": "Un seul héros, mais quel héros.",
    "objectifs": ["Fais monter un héros au niveau 10."],
  },
  {
    "id": "immortel", "cat": "defi", "points": 2,
    "titre": "L’Immortel",
    "recit": "La mort ? Connais pas.",
    "objectifs": ["Aucun de tes héros ne doit mourir avant la 20e minute."],
  },
  {
    "id": "collectionneur", "cat": "defi", "points": 1,
    "titre": "Le Collectionneur",
    "recit": "Six emplacements. Six trésors.",
    "objectifs": ["Remplis les 6 emplacements d’objets d’un de tes héros.", "Fais-en l’inventaire à voix haute, comme un marchand qui vante sa marchandise."],
  },
  {
    "id": "meteorologue", "cat": "defi", "points": 1,
    "titre": "Le Crieur des heures",
    "recit": "Oyez, oyez ! Le soleil se lève sur Azeroth !",
    "objectifs": ["Annonce à voix haute au moins 4 levers de soleil ou tombées de la nuit, avec une formule de crieur public."],
  },
  {
    "id": "squatteur", "cat": "defi", "points": 2,
    "titre": "Le Squatteur",
    "recit": "Ta base est jolie. Je m’installe.",
    "objectifs": ["Construis un bâtiment dans la base d’un ennemi, à portée de vue de son bâtiment principal.", "Il doit tenir au moins 2 minutes."],
  },
  {
    "id": "comedien", "cat": "defi", "points": 1,
    "titre": "Le Comédien",
    "recit": "« Travail, travail ! » Tu as ça dans le sang.",
    "objectifs": ["Au moins 5 fois dans la partie, réponds à quelqu’un par une réplique d’unité de Warcraft (« Prêt à servir », « Pour la Horde ! »…)."],
  },
  {
    "id": "cri-de-guerre", "cat": "defi", "points": 1,
    "titre": "Le Cri de guerre",
    "recit": "Un bon hurlement vaut une armure.",
    "objectifs": ["Avant au moins 3 grandes batailles, pousse un vrai cri de guerre que toute la salle entend."],
  },
  {
    "id": "tresorier", "cat": "defi", "points": 2,
    "titre": "Le Trésorier",
    "recit": "Pourquoi dépenser quand on peut contempler ?",
    "objectifs": ["Aie au moins 3 000 d’or en réserve en même temps, et montre-le à un témoin."],
  },
  {
    "id": "patient", "cat": "defi", "points": 1,
    "titre": "Le Patient",
    "recit": "Rien ne sert de courir.",
    "objectifs": ["N’attaque aucun joueur avant la 12e minute (les monstres neutres sont permis)."],
  },
  {
    "id": "eclaireur", "cat": "defi", "points": 1,
    "titre": "L’Éclaireur",
    "recit": "Connaître le terrain, c’est déjà gagner.",
    "objectifs": ["Avant la 6e minute, repère la base de chaque autre joueur.", "Annonce à voix haute chaque base trouvée."],
  },
  {
    "id": "troubadour", "cat": "defi", "points": 2,
    "titre": "Le Troubadour",
    "recit": "Les exploits ne valent rien sans quelqu’un pour les chanter.",
    "objectifs": ["Chante (pour de vrai, au moins quatre vers) une chanson de taverne de ton invention qui raconte la partie en cours.", "Elle doit citer au moins deux autres joueurs."],
  },
  {
    "id": "mendiant", "cat": "defi", "points": 1, "min": 3,
    "titre": "Le Mendiant",
    "recit": "Une petite pièce pour un pauvre seigneur de guerre ?",
    "objectifs": ["Mendie à voix haute, avec talent.", "Obtiens au moins 300 ressources de dons."],
  },
  {
    "id": "architecte", "cat": "defi", "points": 1,
    "titre": "L’Architecte",
    "recit": "Chaque bâtiment a sa place. Tu les veux tous.",
    "objectifs": ["Construis au moins un exemplaire de chaque bâtiment de ta race."],
  },
  {
    "id": "forteresse", "cat": "defi", "points": 2,
    "titre": "La Forteresse imprenable",
    "recit": "Ils viendront. Ils échoueront.",
    "objectifs": ["Ton bâtiment principal de départ ne doit jamais tomber.", "Il doit atteindre son troisième niveau."],
  },
  {
    "id": "legende", "cat": "defi", "points": 2, "min": 3,
    "titre": "La Légende",
    "recit": "On chantera ton nom dans toutes les tavernes.",
    "objectifs": ["À la fin de la partie, ton héros doit être celui de plus haut niveau (comparez au Jugement)."],
  },
  {
    "id": "kamikaze", "cat": "defi", "points": 1,
    "titre": "Le Kamikaze",
    "recit": "Une belle mort vaut mieux qu’une longue vie.",
    "objectifs": ["Détruis au moins un bâtiment au cœur d’une base ennemie avec ton héros, qui doit mourir sur place.", "Crie ses dernières paroles à voix haute."],
  },
  {
    "id": "cadeau", "cat": "defi", "points": 1,
    "titre": "Le Cadeau",
    "recit": "Un objet offert, une dette contractée.",
    "objectifs": ["Offre un objet à un autre joueur : pose-le devant un de ses héros, qui doit le ramasser."],
  },
  {
    "id": "oeil-partage", "cat": "defi", "points": 2, "min": 4,
    "titre": "L’Œil partagé",
    "recit": "Tu vois tout. Tu sais tout.",
    "objectifs": ["Obtiens la vision partagée d’au moins 3 joueurs en même temps."],
  },
  {
    "id": "commentateur", "cat": "defi", "points": 1, "min": 3,
    "titre": "Le Commentateur",
    "recit": "Et c’est un carnage, mesdames et messieurs !",
    "objectifs": ["Commente à voix haute une bataille entre deux autres joueurs, comme un match, pendant au moins 30 secondes."],
  },
  {
    "id": "crieur", "cat": "defi", "points": 1,
    "titre": "Le Crieur public",
    "recit": "Les nouvelles du front, fraîches du jour !",
    "objectifs": ["À la 10e, à la 20e et à la 30e minute, annonce à voix haute qui domine la partie, selon toi."],
  },
  {
    "id": "mauvais-perdant", "cat": "defi", "points": 1, "min": 3,
    "titre": "Le Mauvais Perdant",
    "recit": "Ce n’est jamais ta faute.",
    "objectifs": ["Chaque fois que tu perds un bâtiment, accuse à voix haute un joueur innocent (pas celui qui t’a attaqué).", "Au moins 3 accusations."],
  },
  {
    "id": "livreur", "cat": "defi", "points": 1, "min": 4,
    "titre": "Le Livreur",
    "recit": "Or, bois, colis express. Livraison garantie.",
    "objectifs": ["Propose à voix haute tes services de livreur.", "Livre au moins 100 ressources à 3 joueurs différents qui t’en font la demande."],
  },
  {
    "id": "moine", "cat": "defi", "points": 2,
    "titre": "Le Moine silencieux",
    "recit": "Le silence est d’or. Les autres, de plomb.",
    "objectifs": ["Ne prononce pas un mot à voix haute pendant 10 minutes d’affilée (écrire dans le chat reste permis).", "Annonce le début de ton silence par un geste solennel."],
  },
  {
    "id": "imitateur", "cat": "defi", "points": 2, "min": 3,
    "titre": "L’Imitateur",
    "recit": "Imiter, c’est la forme la plus sincère de la moquerie.",
    "objectifs": ["Choisis en secret un autre joueur et imite sa façon de parler pendant au moins une minute.", "Au Jugement, la majorité doit deviner qui tu imitais."],
  },
  {
    "id": "joueur-des", "cat": "defi", "points": 1,
    "titre": "Le Joueur de dés",
    "recit": "Le destin choisit ta race. Tu choisis ta gloire.",
    "objectifs": ["Choisis la race « Aléatoire » dans le salon de Warcraft III.", "Annonce ta race à voix haute dès qu’elle apparaît, avec un cri de joie ou de désespoir."],
  },
  {
    "id": "raseur", "cat": "defi", "points": 2,
    "titre": "Le Rasoir",
    "recit": "Le cœur d’une base, c’est son bâtiment principal.",
    "objectifs": ["Rase au moins 2 bâtiments principaux ennemis."],
  },
  {
    "id": "mercenaire", "cat": "defi", "points": 1,
    "titre": "Le Mercenaire",
    "recit": "L’or achète des épées. Les épées achètent de l’or.",
    "objectifs": ["Recrute au moins 5 unités dans des camps de mercenaires."],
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
