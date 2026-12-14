# Changelog

## 1.5.3

English:
- Fix: some texts of the window could still stay empty at the first opening. The fonts are now redrawn each time the window opens.

Français :
- Correction : certains textes de la fenêtre pouvaient encore rester vides à la première ouverture. Les polices sont maintenant redessinées à chaque ouverture de la fenêtre.

## 1.5.2

- Fix: some texts of the window still stayed empty the first time it opened after launching the game. The window now switches its texts to the game's font for an instant and back to its own font, which makes the game draw them (tested in game).

## 1.5.1

- Fix: the first time you opened the window after logging in, some of its texts could stay empty until a /reload. The window's fonts now load as soon as you log in, and its texts are written again once the fonts are ready.

## 1.5.0

- Fish here tab: at the top, the Fishing the zone needs, from the table of Wowhead's Fishing guide for Forever (4 December 2026): the skill needed to fish there and the skill from which no fish gets away (25, 75, 150, 225, 300 or 425), in green when your effective Fishing is enough and in red when it is not, with your effective Fishing below.
- The parts of a zone with other values are named: Jaguero Isle in Stranglethorn Vale (300), the Bay of Storms, Hetaera's Clutch and Scalebeard's Cave in Azshara and Jademir Lake in Feralas (425).
- 425 zones (Burning Steppes, Deadwind Pass, Eastern Plaguelands, Silithus, Winterspring): a line says that players report fish can still get away at 425.

## 1.4.0

- Gear tab: the foods that raise Fishing for a while, from Wowhead's Fishing guide for Forever (2 December 2026): Shiny Silver Coin (+30, Alliance quest Bottles and Baubles in Elwynn Forest), Spinefin Halibut and Filet of Redgill (+18), Rockscale Cod (+12), Bristle Whisker Catfish (+8), Fillet of Frenzy (+5) and Loch Frenzy Delight (+3). Each one shows the character level it needs, the vendors that sell it, and the Cooking skill and recipe vendors to make it yourself.
- Gear tab: Formula: Enchant Gloves - Fishing (+2, Enchanting 145), dropped by the Torn Fin murlocs of Hillsbrad Foothills.
- Gear tab: the Fish Bowl camp object (Fishing 20), learned from Fishing trainers.
- Step tab: when fish still get away, the addon tells you if you have a Fishing food in your bags.

## 1.3.0

- Your schools on the maps: Wowhead does not have the school locations for WoW Forever yet, so the addon remembers the schools you fish. Each catch from a school saves the spot you fished it from, shown on the world map and around the minimap. Hover an icon to see how many times you fished there, when, and what that kind of school gave you. Works in every language; nothing is saved in dungeons.
- New settings for the world map and the minimap, and new commands: /fsh map, /fsh clear.

## 1.2.4

- French client: the names WoW Forever added since Classic (vendors, trainers, monsters and quests) are now in French too, from Wowhead's French WoW Forever pages.

## 1.2.3

- French client: the names of vendors, trainers, monsters, quests and containers are now in French ("Kah Cours-la-Brume", "Harn Jette-Loin"). Names WoW Forever added since Classic stay in English for now.

## 1.2.2

- Step tab: the step title is never cut any more ("A capital city"); its zones are listed on their own line below.
- Step tab: shorter lure line ("Suggested lure"), so it is no longer cut.
- Long item names ("Nat Pagle's Extreme Angler FC-5000") go on two lines instead of being cut.
- The skill bar text now has a soft shadow instead of a thick outline: cleaner and still readable over the filled bar.
- The window now sits above the game's unit frames and other buttons, which no longer show through it.

## 1.2.1

- Fix: the zone list (drop-down) is now opaque, so the zone names no longer mix with the text behind them.
- Equipment tab: the bonus and where to get each item are now shown in full on several lines, instead of being cut with "...".
- French: numbers and their % sign stay on the same line.
- Zone names no longer show the English name in brackets after the French one ("Gangrebois (Felwood)"), and Thunder Bluff is written in French on a French client.
- The skill bar text is outlined, so it stays readable over the filled part of the bar.
- Shorter source line at the bottom of the window, so it no longer runs into the border.
- Counts now read "3 / 20" in French, with no more "1 objets".

## 1.2.0

- New look, "Abyss": deep-sea night blue with a turquoise and violet glow, so the window can be recognised at a glance.
- New fonts: Space Grotesk for titles and text (SIL Open Font License, in Media\Fonts). If the game can't load them, it keeps its own font.

