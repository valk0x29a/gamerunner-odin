package main

isExploderUnlocked : bool;

GetItemName :: proc(buyIndex : int) -> cstring
{
    switch(buyIndex)
    {
        case 0: return "Sharpener";
        case 1: return "Shotgun";
        case 2: return "Sniper Gun";
        case 3: return "Decoy";
        case 4: return "Freezing Grenade";
        case 5: return "Explosive Grenade";
        case 6: return "Exploder";
    };
    return "Invalid Buy Index";
}
