package main
import rl "vendor:raylib"
//

basicTemplate :: entity {
    isEnabled = true,
}

playerTemplate : entity;
sharpenerTemplate : entity;
shotgunTemplate : entity;
exploderTemplate : entity;

GetPlayerTemplate :: proc() -> entity {
    newEntity : entity = basicTemplate
    newEntity.position = Vector2(500, 500);
    newEntity.size = Vector2(16, 16);
    newEntity.defaultColor = rl.VIOLET;
    newEntity.type = PLAYER;
    newEntity.speed = 128.0;
    newEntity.dashDistance = 128;
    newEntity.health = 100;
    newEntity.damagedCooldown = 0.125;
    newEntity.damagedColor = rl.RED;
    newEntity.templateIndex = 1;
    return newEntity;
}

GetNormalEnemyTemplate :: proc() -> entity {
    newEntity : entity = basicTemplate;
    newEntity.size = Vector2(20, 20);
    newEntity.pivot = Vector2(0.5, 0.5);
    newEntity.defaultColor = rl.GREEN;
    newEntity.type = ENEMY;
    newEntity.speed = 150.0;
    newEntity.attackDamage = 10;
    newEntity.attackCooldown = 0.5;
    newEntity.attackRange = 25.0;
    newEntity.health = 30;
    newEntity.damagedCooldown = 0.125;
    newEntity.damagedColor = rl.RED;
    newEntity.stamina = 250.0;
    newEntity.staminaRegenerationSpeed = 50.0;
    newEntity.flipTimer = 1.0;
    newEntity.cashDropAmount = 50;
    newEntity.templateIndex = 11;
    newEntity.drag = 12.0;
    return newEntity;
}

GetBigEnemyTemplate :: proc() -> entity {
    newEntity : entity = basicTemplate;
    newEntity.size = Vector2(64, 64);
    newEntity.pivot = Vector2(0.5, 0.5);
    newEntity.defaultColor = rl.DARKPURPLE;
    newEntity.type = ENEMY;
    newEntity.speed = 35.0;
    newEntity.attackDamage = 20;
    newEntity.attackCooldown = 0.5;
    newEntity.attackRange = 50.0;
    newEntity.health = 40;
    newEntity.damagedCooldown = 0.125;
    newEntity.damagedColor = rl.RED;
    newEntity.stamina = 100.0;
    newEntity.staminaRegenerationSpeed = 20.0;
    newEntity.flipTimer = 2.0;
    newEntity.cashDropAmount = 100;
    newEntity.templateIndex = 2;
    newEntity.drag = 16.0;
    return newEntity;
}

GetFastEnemyTemplate :: proc() -> entity {
    newEntity : entity = basicTemplate;
    newEntity.size = Vector2(16, 16);
    newEntity.pivot = Vector2(0.5, 0.5);
    newEntity.defaultColor = rl.DARKPURPLE;
    newEntity.type = ENEMY;
    newEntity.speed = 225.0;
    newEntity.attackDamage = 10;
    newEntity.attackCooldown = 0.25;
    newEntity.attackRange = 25.0;
    newEntity.health = 20;
    newEntity.damagedCooldown = 0.125;
    newEntity.damagedColor = rl.RED;
    newEntity.stamina = 500.0;
    newEntity.staminaRegenerationSpeed = 100.0;
    newEntity.flipTimer = 0.5;
    newEntity.cashDropAmount = 50;
    newEntity.templateIndex = 3;
    newEntity.drag = 8.0;
    return newEntity;
}

GetBossEnemyTemplate :: proc() -> entity {
    newEntity : entity = basicTemplate;
    newEntity.size = Vector2(96, 96);
    newEntity.pivot = Vector2(0.5, 0.5);
    newEntity.defaultColor = rl.ORANGE;
    newEntity.type = ENEMY;
    newEntity.dashingEnemy = true;
    newEntity.dashDistance = 128;
    newEntity.dashCooldown = 5.0;
    newEntity.speed = 35.0;
    newEntity.attackDamage = 25;
    newEntity.attackCooldown = 0.5;
    newEntity.attackRange = 100.0;
    newEntity.health = 100;
    newEntity.damagedCooldown = 0.125;
    newEntity.damagedColor = rl.RED;
    newEntity.stamina = 500.0;
    newEntity.staminaRegenerationSpeed = 100.0;
    newEntity.flipTimer = 2.0;
    newEntity.cashDropAmount = 250;
    newEntity.templateIndex = 12;
    newEntity.drag = 16.0;
    return newEntity;
}

