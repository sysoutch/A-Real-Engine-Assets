-- What makes the four guns different. `muzzle` is where their shots begin, seen
-- from the gun, and `color` that of their light.
--
-- `radius` is how wide it gets hot, in meters, `heat` how much hotter in one second,
-- `depth` how far the heat goes in, `far` its share there, and `rim` its share
-- around the way in.
return {
	["heat beam"] = {
		model = "heat_beam", muzzle = vec(0, 0.0075, -0.172), color = vec(0.133, 0.448, 1),
		beam = {
			radius = 0.35, heat = 5, depth = 0.45, far = 0.4, rim = 0.35, wobble = 0.05,
			width = 0.07, wave = 0.03, light = 8,
		},
	},
	["laser"] = {
		model = "laser", muzzle = vec(0, 0.0075, -0.25), color = vec(1, 0.019, 0.01),
		beam = {
			radius = 0.1, heat = 14, depth = 0.9, far = 0.75, rim = 0.15, wobble = 0.004,
			width = 0.022, wave = 0, light = 5,
		},
	},
	["plasma"] = { model = "plasma", muzzle = vec(0, 0.0075, -0.202), color = vec(0.263, 0.101, 1), pause = 0.35 },
	["thermite"] = { model = "thermite", muzzle = vec(0, 0.0075, -0.202), color = vec(1, 0.263, 0.019), pause = 0.7 },
}
