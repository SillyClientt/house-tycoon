--!strict
local CFG_TYPES = require(script.Parent.ConfigTypes)

export type NPCData = {
	Name: string?,
	Gender: string,
	Type: CFG_TYPES.NPCCategory,
	Rarity: CFG_TYPES.Rarity?,
	BodyColor: string,
	Hair: string?,
	WorkLocation: string?,
	Player: string?,
}

export type BuildingData = {
	Pivot: string,
	Type: string,
	Level: number,
	Tax: number,
	
	Construction: {
		Built: boolean,
		Progress: number
	}
}

export type AmbientNPCData = {
	DefiningState: 'Peace' | 'War',
	State: string,
	Type: string,
	Model: Model,
	Position: Vector3Value,
	Animator: Animator,
	Humanoid: Humanoid,
	RootPart: BasePart,
	Track: AnimationTrack,
	
	LastAcknowledge: number,
	LastIdle: number,
	Pathing: boolean,
	Acknowledging: boolean,
	Subverted: boolean,
	Stationed: boolean,
	PathIndex: number,

	MoveAnimation: Animation,
	IdleAnimation: Animation,
	
	Stats: {
		Gui: BillboardGui,
		Levels: Frame,
		HealthBar: Frame,
	}?,
	
	Level: number?,
	Path: {Vector3Value}?
}

export type TroopData = {
	Target: number?,
	Group: string,
	Dispensed: boolean,
	ConfigKey: string,
	Index: string | number,
	Level: number,
	State: string,
	LastState: string,
	LastHit: number,
	Health: number,
	LastUpdate: number?,
	RelCFrame: CFrame | {
		X: number,
		Y: number,
		Z: number
	}
}

export type ActiveTrooperData = {
	Target: ActiveTrooperData?,
	
	ConfigKey: string,
	Index: string | number,
	
	Model: Model,
	RootPart: BasePart,
	Animator: Animator,
	Humanoid: Humanoid,
	
	Level: number,
	State: string,
	LastState: string,
	Health: number,
	MaxHealth: number,
	
	Stats: BillboardGui,
	HealthBar: Frame,
	
	Track: AnimationTrack?,
	Animations: {
		Idle: Animation,
		Run: Animation,
		Attack: Animation
	}
}

return nil