GetDashyEnemyTemplate :: proc() -> entity {
    newEntity : entity = basicTemplate;
    newEntity.size = Vector2(16, 16);
    newEntity.pivot = Vector2(0.5, 0.5);
    newEntity.defaultColor = rl.PURPLE;
    newEntity.type = ENEMY;
    newEntity.dashingEnemy = true;
    newEntity.dashDistance = 128;
    newEntity.dashCooldown = 2.0;
    newEntity.speed = 225.0;
    newEntity.attackDamage = 10;
    newEntity.attackCooldown = 0.25;
    newEntity.attackRange = 25.0;
    newEntity.health = 30;
    newEntity.damagedCooldown = 0.125;
    newEntity.damagedColor = rl.RED;
    newEntity.stamina = 500.0;
    newEntity.staminaRegenerationSpeed = 100.0;
    newEntity.flipTimer = 0.5;
    newEntity.cashDropAmount = 150;
    newEntity.templateIndex = 13;
    newEntity.drag = 8.0;
    return newEntity;
}

GetHealthHitboxTemplate :: proc() -> entity {
    healthHitbox : entity = basicTemplate;
    healthHitbox.pivot = Vector2(0.5, 0.5);
    healthHitbox.defaultColor = rl.BLUE;
    healthHitbox.type = HEALTH_HITBOX;
    healthHitbox.damagedCooldown = 0.125;
    healthHitbox.damagedColor = rl.RED;
    healthHitbox.templateIndex = 4;
    return healthHitbox;
}

GetHandgunTemplate :: proc() -> entity {
    handgun : entity = basicTemplate;
    handgun.attackRange = 10.0;
    handgun.ammoCount = 7;
    handgun.reloadCooldown = 2.5;
    handgun.isAutomatic = true;
    handgun.templateIndex = 5;
    return handgun;
}

GetSharpenerTemplate :: proc() -> entity {
    sharpener : entity = basicTemplate;
    sharpener.attackCooldown = 0.2;
    sharpener.attackRange = 10.0;
    sharpener.reloadCooldown = 4.0;
    sharpener.isAutomatic = true;
    sharpener.canBeEquipped = true;
    sharpener.buttonIndex = 0;
    sharpener.templateIndex = 6;
    return sharpener;
}

GetShotgunTemplate :: proc() -> entity {
    shotgun : entity = basicTemplate;
    shotgun.attackDamage = 20;
    shotgun.attackRange = 10.0;
    shotgun.reloadCooldown = 7.5;
    shotgun.isAutomatic = false;
    shotgun.canBeEquipped = true;
    shotgun.buttonIndex = 1;
    shotgun.size = Vector2(0, 32);
    shotgun.templateIndex = 7;
    return shotgun;
}

GetSniperGunTemplate :: proc() -> entity {
    sniperGun : entity = basicTemplate;
    sniperGun.attackDamage = 20;
    sniperGun.attackCooldown = 1.0;
    sniperGun.attackRange = 20.0;
    sniperGun.ammoCount = 4;
    sniperGun.reloadCooldown = 1.0;
    sniperGun.isAutomatic = false;
    sniperGun.canBeEquipped = true;
    sniperGun.buttonIndex = 2;
    sniperGun.templateIndex = 8;
    return sniperGun;
}

GetExploderTemplate :: proc() -> entity {
    newEntity : entity = basicTemplate;
    newEntity.isAutomatic = false;
    newEntity.canBeEquipped = true;
    newEntity.buttonIndex = 6;
    newEntity.templateIndex = 14;
    return newEntity;
}

GetDecoyTemplate :: proc() -> entity {
    decoy : entity = basicTemplate;
    decoy.buttonIndex = 3;
    return decoy;
}

GetFreezingGrenadeTemplate :: proc() -> entity {
    freezingGrenade : entity = basicTemplate;
    //freezingGrenade.stamina = -100.0f;
    freezingGrenade.attackRange = 100.0;
    freezingGrenade.buttonIndex = 4;
    return freezingGrenade;
}

GetExplosiveGrenadeTemplate :: proc() -> entity {
    explosiveGrenade : entity = basicTemplate;
    explosiveGrenade.attackDamage = 10;
    explosiveGrenade.attackRange = 100.0;
    explosiveGrenade.buttonIndex = 5;
    return explosiveGrenade;
}

GetUpgraderTemplate :: proc() -> entity {
    upgrader : entity = basicTemplate;
    upgrader.position = Vector2(640, 320);
    upgrader.previousPosition = upgrader.position;
    upgrader.size = Vector2(32, 32);
    upgrader.pivot = Vector2(0.5, 0.5);
    upgrader.type = UPGRADER;
    upgrader.defaultColor = rl.GOLD;
    return upgrader;
}