## 1.1.0

- New **Fish here** tab: what you catch in the zone you are in, with the share of each catch, from Wowhead's records for WoW Forever (52 zones).
- For each catch: the Cooking recipes that use it, the Cooking skill they need (in red when yours is too low), whether you know them (read from Cooking Assistant when it is installed), and where to learn them: vendor and zone for your faction, monster, quest.
- It also says which fish mostly come from schools, which catches open with a right-click, which ones are quest items, and which other professions use them.
- A drop-down list lets you pick any other zone (your zone is marked), and a "Here" button brings you back to your zone. New command: `/fsh here`.

## 1.0.6

- Fix: closing the profession window no longer brings back a window it had hidden on another profession tab. Closing the profession window now closes the assistants with it, including one you had opened with the minimap button. A window opened by equipping a fishing pole still stays open while the pole is equipped.

## 1.0.5

- Fix: a window opened with the minimap button no longer stays on screen when the profession window shows another profession, so the assistants no longer stack. It comes back on its own profession tab, and when the profession window closes.

## 1.0.4

- Fix: item names no longer stay on "Loading..." for items your character has never seen. The addon now also listens to the game's other item-data event and retries by itself for a few seconds.

## 1.0.3

- Fix: once you have moved the window, it now opens where you left it, also when it opens by itself with the profession window or when you switch profession tabs. `/fsh reset` puts it back next to the profession window.

## 1.0.2

- New: the window also opens next to the profession window when you open its Fishing tab, and closes when you switch to another profession.

## 1.0.1

- Fix: Fishing is now also found through the skill list when the game's profession list does not include it.

## 1.0.0

- First release for WoW Forever (interface 16001).
- Fishing route from 1 to 300 from Wowhead's guide (25 November 2026), with the zones for your faction.
- Effective skill (skill plus pole, lure and gear bonus) and the skill at which no fish gets away in the zone.
- Best pole you can get at your level and lure to use, with bag and bank counts.
- Where to get every fishing item: vendor and zone (for your faction), monster with zone and level, quest, or container.
- Rank reminders: trainers of your faction, the Expert book and its vendor, Nat Pagle's Artisan quest.
- Gear tab with every pole, lure, fishing gear, book and camping blueprint.
- Opens when you equip a fishing pole and closes when you take it off (can be turned off).
- Minimap button and settings page in Options > AddOns.
- English and French.

---

# Journal des modifications

## 1.5.0

- Onglet Poissons ici : en haut, la Pêche que demande la zone, d'après le tableau du guide Pêche de Wowhead pour Forever (4 décembre 2026) : la compétence pour y pêcher et celle à partir de laquelle plus aucun poisson ne s'échappe (25, 75, 150, 225, 300 ou 425), en vert si ta Pêche effective suffit et en rouge sinon, avec ta Pêche effective en dessous.
- Les parties de zone qui ont d'autres valeurs sont nommées : l'île de Jaguero dans la vallée de Strangleronce (300), la baie des tempêtes, Hetaera's Clutch et Scalebeard's Cave en Azshara et le lac des Jademir à Féralas (425).
- Zones à 425 (steppes Ardentes, défilé de Deuillevent, Maleterres de l'Est, Silithus, Berceau-de-l'Hiver) : une ligne précise que, d'après des joueurs, des poissons peuvent encore s'échapper à 425.

## 1.2.2

- Onglet Étape : le titre de l'étape n'est plus coupé (« Une capitale ») ; ses zones sont écrites sur une ligne à part en dessous.
- Onglet Étape : ligne d'appât plus courte (« Appât conseillé »), elle n'est plus coupée.
- Les noms d'objets longs (« FC-5000 de Nat Pagle, pêcheur de l'extrême ») passent sur deux lignes au lieu d'être coupés.
- Le texte de la barre de compétence a maintenant une ombre légère au lieu d'un contour épais : plus net, toujours lisible sur la barre remplie.
- La fenêtre passe au-dessus des cadres de personnage du jeu et des autres boutons, qui ne s'affichent plus par-dessus.

## 1.2.1

