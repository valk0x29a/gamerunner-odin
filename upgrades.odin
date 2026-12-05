package main

sharpenerPrice : int = 100;
isSharpenerUnlocked := false;
// const int sharpenerUpgradeIndex = 3;
shotgunPrice : int = 100;
isShotgunUnlocked := false;
sniperGunPrice : int = 0;
isSniperGunUnlocked := false;

decoyPrice : int = 100;
freezingGrenadePrice : int = 100;
explosiveGrenadePrice : int = 100;

currentHandgunUpgrade : int = 0;
handgunUpgradesCount : int = 2;
handgunUpgradesPrices : [1]int;
handgunUpgrade :: struct
{
    attackDamage : int,
    attackCooldown : f32,
}
handgunUpgrades : [2]handgunUpgrade;

currentDashUpgrade : int = 0;
dashUpgradesCount : int = 3;
dashUpgradesPrices : [2]int;
dashUpgrade :: struct
{
    numberOfDashes : int,
    dashCooldown : f32,
}
dashUpgrades : [3]dashUpgrade;

currentMaxHealthUpgrade : int = 0;
maxHealthUpgradesCount : int = 3;
maxHealthUpgradesPrices: [2]int;
maxHealthUpgrades: [3]int;

currentSharpenerMagazineUpgrade : int = 0;
sharpenerMagazineUpgradesCount : int = 5;
sharpenerMagazineUpgradesPrices: [4]int;
sharpenerMagazineUpgrades : [5]int;

currentSharpenerDamageUpgrade : int = 0;
sharpenerDamageUpgradesCount : int = 5;
sharpenerDamageUpgradesPrices : [4]int;
sharpenerDamageUpgrades : [5]int;

currentShotgunMagazineUpgrade : int = 0;
shotgunMagazineUpgradesCount : int = 5;
shotgunMagazineUpgradesPrices : [4]int;
shotgunMagazineUpgrades : [5]int;

currentShotgunCooldownUpgrade : int = 0;
shotgunCooldownUpgradesCount : int = 5;
shotgunCooldownUpgradesPrices : [4]int;
shotgunCooldownUpgrades : [5]f32;

currentShotgunBulletCountUpgrade : int = 0;
shotgunBulletCountUpgradesCount : int = 5;
shotgunBulletCountUpgradesPrices : [4]int;
shotgunBulletCountUpgrades : [5]int;

currentExploderUpgrade : int = 0;
exploderUpgradesCount : int = 2;
exploderUpgradesPrices : [1]int;
exploderUpgrade :: struct
{
    attackDamage : int,
    attackCooldown : f32,
    attackRange : f32,
}
exploderUpgrades : [2]exploderUpgrade;

exploderPrice : int = 100;
isExploderUnlocked := false;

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

IsBought :: proc(buyIndex : int) -> ^bool
{
    switch(buyIndex)
    {
        case 0: return &isSharpenerUnlocked;
        case 1: return &isShotgunUnlocked;
        case 2: return &isSniperGunUnlocked;
        case 6: return &isExploderUnlocked;
    };
    return nil;
}

GetPrice :: proc(buyIndex : int) -> int
{
    switch(buyIndex)
    {
        case 0: return sharpenerPrice;
        case 1: return shotgunPrice;
        case 2: return sniperGunPrice;
        case 3: return decoyPrice;
        case 4: return freezingGrenadePrice;
        case 5: return explosiveGrenadePrice;
        case 6: return exploderPrice;
    };
    return max(int);
}

GetBuyItem :: proc(buyIndex : int) -> ^entity
{
    switch(buyIndex)
    {
        case 0: return sharpener;
        case 1: return shotgun;
        case 2: return sniperGun;
        case 3: return decoy;
        case 4: return freezingGrenade;
        case 5: return explosiveGrenade;
        case 6: return exploder;
    };
    return nil;
}

GetUpgradeButtonText :: proc(upgradeIndex : int) -> cstring
{
    switch(upgradeIndex)
    {
        case 0: return "Upgrade Handgun";
        case 1: return "Upgrade Dash";
        case 2: return "Upgrade Max Health";
        case 3: return "Upgrade Magazine"; // Sharpener
        case 4: return "Upgrade Damage";
        case 5: return "Upgrade Magazine"; // Shotgun
        case 6: return "Upgrade Cooldown";
        case 7: return "Upgrade Pellets Count";
        case 8: return "Upgrade Exploder";
    };
    return "Invalid Upgrade Index";
}

