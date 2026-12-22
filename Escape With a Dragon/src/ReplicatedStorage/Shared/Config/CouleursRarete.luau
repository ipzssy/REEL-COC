--!strict
-- Couleurs d'un TEXTE ou d'une LUEUR de rareté (audit F60) : même teinte que DRAGON_DATABASE.json, éclaircie pour un
-- fond sombre (« Secret » est presque noir, « Cosmique » bleu nuit) ou assombrie pour le parchemin. Une rareté absente
-- d'une table garde sa couleur du catalogue. Contraste d'au moins 4,5 dans les deux cas : tests/raretes.spec.
return {
	SurSombre = {
		Epique = "b880f5",
		Mythique = "ff6681",
		Cosmique = "a49bff",
		Secret = "cfc6f2",
		Primordial = "ff6a4c",
	} :: { [string]: string },
	SurClair = {
		Commun = "5f6a75",
		PeuCommun = "2f7a2f",
		Rare = "22699e",
		Epique = "7a3cc0",
		Legendaire = "8a5a00",
		Mythique = "b82a45",
		Divin = "6f6420",
		Celeste = "1f6e78",
		Transcendant = "a03a95",
		Primordial = "c42000",
	} :: { [string]: string },
}
