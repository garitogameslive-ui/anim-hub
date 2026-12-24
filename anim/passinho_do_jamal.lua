return {
	name = "Passinho do Jamal", rig = "R6", loop = true, speed = 8.4,
	step = function(t, j)
		local k = math.sin(t)
		if j.RootJoint then j.RootJoint.Transform = CFrame.new(k * 0.28, -math.abs(k) * 0.22, 0) * CFrame.Angles(0, k * 0.5, -k * 0.15) end
		if j.RightHip then j.RightHip.Transform = CFrame.Angles(math.rad(-38) * math.max(0, k), 0, math.rad(16)) end
		if j.LeftHip then j.LeftHip.Transform = CFrame.Angles(math.rad(-38) * math.max(0, -k), 0, math.rad(-16)) end
		if j.LeftShoulder then j.LeftShoulder.Transform = CFrame.Angles(math.rad(-55), 0, math.rad(-35 + k * 25)) end
		if j.RightShoulder then j.RightShoulder.Transform = CFrame.Angles(math.rad(-30), 0, math.rad(35 - k * 25)) end
	end,
}
