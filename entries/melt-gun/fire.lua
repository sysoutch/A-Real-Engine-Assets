-- Fires at everything that has the component Meltable. Belongs to an object with a
-- part "Gun", whose model it chooses. Rename the part to keep a model of your own.
--
-- Other scripts can use it: `gun:script("fire"):hold(true)`. `choose` changes the kind,
-- `hold` holds the trigger, `shoot` pulls it once, `aim_at` shoots at a place, `target`
-- is what it hits right now, and `clear` takes away what still flies and burns.
local KINDS = require("library/melt-gun/kinds")
local Tools = require("library/melt-gun/tools")

local Fire = {
	kind = "heat beam", -- or "laser", "plasma", "thermite"
	firing = false, -- all the time, for machines
	by_player = true, -- with the left mouse button and the right trigger
	aim = "view", -- at the middle of the screen, or at the "mouse", or "forward"
	power = 1, -- how quickly things melt
	size = 1, -- how large the holes get
	range = 80, -- in meters
	volume = 0.7,
	color = vec(), -- of its light. All zero is the usual one
	muzzle = vec(), -- where shots begin. All zero is the end of the usual model
}

local MOST_SHOTS = 4 -- that wait to be fired

function Fire:start()
	self:prepare()
end

function Fire:prepare()
	if self.mouth then
		return
	end
	self.shots, self.asked, self.wait, self.kick, self.glow, self.impact = {}, 0, 0, 0, 0, 0
	self.mouth = spawn({ name = "Mouth" })
	self.mouth.parent = self.entity
	self.model = Tools.part(self.entity, "Gun")
	self.rest = self.model and self.model.position
end

function Fire:choose(kind)
	if not KINDS[kind] then
		error("there is no gun `" .. tostring(kind) .. "`")
	end
	self.kind = kind
end

function Fire:hold(on)
	self.firing = on
end

function Fire:shoot()
	self:prepare()
	self.asked = math.min(self.asked + 1, MOST_SHOTS)
end

-- Without a place it aims by its own setting again.
function Fire:aim_at(place)
	self.goal = place
end

function Fire:clear()
	self:prepare()
	for _, shot in ipairs(self.shots) do
		if shot:exists() then
			shot:destroy()
		end
	end
	self.shots = {}
end

-- The color of its light, and whether it is not the usual one.
function Fire:light()
	local own = self.color:length() > 0
	return own and self.color or KINDS[self.kind].color, own
end

-- Shows the gun that was chosen.
function Fire:show()
	self.shown, self.shown_size, self.shown_color = self.kind, self.size, self.color
	local kind, light = KINDS[self.kind], self:light()
	if self.model then
		self.model:set("MeshRenderer", { mesh = Tools.file(kind.model .. ".glb#gun") })
		self.model:set_shader("light", light)
	end
	self.mouth.position = self.muzzle:length() > 0 and self.muzzle or kind.muzzle
	if self.ray then
		self.ray:destroy()
		self.ray = nil
	end
	self.glow, self.impact = 0, 0
	if not kind.beam then
		return
	end
	local ray = Tools.effect(kind.model, nil, 1)
	ray.parent, ray.position, ray.rotation = self.entity, vec(), vec()
	self.ray = ray
	self.core, self.halo = Tools.part(ray, "Core"), Tools.part(ray, "Halo")
	self.core:set_shader("light", (light * 0.45 + vec(0.55, 0.55, 0.55)) * 5)
	self.halo:set_shader("light", light * 1.3)
	self.muzzle_light, self.hit = Tools.part(ray, "Muzzle light"), Tools.part(ray, "Hit")
	self.muzzle_light:set("PointLight", { color = light })
	self.hit_light, self.noise = Tools.part(self.hit, "Light"), Tools.part(ray, "Noise")
	self.sprays = { Tools.part(self.hit, "Sparks"), Tools.part(self.hit, "Flames"), Tools.part(self.hit, "Smoke") }
	self.spraying = false
end

function Fire:is_pulled()
	if self.firing then
		return true
	end
	if not self.by_player then
		return false
	end
	-- Fingers look around, so they need a button that calls `hold`.
	local clicked = input.mouse("left") and not input.touch() and not ui.hovered()
	return clicked or input.pad("right trigger")
end

-- Where a look along the shot begins, and its direction.
function Fire:line(muzzle)
	if self.goal then
		return muzzle, (self.goal - muzzle):normalized()
	end
	if self.aim ~= "forward" then
		local ray = camera.ray(self.aim ~= "mouse" and camera.pixels() * 0.5 or nil)
		if ray then
			return ray.origin, ray.direction:normalized()
		end
	end
	return muzzle, self.entity.forward
end