GetCurrentUpgrade :: proc(upgradeIndex : int) -> ^int
{
    switch(upgradeIndex)
    {
        case 0: return &currentHandgunUpgrade;
        case 1: return &currentDashUpgrade;
        case 2: return &currentMaxHealthUpgrade;
        case 3: return &currentSharpenerMagazineUpgrade;
        case 4: return &currentSharpenerDamageUpgrade;
        case 5: return &currentShotgunMagazineUpgrade;
        case 6: return &currentShotgunCooldownUpgrade;
        case 7: return &currentShotgunBulletCountUpgrade;
        case 8: return &currentExploderUpgrade;
    };
    return nil;
}

GetUpgradesCount :: proc(upgradeIndex : int) -> int
{
    switch(upgradeIndex)
    {
        case 0: return handgunUpgradesCount;
        case 1: return dashUpgradesCount;
        case 2: return maxHealthUpgradesCount;
        case 3: return sharpenerMagazineUpgradesCount;
        case 4: return sharpenerDamageUpgradesCount;
        case 5: return shotgunMagazineUpgradesCount;
        case 6: return shotgunCooldownUpgradesCount;
        case 7: return shotgunBulletCountUpgradesCount;
        case 8: return exploderUpgradesCount;
    };
    return max(int);
}

GetUpgradeCost :: proc(upgradeIndex : int) -> int
{
    currentUpgrade : int = GetCurrentUpgrade(upgradeIndex)^;
    if(currentUpgrade == GetUpgradesCount(upgradeIndex)-1) { return max(int); }
    switch(upgradeIndex)
    {
        case 0: return handgunUpgradesPrices[currentUpgrade];
        case 1: return dashUpgradesPrices[currentUpgrade];
        case 2: return maxHealthUpgradesPrices[currentUpgrade];
        case 3: return sharpenerMagazineUpgradesPrices[currentUpgrade];
        case 4: return sharpenerDamageUpgradesPrices[currentUpgrade];
        case 5: return shotgunMagazineUpgradesPrices[currentUpgrade];
        case 6: return shotgunCooldownUpgradesPrices[currentUpgrade];
        case 7: return shotgunBulletCountUpgradesPrices[currentUpgrade];
        case 8: return exploderUpgradesPrices[currentUpgrade];
    };
    return max(int);
}