GetUpgradeButtonTemplate :: proc() -> entity {
    upgradeButton : entity = basicTemplate;
    upgradeButton.type = UI_UPGRADER_BUTTON;
    upgradeButton.isUI = true;
    upgradeButton.defaultColor = rl.WHITE;
    upgradeButton.damagedCooldown = 0.125;
    upgradeButton.damagedColor = rl.GRAY;
    upgradeButton.buttonCallback = Upgrade;
    upgradeButton.templateIndex = 9;
    return upgradeButton;
}

GetBuyButtonTemplate :: proc() -> entity {
    buyButton : entity = basicTemplate;
    buyButton.type = UI_UPGRADER_BUY_BUTTON;
    buyButton.isUI = true;
    buyButton.defaultColor = rl.WHITE;
    buyButton.damagedCooldown = 0.125;
    buyButton.damagedColor = rl.GRAY;
    buyButton.buttonCallback = BuyOrEquip;
    buyButton.templateIndex = 10;
    return buyButton;
}

GetHealthPickupTemplate :: proc() -> entity {
    newEntity : entity = basicTemplate;
    newEntity.size = Vector2(8, 8);
    newEntity.pivot = Vector2(0.5, 0.5);
    newEntity.defaultColor = rl.BLUE;
    newEntity.type = HEALTH_PICKUP;
    return newEntity;
}

GetDamageTextTemplate :: proc() -> entity {
    newEntity : entity = basicTemplate;
    newEntity.defaultColor = rl.RED;
    newEntity.type = UI_DAMAGE_TEXT;
    newEntity.isUI = true;
    newEntity.speed = 16.0;
    newEntity.destroyTimer = -1.0;
    return newEntity;
}

GetHitPointTemplate :: proc() -> entity {
    newEntity : entity = basicTemplate;
    newEntity.size = Vector2(4, 4);
    newEntity.pivot = Vector2(0.5, 0.5);
    newEntity.defaultColor = rl.RED;
    newEntity.destroyTimer = -0.5;
    return newEntity;
}

GetPlacedDecoyTemplate :: proc() -> entity {
    newEntity : entity = basicTemplate;
    newEntity.size = Vector2(16, 16);
    newEntity.pivot = Vector2(0.5, 0.5);
    newEntity.defaultColor = rl.GRAY;
    newEntity.type = DECOY;
    newEntity.destroyTimer = -10.0;
    return newEntity;
}

GetFreezingGrenadeVFXTemplate :: proc() -> entity {
    newEntity : entity = basicTemplate;
    newEntity.size = Vector2(100, 0);
    newEntity.pivot = Vector2(0.5, 0.5);
    newEntity.defaultColor = rl.LIGHTGRAY;
    newEntity.type = RADIUS_VFX;
    newEntity.destroyTimer = -0.1;
    return newEntity;
}

GetExplosiveGrenadeVFXTemplate :: proc() -> entity {
    newEntity : entity = basicTemplate;
    newEntity.size = Vector2(100, 0);
    newEntity.pivot = Vector2(0.5, 0.5);
    newEntity.defaultColor = rl.RED;
    newEntity.type = RADIUS_VFX;
    newEntity.destroyTimer = -0.1;
    return newEntity;
}

GetBulletVFXTemplate :: proc() -> entity {
    newEntity : entity = basicTemplate;
    newEntity.defaultColor = rl.RED;
    newEntity.type = LINE_VFX;
    newEntity.destroyTimer = -0.02;
    return newEntity;
}

GetTemplate :: proc(templateIndex : int) -> entity {
    switch(templateIndex)
    {
        case 0: return basicTemplate;
        case 1: return playerTemplate;
        case 2: return GetBigEnemyTemplate();
        case 3: return GetFastEnemyTemplate();
        case 4: return GetHealthHitboxTemplate();
        case 5: return GetHandgunTemplate();
        case 6: return sharpenerTemplate;
        case 7: return shotgunTemplate;
        case 8: return GetSniperGunTemplate();
        case 9: return GetUpgradeButtonTemplate();
        case 10: return GetBuyButtonTemplate();
        case 11: return GetNormalEnemyTemplate();
        case 12: return GetBossEnemyTemplate();
        case 13: return GetDashyEnemyTemplate();
        case 14: return exploderTemplate;
        case: return basicTemplate;
    }
};

InitializeTemplates :: proc()
{
    playerTemplate = GetPlayerTemplate();
    sharpenerTemplate = GetSharpenerTemplate();
    shotgunTemplate = GetShotgunTemplate();
    exploderTemplate = GetExploderTemplate();
}



