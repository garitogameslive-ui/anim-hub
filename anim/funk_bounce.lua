return {
	name = "Funk Bounce", rig = "R6", loop = true, speed = 8.8,
	step = function(t, j)
		local b = math.abs(math.sin(t))
		if j.RootJoint then j.RootJoint.Transform = CFrame.new(0, -b * 0.28, 0) * CFrame.Angles(0, math.sin(t * 0.5) * 0.2, 0) end
		if j.LeftHip then j.LeftHip.Transform = CFrame.Angles(math.rad(-32) * b, 0, 0) end
		if j.RightHip then j.RightHip.Transform = CFrame.Angles(math.rad(-32) * b, 0, 0) end
	end,
}
