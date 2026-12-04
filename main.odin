package main

import "core:fmt"
import rand "core:math/rand"
import rl "vendor:raylib"

firstFreeIndex : int = 0
capacity : int = 4
entities : [dynamic]entity

equippedWeapon : ^entity;
handgun : ^entity; // always at first slot
inventorySecondSlot : ^entity;
//available weapons
sharpener : ^entity;
shotgun : ^entity;
sniperGun : ^entity;

equippedGrenade : ^entity;
decoy : ^entity;
freezingGrenade : ^entity;
explosiveGrenade : ^entity;

exploder : ^entity;

player : ^entity;

isUpgraderUIActive := false;

SetStartPosition :: proc(e : ^entity, position : rl.Vector2)
{
    e^.position = position;
    e^.previousPosition = e^.position;
}

SetStartPositionAndSize :: proc(e : ^entity, position : rl.Vector2, size : rl.Vector2)
{
    e^.position = position;
    e^.previousPosition = e^.position;
    e^.size = size;
}

addEntity :: proc(newEntity : entity) -> ^entity
{
    append(&entities, newEntity);
    defer firstFreeIndex += 1;
    return &entities[firstFreeIndex];
    // if(newEntity.type == ENEMY) { enemiesCount++; }
}

UpdatePlayerMovement :: proc()
{
    for i : int = 0; i < firstFreeIndex; i += 1
    {
        if(entities[i].type != PLAYER) { continue; }
        player : ^entity = &entities[i];
        speed : f32 = player^.speed * rl.GetFrameTime();
        player^.dashDirection = [2]f32{0,0};
        if(rl.IsKeyDown(rl.KeyboardKey.W))
        {
            player^.position.y -= speed;
            player^.dashDirection.y = -1;
        }
        if(rl.IsKeyDown(rl.KeyboardKey.S))
        {
            player^.position.y += speed;
            player^.dashDirection.y = 1;
        }
        if(rl.IsKeyDown(rl.KeyboardKey.A))
        {
            player^.position.x -= speed;
            player^.dashDirection.x = -1;
        }
        if(rl.IsKeyDown(rl.KeyboardKey.D))
        {
            player^.position.x += speed;
            player^.dashDirection.x = 1;
        }
    }
}

UpdatePlayerDash :: proc()
{
    for i := 0; i < firstFreeIndex; i += 1
    {
        if(entities[i].type != PLAYER) { continue; }
        player : ^entity = &entities[i];
        if(rl.IsKeyPressed(rl.KeyboardKey.SPACE) && player^.numberOfDashes > 0)
        {
            if(player^.dashDirection.x == 0 && player^.dashDirection.y == 0)
            {
                player^.dashDirection.y = 1;
            }
            player^.position.x += player^.dashDirection.x * f32(player^.dashDistance);
            player^.position.y += player^.dashDirection.y * f32(player^.dashDistance);
            player^.numberOfDashes -= 1;

            result : RayCastAllHitsResult = RayCastAllHits(player^.position, player^.previousPosition, ENEMY, getSqrDistance(player^.position, player^.previousPosition));
            // printf("%d\n", result.indexesCount);
            for j := 0; j < result.indexesCount; j += 1
            {
                entityIndex : int = result.entityIndexes[j];
                entities[entityIndex].stamina -= 25.0; //hits two times the same entity
                if(entities[entityIndex].stamina < -1.0)
                {
                    entities[entityIndex].stamina = -1.0;
                }
                // printf("%f\n", entities[result.entityIndexes[j]]->stamina);
            }
            // free(result.entityIndexes);
            // free(result.hitPositions);
        }

        if(player^.numberOfDashes < GetTemplate(player^.templateIndex).numberOfDashes)
        {
            player^.dashCooldown -= rl.GetFrameTime();
            if(player^.dashCooldown <= 0)
            {
                player^.numberOfDashes += 1;
                player^.dashCooldown = GetTemplate(player^.templateIndex).dashCooldown;
            }
        }
        player^.previousPosition = player^.position;
    }
}

