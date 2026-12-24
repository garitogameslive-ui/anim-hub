return {
	name = "Tweenslop", rig = "R6", loop = true, speed = 9.0,
	step = function(t, j)
		local s = math.sin(t)
		if j.RootJoint then j.RootJoint.Transform = CFrame.new(s * 0.22, math.abs(math.cos(t)) * 0.25, 0) * CFrame.Angles(0, s * 0.45, s * 0.18) end
		if j.Neck then j.Neck.Transform = CFrame.Angles(s * 0.2, -s * 0.35, -s * 0.22) end
		if j.LeftShoulder then j.LeftShoulder.Transform = CFrame.Angles(math.rad(-45 + s * 40), 0, math.rad(-25)) end
		if j.RightShoulder then j.RightShoulder.Transform = CFrame.Angles(math.rad(-45 - s * 40), 0, math.rad(25)) end
	end,
}
