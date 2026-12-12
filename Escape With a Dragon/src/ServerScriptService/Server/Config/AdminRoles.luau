--!strict
-- Rôles de l'Ultimate Admin Control, par UserId Roblox. SERVEUR UNIQUEMENT (ServerScriptService n'est jamais répliqué
-- au client). Le Propriétaire est fixé ici ; les autres rôles s'ajoutent dans `Team` (UserId -> rôle).
-- Rôles : "Proprietaire" | "Administrateur" | "Organisateur" | "Moderateur" | "Createur" (ADMIN_PERMISSIONS.md).
return {
	Owner = 7713293654,
	Team = {} :: { [number]: string },
	-- Places où les commandes de test sont permises (place privée de test). Le jeu principal n'y figure JAMAIS.
	TestPlaces = { 106636963352161 } :: { number },
}
