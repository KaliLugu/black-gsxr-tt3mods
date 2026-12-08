-- Black GSX-R : la texture de couleur du carénage est recalculée à l'installation à partir de
-- celle du jeu, au lieu d'être livrée toute faite (5 × 11 Mo).
local ptx = require("ptx")

local MOTOS = { "SZK001", "SZK002", "SZK003", "SZK004", "SZK005" }

return {
  installer = function(ttm)
    local o = ttm.options
    local rgb = o.couleur:match("^#?(%x%x%x%x%x%x)$")
    if not rgb then error("couleur attendue sous la forme RRGGBB : " .. o.couleur) end
    for _, moto in ipairs(MOTOS) do
      if o[moto:lower()] then
        local chemin = "WIN32/GRAPH/VEHICLES/" .. moto .. "/TEXTURES/FAIRBODY_D.PTX"
        local texture, blocs = ptx.remplir(ttm.fichiers.origine(chemin), rgb)
        ttm.fichiers.ecrire(chemin, texture)
        ttm.journal("%s : %d blocs, #%s", moto, blocs, rgb)
      end
    end
  end,
}