PrepareUpgrades :: proc()
{
    handgunUpgrades[0].attackCooldown = 0.5;
    handgunUpgrades[0].attackDamage = 10;

    handgunUpgrades[1].attackCooldown = 0.25;
    handgunUpgrades[1].attackDamage = 12;
    handgunUpgradesPrices[0] = 100;

    dashUpgrades[0].dashCooldown = 2.0;
    dashUpgrades[0].numberOfDashes = 1;

    dashUpgrades[1].dashCooldown = 1.5;
    dashUpgrades[1].numberOfDashes = 2;
    dashUpgradesPrices[0] = 100;

    dashUpgrades[2].dashCooldown = 0.75;
    dashUpgrades[2].numberOfDashes = 3;
    dashUpgradesPrices[1] = 200;

    maxHealthUpgrades[0] = 100;
    maxHealthUpgrades[1] = 125;
    maxHealthUpgradesPrices[0] = 100;
    maxHealthUpgrades[2] = 150;
    maxHealthUpgradesPrices[1] = 200;


    sharpenerMagazineUpgrades[0] = 20;
    sharpenerMagazineUpgrades[1] = 22;
    sharpenerMagazineUpgrades[2] = 24;
    sharpenerMagazineUpgrades[3] = 26;
    sharpenerMagazineUpgrades[4] = 28;
    sharpenerMagazineUpgradesPrices[0] = 100;
    sharpenerMagazineUpgradesPrices[1] = 200;
    sharpenerMagazineUpgradesPrices[2] = 300;
    sharpenerMagazineUpgradesPrices[3] = 400;

    sharpenerDamageUpgrades[0] = 5;
    sharpenerDamageUpgrades[1] = 6;
    sharpenerDamageUpgrades[2] = 8;
    sharpenerDamageUpgrades[3] = 10;
    sharpenerDamageUpgrades[4] = 12;
    sharpenerDamageUpgradesPrices[0] = 100;
    sharpenerDamageUpgradesPrices[1] = 200;
    sharpenerDamageUpgradesPrices[2] = 300;
    sharpenerDamageUpgradesPrices[3] = 400;

    shotgunMagazineUpgrades[0] = 4;
    shotgunMagazineUpgrades[1] = 5;
    shotgunMagazineUpgrades[2] = 6;
    shotgunMagazineUpgrades[3] = 7;
    shotgunMagazineUpgrades[4] = 8;
    shotgunMagazineUpgradesPrices[0] = 100;
    shotgunMagazineUpgradesPrices[1] = 200;
    shotgunMagazineUpgradesPrices[2] = 300;
    shotgunMagazineUpgradesPrices[3] = 400;

    shotgunCooldownUpgrades[0] = 2.0;
    shotgunCooldownUpgrades[1] = 1.0;
    shotgunCooldownUpgrades[2] = 0.75;
    shotgunCooldownUpgrades[3] = 0.6;
    shotgunCooldownUpgrades[4] = 0.5;
    shotgunCooldownUpgradesPrices[0] = 100;
    shotgunCooldownUpgradesPrices[1] = 200;
    shotgunCooldownUpgradesPrices[2] = 300;
    shotgunCooldownUpgradesPrices[3] = 400;

    shotgunBulletCountUpgrades[0] = 3;
    shotgunBulletCountUpgrades[1] = 4;
    shotgunBulletCountUpgrades[2] = 5;
    shotgunBulletCountUpgrades[3] = 6;
    shotgunBulletCountUpgrades[4] = 7;
    shotgunBulletCountUpgradesPrices[0] = 100;
    shotgunBulletCountUpgradesPrices[1] = 200;
    shotgunBulletCountUpgradesPrices[2] = 300;
    shotgunBulletCountUpgradesPrices[3] = 400;

    exploderUpgrades[0].attackCooldown = 4.0;
    exploderUpgrades[0].attackDamage = 16;
    exploderUpgrades[0].attackRange = 150.0;

    exploderUpgrades[1].attackCooldown = 2.0;
    exploderUpgrades[1].attackDamage = 16;
    exploderUpgrades[1].attackRange = 200.0;
    exploderUpgradesPrices[0] = 100;
}

SetUpgrades :: proc()
{
    playerTemplate.dashCooldown = dashUpgrades[currentDashUpgrade].dashCooldown;
    playerTemplate.numberOfDashes = dashUpgrades[currentDashUpgrade].numberOfDashes;
    playerTemplate.health = maxHealthUpgrades[currentMaxHealthUpgrade];
    player.numberOfDashes = dashUpgrades[currentDashUpgrade].numberOfDashes;
    player.dashCooldown = dashUpgrades[currentDashUpgrade].dashCooldown;
    handgun.attackCooldown = handgunUpgrades[currentHandgunUpgrade].attackCooldown;
    handgun.attackDamage = handgunUpgrades[currentHandgunUpgrade].attackDamage;
    sharpenerTemplate.ammoCount = sharpenerMagazineUpgrades[currentSharpenerMagazineUpgrade];
    sharpener.attackDamage = sharpenerDamageUpgrades[currentSharpenerDamageUpgrade];
    shotgunTemplate.ammoCount = shotgunMagazineUpgrades[currentShotgunMagazineUpgrade];
    shotgun.attackCooldown = shotgunCooldownUpgrades[currentShotgunCooldownUpgrade];
    shotgun.count = shotgunBulletCountUpgrades[currentShotgunBulletCountUpgrade];
    exploderTemplate.attackCooldown = exploderUpgrades[currentExploderUpgrade].attackCooldown;
    exploder.attackCooldown = exploderTemplate.attackCooldown;
    exploder.attackDamage = exploderUpgrades[currentExploderUpgrade].attackDamage;
    exploder.attackRange = exploderUpgrades[currentExploderUpgrade].attackRange;
}
