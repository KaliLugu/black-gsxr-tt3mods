-- Textures PTX (RIFF « PATX »). Seul le format DXT1 est géré.
local M = {}

-- Remplit tous les niveaux de mipmap d'une couleur unie. `rgb` : "RRGGBB".
-- Renvoie la nouvelle texture et le nombre de blocs 4×4 écrits.
function M.remplir(d, rgb)
  assert(d:sub(1, 4) == "RIFF" and d:sub(21, 24) == "PATX", "pas une texture RIFF PATX")
  assert(d:sub(0x3d, 0x40) == "DXT1", "seul le format DXT1 est géré")
  local r, g, b = tonumber(rgb:sub(1, 2), 16), tonumber(rgb:sub(3, 4), 16), tonumber(rgb:sub(5, 6), 16)
  local c = ((r >> 3) << 11) | ((g >> 2) << 5) | (b >> 3)
  local bloc = string.pack("<I2I2I4", c, c, 0)   -- deux couleurs identiques, indices à 0

  local morceaux, n, copie = {}, 0, 1           -- copie : début de la partie pas encore recopiée
  local function parcourir(p, fin)              -- p : position 0-based d'un en-tête de chunk
    while p + 8 <= fin do
      local id, taille = string.unpack("<c4I4", d, p + 1)
      if not id:match("^[%w_ ]+$") or #id ~= 4 then return end
      local s = p + 8
      if id == "LIST" then
        parcourir(s + 4, s + taille)
      elseif id == "Pixl" then
        morceaux[#morceaux + 1] = d:sub(copie, s)
        morceaux[#morceaux + 1] = bloc:rep(taille // 8)
        copie = s + taille + 1
        n = n + taille // 8
      end
      p = s + taille
    end
  end
  parcourir(12, #d)
  assert(n > 0, "aucun bloc de pixels trouvé")
  morceaux[#morceaux + 1] = d:sub(copie)
  return table.concat(morceaux), n
end

return M
