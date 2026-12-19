-- The config for the dev build style's Barehanded fighting type

const Barehanded = {
	AttackDisabledWindow = 0.9,

	Movement = {
		Speed = 12,
		CanJump = true,

		SpeedMultipliers = {
			Forward = 1,
			Backward = 1,
			Left = 1,
			Right = 1
		},

		JumpHeight = 7.2,
		JumpCooldown = 1
	},

	Attacks = {
		-- // Light strings \\ --
		Attack_1_0_0 = {	
			-- The type of period the attack has (if at all)
			Period = {
				Type = "GracePeriod",
				Duration = 0.25
			},

			-- Combo properties of the attack
			Combo = {
				Opener = true, -- Is this an opener attack
				Next = {
					"Attack_1_0_0",
					"Attack_2_0_0",
					"Attack_1_1_0"
				}, -- Possible attacks after this one

				NextWindow = {
					Start = 0.2,
					Finish = 1.2
				}
			},

			-- How it behaves with the performer
			Behavior = {
				SpeedMultiplier = 0.8 -- Speed multiplier while attack is being performed
			},

			-- How it interacts with a guarding opponent
			Interaction = {
				Guard = "Block",
				Deflectable = true
			},

			-- Hit registrations of the attack
			HitRegs = {
				{
					Trigger = {
						Type = "Marker",
						Marker = "Hit"
					},

					Mode = {
						Type = "Once"
					},

					Registration = {
						Type = "Hitbox",
						Size = Vector3.new(3, 5, 3),
						Offset = CFrame.new(0, 0, -3)
					}
				}
			}
		},

		Attack_2_0_0 = {
			Period = {
				Type = "GracePeriod",
				Duration = 0.25
			},

			Combo = {
				Opener = false,
				Next = {"Attack_3_0_0", "Attack_2_1_0"},
				NextWindow = {
					Start = 0.2,
					Finish = 1.2
				}
			},

			Behavior = {
				SpeedMultiplier = 0.8
			},

			Interaction = {
				Guard = "Block",
				Deflectable = true
			},

			HitRegs = {
				{
					Trigger = {
						Type = "Marker",
						Marker = "Hit"
					},

					Mode = {
						Type = "Once"
					},

					Registration = {
						Type = "Hitbox",
						Size = Vector3.new(3, 5, 3),
						Offset = CFrame.new(0, 0, -3)
					}
				}
			}
		},

		Attack_3_0_0 = {
			Period = {
				Type = "GracePeriod",
				Duration = 0.25
			},

			Combo = {
				Opener = false,
				Next = {"Attack_3_1_0"},
				NextWindow = {
					Start = 0.2,
					Finish = 1.2
				}
			},

			Behavior = {
				SpeedMultiplier = 0.8
			},

			Interaction = {
				Guard = "Block",
				Deflectable = true
			},

			HitRegs = {
				{
					Trigger = {
						Type = "Marker",
						Marker = "Hit"
					},

					Mode = {
						Type = "Once"
					},

					Registration = {
						Type = "Hitbox",
						Size = Vector3.new(3, 5, 3),
						Offset = CFrame.new(0, 0, -3)
					}
				}
			}
		},

		-- // Finishers \\ --
		Attack_1_1_0 = {
			Period = {
				Type = "PerfectStrike",
				Duration = 0.2
			},

			Combo = {
				Opener = false,
				Next = {"Attack_1_1_1"},
				NextWindow = {
					Start = 0.2,
					Finish = 2
				}
			},

			Behavior = {
				SpeedMultiplier = 0.7
			},

			Interaction = {
				Guard = "Break",
				Deflectable = true
			},

			HitRegs = {
				{
					Trigger = {
						Type = "Marker",
						Marker = "Hit"
					},

					Mode = {
						Type = "Once"
					},

					Registration = {
						Type = "Hitbox",
						Size = Vector3.new(5, 5, 6),
						Offset = CFrame.new(0, 0, -5)
					}
				}
			},

			HitEffects = {Stagger = 1.5}
		},

		Attack_2_1_0 = {
			Period = {
				Type = "PerfectStrike",
				Duration = 0.2
			},

			Combo = {
				Opener = false,
				Next = {"Attack_2_1_1"},
				NextWindow = {
					Start = 0.2,
					Finish = 2
				}
			},

			Behavior = {
				SpeedMultiplier = 0.7
			},

			Interaction = {
				Guard = "Break",
				Deflectable = true
			},

			HitRegs = {
				{
					Trigger = {
						Type = "Marker",
						Marker = "Hit"
					},

					Mode = {
						Type = "Once"
					},

					Registration = {
						Type = "Hitbox",
						Size = Vector3.new(3, 5, 3),
						Offset = CFrame.new(0, 0, -3)
					}
				}
			},

			HitEffects = {Stagger = 1.5}
		},

		Attack_3_1_0 = {
			Period = {
				Type = "PerfectStrike",
				Duration = 0.2
			},

			Combo = {
				Opener = false,
				Next = {"Attack_3_1_1"},
				NextWindow = {
					Start = 0.2,
					Finish = 2
				}
			},

			Behavior = {
				SpeedMultiplier = 0.7
			},

			Interaction = {
				Guard = "Break",
				Deflectable = true
			},

			HitEffects = {Stagger = 2.5},

			HitRegs = {
				{
					Trigger = {
						Type = "Marker",
						Marker = "Hit"
					},

					Mode = {
						Type = "Once"
					},

					Registration = {
						Type = "Hitbox",
						Size = Vector3.new(3, 5, 3),
						Offset = CFrame.new(0, 0, -3)
					}
				}
			},
		},

		-- // Perfect Strikes \\ --
		Attack_1_1_1 = {
			PerfectStrike = {
				RequiresHeatMode = true,
				HeatCost = 10,
			},

			Behavior = {
				SpeedMultiplier = 0.6
			},

			Interaction = {
				Guard = "HeavyBreak",
				Deflectable = false
			},

			HitRegs = {
				{
					Trigger = {
						Type = "Marker",
						Marker = "Hit"
					},

					Mode = {
						Type = "Once"
					},

					Registration = {
						Type = "Hitbox",
						Size = Vector3.new(3, 5, 3),
						Offset = CFrame.new(0, 0, -3)
					}
				}
			},

			HitEffects = {Stun = 2},
			QTEs = {
				[1] = "Chairsnatch"
			}
		},

		Attack_2_1_1 = {
			PerfectStrike = {
				RequiresHeatMode = true,
				HeatCost = 10
			},

			Behavior = {
				SpeedMultiplier = 0.6
			},

			Interaction = {
				Guard = "HeavyBreak",
				Deflectable = false
			},

			HitRegs = {
				{
					Trigger = {
						Type = "Marker",
						Marker = "Hit"
					},

					Mode = {
						Type = "Once"
					},

					Registration = {
						Type = "Hitbox",
						Size = Vector3.new(3, 5, 3),
						Offset = CFrame.new(0, 0, -3)
					}
				}
			},

			HitEffects = {Stun = 2.5},
			QTEs = {
				[1] = "Chairsnatch"
			}
		},

		Attack_3_1_1 = {
			PerfectStrike = {
				RequiresHeatMode = true,
				HeatCost = 20,

				QTEs = {
					[1] = "Chairsnatch",
					[2] = "Hornet" -- Brutal counter that inflicts heavy stun
				}
			},

			Behavior = {
				SpeedMultiplier = 0.6
			},

			Interaction = {
				Guard = "Ignore",
				Deflectable = false
			},

			HitEffects = {Stun = 3},

			HitRegs = {
				{
					Trigger = {
						Type = "Marker",
						Marker = "Hit"
					},

					Mode = {
						Type = "Once"
					},

					Registration = {
						Type = "Hitbox",
						Size = Vector3.new(3, 5, 3),
						Offset = CFrame.new(0, 0, -3)
					}
				}
			},
		}
	},
	
	Evasive = {
		Type = "Dodge",
		
		Settings = {
			AmountOfDodges = 3,
			DodgeDistance = 4,
			DodgeSpeed = 48,

			DodgeWindow = 0.2,
			DodgeCooldown = 3,
			DodgeReset = 1.2,
		},
	},
	
	-- // Aerial \\ --
	Aerial = {
		-- Delay after jumping before
		-- the first input window opens
		Period = {
			Delay = 0.3,
			Duration = 0.3
		},

		-- Raw inputs
		Inputs = {
			AttackHeavy = "AttackHeavy",
			Jump = "Jump"
		},

		Actions = {
			AttackHeavy = {
				Type = "Attack",
				Period = {
					Type = "PerfectStrike",
					Duration = 0.2
				}
			},

			Jump = {
				Type = "DoubleJump",
				Period = {
					Type = "PerfectStrike",
					Delay = 0.35,
					Duration = 0.2,

					Followups = {
						AttackHeavy = "Wirestrike"
					}
				}
			},

			Wirestrike = {
				Type = "Attack"
			}
		},
	}
}

return table.freeze(Barehanded)