- Correction : la liste des zones (menu déroulant) est maintenant opaque, ses noms ne se mélangent plus au texte derrière.
- Onglet Équipement : le bonus et l'endroit où trouver chaque objet s'affichent en entier sur plusieurs lignes, au lieu d'être coupés par « ... ».
- Les nombres et leur signe % restent sur la même ligne.
- Les noms de zone n'affichent plus le nom anglais entre parenthèses (« Gangrebois (Felwood) »), et Thunder Bluff s'écrit Les Pitons-du-Tonnerre sur un client français.
- Le texte de la barre de compétence est entouré d'un contour : il reste lisible sur la partie remplie de la barre.
- Ligne de source plus courte en bas de la fenêtre : elle ne déborde plus sur la bordure.
- Les compteurs s'écrivent « 3 / 20 » : plus de « 1 objets ».

## 1.2.0

- Nouvelle apparence, « Abysses » : bleu nuit des grands fonds avec une lueur turquoise et violette, pour reconnaître la fenêtre au premier coup d'œil.
- Nouvelles polices : Space Grotesk pour les titres et le texte (licence SIL Open Font License, dans Media\Fonts). Si le jeu ne peut pas les charger, il garde sa propre police.

## 1.1.0

- Nouvel onglet **Poissons ici** : ce que tu pêches dans ta zone, avec la part de chaque prise, d'après les relevés Wowhead pour WoW Forever (52 zones).
- Pour chaque prise : les recettes de Cuisine qui l'utilisent, la compétence de Cuisine demandée (en rouge quand la tienne est trop basse), si tu les connais (lu dans Assistant Cuisine quand il est installé), et où les apprendre : vendeur et zone de ta faction, monstre, quête.
- Il indique aussi les poissons qui viennent surtout des bancs, les prises qui s'ouvrent d'un clic droit, les objets de quête, et les autres métiers qui les utilisent.
- Une liste déroulante permet de choisir n'importe quelle autre zone (ta zone y est indiquée), et un bouton « Ici » te ramène à ta zone. Nouvelle commande : `/peche ici`.

## 1.0.6

- Correction : fermer la fenêtre de métier ne fait plus réapparaître une fenêtre qu'elle avait cachée sur l'onglet d'un autre métier. Fermer la fenêtre de métier ferme maintenant les assistants avec elle, même celui que tu avais ouvert avec le bouton de la minicarte. Une fenêtre ouverte en équipant une canne à pêche reste ouverte tant que la canne est équipée.

## 1.0.5

- Correction : une fenêtre ouverte avec le bouton de la minicarte ne reste plus à l'écran quand la fenêtre de métier affiche un autre métier, les assistants ne s'empilent plus. Elle revient sur l'onglet de son métier, et quand la fenêtre de métier se ferme.

## 1.0.4

- Correction : les noms d'objets ne restent plus bloqués sur « Chargement... » pour les objets que ton personnage n'a jamais vus. L'addon écoute maintenant aussi l'autre événement du jeu qui annonce les données d'objet, et réessaie tout seul pendant quelques secondes.

## 1.0.3

- Correction : une fois que tu as déplacé la fenêtre, elle s'ouvre maintenant là où tu l'as laissée, aussi quand elle s'ouvre toute seule avec la fenêtre de métier ou quand tu changes d'onglet de métier. `/peche reset` la remet à côté de la fenêtre de métier.

## 1.0.2

- Nouveau : la fenêtre s'ouvre aussi à côté de la fenêtre de métier quand tu ouvres son onglet Pêche, et se ferme quand tu passes à un autre métier.

## 1.0.1

- Correction : la Pêche est maintenant aussi trouvée par la liste des compétences quand la liste des métiers du jeu ne la contient pas.

## 1.0.0

- Première version pour WoW Forever (interface 16001).
- Route de Pêche de 1 à 300 d'après le guide de Wowhead (25 novembre 2026), avec les zones de ta faction.
- Compétence effective (compétence plus bonus de la canne, de l'appât et de l'équipement) et compétence à partir de laquelle plus aucun poisson ne s'échappe dans la zone.
- Meilleure canne obtenable à ton niveau et appât à utiliser, avec le compte des sacs et de la banque.
- Où trouver chaque objet de pêche : vendeur et zone (de ta faction), monstre avec sa zone et son niveau, quête ou coffre.
- Rappel des rangs : maîtres de ta faction, le livre Expert et son vendeur, la quête Artisan de Nat Pagle.
- Onglet Équipement avec toutes les cannes, appâts, pièces d'équipement de pêche, livres et plans de camping.
- S'ouvre quand tu équipes une canne à pêche et se ferme quand tu la ranges (désactivable).
- Bouton de la minicarte et page de réglages dans Options > AddOns.
- Français et anglais.