UpdatePlayerAttackCooldowns :: proc()
{
    for i := 0; i < firstFreeIndex; i += 1
    {
        if(entities[i].type != PLAYER) { continue; }
        player : ^entity = &entities[i];
        if(player^.attackCooldown > 0)
        {
            player^.attackCooldown -= rl.GetFrameTime();
        }
        // printf("%f\n", player->currentAttackCooldown);
        if(rl.IsKeyPressed(rl.KeyboardKey.R))
        {
            player^.reloadCooldown = equippedWeapon^.reloadCooldown;
        }
        if(player^.reloadCooldown > 0)
        {
            player^.reloadCooldown -= rl.GetFrameTime();
            if(player^.reloadCooldown <= 0)
            {
                equippedWeapon^.ammoCount = GetTemplate(equippedWeapon^.templateIndex).ammoCount;
            }
        }

        // if(exploder^.attackCooldown > 0)
        // {
        //     exploder^.attackCooldown -= GetFrameTime();
        // }
    }
}

UpdatePlayerEquipment :: proc()
{
    for i := 0; i < firstFreeIndex; i += 1
    {
        if(entities[i].type != PLAYER) { continue; }
        player : ^entity = &entities[i];

        if(rl.IsKeyPressed(rl.KeyboardKey.ONE))
        {
            equippedWeapon = handgun;
            player^.reloadCooldown = 0;
        }
        if(rl.IsKeyPressed(rl.KeyboardKey.TWO) && inventorySecondSlot != nil)
        {
            equippedWeapon = inventorySecondSlot;
            player^.reloadCooldown = 0;
        }
        if(rl.IsKeyPressed(rl.KeyboardKey.THREE) && decoy^.count > 0)
        {
            equippedGrenade = decoy;
        }
        if(rl.IsKeyPressed(rl.KeyboardKey.FOUR) && freezingGrenade^.count > 0)
        {
            equippedGrenade = freezingGrenade;
        }
        if(rl.IsKeyPressed(rl.KeyboardKey.FIVE) && explosiveGrenade^.count > 0)
        {
            equippedGrenade = explosiveGrenade;
        }
    }
}

