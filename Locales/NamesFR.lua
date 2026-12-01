local _, ns = ...

if GetLocale() ~= "frFR" then return end

-- French names of the vendors, trainers, monsters, quests and containers shown by the addon (English name -> French
-- name), from the French World of Warcraft Classic database (pfQuest,
-- github.com/shagu/pfQuest). Names WoW Forever added since Classic stay
-- in English. Generated: do not edit by hand.
ns.NAMES_FR = {
    ["Androl Oakhand"] = "Androl Chênemain",
    ["Barrens Giraffe"] = "Girafe des Tarides",
    ["Blackrock Sentry"] = "Factionnaire rochenoire",
    ["Derak Nightfall"] = "Derak Tombenuit",
    ["Electropellers"] = "Pêche aux Electropellers",
    ["Fillius Fizzlespinner"] = "Fillius Tourneflop",
    ["Greater Tarantula"] = "Grande tarentule",
    ["Grimnur Stonebrand"] = "Grimnur Brandepierre",
    ["Harn Longcast"] = "Harn Jette-Loin",
    ["Heldan Galesong"] = "Heldan Chantetrombe",
    ["Jammal'an the Prophet"] = "Jammal'an le Prophète",
    ["Kah Mistrunner"] = "Kah Cours-la-Brume",
    ["Katoom the Angler"] = "Katoom le pêcheur",
    ["Khara Deepwater"] = "Khara Eau-profonde",
    ["Lord Angler"] = "Seigneur Baudroie",
    ["Malgin Barleybrew"] = "Malgin Brasselorge",
    ["Master Angler"] = "Le grand prix",
    ["Myizz Luckycatch"] = "Myizz Belleprise",
    ["Naal Mistrunner"] = "Naal Cours-la-Brume",
    ["Nessa Shadowsong"] = "Nessa Chantelombre",
    ["Old Man Heming"] = "Vieil Heming",
    ["Rare Fish - Brownell's Blue Striped Racer"] = "Poisson rare : le tassergal à dos rayé",
    ["Rare Fish - Dezian Queenfish"] = "Poisson rare : le talang dezien",
    ["Rare Fish - Keefer's Angelfish"] = "Poisson rare : le scalaire de Keefer",
    ["Rotted One"] = "Pourri",
    ["Savannah Highmane"] = "Grande crinière des savanes",
    ["Sewa Mistrunner"] = "Sewa Cours-la-Brume",
    ["Sheendra Tallgrass"] = "Sheendra Hautes-Herbes",
    ["Shellfish Trap"] = "Casier à crustacés",
    ["Snapjaws, Mon!"] = "Les Gueules d'acier, l'ami !",
    ["Tansy Puddlefizz"] = "Tansy Flaquabulle",
    ["The Family and the Fishing Pole"] = "La famille à la canne à pêche",
    ["Uthan Stillwater"] = "Uthan Eau-Plate",
    ["Warg Deepwater"] = "Warg Eau-profonde",
}
