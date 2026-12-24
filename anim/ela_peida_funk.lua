return {
	name = "Ela Peida Funk", rig = "R6", loop = true, speed = 9.6,
	step = function(t, j)
		local p = math.abs(math.sin(t))
		local s = math.sin(t * 2)
		if j.RootJoint then j.RootJoint.Transform = CFrame.new(0, -p * 0.34, 0) * CFrame.Angles(math.rad(14) * p, s * 0.32, 0) end
		if j.LeftHip then j.LeftHip.Transform = CFrame.Angles(math.rad(-25) * p, 0, math.rad(-22) * p) end
		if j.RightHip then j.RightHip.Transform = CFrame.Angles(math.rad(-25) * p, 0, math.rad(22) * p) end
		if j.Neck then j.Neck.Transform = CFrame.Angles(math.rad(-12) * p, s * 0.25, 0) end
	end,
}
