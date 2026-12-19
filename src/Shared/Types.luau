export type ChairData = {
	ChairName: string,
	CFrame: CFrame,

	Index: number,
	Angle: number
}

export type LayoutData = {
	Type: string,
	Center: Vector3,
	
	Chairs: {ChairData},
	Metadata: {[string]: any}
}

export type AnimationProfile = "Default" | "Traversal" | "Combat"
export type CombatMode = "Barehanded" | "Chair"
export type LocomotionState = "Idle" | "Moving" | "Jumping" | "Freefall" | "Climbing" | "Sitting" | "Disabled"

export type MusicPack = {
	Name: string,
	
	Travel: Sound,
	Combat: Sound,
	Showdown: Sound
}

export type MusicPlayback = {
	Type: string,
	StartedAt: number,
	Duration: number?
}

export type ActionRequest = {
	Context: string,
	Action: string,
	Data: {}?
}

export type ActionExecution = {
	Character: Model,
	CombatState: CombatState,
	
	FightingType: "Barehanded" | "Chair",
	StyleName: string,
	
	InputName: string,
	InputState: Enum.UserInputState,
	InputObject: InputObject
}

export type HitJob = {
	Character: Model,
	
	Style: string,
	FightingType: string,
	Action: string,
	Context: string,
	
	Revision: number,
	Config: {},
	Active: boolean
}

export type EvasiveState = {
	Used: number,
	Revision: number,
	Active: boolean,

	WindowUntil: number,
	CooldownUntil: number,
	ResetAt: number,

	Cancel: ((brake: boolean?) -> ())?,
}

export type AttackState = {
	Revision: number,
	Phase: string,
	
	GracePeriodBlocked: boolean,
	PerfectStrikeBlocked: boolean,
	
	PendingPeriod: string?,
	
	Light: number,
	Finisher: number,
	PerfectStrike: number?
}

export type AerialState = {
	Active: boolean,
	Revision: number,
	Phase: string,
	
	Entry: string?,
	Move: string?,
	
	Light: number,
	PerfectStrike: number,
	
	JumpCount: number,
	CurrentAction: string?,
	
	ActivePeriod: {}?,
	PendingPeriod: string?,
	
	ActionWindowBlocked: boolean
}

export type CombatState = {
	Mode: CombatMode,
	Attack: AttackState,
	Aerial: AerialState,
	Evasive: EvasiveState,
	
	ActionAnimation: {
		Name: string,
		Type: string,
		Context: "Ground" | "Aerial"
	}?,
	
	PreviousAction: string?,
	CurrentAction: string?,
	PossibleActions: {[string]: boolean}?,
	
	ComboOpensAt: number,
	ComboClosesAt: number,
	
	LastStyleRevision: number,
	ServerAction: any?
}

export type ActionContext = {
	Character: Model,
	CombatState: CombatState,
	State: AerialState | AttackState,
	
	ActionType: string,
	Style: string,
	FightingType: string,
	
	Revision: number,
	Opponent: Model?,
	Data: {}
}

export type PlayerCombatValues = {
	FightingStyle: StringValue,
	FightingType: StringValue
}

export type PlayerState = {
	Player: Player,
	Combat: CombatState?,
	HitsBlockedUntil: number,
	
	GameState: "Lobby" | "Game" | "Combat",
	Movement: {
		Airborne: boolean,
		Traversing: boolean
	},
	
	Defense: {
		Blocking: boolean,
		PerfectGuardUntil: number?,
		InvulnerableUntil: number?
	},

	Ping: number?
}

return {}