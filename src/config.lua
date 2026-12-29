local config = {
  version = 1;
  enabled = true;

  Duos = {
    AirControl = true;
    BitterEnd = true;
    BleedingHeart = true;
    BlindingSmite = true;
    BloodBorn = true;
    BubblingCauldron = true;
    BurntOffering = true;
    ColdHearted = true;
    DifferentLeague = true;
    DiscerningTaste = true;
    EnergyOverflow = true;
    ExplosiveSparks = true;
    FamilyReunion = true;
    FamilyTrade = true;
    GentleCaress = true;
    GildedHook = true;
    GlacialAdvance = true;
    GoldenRule = true;
    HotIron = true;
    IngeniousInvention = true;
    IntertwinedFate = true;
    KindledSpirit = true;
    LandMine = true;
    NastyComeback = true;
    OrbitalRing = true;
    PermafrostShield = true;
    PlasmicCapacitor = true;
    RazorShoals = true;
    RoomTemperature = true;
    RoyalBanquet = true;
    SacrosanctAlms = true;
    SolarEclipse = true;
    SolarFlare = true;
    SpontaneousCombustion = true;
    StormFront = true;
    TectonicCycle = true;
    TippedScales = true;
    WinterSolstice = true;
    WishingWell = true;
  };

  Experimental = {
    BoilingBlood = false;

    ConvectiveVortex = false;

    VolcanicEruption = false;

    SpitefulStrength = false;

    VolcanicRift = false;

    WarsongRally = false;

    DifferentLeagueAlt = false;

    GlacialAdvanceAlt = false;

    HotIronAlt = false;

    SolarFlareAlt = false;

    ApocalypticStorm = false;

    WinterSolsticeAlt = false;

    Pandemonium = false;

    ZagreusJourney = false;

    HermesDuos = false;

    -- lets Droppable Gods offer Artemis, Athena, Dionysus and Hades as regular boon rewards and in shops
    DroppableGodRewards = false;
  };

  Options = {
    OneDuoPerPair = false;

    -- resets all timed cooldowns (like Volcanic Strike, Unseen Ire, etc.) at the start of each encounter
    -- cd resets are picked up by tectonic cycle
    TectonicCycleResetsCooldowns = false;
  };
}

return config
