--!strict
-- Dernier état public reçu du serveur. Lecture seule côté client.
-- Audit C6 : après le premier envoi complet, le serveur n'envoie que les parties modifiées (Session.envoyerEtat).
local Net = require(game.ReplicatedStorage.Shared.Net)

local State = {}
State.Current = nil :: { [string]: any }?
State.Changed = Instance.new("BindableEvent")

function State.start()
	Net.event("StateSync").OnClientEvent
		:Connect(function(recu: { [string]: any }, partiel: boolean?, retires: { string }?)
			local s = recu
			if partiel and State.Current then
				s = table.clone(State.Current)
				for cle, valeur in recu do
					s[cle] = valeur
				end
				for _, cle in retires or {} :: { string } do
					s[cle] = nil
				end
			end
			State.Current = s
			State.Changed:Fire(s)
		end)
end

return State