function Fire:update(dt)
	if dt <= 0 then
		return -- The game stands still.
	end
	self:prepare()
	if self.shown ~= self.kind or self.shown_size ~= self.size or self.shown_color ~= self.color then
		self:show()
	end
	local kind = KINDS[self.kind]
	local pulled = self:is_pulled()
	self.wait, self.kick = math.max(0, self.wait - dt), math.max(0, self.kick - dt * 0.6)
	self.target = nil
	if pulled or self.asked > 0 or self.glow > 0 or self.impact > 0 then
		local muzzle = self.mouth.world_position
		local from, way = self:line(muzzle)
		self.target = Tools.trace(self.entity, from, way, self.range)
		local finish = self.target and self.target.point or from + way * self.range
		if kind.beam then
			self:burn(kind.beam, muzzle, finish, way, pulled or self.asked > 0, dt)
			self.asked = 0
		elseif pulled and self.wait <= 0 or self.asked > 0 then
			self.asked = math.max(0, self.asked - 1)
			self.wait, self.kick = kind.pause, 0.045
			self:launch(muzzle, finish, way)
		end
	end
	-- It moves back a little with every shot.
	if self.model then
		self.model.position = self.rest + vec(0, self.kick * 0.3, self.kick)
	end
end

------------------------------------------------------------------------ beams

function Fire:burn(beam, muzzle, finish, way, on, dt)
	self.glow = math.min(1, math.max(0, self.glow + dt * (on and 12 or -6)))
	local hit = on and self.target or nil
	if hit and hit.melts then
		self:melt(beam, hit.point, way, dt)
	end
	-- The gun may be larger in a hand that is seen from afar.
	local size, above = 1, self.entity
	while above do
		size, above = size * above.scale.x, above.parent
	end
	self.ray.scale = vec(1 / size, 1 / size, 1 / size)

	local tremble, thick = Tools.between(1, 1.35), math.sqrt(self.size)
	self:stretch(self.core, beam, muzzle, finish, beam.width * thick)
	self:stretch(self.halo, beam, muzzle, finish, beam.width * thick * 3.2 * tremble)

	local wanted = hit and beam.light * Tools.between(0.85, 1.2) or 0
	self.impact = self.impact + math.max(-40 * dt, math.min(40 * dt, wanted - self.impact))
	self.hit_light:set("PointLight", { intensity = self.impact })
	self.muzzle_light:set("PointLight", { intensity = 2 * self.glow * tremble })
	self.muzzle_light.world_position = muzzle
	if hit then
		self.hit.world_position = hit.point
		Tools.face(self.hit, hit.normal)
	end
	if self.spraying ~= (hit ~= nil) then
		self.spraying = hit ~= nil
		for _, spray in ipairs(self.sprays) do
			spray:emit(self.spraying)
		end
	end
	self.noise:tune({ volume = self.volume * self.glow, paused = self.glow <= 0 })
	if on then
		self.kick = 0.004 * tremble
	end
end

-- Puts a band between two places. Its shader does the rest.
function Fire:stretch(band, beam, from, to, width)
	band.active = self.glow > 0
	if not band.active then
		return
	end
	local ray = camera.ray(vec())
	band.world_position = (from + to) * 0.5
	Tools.face(band, to - from)
	band.scale = vec(width, width, (to - from):length())
	band:set_shader("start", from)
	band:set_shader("finish", to)
	band:set_shader("eye", ray and ray.origin or from + vec(0, 1, 0))
	band:set_shader("width", width * self.glow)
	band:set_shader("wave", beam.wave)
end

-- Heats the place that the beam meets, and the edge of the hole that it went in by,
-- so that the glow comes out of it.
function Fire:melt(beam, at, way, dt)
	local radius, heat = beam.radius * self.size, beam.heat * self.power * dt
	local start = at + Tools.ball() * beam.wobble * self.size
	melt.heat(start - way * radius * 0.3, radius, heat, start + way * beam.depth * self.size, beam.far)
	local rim = self.rim
	if rim then
		local offset = at - rim
		local along = offset:dot(way)
		if (offset - way * along):length() > radius * 0.8 or along < -radius then
			rim = nil
		end
	end
	self.rim = rim or at
	if self.rim:distance(at) > radius * 0.5 then
		melt.heat(self.rim - way * radius * 0.3, radius * 1.3, heat * beam.rim, at)
	end
end

------------------------------------------------------------------------ shots

function Fire:launch(muzzle, finish, way)
	local left = {}
	for _, shot in ipairs(self.shots) do
		if shot:exists() then
			left[#left + 1] = shot
		end
	end
	local light, own = self:light()
	local tint = own and light or nil
	local straight = finish - muzzle
	straight = straight:length() > 0.01 and straight:normalized() or way
	local size = math.max(0.05, self.size)
	local shot = Tools.effect(self.kind == "plasma" and "bolt" or "charge", muzzle, size, tint)
	shot:script("shot"):go({
		by = self.entity, kind = self.kind, power = self.power, size = size, range = self.range,
		volume = self.volume, color = tint, shots = left,
	}, straight)
	left[#left + 1] = shot
	self.shots = left
	Tools.effect("flash", muzzle, 1, light)
	Tools.sound(self.kind, muzzle, self.volume, self.kind == "plasma" and 1 or 1.2)
end

return Fire
