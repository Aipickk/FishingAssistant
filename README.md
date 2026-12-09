# Fishing Assistant

**For World of Warcraft: Forever.** A small window that tells you where to fish to level Fishing from 1 to 300, whether fish will get away there, which pole and lure to use, where to get every fishing item, and what you catch in your zone with the Cooking recipes that use it.

## Features

- Detects your Fishing skill and shows the current step of the route: where to fish for your faction (starting zone, capital city, Dustwallow Marsh or Stranglethorn Vale, Tanaris) and how many points are left.
- Shows your effective skill (your skill plus the bonus of your pole, lure and gear) and the skill at which no fish gets away in those zones. Below it, it tells you to use a lure.
- **Your fishing gear**: the best pole you can use and get at your level, and the lure to use, with what you have in your bags and bank.
- **Where to get them**: for every pole, lure, piece of fishing gear, the Expert book and the camping blueprints: the vendor and zone (for your faction), the monster with its zone and level, the quest, or the container.
- Reminds you to train the next rank when you reach it: Fishing trainers of your faction for Apprentice and Journeyman, the book *Expert Fishing - The Bass and You* sold by Old Man Heming in Booty Bay for Expert, and Nat Pagle's quest in Dustwallow Marsh for Artisan.
- **Gear tab**: every pole, lure, piece of fishing gear, food that raises Fishing (with the vendors and the Cooking recipe), the gloves enchantment, book and camp object you can get, with its bonus, the skill it needs, where to get it and whether you have it. A button hides what you already have.
- **Fish here tab**: the Fishing the zone needs (to fish there, and from which skill no fish gets away, from Wowhead's Fishing guide), what you catch in the zone you are in and the share of each catch (from Wowhead's records for WoW Forever, 52 zones). For each catch: the Cooking recipes that use it, with the Cooking skill they need, whether you know them, and where to learn them (vendor and zone, monster, quest); the fish that mostly come from schools; the containers to open; quest items; and the other professions that use it. A drop-down list lets you pick any other zone.
- Opens by itself when you equip a fishing pole (and closes when you take it off), or next to the profession window when you open its Fishing tab (and closes when you switch to another profession). You can turn this off in the settings.
- Item and zone names come from the game, so they appear in your client's language. The interface is in English and French.
- **Your schools on the maps**: Wowhead does not know where the schools of fish are in WoW Forever yet, so the addon remembers the ones you fish: every catch from a school (Oily Blackmouth, Firefin Snapper, Sagefish, Stonescale Eel, Floating Wreckage, Oil Spill...) saves the spot you fished it from. Open the world map to see them as icons; hover one to see how many times you fished there, when, and what that kind of school gave you. The schools around you also show on the minimap. Schools are recognised by their game object (or their English or French name), and nothing is saved in dungeons.

## Commands

- `/fsh` or `/peche`: show or hide the window
- `/fsh gear` or `/peche equipement`: open the gear tab
- `/fsh here` or `/peche ici`: open the fish of the zone tab
- `/fsh reset`: move the window back to its default position
- `/fsh minimap` or `/peche minicarte`: show or hide the minimap button
- `/fsh map` or `/peche carte`: show or hide the schools you fished on the world map and the minimap
- `/fsh clear` or `/peche effacer`: erase the schools saved on the maps
- `/fsh help` or `/peche aide`: list the commands

## Minimap button and settings

- A button sits around the minimap: left click opens or closes the window, right click opens the settings, and you can drag it around the minimap.
- Fishing Assistant has its own page in the game menu: Options > AddOns > Fishing Assistant. It has a checkbox for the minimap button, one for opening the window automatically, and one each for the schools on the world map and on the minimap.

## Notes

- The bank is only counted after you have opened it once in the session.
- The route follows Wowhead's Fishing guide for WoW Forever (updated 25 November 2026). Fishing skill only depends on how many fish you catch, not on the zone.
- The catches of each zone come from the Fishing tab of Wowhead's WoW Forever zone pages (29 November 2026), schools included. When Wowhead has few records for a zone, the window says the shares are rough.

## License

MIT. Made by Aipickk.

## Names in French

On a French client, the names of vendors, trainers, monsters, quests and containers are shown in French. They come from the French World of Warcraft Classic database of pfQuest (github.com/shagu/pfQuest, MIT license). Names that WoW Forever added since Classic come from Wowhead's French WoW Forever pages.

## Fonts

The window uses Space Grotesk, under the SIL Open Font License (license files in Media/Fonts).

---

# Assistant Pêche

**Pour World of Warcraft: Forever.** Une petite fenêtre qui te dit où pêcher pour monter la Pêche de 1 à 300, si les poissons vont s'échapper, quelle canne et quel appât utiliser, où trouver chaque objet de pêche, et ce que tu pêches dans ta zone avec les recettes de Cuisine qui l'utilisent.

## Fonctions

