export type EnemyProperties = {
    Name: string,
    Health: number,
    MaxHealth: number,
    WalkSpeed: number,
    KillReward: number,
}

export type Enemy = EnemyProperties & {
    Id: string,
    UniqueId: string,
    SpawnedAt: number, --time
    DistanceTravelled: number,
    Position: Vector3,
}

return {}
