export type Wave = {
    Enemies: { { EnemyId: string, Amount: number, Interval: number } },
    WaveConfigs: {
        Duration: number?, --Default: 40
        Skippable: boolean?, --Default: true
    }?
}

export type Gamemode = {
    Waves: { Wave },
    GamemodeConfigs: {
        WaveRewards: (wavesCompleted: number) -> number,
        IntermissionDuration: number?, --Default: 5
    }
}

return {}