- Détecte ta compétence de Pêche et affiche l'étape actuelle de la route : où pêcher selon ta faction (zone de départ, capitale, Marécage d'Âprefange ou Strangleronce, Tanaris) et combien de points il reste.
- Affiche ta compétence effective (ta compétence plus le bonus de ta canne, de ton appât et de ton équipement) et la compétence à partir de laquelle plus aucun poisson ne s'échappe dans ces zones. En dessous, il te dit d'utiliser un appât.
- **Ton équipement de pêche** : la meilleure canne que tu peux utiliser et obtenir à ton niveau, et l'appât à utiliser, avec ce que tu as dans tes sacs et ta banque.
- **Où les trouver** : pour chaque canne, appât, pièce d'équipement de pêche, le livre Expert et les plans de camping : le vendeur et sa zone (de ta faction), le monstre avec sa zone et son niveau, la quête ou le coffre.
- Te rappelle d'apprendre le rang suivant au bon moment : les maîtres de pêche de ta faction pour Apprenti et Compagnon, le livre *Expert Fishing - The Bass and You* vendu par Old Man Heming à Baie-du-Butin pour Expert, et la quête de Nat Pagle au Marécage d'Âprefange pour Artisan.
- **Onglet Équipement** : toutes les cannes, appâts, pièces d'équipement de pêche, nourritures qui augmentent la Pêche (avec leurs vendeurs et la recette de Cuisine), l'enchantement de gants, les livres et objets de camp que tu peux obtenir, avec leur bonus, la compétence demandée, où les trouver et si tu les as. Un bouton masque ce que tu as déjà.
- **Onglet Poissons ici** : la Pêche que demande la zone (pour y pêcher, et à partir de quelle compétence plus aucun poisson ne s'échappe, d'après le guide Pêche de Wowhead), ce que tu pêches dans ta zone et la part de chaque prise (relevés Wowhead pour WoW Forever, 52 zones). Pour chaque prise : les recettes de Cuisine qui l'utilisent, avec la compétence de Cuisine demandée, si tu les connais et où les apprendre (vendeur et zone, monstre, quête) ; les poissons qui viennent surtout des bancs ; ce qui s'ouvre ; les objets de quête ; et les autres métiers qui l'utilisent. Une liste déroulante permet de choisir n'importe quelle autre zone.
- S'ouvre tout seul quand tu équipes une canne à pêche (et se ferme quand tu la ranges), ou à côté de la fenêtre de métier quand tu ouvres son onglet Pêche (et se ferme quand tu passes à un autre métier). Tu peux le désactiver dans les réglages.
- Les noms des objets et des zones viennent du jeu, dans la langue de ton client. L'interface est en français et en anglais.
- **Tes bancs sur les cartes** : Wowhead ne sait pas encore où sont les bancs de poissons dans WoW Forever, alors l'addon retient ceux que tu pêches : chaque prise dans un banc (bouches-noires huileux, lutjans de nagefeu, sagerelles, anguilles pierre-écaille, débris flottants, nappe de pétrole…) enregistre l'endroit d'où tu l'as pêché. Ouvre la carte du monde pour les voir sous forme d'icônes ; passe la souris sur l'une d'elles pour voir combien de fois tu as pêché là, quand, et ce que ce type de banc t'a donné. Les bancs autour de toi s'affichent aussi sur la minicarte. Les bancs sont reconnus par leur objet de jeu (ou leur nom anglais ou français), et rien n'est enregistré dans les donjons.

## Commandes

- `/peche` ou `/fsh` : afficher ou cacher la fenêtre
- `/peche equipement` ou `/fsh gear` : ouvrir l'onglet équipement
- `/peche ici` ou `/fsh here` : ouvrir l'onglet des poissons de la zone
- `/peche reset` : replacer la fenêtre à sa position de départ
- `/peche minicarte` ou `/fsh minimap` : afficher ou cacher le bouton de la minicarte
- `/peche carte` ou `/fsh map` : afficher ou cacher les bancs pêchés sur la carte du monde et la minicarte
- `/peche effacer` ou `/fsh clear` : effacer les bancs enregistrés sur les cartes
- `/peche aide` ou `/fsh help` : lister les commandes

## Bouton de la minicarte et réglages

- Un bouton se trouve autour de la minicarte : clic gauche pour ouvrir ou fermer la fenêtre, clic droit pour les réglages, et tu peux le faire glisser autour de la minicarte.
- Assistant Pêche a sa page dans le menu du jeu : Options > AddOns > Assistant Pêche. Elle contient une case pour le bouton de la minicarte, une pour l'ouverture automatique, une pour les bancs sur la carte du monde et une pour ceux de la minicarte.

## Remarques

- La banque n'est comptée qu'après l'avoir ouverte une fois dans la session.
- La route suit le guide de la Pêche de Wowhead pour WoW Forever (mis à jour le 25 novembre 2026). La compétence de Pêche ne dépend que du nombre de poissons attrapés, pas de la zone.
- Les prises de chaque zone viennent de l'onglet Pêche des pages de zone Wowhead pour WoW Forever (29 novembre 2026), bancs compris. Quand Wowhead a peu de relevés pour une zone, la fenêtre précise que les parts sont approximatives.

## Licence

MIT. Créé par Aipickk.

## Noms en français

Sur un client français, les noms des vendeurs, des maîtres, des monstres, des quêtes et des coffres sont en français. Ils viennent de la base française de World of Warcraft Classic de pfQuest (github.com/shagu/pfQuest, licence MIT). Les noms que WoW Forever a ajoutés depuis Classic viennent des pages françaises WoW Forever de Wowhead.

## Polices

La fenêtre utilise Space Grotesk, sous licence SIL Open Font License (fichiers de licence dans Media/Fonts).
