## Warcraft III : quêtes et coups du destin.
## {A} et {B} : joueurs tirés au sort ; {P} : partenaire d’un pacte ; {X}, {Y} : joueurs visés par le destin.
## role "nuire" : la cible est menacée ; les quêtes "proteger" visent de préférence un joueur menacé.
## duo : la même quête est donnée à deux joueurs liés par un pacte.
## <a|b|c> : texte pour débutant, confirmé ou expert ; un objectif vide pour un niveau disparaît.
## Destin : duree en minutes ; revele dévoile la catégorie de la quête de {X} ; secret = ordre privé pour {X}.
extends RefCounted

const CATEGORIES = {
  "trahison": { "nom": "Trahison", "icone": "dague" },
  "alliance": { "nom": "Alliance", "icone": "anneaux" },
  "chasse": { "nom": "Chasse", "icone": "epees" },
  "manigance": { "nom": "Manigance", "icone": "oeil" },
  "pacte": { "nom": "Pacte secret", "icone": "goutte" },
  "defi": { "nom": "Défi", "icone": "etoile" },
}

const QUETES = [

  # Toutes les quêtes se jouent dans les 10 à 15 premières minutes : aucune ne demande de survivre longtemps.

  # ---------------------------------------------------------------- Trahison

  {
    "id": "poignard", "cat": "trahison", "points": 2, "cibles": 1, "role": "nuire",
    "titre": "Le Poignard dans le dos",
    "recit": "On ne frappe jamais aussi bien que ceux qui vous tournent le dos.",
    "objectifs": [
      "Allie-toi avec {A}.",
      "Romps l’alliance et tue son héros ou <3|5|10> de ses unités, puis lance-lui : « Rien de personnel, {A}. »",
    ],
  },
  {
    "id": "baiser-empoisonne", "cat": "trahison", "points": 2, "cibles": 1, "role": "nuire",
    "titre": "Le Baiser empoisonné",
    "recit": "Un présent ouvre toutes les portes… et endort toutes les méfiances.",
    "objectifs": [
      "Offre <50|100|200> d’or à {A} en annonçant à voix haute : « Un gage d’amitié éternelle. »",
      "Attaque-le dans les 3 minutes qui suivent ton cadeau.",
    ],
  },
  {
    "id": "loup-bergerie", "cat": "trahison", "points": 3, "cibles": 1, "role": "nuire",
    "titre": "Le Loup dans la bergerie",
    "recit": "Il t’a confié ses soldats. Quelle touchante naïveté.",
    "objectifs": [
      "Obtiens de {A} le contrôle partagé de ses unités (menu Alliés, F11).",
      "Envoie <2|3|6> de ses unités à une mort certaine en criant : « Pour la bonne cause ! »",
    ],
  },
  {
    "id": "agent-double", "cat": "trahison", "points": 3, "cibles": 2, "min": 4,
    "titre": "L’Agent double",
    "recit": "Servir deux maîtres, c’est toucher deux soldes.",
    "objectifs": [
      "Sois allié en même temps avec {A} et {B}.",
      "Pousse l’un des deux à attaquer l’autre pendant que tu es encore allié aux deux.",
      "<||Au moment du choc, abandonne les deux et attaque le plus affaibli.>",
    ],
  },
  {
    "id": "volte-face", "cat": "trahison", "points": 2, "min": 3,
    "titre": "La Volte-face",
    "recit": "Au cœur de la mêlée, change de bannière.",
    "objectifs": [
      "Pendant une bataille aux côtés d’un allié, romps l’alliance en plein combat et retourne tes troupes contre lui.",
      "Crie « Surprise ! » au moment où tu frappes.",
      "<||Tue au moins 3 de ses unités avant qu’il ne batte en retraite.>",
    ],
  },
  {
    "id": "faux-serment", "cat": "trahison", "points": 2, "cibles": 1, "role": "nuire",
    "titre": "Le Faux Serment",
    "recit": "Jure sur ton honneur. De toute façon, tu n’en as pas.",
    "objectifs": [
      "Lève-toi et jure, main sur le cœur : « Jamais je ne lèverai la main sur {A} ! »",
      "Dans les <8|5|5> minutes, détruis <un|un|deux> de ses bâtiments.",
    ],
  },
  {
    "id": "traitre-annonce", "cat": "trahison", "points": 2, "min": 3,
    "titre": "Le Traître annoncé",
    "recit": "Le plus beau des mensonges, c’est la vérité que personne ne croit.",
    "objectifs": [
      "Annonce à voix haute : « L’un d’entre vous sera trahi par moi. »",
      "Trouve quand même un allié, puis attaque-le.",
      "<||Ton allié doit avoir dit à voix haute qu’il te fait confiance.>",
    ],
  },
  {
    "id": "judas", "cat": "trahison", "points": 2, "cibles": 1, "role": "nuire", "min": 3,
    "titre": "Le Judas",
    "recit": "Trente pièces d’argent, c’était le tarif d’avant l’inflation.",
    "objectifs": [
      "Deviens l’allié de {A}.",
      "Mets aux enchères à voix haute la position de son armée : « Qui m’en donne <50|100|200> d’or ? » Un joueur doit payer.",
    ],
  },
  {
    "id": "cheval-troie", "cat": "trahison", "points": 2, "cibles": 1, "role": "nuire",
    "titre": "Le Cheval de Troie",
    "recit": "Un ambassadeur, quelle charmante attention. Il a même apporté sa hache.",
    "objectifs": [
      "Annonce à {A} que tu lui envoies un « ambassadeur de paix », et fais entrer une de tes unités dans sa base.",
      "Une fois sur place, ton ambassadeur doit attaquer un de ses bâtiments ou de ses ouvriers.",
      "<||Ton ambassadeur doit repartir vivant.>",
    ],
  },
  {
    "id": "traitre-repenti", "cat": "trahison", "points": 3,
    "titre": "Le Traître repenti",
    "recit": "Pardonner, c’est divin. Se faire pardonner, c’est un art.",
    "objectifs": [
      "Trahis un allié : romps l’alliance et attaque-le.",
      "Puis demande-lui pardon à genoux, pour de vrai : il doit accepter de redevenir ton allié.",
      "<||Puis trahis-le une seconde fois.>",
    ],
  },
  {
    "id": "mutinerie", "cat": "trahison", "points": 3, "min": 4,
    "titre": "La Mutinerie",
    "recit": "Les grandes coalitions finissent toujours au couteau.",
    "objectifs": [
      "Fais partie d’une alliance d’au moins 3 joueurs.",
      "Convaincs un autre membre de trahir avec toi un troisième : attaquez-le ensemble.",
      "<||Votre victime doit perdre un héros ou un bâtiment dans l’attaque.>",
    ],
  },

  # ---------------------------------------------------------------- Alliance

  {
    "id": "garde-du-corps", "cat": "alliance", "points": 2, "cibles": 1, "role": "proteger", "min": 3,
    "titre": "Le Garde du corps",
    "recit": "Ta lame est à son service.",
    "objectifs": [
      "Proclame à voix haute : « Qui touche à {A} aura affaire à moi ! »",
      "Quand {A} se fait attaquer, envoie tes troupes combattre ses assaillants.",
      "<||Recommence lors d’une deuxième attaque contre {A}.>",
    ],
  },
  {
    "id": "serment-amitie", "cat": "alliance", "points": 1, "cibles": 1, "role": "proteger",
    "titre": "Le Serment d’amitié",
    "recit": "Une poignée de main, un sac d’or, et c’est pour la vie. Enfin, presque.",
    "objectifs": [
      "Allie-toi avec {A}.",
      "Échangez un cadeau : chacun envoie au moins <50|100|200> ressources à l’autre.",
    ],
  },
  {
    "id": "faiseur-de-rois", "cat": "alliance", "points": 2, "cibles": 1, "role": "proteger", "min": 3,
    "titre": "Le Faiseur de rois",
    "recit": "Peu importe qui porte la couronne, tant que c’est toi qui l’as posée.",
    "objectifs": [
      "Aide {A} à détruire <un bâtiment ennemi|un bâtiment ennemi|deux bâtiments ennemis> : vos troupes doivent attaquer ensemble.",
      "Proclame ensuite : « Inclinez-vous devant {A}, mon champion ! »",
    ],
  },
  {
    "id": "grande-coalition", "cat": "alliance", "points": 2, "min": 4,
    "titre": "La Grande Coalition",
    "recit": "Seul, on va vite. À quatre, on écrase tout.",
    "objectifs": [
      "Lève-toi et appelle à une coalition contre un joueur de ton choix.",
      "Dans les 5 minutes, au moins <2|3|3> joueurs (toi compris) doivent l’attaquer en même temps.",
      "<||Votre cible doit perdre un bâtiment.>",
    ],
  },
  {
    "id": "entremetteur", "cat": "alliance", "points": 2, "cibles": 2, "min": 3,
    "titre": "L’Entremetteur",
    "recit": "Tu as toujours eu le don de rapprocher les cœurs. Et les armées.",
    "objectifs": [
      "Convaincs {A} et {B} de s’allier.",
      "Célèbre leur union à voix haute : « Par les pouvoirs qui me sont conférés, je vous déclare alliés ! »",
      "<||Leur alliance doit tenir au moins 5 minutes.>",
    ],
  },
  {
    "id": "bon-samaritain", "cat": "alliance", "points": 1, "min": 3,
    "titre": "Le Bon Samaritain",
    "recit": "Tendre la main à celui qui tombe, c’est s’acheter un ami.",
    "objectifs": [
      "Quand un joueur perd son héros ou un bâtiment, envoie-lui <50|150|300> ressources dans la minute.",
      "Il doit te remercier à voix haute.",
    ],
  },
  {
    "id": "mecene", "cat": "alliance", "points": 1,
    "titre": "Le Mécène",
    "recit": "L’or n’a pas d’odeur. La gratitude, si.",
    "objectifs": [
      "Envoie au total <150|300|600> ressources à d’autres joueurs.",
      "Annonce chaque don avec emphase : « Le grand mécène offre… »",
    ],
  },
  {
    "id": "freres-armes", "cat": "alliance", "points": 1, "cibles": 1, "role": "proteger",
    "titre": "Frères d’armes",
    "recit": "Le sang versé ensemble scelle plus sûrement que les serments.",
    "objectifs": [
      "Combats aux côtés de {A} : vos deux armées attaquent la même cible (un joueur ou un camp de monstres).",
      "Après la bataille, checkez-vous pour de vrai.",
      "<||Vous devez gagner la bataille.>",
    ],
  },
  {
    "id": "demande-mariage", "cat": "alliance", "points": 2, "cibles": 1, "role": "proteger",
    "titre": "La Demande en mariage",
    "recit": "L’amour, c’est partager sa vision. Et son or.",
    "objectifs": [
      "Mets un genou à terre, pour de vrai, et demande {A} en alliance devant tout le monde.",
      "S’il accepte, partagez la vision. S’il refuse, il te doit 100 d’or de dédommagement, et doit les payer.",
      "<||Prononce des vœux d’au moins trois phrases, sans rire.>",
    ],
  },
  {
    "id": "ambassadeur", "cat": "alliance", "points": 2, "min": 4,
    "titre": "L’Ambassadeur",
    "recit": "Tu as serré plus de mains qu’un paysan n’a coupé d’arbres.",
    "objectifs": [
      "Sois allié, à un moment ou un autre, avec <2|3|3> joueurs différents.",
      "<||Dont deux en même temps.>",
    ],
  },
  {
    "id": "banquet", "cat": "alliance", "points": 1,
    "titre": "Le Banquet",
    "recit": "Rien ne vaut un bon repas pour faire tomber les armes.",
    "objectifs": [
      "Invite à voix haute un joueur à « dîner » : son héros doit venir dans ta base.",
      "Offre-lui un objet ou <50|100|200> d’or, et laisse-le repartir sain et sauf.",
    ],
  },

  # ---------------------------------------------------------------- Chasse

  {
    "id": "vendetta", "cat": "chasse", "points": 2, "cibles": 1, "role": "nuire",
    "titre": "La Vendetta",
    "recit": "Tu ne te souviens plus de l’offense. Seulement de la rancune.",
    "objectifs": [
      "Tue <une|2|3> fois un héros de {A} (toujours le même, ça compte).",
      "À chaque fois, annonce le score à voix haute : « Et de un ! »",
    ],
  },
  {
    "id": "chasseur-primes", "cat": "chasse", "points": 2, "cibles": 1, "role": "nuire", "min": 3,
    "titre": "Le Commanditaire",
    "recit": "Pourquoi se salir les mains quand d’autres le font pour de l’or ?",
    "objectifs": [
      "Annonce une prime : « <50|100|200> d’or à qui tuera le héros de {A} ! »",
      "Un autre joueur doit tuer un héros de {A}, et tu dois lui payer la prime.",
    ],
  },
  {
    "id": "vautour", "cat": "chasse", "points": 2, "min": 3,
    "titre": "Le Vautour",
    "recit": "Laisse les autres se battre. Ramasse les restes.",
    "objectifs": [
      "Tue un héros ou détruis un bâtiment qu’un autre joueur était en train d’attaquer.",
      "Remercie-le à voix haute pour « le travail préparatoire ».",
      "<||Fais-le deux fois.>",
    ],
  },
  {
    "id": "revanche", "cat": "chasse", "points": 1,
    "titre": "La Revanche",
    "recit": "Le premier qui te cherche te trouve.",
    "objectifs": [
      "Le premier joueur qui attaque tes unités devient ta cible : pointe-le du doigt en criant « Vengeance ! »",
      "<Tue 5 de ses unités|Tue son héros ou détruis un de ses bâtiments|Tue son héros et détruis un de ses bâtiments>.",
    ],
  },
  {
    "id": "regicide", "cat": "chasse", "points": 2, "min": 3,
    "titre": "Le Régicide",
    "recit": "Plus haute est la couronne, plus belle est la chute.",
    "objectifs": [
      "Demande à voix haute qui a le héros de plus haut niveau.",
      "<Participe à sa mise à mort : une attaque à plusieurs compte|Tue ce héros|Tue ce héros sans l’aide d’un allié>.",
    ],
  },
  {
    "id": "duel-honneur", "cat": "chasse", "points": 2, "cibles": 1, "role": "nuire",
    "titre": "Le Duel d’honneur",
    "recit": "Héros contre héros, au soleil, devant témoins.",
    "objectifs": [
      "Défie {A} à voix haute en duel de héros, sans aucune unité.",
      "<Tiens au moins 20 secondes|Gagne le duel|Gagne le duel sans potion>. S’il refuse, tue son héros n’importe comment, en criant « Lâche ! »",
    ],
  },
  {
    "id": "harceleur", "cat": "chasse", "points": 1, "cibles": 1, "role": "nuire",
    "titre": "Le Harceleur",
    "recit": "Pas de bataille rangée. Juste mille petites piqûres.",
    "objectifs": [
      "Tue <3|5|10> ouvriers de {A} (péons, paysans, acolytes ou feux follets).",
    ],
  },
  {
    "id": "tueur-heros", "cat": "chasse", "points": 2,
    "titre": "Le Tueur de héros",
    "recit": "Les héros aussi saignent. Tu vas le prouver.",
    "objectifs": [
      "Tue <un héros ennemi|3 héros ennemis|5 héros ennemis>.",
    ],
  },
  {
    "id": "trophees", "cat": "chasse", "points": 2, "min": 4,
    "titre": "Le Chasseur de trophées",
    "recit": "Une tête de chaque couleur, pour orner ton trône.",
    "objectifs": [
      "Tue un héros <d’un joueur de ton choix|de 2 joueurs différents|de 3 joueurs différents>.",
      "Au Jugement, présente ta collection comme un musée.",
    ],
  },
  {
    "id": "braconnier", "cat": "chasse", "points": 1, "cibles": 1, "role": "nuire",
    "titre": "Le Braconnier",
    "recit": "Il a fait tout le travail. Toi, tu prends l’expérience.",
    "objectifs": [
      "Pendant que {A} attaque un camp de monstres neutres, vole-lui le dernier monstre.",
      "Dis-lui « Merci ! » à voix haute.",
      "<||Fais-le deux fois.>",
    ],
  },
  {
    "id": "raid-eclair", "cat": "chasse", "points": 2, "cibles": 1, "role": "nuire",
    "titre": "Le Raid éclair",
    "recit": "Un coup, un seul, mais au bon endroit.",
    "objectifs": [
      "Préviens à voix haute : « {A}, j’arrive ! »",
      "Dans les <5|3|3> minutes, détruis <un bâtiment|un bâtiment|deux bâtiments> dans sa base.",
    ],
  },

  # ---------------------------------------------------------------- Manigance

  {
    "id": "bouc-emissaire", "cat": "manigance", "points": 2, "cibles": 2, "role": "nuire", "min": 3,
    "titre": "Le Bouc émissaire",
    "recit": "Un incendie, deux voisins, et toi qui tiens l’allumette.",
    "objectifs": [
      "Pousse {A} à attaquer {B}, sans jamais attaquer {B} toi-même.",
      "<||Au Jugement, {A} doit jurer que l’idée venait de lui.>",
    ],
  },
  {
    "id": "marionnettiste", "cat": "manigance", "points": 2, "cibles": 1, "min": 3,
    "titre": "Le Marionnettiste",
    "recit": "Il croit décider. Toi, tu tires les fils.",
    "objectifs": [
      "Convaincs {A} de rompre une alliance avec un autre joueur.",
      "Puis convaincs-le de s’allier avec toi.",
      "<||Tout doit être fait en moins de 10 minutes.>",
    ],
  },
  {
    "id": "bluffeur", "cat": "manigance", "points": 2,
    "titre": "Le Bluffeur",
    "recit": "Le meilleur endroit pour cacher un secret, c’est sous un faux secret.",
    "objectifs": [
      "Annonce à voix haute ta « quête secrète » : une fausse, inventée mais crédible.",
      "Au Jugement, avant ton sceau, demande qui t’a cru : <au moins un joueur doit|au moins un joueur doit|au moins la moitié des joueurs doivent> lever la main.",
    ],
  },
  {
    "id": "espion", "cat": "manigance", "points": 1, "cibles": 1,
    "titre": "L’Espion",
    "recit": "Voir sans être vu. Savoir sans rien dire… sauf au plus offrant.",
    "objectifs": [
      "Obtiens la vision partagée de {A}.",
      "Révèle à voix haute à un autre joueur où se trouve l’armée de {A}.",
      "<||Fais-toi payer au moins 100 d’or pour l’information.>",
    ],
  },
  {
    "id": "corrupteur", "cat": "manigance", "points": 2, "cibles": 1, "min": 3,
    "titre": "Le Corrupteur",
    "recit": "Tout homme a son prix. Le sien est raisonnable.",
    "objectifs": [
      "Paie {A} (au moins 100 d’or) pour qu’il attaque le joueur de ton choix.",
      "Il doit attaquer dans les <5|3|2> minutes qui suivent.",
    ],
  },
  {
    "id": "rumeur", "cat": "manigance", "points": 2, "cibles": 1, "role": "nuire", "min": 3,
    "titre": "La Rumeur",
    "recit": "Une calomnie fait le tour d’Azeroth pendant que la vérité met ses bottes.",
    "objectifs": [
      "Annonce à voix haute que tu as « des preuves » que {A} prépare une trahison.",
      "Dans les <8|5|3> minutes, un joueur doit rompre son alliance avec {A} ou l’attaquer.",
    ],
  },
  {
    "id": "colombe", "cat": "manigance", "points": 2, "min": 3,
    "titre": "La Colombe",
    "recit": "Tu prêches la paix. Surtout quand la guerre arrange tes ennemis.",
    "objectifs": [
      "Lève-toi et proclame une trêve <d’une minute|de 2 minutes|de 4 minutes> entre deux joueurs qui se battent.",
      "Ils doivent l’accepter à voix haute et la respecter.",
    ],
  },
  {
    "id": "confesseur", "cat": "manigance", "points": 2, "min": 3,
    "titre": "Le Confesseur",
    "recit": "Les secrets pèsent lourd. Tu proposes de les porter.",
    "objectifs": [
      "Convaincs un autre joueur de te révéler sa quête principale.",
      "Au Jugement, cite-la avant que son sceau soit brisé : si tu as raison, ta quête est accomplie.",
      "<||Sans jamais lui parler de la tienne.>",
    ],
  },
  {
    "id": "fausse-mort", "cat": "manigance", "points": 2,
    "titre": "La Fausse Agonie",
    "recit": "Rien n’attendrit un cœur comme un ennemi à genoux. Rien ne le surprend comme un ennemi qui se relève.",
    "objectifs": [
      "Supplie à voix haute qu’on t’aide : tu serais « au bord de l’élimination ».",
      "Reçois au moins <50|150|300> ressources, puis attaque un de tes généreux donateurs.",
    ],
  },
  {
    "id": "usurier", "cat": "manigance", "points": 2, "dette": 2,
    "titre": "L’Usurier",
    "recit": "Prêter, c’est donner. Avec intérêts.",
    "objectifs": [
      "Prête <100|200|300> d’or à un joueur, en annonçant le contrat à voix haute : il te rendra <150|300|500>, sinon il perdra 2 points.",
      "S’il te rembourse, ta quête est accomplie.",
      "S’il ne rembourse pas, tu ne gagnes rien, mais au Jugement tu désignes ton débiteur : il perd 2 points.",
    ],
  },
  {
    "id": "parrain", "cat": "manigance", "points": 2, "min": 3,
    "titre": "Le Parrain",
    "recit": "Belle base. Ce serait dommage qu’il lui arrive malheur.",
    "objectifs": [
      "Propose ta « protection » à voix haute, contre un loyer.",
      "Un joueur doit te payer au moins <50|100|200> d’or pour cette protection.",
    ],
  },
  {
    "id": "faux-prophete", "cat": "manigance", "points": 2, "min": 3,
    "titre": "Le Prophète",
    "recit": "L’avenir appartient à ceux qui le prédisent… et qui l’aident un peu.",
    "objectifs": [
      "Fais 3 prophéties à voix haute sur les 10 prochaines minutes (« Bleu perdra son héros ! »).",
      "Au moins <une doit|2 doivent|3 doivent> se réaliser.",
    ],
  },
  {
    "id": "conseiller", "cat": "manigance", "points": 1, "cibles": 1, "role": "proteger",
    "titre": "Le Conseiller de l’ombre",
    "recit": "Les rois passent. Les conseillers restent.",
    "objectifs": [
      "Donne 2 conseils stratégiques à {A}, à voix haute.",
      "Au Jugement, {A} doit reconnaître qu’il en a suivi au moins un.",
      "<||Et il doit t’en remercier publiquement.>",
    ],
  },
  {
    "id": "negociant", "cat": "manigance", "points": 1, "min": 3,
    "titre": "Le Négociant",
    "recit": "Tu ne vends rien. Tu prends juste ta commission.",
    "objectifs": [
      "Organise à voix haute un échange entre deux autres joueurs (or contre bois, objet contre or…).",
      "L’échange doit avoir lieu, et l’un d’eux doit te verser <20|50|100> d’or de commission.",
    ],
  },
  {
    "id": "provocateur", "cat": "manigance", "points": 2, "min": 3,
    "titre": "L’Agent provocateur",
    "recit": "Ce n’est pas toi qui as commencé. Enfin, officiellement.",
    "objectifs": [
      "Provoque un joueur à voix haute, de façon bien théâtrale, jusqu’à ce qu’il t’attaque.",
      "Crie alors : « Vous l’avez tous vu, il a attaqué le premier ! »",
      "<||Un autre joueur doit prendre ta défense et l’attaquer à son tour.>",
    ],
  },

  # ---------------------------------------------------------------- Pactes secrets (deux joueurs, la même quête)

  {
    "id": "pacte-sang", "cat": "pacte", "points": 3, "duo": true, "min": 4,
    "titre": "Le Pacte de sang",
    "recit": "Deux lames, un seul serment. Personne ne doit savoir.",
    "objectifs": [
      "Ne vous attaquez pas, {P} et toi, et ne révélez votre pacte à personne.",
      "Ensemble, détruisez <un bâtiment ennemi|un bâtiment principal ennemi|un bâtiment principal ennemi avant la 20e minute>.",
    ],
  },
  {
    "id": "jumeaux", "cat": "pacte", "points": 3, "duo": true, "min": 4,
    "titre": "Les Faux Ennemis",
    "recit": "Pour mieux tromper le monde, faites-lui croire que vous vous haïssez.",
    "objectifs": [
      "{P} et toi, jouez une dispute publique bien théâtrale à voix haute.",
      "Puis alliez-vous soudainement et attaquez ensemble un troisième joueur.",
      "<||Votre victime doit perdre un héros ou un bâtiment.>",
    ],
  },
  {
    "id": "rivaux", "cat": "pacte", "points": 2, "duo": true, "min": 4,
    "titre": "La Course aux héros",
    "recit": "Vous avez la même quête. Un seul la réussira.",
    "objectifs": [
      "{P} a la même quête que toi : le premier de vous deux qui tue <un héros ennemi|un héros ennemi|deux héros ennemis> la réussit, l’autre échoue.",
      "Interdit de vous attaquer entre vous.",
    ],
  },
  {
    "id": "bourse", "cat": "pacte", "points": 2, "duo": true, "min": 4,
    "titre": "La Banque des complices",
    "recit": "Ce qui est à toi est à lui. Et réciproquement.",
    "objectifs": [
      "Échangez au moins <150|300|600> ressources entre {P} et toi.",
      "Annoncez chaque envoi à voix haute, comme un banquier : « Virement effectué ! »",
    ],
  },
  {
    "id": "complices", "cat": "pacte", "points": 3, "duo": true, "min": 4,
    "titre": "Les Complices",
    "recit": "Un mot de passe, un regard, et le piège se referme.",
    "objectifs": [
      "Convenez en secret, {P} et toi, d’un mot de code.",
      "Criez-le ensemble à voix haute, puis attaquez le même joueur dans <les 3 minutes|les 2 minutes|la minute>.",
    ],
  },
  {
    "id": "secret-partage", "cat": "pacte", "points": 2, "duo": true, "min": 4,
    "titre": "Le Secret partagé",
    "recit": "Un secret à deux est un secret. À trois, c’est une rumeur.",
    "objectifs": [
      "Aidez-vous au moins <une|une|trois> fois, {P} et toi : un cadeau de 100 ressources ou une attaque commune.",
      "Au Jugement, avant votre sceau, chacun devine votre partenaire : personne ne doit trouver.",
    ],
  },
  {
    "id": "pacte-traitre", "cat": "pacte", "points": 3, "duo": true, "min": 4,
    "titre": "Le Pacte des traîtres",
    "recit": "Vous vous faites confiance. C’est bien là le problème.",
    "objectifs": [
      "Alliez-vous, {P} et toi, dès que possible.",
      "Le premier de vous deux qui trahit l’autre (<rompre puis attaquer|rompre puis attaquer|rompre, puis tuer un héros ou détruire un bâtiment>) réussit seul la quête.",
      "Si personne ne trahit, vous la réussissez tous les deux.",
    ],
  },

  # ---------------------------------------------------------------- Défis (quête secondaire)

  {
    "id": "heros-taverne", "cat": "defi", "points": 1,
    "titre": "Le Héros de taverne",
    "recit": "Les meilleurs héros se recrutent entre deux chopes.",
    "objectifs": ["Recrute un héros de la taverne et commande-lui une tournée imaginaire à voix haute.", "<||Avec lui, tue un héros ennemi.>"],
  },
  {
    "id": "paysan-heroique", "cat": "defi", "points": 1,
    "titre": "Le Paysan héroïque",
    "recit": "Il n’avait qu’une pioche. Ça a suffi.",
    "objectifs": ["Un de tes ouvriers doit tuer <une unité ennemie|une unité ennemie|3 unités ennemies> (pas un monstre).", "Célèbre l’exploit en lui donnant un nom."],
  },
  {
    "id": "poete-funebre", "cat": "defi", "points": 1,
    "titre": "Le Poète funèbre",
    "recit": "Chaque héros mérite une oraison. Même les tiens.",
    "objectifs": ["Quand un héros meurt (le tien ou un autre), déclame un poème de <deux vers|deux vers|quatre vers qui riment> en son honneur."],
  },
  {
    "id": "heraut", "cat": "defi", "points": 1,
    "titre": "Le Héraut",
    "recit": "Une attaque sans annonce, c’est une attaque sans panache.",
    "objectifs": ["Avant <une|2|4> de tes attaques contre un joueur, annonce-les à voix haute par une phrase épique."],
  },
  {
    "id": "nettoyeur", "cat": "defi", "points": 1,
    "titre": "Le Nettoyeur",
    "recit": "Ces monstres ne vont pas se chasser tout seuls.",
    "objectifs": ["Nettoie <2|4|7> camps de monstres neutres."],
  },
  {
    "id": "aviateur", "cat": "defi", "points": 1,
    "titre": "L’Aviateur",
    "recit": "Pourquoi marcher quand on peut voler ?",
    "objectifs": ["Aie <2|3|6> unités volantes en même temps, et fais un bruit d’avion à chaque décollage."],
  },
  {
    "id": "paranoiaque", "cat": "defi", "points": 1,
    "titre": "Le Bâtisseur paranoïaque",
    "recit": "Ce n’est pas de la peur. C’est de la prévoyance.",
    "objectifs": ["Construis <2|3|6> tours défensives."],
  },
  {
    "id": "expansionniste", "cat": "defi", "points": 1,
    "titre": "L’Expansionniste",
    "recit": "Une mine, c’est un village. Deux, c’est un empire.",
    "objectifs": ["Construis un deuxième bâtiment principal sur une autre mine d’or.", "<||Avant la 10e minute.>"],
  },
  {
    "id": "demolisseur", "cat": "defi", "points": 2,
    "titre": "Le Démolisseur",
    "recit": "Tu ne construis rien. Tu démolis tout.",
    "objectifs": ["Détruis <2|3|6> bâtiments ennemis."],
  },
  {
    "id": "champion", "cat": "defi", "points": 1,
    "titre": "Le Champion",
    "recit": "Un seul héros, mais quel héros.",
    "objectifs": ["Fais monter un héros au niveau <3|4|6> et annonce chaque niveau gagné par un « Ding ! » sonore."],
  },
  {
    "id": "phenix", "cat": "defi", "points": 1,
    "titre": "Le Phénix",
    "recit": "La mort n’est qu’un contretemps.",
    "objectifs": ["Ressuscite un héros à ton autel et annonce son retour : « Je suis de retour ! »", "<||Puis tue un héros ennemi avec lui.>"],
  },
  {
    "id": "collectionneur", "cat": "defi", "points": 1,
    "titre": "Le Colporteur",
    "recit": "Approchez, approchez ! Tout doit disparaître !",
    "objectifs": ["Porte <2|3|6> objets sur un héros et vante-les à voix haute comme un marchand de foire."],
  },
  {
    "id": "meteorologue", "cat": "defi", "points": 1,
    "titre": "Le Crieur des heures",
    "recit": "Oyez, oyez ! Le soleil se lève sur Azeroth !",
    "objectifs": ["Annonce <2|2|4> levers de soleil ou tombées de la nuit, avec une formule de crieur public."],
  },
  {
    "id": "squatteur", "cat": "defi", "points": 2,
    "titre": "Le Squatteur",
    "recit": "Ta base est jolie. Je m’installe.",
    "objectifs": ["Construis un bâtiment dans la base d’un ennemi, à portée de vue de son bâtiment principal.", "Il doit tenir <30 secondes|1 minute|3 minutes>."],
  },
  {
    "id": "comedien", "cat": "defi", "points": 1,
    "titre": "Le Comédien",
    "recit": "« Travail, travail ! » Tu as ça dans le sang.",
    "objectifs": ["<2|3|6> fois dans la partie, réponds à quelqu’un par une réplique d’unité de Warcraft (« Prêt à servir », « Pour la Horde ! »…)."],
  },
  {
    "id": "cri-de-guerre", "cat": "defi", "points": 1,
    "titre": "Le Cri de guerre",
    "recit": "Un bon hurlement vaut une armure.",
    "objectifs": ["Avant <une bataille|2 batailles|4 batailles>, pousse un vrai cri de guerre que toute la salle entend."],
  },
  {
    "id": "tresorier", "cat": "defi", "points": 1,
    "titre": "L’Harpagon",
    "recit": "Pourquoi dépenser quand on peut contempler ?",
    "objectifs": ["Aie <500|1 000|2 000> d’or en réserve en même temps, montre-le à un témoin et caresse ton tas d’or en ricanant."],
  },
  {
    "id": "patient", "cat": "defi", "points": 1,
    "titre": "Le Pacifiste",
    "recit": "Rien ne sert de courir.",
    "objectifs": ["N’attaque aucun joueur avant la <5|8|12>e minute (les monstres neutres sont permis)."],
  },
  {
    "id": "eclaireur", "cat": "defi", "points": 1,
    "titre": "L’Éclaireur",
    "recit": "Connaître le terrain, c’est déjà gagner.",
    "objectifs": ["Avant la <8|6|4>e minute, repère 2 bases ennemies (toutes, s’il y en a moins).", "Annonce chaque base trouvée : « Terre en vue ! »"],
  },
  {
    "id": "troubadour", "cat": "defi", "points": 2,
    "titre": "Le Troubadour",
    "recit": "Les exploits ne valent rien sans quelqu’un pour les chanter.",
    "objectifs": ["Chante, pour de vrai, <deux|quatre|six> vers de ton invention sur la partie en cours.", "La chanson doit citer au moins un autre joueur."],
  },
  {
    "id": "mendiant", "cat": "defi", "points": 1, "min": 3,
    "titre": "Le Mendiant",
    "recit": "Une petite pièce pour un pauvre seigneur de guerre ?",
    "objectifs": ["Mendie à voix haute, avec talent, et obtiens <50|100|200> ressources de dons."],
  },
  {
    "id": "decorateur", "cat": "defi", "points": 1,
    "titre": "Le Décorateur",
    "recit": "L’art n’a pas besoin d’être utile.",
    "objectifs": ["Construis un bâtiment à un endroit absurde (au milieu de la carte, devant une taverne…) et présente-le fièrement à voix haute.", "<||Il doit tenir debout 3 minutes.>"],
  },
  {
    "id": "pique-nique", "cat": "defi", "points": 1,
    "titre": "Le Pique-nique",
    "recit": "La guerre, oui. Mais pas le ventre vide.",
    "objectifs": ["Annonce un « pique-nique » à voix haute et arrête ton héros <15|30|60> secondes près d’une fontaine ou d’une taverne."],
  },
  {
    "id": "premier-classe", "cat": "defi", "points": 1, "min": 3,
    "titre": "Le Premier de la classe",
    "recit": "Le premier arrivé a toujours raison.",
    "objectifs": ["Sois le premier à crier « Niveau <2|3|4> ! » quand ton héros atteint le niveau <2|3|4> (le premier qui le crie, preuve à l’appui, réussit)."],
  },
  {
    "id": "kamikaze", "cat": "defi", "points": 1,
    "titre": "Le Kamikaze",
    "recit": "Une belle mort vaut mieux qu’une longue vie.",
    "objectifs": ["Lance ton héros seul dans une base ennemie : il doit y tuer au moins <une unité|une unité|cinq unités> avant de tomber.", "Crie ses dernières paroles à voix haute."],
  },
  {
    "id": "cadeau", "cat": "defi", "points": 1,
    "titre": "Le Cadeau",
    "recit": "Un objet offert, une dette contractée.",
    "objectifs": ["Offre un objet à un autre joueur : pose-le devant un de ses héros, qui doit le ramasser.", "<||Fais-toi offrir quelque chose en retour.>"],
  },
  {
    "id": "oeil-partage", "cat": "defi", "points": 1, "min": 4,
    "titre": "L’Œil partagé",
    "recit": "Tu vois tout. Tu sais tout.",
    "objectifs": ["Obtiens la vision partagée de 2 joueurs en même temps.", "<||L’un d’eux ne doit pas être ton allié quand tu la lui demandes.>"],
  },
  {
    "id": "commentateur", "cat": "defi", "points": 1, "min": 3,
    "titre": "Le Commentateur",
    "recit": "Et c’est un carnage, mesdames et messieurs !",
    "objectifs": ["Commente à voix haute une bataille entre deux autres joueurs, comme un match, pendant <20|30|60> secondes."],
  },
  {
    "id": "dresseur", "cat": "defi", "points": 1,
    "titre": "Le Dresseur",
    "recit": "Elle s’appelle Brigitte. Elle a une hache.",
    "objectifs": ["Donne un nom à une de tes unités et présente-la à tout le monde.", "Si elle meurt, organise-lui des funérailles à voix haute ; sinon, fais-lui saluer la salle au Jugement.", "<||Avant cela, elle doit tuer 3 unités.>"],
  },
  {
    "id": "mauvais-perdant", "cat": "defi", "points": 1, "min": 3,
    "titre": "Le Mauvais Perdant",
    "recit": "Ce n’est jamais ta faute.",
    "objectifs": ["Les <2|2|4> premières fois que tu perds une unité au combat, accuse à voix haute un joueur innocent (pas celui qui t’a attaqué)."],
  },
  {
    "id": "livreur", "cat": "defi", "points": 1, "min": 4,
    "titre": "Le Livreur",
    "recit": "Or, bois, colis express. Livraison garantie.",
    "objectifs": ["Propose tes services de livreur à voix haute.", "Livre <25|50|100> ressources à 2 joueurs différents qui t’en font la demande."],
  },
  {
    "id": "moine", "cat": "defi", "points": 2,
    "titre": "Le Moine silencieux",
    "recit": "Le silence est d’or. Les autres, de plomb.",
    "objectifs": ["Annonce ton vœu par un geste solennel, puis ne dis plus un mot à voix haute pendant <3|5|8> minutes (le chat reste permis)."],
  },
  {
    "id": "imitateur", "cat": "defi", "points": 2, "min": 3,
    "titre": "L’Imitateur",
    "recit": "Imiter, c’est la forme la plus sincère de la moquerie.",
    "objectifs": ["Choisis en secret un autre joueur et imite sa façon de parler pendant <30 secondes|une minute|deux minutes>.", "Au Jugement, la majorité doit deviner qui tu imitais."],
  },
  {
    "id": "joueur-des", "cat": "defi", "points": 1,
    "titre": "Le Joueur de dés",
    "recit": "Le destin choisit ta race. Tu choisis ta gloire.",
    "objectifs": ["Choisis la race « Aléatoire » dans le salon de Warcraft III.", "Annonce ta race dès qu’elle apparaît, avec un cri de joie ou de désespoir.", "<||Ne te plains jamais de ta race de toute la partie.>"],
  },
  {
    "id": "raseur", "cat": "defi", "points": 2,
    "titre": "Le Rasoir",
    "recit": "Le cœur d’une base, c’est son bâtiment principal.",
    "objectifs": ["<Participe à la destruction d’un|Rase un|Rase, sans aide, un> bâtiment principal ennemi."],
  },
  {
    "id": "mercenaire", "cat": "defi", "points": 1,
    "titre": "Le Mercenaire",
    "recit": "L’or achète des épées. Les épées achètent de l’or.",
    "objectifs": ["Recrute <2|2|4> unités dans un camp de mercenaires et présente-les comme « mes cousins »."],
  },
  {
    "id": "danseur", "cat": "defi", "points": 1,
    "titre": "Le Danseur",
    "recit": "Avant de frapper, on salue. Avec style.",
    "objectifs": ["Fais danser ton héros (petits allers-retours) devant un héros ennemi juste avant de le combattre, en criant « Admire mes pas ! »", "<||Et gagne le combat.>"],
  },
  {
    "id": "marchand", "cat": "defi", "points": 1, "min": 3,
    "titre": "Le Marchand de tapis",
    "recit": "Pour toi, mon ami, prix spécial.",
    "objectifs": ["Vends un objet à un autre joueur contre de l’or, après une vraie négociation à voix haute.", "<||Pour au moins 200 d’or.>"],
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
