-- Pose de impacto usando o braço direito (sem animações de violência explícita)
return {
	name = "Sayori Morta (R.Arm)", rig = "R6", loop = false, speed = 1.0,
	step = function(_, j)
		if j.RootJoint then j.RootJoint.Transform = CFrame.new(0, -0.35, 0) * CFrame.Angles(math.rad(18), 0, math.rad(-10)) end
		if j.Neck then j.Neck.Transform = CFrame.Angles(math.rad(26), math.rad(12), math.rad(-22)) end
		if j.RightShoulder then j.RightShoulder.Transform = CFrame.Angles(math.rad(-148), math.rad(18), math.rad(-24)) end
		if j.LeftShoulder then j.LeftShoulder.Transform = CFrame.Angles(math.rad(12), 0, math.rad(-10)) end
		if j.LeftHip then j.LeftHip.Transform = CFrame.Angles(math.rad(-16), 0, 0) end
		if j.RightHip then j.RightHip.Transform = CFrame.Angles(math.rad(14), 0, 0) end
	end,
}