UpdatePlayerAttack :: proc()
{
    for i := 0; i < firstFreeIndex; i += 1
    {
        if(entities[i].type != PLAYER) { continue; }
        player : ^entity = &entities[i];

        shouldShot : bool = equippedWeapon^.isAutomatic ? rl.IsMouseButtonDown(rl.MouseButton.LEFT) : rl.IsMouseButtonPressed(rl.MouseButton.LEFT);
        if(shouldShot && player^.attackCooldown <= 0 && player^.reloadCooldown <= 0 && !isUpgraderUIActive && equippedWeapon^.ammoCount > 0 && equippedWeapon^.count == 0)
        {
            ShootBullet(rl.GetMousePosition());

            player^.attackCooldown = equippedWeapon^.attackCooldown;
            equippedWeapon^.ammoCount -= 1;
            if(equippedWeapon^.ammoCount <= 0)
            {
                player^.reloadCooldown = equippedWeapon^.reloadCooldown;
            }
        }
        else if(shouldShot && player^.attackCooldown <= 0 && player^.reloadCooldown <= 0 && !isUpgraderUIActive && equippedWeapon^.ammoCount > 0)
        {
            for j := 0; j < equippedWeapon^.count; j += 1
            {
                offset : rl.Vector2 = rl.GetMousePosition() - player^.position;
                offset = Vector2(abs(offset.y), abs(offset.x));
                maxSpread : f32 = equippedWeapon^.size.y / rl.Vector2Length(offset);
                offsetMultiplayer : f32 = f32(int(rand.int31()) % int((maxSpread * 2 * 100))) / 100;
                offsetMultiplayer -= maxSpread;
                shotPosition : rl.Vector2 = rl.GetMousePosition() + (offset * [2]f32{offsetMultiplayer, offsetMultiplayer});
                ShootBullet(shotPosition);
            }
            player^.attackCooldown = equippedWeapon^.attackCooldown;
            equippedWeapon^.ammoCount -= 1;
            if(equippedWeapon^.ammoCount <= 0)
            {
                player^.reloadCooldown = equippedWeapon^.reloadCooldown;
            }
        }

        if(rl.IsMouseButtonPressed(rl.MouseButton.RIGHT) && equippedGrenade != nil && equippedGrenade^.count > 0)
        {
            if(equippedGrenade == decoy)
            {
                placedDecoy := GetPlacedDecoyTemplate();
                placedDecoy.position = rl.GetMousePosition();
                addEntity(placedDecoy);
            }
            else
            {
                for j := 0; j < firstFreeIndex; j += 1
                {
                    if(entities[j].type != ENEMY) { continue; }
                    dist := getSqrDistance(rl.GetMousePosition(), entities[j].position);
                    if(dist > equippedGrenade^.attackRange*equippedGrenade^.attackRange ) { continue; }
                    if(equippedGrenade == freezingGrenade)
                    {
                        entities[j].stamina = -0.1;//+= equippedGrenade->stamina;
                        freezingGrenadeVFX := GetFreezingGrenadeVFXTemplate();
                        freezingGrenadeVFX.position = rl.GetMousePosition();
                        addEntity(freezingGrenadeVFX);
                    }
                    if(equippedGrenade == explosiveGrenade)
                    {
                        entities[j].health -= equippedGrenade^.attackDamage;
                        damageTextPosition : rl.Vector2 = entities[j].position + Vector2(0, -20);
                        SpawnDamageText(damageTextPosition, equippedWeapon^.attackDamage);
                        explosiveGrenadeVFX := GetExplosiveGrenadeVFXTemplate();
                        explosiveGrenadeVFX.position = rl.GetMousePosition();
                        addEntity(explosiveGrenadeVFX);
                    }
                }
            }
            equippedGrenade^.count -= 1
        }

        if(rl.IsKeyPressed(rl.KeyboardKey.Q) && isExploderUnlocked && exploder^.attackCooldown <= 0 && !isUpgraderUIActive)
        {
            for j := 0; j < firstFreeIndex; j += 1
            {
                if(entities[j].type != ENEMY) { continue; }
                offset : rl.Vector2 = entities[j].position - entities[i].position;
                multiplier : f32 = f32(exploder^.attackDamage) / rl.Vector2Length(offset);
                strength : f32 = max(f32(exploder^.attackRange) - rl.Vector2Length(offset), 0);
                fmt.println("%f\n", strength);
                fmt.println("%f\n", multiplier);
                entities[j].velocity = offset * [2]f32{multiplier * strength, multiplier * strength};
            }
            exploder^.attackCooldown = GetTemplate(exploder^.templateIndex).attackCooldown;
        }
    }
}

ShootBullet :: proc(targetPosition : rl.Vector2)
{
    offset  : rl.Vector2 = targetPosition - player^.position;
    offset *= Vector2(9, 9);
    bulletVFX := GetBulletVFXTemplate();
    bulletVFX.position = player^.position + offset;
    bulletVFX.previousPosition = player^.position;
    addEntity(bulletVFX);

    result := RayCastHit(player^.position, targetPosition, ENEMY | HEALTH_HITBOX);
    if(!result.colliding) { return; }

    SpawnHitPoint(result.hitPosition);
    entityIndex := result.entityIndex;
    e : ^entity = &entities[entityIndex];
    if(entities[entityIndex].type == HEALTH_HITBOX)
    {
        entities[entityIndex].damagedCooldown = GetTemplate(entities[entityIndex].templateIndex).damagedCooldown;
        e = entities[entityIndex].parent;
    }

    x := result.hitPosition.x;
    marginOfError : f32 = 1.0;
    entityCorner := GetEntityCorner(e);
    isHittingFront : bool = e^.isFlipped ? x < entityCorner.x + e^.size.x - marginOfError : x > entityCorner.x + marginOfError;
    attackMultiplier : f32 = isHittingFront ? 0.5 : 1.0;
    e^.health -= int(f32(equippedWeapon^.attackDamage) * attackMultiplier);
    e^.damagedCooldown = GetTemplate(e^.templateIndex).damagedCooldown;
    if(e^.dashingEnemy)
    {
        dash : int = int(rand.int31() % 2);
        if(dash == 1)
        {
            yDirection : int = int(rand.int31() % 3) - 1;
            xDirection : int = int(rand.int31() % 3) - 1;
            e^.dashDirection = Vector2(f32(xDirection) * 0.25, f32(yDirection) * 0.25);
        }
    }
    if(e^.health <= 0)
    {
        // printf("%d\n", entities[entityIndex]->entityType);
        if(entities[entityIndex].type == HEALTH_HITBOX)
        {
            healthPickup := GetHealthPickupTemplate();
            SetStartPosition(&healthPickup, e^.position);
            addEntity(healthPickup);
        }
    }

    damageTextPosition : rl.Vector2 = result.hitPosition + Vector2(0, -20);
    SpawnDamageText(damageTextPosition, int(f32(equippedWeapon^.attackDamage) * attackMultiplier));
}

