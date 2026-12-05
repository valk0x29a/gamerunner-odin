package main

import rl "vendor:raylib"

GetGrenadeText :: proc() -> cstring
{
    if(equippedGrenade == decoy) { return "Decoy"; }
    if(equippedGrenade == freezingGrenade) { return "Freezing Grenade"; }
    if(equippedGrenade == explosiveGrenade) { return "Explosvie Grenade"; }
    else { return "Not a Grenade!!!"; }
}


DrawPlayerHUD :: proc()
{
    waveText : cstring;
    if(nextWaveTimer > 0)
    {
        waveText = rl.TextFormat("    Next Wave starts in: %.1fs", nextWaveTimer);
        rl.DrawText("Press 'K' to skip the Interwave", 425, 60, 20, rl.RED);
    }
    else
    {
        waveText = rl.TextFormat("Current Wave: %d / Enemies left: %d", currentWaveIndex, enemiesCount);
    }
    rl.DrawText(waveText, 325, 20, 40, rl.RED);

    rl.DrawText(rl.TextFormat("Number of Dashes: %d", player.numberOfDashes), 550, 670, 20, rl.RED);
    rl.DrawText(rl.TextFormat("Player Health: %d", player.health), 25, 685, 20, rl.RED);
    rl.DrawText(rl.TextFormat("Cash: %d", playerCash), 25, 25, 20, rl.RED);
    text : cstring = player.reloadCooldown > 0 ? "Reloading..." : rl.TextFormat("Ammo: %d/%d", equippedWeapon.ammoCount, GetTemplate(equippedWeapon.templateIndex).ammoCount);
    rl.DrawText(text, 1155, 685, 20, rl.RED);
    rl.DrawText(equippedWeapon == handgun ? "Handgun" : GetItemName(equippedWeapon.buttonIndex), 1155, 660, 20, rl.RED);
    if(equippedGrenade != nil)
    {
        rl.DrawText(rl.TextFormat("Equipped Grenade:\n %s", GetGrenadeText()), 1080, 595, 20, rl.RED);
        rl.DrawText(rl.TextFormat("Count: %d", equippedGrenade.count), 1125, 635, 20, rl.RED);
    }
    if(isExploderUnlocked)
    {
        exploderText : cstring = exploder.attackCooldown <= 0 ? "Exploder ready" : rl.TextFormat("Exploder ready in %.1fs", exploder.attackCooldown);
        rl.DrawText(exploderText, 25, 655, 20, rl.RED);
    }
}
