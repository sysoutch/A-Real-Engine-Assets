-- What the scripts of the gun share.
local Tools = {}

local HOME = "library/melt-gun/"
-- Pieces of rock that fly about, which shots go through.
local ALL_BUT_PIECES = 0x7fffffff
-- How much of the sparks and smoke a computer has to draw.
local SHARES = { lowest = 0.35, low = 0.5, medium = 0.75 }

function Tools.file(name)
	return HOME .. name
end

-- The part of an object that has this name.
function Tools.part(object, name)
	for _, child in ipairs(object.children) do
		if child.name == name then
			return child
		end
	end
end

-- Somewhere between two numbers.
function Tools.between(low, high)
	return low + (high - low) * math.random()
end

-- Somewhere in a ball around zero.
function Tools.ball()
	local between = Tools.between
	return vec(between(-1, 1), between(-1, 1), between(-1, 1)):limited(1)
end

-- Turns an object until the axis -Z looks this way. The parts of the effects lie so
-- that they then fly along it.
function Tools.face(object, way)
	-- Straight up has no side to it.
	if math.abs(way.y) > 0.999 then
		way = way + vec(0.01, 0, 0)
	end
	object:look_at(object.world_position + way)
end

local function is_within(object, top)
	while object do
		if object == top then
			return true
		end
		object = object.parent
	end
	return false
end

local function melts(object)
	while object do
		if object:get("Meltable") then
			return true
		end
		object = object.parent
	end
	return false
end

-- The first solid thing in this direction, through the holes of what melted, or nil.
-- `by` is the gun. Whoever holds it is not in its way.
function Tools.trace(by, from, way, range)
	local rock = melt.ray(from, way, range)
	if rock then
		rock.melts, range = true, rock.distance
	end
	local own = by:exists() and by or nil
	for _, hit in ipairs(physics.raycast_all(from, way, { distance = range, mask = ALL_BUT_PIECES })) do
		-- Without a normal the ray starts inside of it.
		local is_own = own and (is_within(own, hit.object) or is_within(hit.object, own))
		if hit.normal:length() > 0 and not is_own and not melts(hit.collider) then
			hit.melts = false
			return hit
		end
	end
	return rock
end

-- What takes the color of the gun. Fire and smoke have their own.
local TINTED = { Glow = true, Trail = true, Core = true }

-- Makes an effect fit the quality of the picture, and gives it another color if
-- the gun has one of its own.
local function fit(object, share, color)
	local emitter = object:get("ParticleEmitter")
	if emitter and (share < 1 or color) then
		local settings = emitter.settings
		local changes = { rate = settings.rate * share }
		if #settings.bursts > 0 then
			local count = math.max(1, math.floor(settings.bursts[1].count * share + 0.5))
			changes.bursts = { { time = 0, count = count } }
		end
		if color and TINTED[object.name] then
			changes.color = settings.color
			for _, step in ipairs(changes.color) do
				step[2] = { color.x, color.y, color.z, step[2][4] }
			end
		end
		object:set("ParticleEmitter", { settings = changes })
	end
	if color and object:get("PointLight") then
		object:set("PointLight", { color = color })
	end
	for _, child in ipairs(object.children) do
		fit(child, share, color)
	end
end

-- Adds an effect. `size` makes all of it larger. With a `color`, it gets that one.
function Tools.effect(name, place, size, color)
	local effect = spawn(HOME .. name .. ".prefab.ron", place)
	effect.scale = vec(size, size, size)
	fit(effect, SHARES[quality.get()] or 1, color)
	return effect
end

function Tools.sound(name, place, volume, pitch)
	if volume > 0 then
		audio.play(HOME .. name .. ".wav", { volume = volume, pitch = pitch, variation = 0.08, position = place })
	end
end

return Tools