SpawnHitPoint :: proc(position : rl.Vector2)
{
    hitPoint := GetHitPointTemplate();
    SetStartPosition(&hitPoint, position);
    addEntity(hitPoint);
}

SpawnDamageText :: proc(position : rl.Vector2, damage : int)
{
    damageText := GetDamageTextTemplate();
    SetStartPosition(&damageText, position);
    damageText.attackDamage = damage;
    addEntity(damageText);
}

Upgrade :: proc(thisButton : ^entity)
{
    // int upgradeIndex = thisButton->buttonIndex;
    // thisButton->damagedCooldown = GetTemplate(thisButton->templateIndex).damagedCooldown;
    // ^int currentUpgrade = GetCurrentUpgrade(upgradeIndex);
    // int upgradesCount = GetUpgradesCount(upgradeIndex);
    // if(currentUpgrade^ < upgradesCount-1)
    // {
    //     playerCash -= GetUpgradeCost(upgradeIndex);
    //     (currentUpgrade^) += 1;
    //     SetUpgrades();
    // }
}

BuyOrEquip :: proc(thisButton : ^entity)
{
    // int buyIndex = thisButton->buttonIndex;
    //
    // thisButton->damagedCooldown = GetTemplate(thisButton->templateIndex).damagedCooldown;
    //
    // bool* isBought = IsBought(buyIndex);
    // if(isBought != NULL)
    // {
    //     if(!(*isBought))
    //     {
    //         if(playerCash < GetPrice(buyIndex)) { return; }
    //         playerCash -= GetPrice(buyIndex);
    //         *isBought = true;
    //         if(buyIndex == 6)
    //         {
    //             thisButton->type = UI_UPGRADER_BUTTON;
    //             thisButton->buttonCallback = Upgrade;
    //             thisButton->buttonIndex = 8;
    //         }
    //     }
    // }
    // else
    // {
    //     if(playerCash < GetPrice(buyIndex)) { return; }
    //     playerCash -= GetPrice(buyIndex);
    // }
    // entity* item = GetBuyItem(buyIndex);
    // if(item == exploder) { return; }
    // if(item->canBeEquipped)
    // {
    //     inventorySecondSlot = item;
    // }
    // else
    // {
    //     item->count++;
    //     if(equippedGrenade == NULL)
    //     {
    //         equippedGrenade = item;
    //     }
    // }
}

main :: proc() {
    fmt.println("Hellope!")

    // rl.SetConfigFlags(rl.FLAG_VSYNC_HINT);
    rl.InitWindow(1280, 720, "GameRunner - Raylib - Odin")

    addEntity(entity {
        position=[2]f32{400,400},
        size=[2]f32{10,10},
        defaultColor=rl.GREEN,
        type=DEFAULT
        }
    );
    player : entity = GetPlayerTemplate();
    fmt.println(player.type);
    addEntity(GetPlayerTemplate());

    for !rl.WindowShouldClose()
    {
        rl.BeginDrawing()
            rl.ClearBackground(rl.SKYBLUE)
            UpdatePlayerMovement();
            UpdatePlayerDash();
            UpdatePlayerAttackCooldowns();
            UpdatePlayerEquipment();
            // UpdatePlayerAttack(); crashes the game
            rl.DrawFPS(0,0)
            for i : int = 0; i < firstFreeIndex; i+= 1
            {
                if !entities[i].isEnabled { continue }
                startPos : rl.Vector2 = GetEntityCorner(&entities[i])
                rl.DrawRectangleV(startPos, entities[i].size, entities[i].defaultColor);
            }
        rl.EndDrawing()
    }

    rl.CloseWindow()
}
