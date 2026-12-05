package main

import "core:fmt"
import math "core:math"
import rand "core:math/rand"
import rl "vendor:raylib"

NEXT_WAVE_TIMER :: 5.0;
SAFE_ZONE_RADIUS :: 96.0;

firstFreeIndex : int = 0;
capacity : int = 4;
entities : [dynamic]entity;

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

wave :: struct
{
    normalEnemyCount : int,
    fastEnemyCount : int,
    bigEnemyCount : int,
    bossEnemyCount : int,
    dashyEnemyCount : int,
    wavePrize : int,
}

WAVES_COUNT :: 32;
waves : [WAVES_COUNT]wave;

currentWaveIndex := 0;

nextWaveTimer : f32 = NEXT_WAVE_TIMER;

enemiesCount := 0;
playerCash := 100;

player : ^entity;

isUpgraderUIActive := false;

addEntity :: proc(newEntity : entity) -> ^entity
{
    append(&entities, newEntity);
    defer firstFreeIndex += 1;
    if(newEntity.type == ENEMY) { enemiesCount += 1; }
    return &entities[firstFreeIndex];
    // if(newEntity.type == ENEMY) { enemiesCount++; }
}

removeEntity :: proc(entityIndex : int)
{
    if(entities[entityIndex].child != nil)
    {
        entities[entityIndex].child.parent = nil;
    }
    if(entities[entityIndex].parent != nil)
    {
        entities[entityIndex].parent.child = nil;
    }

    if(entities[entityIndex].type == ENEMY)
    {
        enemiesCount -= 1;
        if(enemiesCount <= 0)
        {
            EndWave();
        }
    }
    lastFilledIndex := firstFreeIndex-1;
    if(entityIndex != lastFilledIndex)
    {
        endEntity : ^entity = &entities[lastFilledIndex];
        deletedEntity : ^entity = &entities[entityIndex];
        entities[entityIndex] = endEntity^;
        entities[lastFilledIndex] = deletedEntity^;
    }

    // free(entities[lastFilledIndex]);
    entities[lastFilledIndex] = entity{};
    firstFreeIndex -= 1;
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
        if(rl.IsKeyPressed(rl.KeyboardKey.SPACE)/* && player^.numberOfDashes > 0*/)
        {
            if(player^.dashDirection.x == 0 && player^.dashDirection.y == 0)
            {
                player^.dashDirection.y = 1;
            }
            player^.position.x += player^.dashDirection.x * f32(player^.dashDistance);
            player^.position.y += player^.dashDirection.y * f32(player^.dashDistance);
            player^.numberOfDashes -= 1;

            result : RayCastAllHitsResult = RayCastAllHits(player^.position, player^.previousPosition, ENEMY, getSqrDistance(player^.position, player^.previousPosition));
            fmt.println(result);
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

        if(exploder^.attackCooldown > 0)
        {
            exploder^.attackCooldown -= rl.GetFrameTime();
        }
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

DeleteDeadEnemies :: proc()
{
    for i := 0; i < firstFreeIndex; i += 1
    {
        if(entities[i].type != ENEMY) { continue; }
        if(entities[i].health <= 0)
        {
            playerCash += entities[i].cashDropAmount;
            removeEntity(i);
            continue;
        }
    }
}

UpdateEnemiesTarget :: proc()
{
    for i := 0; i < firstFreeIndex; i += 1
    {
        if(entities[i].type != ENEMY) { continue; }
        minDist : f32 = math.F32_MAX;
        minIndex : int = -1;
        for j := 0; j < firstFreeIndex; j += 1
        {
            if(entities[j].type != PLAYER && entities[j].type != DECOY) { continue; }
            dist := getSqrDistance(entities[i].position, entities[j].position);
            if(dist < minDist)
            {
                minDist = dist;
                minIndex = j;
            }
        }
        entities[i].target = minIndex >= 0 ? &entities[minIndex] : nil;
    }
}

UpdateEnemiesRegeneration :: proc()
{
    for i := 0; i < firstFreeIndex; i += 1
    {
        if(entities[i].type != ENEMY) { continue; }
        if(!entities[i].isRegenerating) { continue; }

        entities[i].stamina += rl.GetFrameTime() * entities[i].staminaRegenerationSpeed;
        if(entities[i].stamina > GetTemplate(entities[i].templateIndex).stamina)
        {
            entities[i].isRegenerating = false;
            entities[i].defaultColor = GetTemplate(entities[i].templateIndex).defaultColor;
        }
    }
}

UpdateEnemiesMovement :: proc()
{
    for i := 0; i < firstFreeIndex; i += 1
    {
        if(entities[i].type != ENEMY) { continue; }
        if(entities[i].isRegenerating) { continue; }
        if(entities[i].target == nil) { continue; }

        speed : f32 = entities[i].speed * rl.GetFrameTime();
        enemyPos := entities[i].position;
        playerPos := entities[i].target.position;
        if(enemyPos.x < playerPos.x)
        {
            if(entities[i].isFlipped)
            {
                entities[i].flipTimer -= rl.GetFrameTime();
            }
            else
            {
                entities[i].position.x += min(speed, abs(enemyPos.x - playerPos.x));
                entities[i].flipTimer = GetTemplate(entities[i].templateIndex).flipTimer;
            }
        }
        if(enemyPos.x > playerPos.x)
        {
            if(!entities[i].isFlipped)
            {
                entities[i].flipTimer -= rl.GetFrameTime();
            }
            else
            {
                entities[i].position.x -= min(speed, abs(enemyPos.x - playerPos.x));
                entities[i].flipTimer = GetTemplate(entities[i].templateIndex).flipTimer;
            }
        }
        if(enemyPos.y < playerPos.y)
        {
            entities[i].position.y += min(speed, abs(enemyPos.y - playerPos.y));
        }
        if(enemyPos.y > playerPos.y)
        {
            entities[i].position.y -= min(speed, abs(enemyPos.y - playerPos.y));
        }
    }
}

ExecuteEnemiesFlip :: proc()
{
    for i := 0; i < firstFreeIndex; i += 1
    {
        if(entities[i].type != ENEMY) { continue; }
        if(entities[i].isRegenerating) { continue; }
        if(entities[i].target == nil) { continue; }

        if(entities[i].flipTimer >= 0) { continue; }

        entities[i].flipTimer = GetTemplate(entities[i].templateIndex).flipTimer;
        entities[i].isFlipped = !entities[i].isFlipped;
        entities[i].stamina -= 10.0;
        if(entities[i].dashingEnemy)
        {
            entities[i].dashDirection.x = entities[i].isFlipped ? 1 : -1;
        }
    }
}

UpdateEnemiesDash :: proc()
{
    for i := 0; i < firstFreeIndex; i += 1
    {
        if(entities[i].type != ENEMY) { continue; }
        if(entities[i].isRegenerating) { continue; }
        if(entities[i].target == nil) { continue; }
        if(!entities[i].dashingEnemy) { continue; }

        enemyPos := entities[i].position;
        playerPos := entities[i].target.position;

        entities[i].dashCooldown -= rl.GetFrameTime();
        if(entities[i].dashCooldown > 0) { continue; }
        if(getSqrDistance(entities[i].position, entities[i].target.position) > f32(entities[i].dashDistance * entities[i].dashDistance))
        {
            entities[i].dashDirection.x = enemyPos.x < playerPos.x ? 1 : -1;
            entities[i].dashDirection.y = enemyPos.y < playerPos.y ? 1 : -1;
            entities[i].dashCooldown = GetTemplate(entities[i].templateIndex).dashCooldown;
        }
    }
}

ExecuteEnemiesDash :: proc()
{
    for i := 0; i < firstFreeIndex; i += 1
    {
        if(entities[i].type != ENEMY) { continue; }
        if(!entities[i].dashingEnemy) { continue; }
        if(entities[i].dashDirection.x == 0 && entities[i].dashDirection.y == 0) { continue; }
        if(entities[i].isRegenerating) { entities[i].dashDirection = Vector2(0); continue; }
        entities[i].position += entities[i].dashDirection * f32(entities[i].dashDistance);
        entities[i].dashDirection = Vector2(0);
        entities[i].previousPosition = entities[i].position;
    }
}

UpdateEnemiesAttack :: proc()
{
    for i := 0; i < firstFreeIndex; i += 1
    {
        if(entities[i].type != ENEMY) { continue; }

        if(entities[i].target == nil || entities[i].isRegenerating) { continue; }
        if(entities[i].target.type == DECOY) { continue; }
        player : ^entity = entities[i].target;
        if(getSqrDistance(player.position, entities[i].position) <= entities[i].attackRange*entities[i].attackRange)
        {
            if(entities[i].attackCooldown > 0)
            {
                entities[i].attackCooldown -= rl.GetFrameTime();
            }
            else
            {
                player.health -= entities[i].attackDamage;
                player.damagedCooldown = GetTemplate(player.templateIndex).damagedCooldown;
                //printf("Health: %d ", player->health);
                if(player.health <= 0)
                {
                    ReloadGame();
                }
                entities[i].attackCooldown = GetTemplate(entities[i].templateIndex).attackCooldown;
            }
        }
        else
        {
            entities[i].attackCooldown = GetTemplate(entities[i].templateIndex).attackCooldown;
        }
    }
}

UpdateEnemiesVelocity :: proc()
{
    for i := 0; i < firstFreeIndex; i += 1
    {
        if(entities[i].type != ENEMY) { continue; }
        entities[i].position += entities[i].velocity * Vector2(rl.GetFrameTime());
        entities[i].velocity -= entities[i].velocity * Vector2(rl.GetFrameTime() * entities[i].drag);
        if(isEntityColliding(i, ENEMY | PLAYER))
        {
            entities[i].position = entities[i].previousPosition;
        }

        entities[i].stamina -= getSqrDistance(entities[i].position, entities[i].previousPosition) * 0.1;
        if(entities[i].stamina < 0)
        {
            entities[i].isRegenerating = true;
            entities[i].defaultColor = rl.GRAY;
        }
        entities[i].previousPosition = entities[i].position;
    }
}

UpdateHealthHitBoxes :: proc()
{
    for i := 0; i < firstFreeIndex; i += 1
    {
        if(entities[i].type != HEALTH_HITBOX) { continue; }
        if(entities[i].parent == nil) { removeEntity(i); continue; }
        offset := entities[i].previousPosition;
        if(entities[i].parent.isFlipped)
        {
            offset.x = -offset.x;
        }
        entities[i].position = entities[i].parent.position + offset
    }
}

UpdateHealthPickups :: proc()
{
    for i := 0; i < firstFreeIndex; i += 1
    {
        if(entities[i].type != HEALTH_PICKUP) { continue; }
        dist := getSqrDistance(entities[i].position, player^.position);
        if(dist < 72.0)
        {
            if(player^.health < GetTemplate(player^.templateIndex).health)
            {
                player^.health += 10.0;
                if(player^.health > GetTemplate(player^.templateIndex).health)
                {
                    player^.health = GetTemplate(player^.templateIndex).health;
                }
                removeEntity(i);
            }
        }
    }
}

UpdateWaves :: proc()
{
    // printf("number of enemies: %d\n", enemiesCount);
    if(nextWaveTimer > 0)
    {
        nextWaveTimer -= rl.GetFrameTime();
        if(nextWaveTimer <= 0)
        {
            SpawnEnemies();
            if(currentWaveIndex <= WAVES_COUNT - 1)
            {
                currentWaveIndex += 1;
            }
            isUpgraderUIActive = false;
        }
    }
}

UpdateUpgrader :: proc()
{
    for i := 0; i < firstFreeIndex; i += 1
    {
        if(entities[i].type != UPGRADER) { continue; }
        if(nextWaveTimer <= 0) { entities[i].isEnabled = false; continue; }
        else
        {
            entities[i].isEnabled = true;
        }
        dist := getSqrDistance(player.position, entities[i].position);
        if(dist < 32.0*32.0)
        {
            if(rl.IsKeyPressed(rl.KeyboardKey.E))
            {
                isUpgraderUIActive = !isUpgraderUIActive;
            }
        }
        else
        {
            isUpgraderUIActive = false;
        }
    }
}

UpdateDestroyTimer :: proc()
{
    for i := 0; i < firstFreeIndex; i += 1
    {
        if(entities[i].destroyTimer < 0.0)
        {
            entities[i].destroyTimer += rl.GetFrameTime();
            if(entities[i].destroyTimer >= 0.0)
            {
                removeEntity(i);
            }
        }
    }
}

UpdateDamageTexts :: proc()
{
    for i := 0; i < firstFreeIndex; i += 1
    {
        if(!entities[i].isUI) { continue; }
        if(entities[i].type == UI_DAMAGE_TEXT)
        {
            entities[i].position.y -= entities[i].speed * rl.GetFrameTime();
        }
    }
}

DrawRadiusVFX :: proc()
{
    for i := 0; i < firstFreeIndex; i += 1
    {
        if(entities[i].type != RADIUS_VFX) { continue; }
        rl.DrawCircleV(entities[i].position, entities[i].size.x, entities[i].defaultColor);
    }
}


DrawLineVFX :: proc()
{
    for i := 0; i < firstFreeIndex; i += 1
    {
        if(entities[i].type != LINE_VFX) { continue; }
        rl.DrawLineV(entities[i].previousPosition, entities[i].position, entities[i].defaultColor);
    }
}

UpdateDamagedCooldown :: proc()
{
    for i := 0; i < firstFreeIndex; i += 1
    {
        if(entities[i].damagedCooldown > 0)
        {
            entities[i].damagedCooldown -= rl.GetFrameTime();
        }
    }
}

ShootBullet :: proc(targetPosition : rl.Vector2)
{
    offset  : rl.Vector2 = targetPosition - player^.position;
    offset *= Vector2(9);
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

EnforceMapBounds :: proc()
{
    for i := 0; i < firstFreeIndex; i += 1
    {
        if(entities[i].type != ENEMY && entities[i].type != PLAYER) { continue; }
        entities[i].position.x = max(0, entities[i].position.x);
        entities[i].position.x = min(1280, entities[i].position.x);
        entities[i].position.y = max(0, entities[i].position.y);
        entities[i].position.y = min(720, entities[i].position.y);
    }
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


GetRandomEnemySpawnPosition :: proc() -> rl.Vector2
{
    x : int = int(rand.int31()) % 1280;
    y : int = int(rand.int31()) % 720;
    iterations : int = 0;
    for rl.Vector2Length(player.position - Vector2(f32(x), f32(y))) <= SAFE_ZONE_RADIUS && iterations < 256
    {
        x = int(rand.int31()) % 1280;
        y = int(rand.int31()) % 720;
        iterations += 1;
    }
    return Vector2(f32(x), f32(y));
}

SpawnEnemy :: proc(base : entity, healthXOffset : f32, healthSize : int)
{
    newEnemy := addEntity(base);
    healthHitbox := GetHealthHitboxTemplate();
    SetStartPositionAndSize(&healthHitbox, Vector2(-healthXOffset, 0.0), Vector2(f32(healthSize)));
    healthHitbox.parent = newEnemy;
    healthHitbox.damagedCooldown = 0;
    hitbox := addEntity(healthHitbox);
    newEnemy.child = hitbox;
    newEnemy.damagedCooldown = 0;
    newEnemy.dashCooldown = 0;
}

SpawnEnemies :: proc()
{
    for i := 0; i < waves[currentWaveIndex].bigEnemyCount; i += 1
    {
        bigEnemy := GetBigEnemyTemplate();
        SetStartPosition(&bigEnemy, GetRandomEnemySpawnPosition());
        SpawnEnemy(bigEnemy, 36.0, 16);
    }

    for i := 0; i < waves[currentWaveIndex].fastEnemyCount; i += 1
    {
        fastEnemy := GetFastEnemyTemplate();
        SetStartPosition(&fastEnemy, GetRandomEnemySpawnPosition());
        SpawnEnemy(fastEnemy, 10.0, 4);
    }

    for i := 0; i < waves[currentWaveIndex].normalEnemyCount; i += 1
    {
        normalEnemy := GetNormalEnemyTemplate();
        SetStartPosition(&normalEnemy, GetRandomEnemySpawnPosition());
        SpawnEnemy(normalEnemy, 12.0, 6);
    }


    for i := 0; i < waves[currentWaveIndex].bossEnemyCount; i += 1
    {
        bossEnemy := GetBossEnemyTemplate();
        SetStartPosition(&bossEnemy, GetRandomEnemySpawnPosition());
        SpawnEnemy(bossEnemy, 48.0, 24);
    }

    for i := 0; i < waves[currentWaveIndex].dashyEnemyCount; i += 1
    {
        dashyEnemy := GetDashyEnemyTemplate();
        SetStartPosition(&dashyEnemy, GetRandomEnemySpawnPosition());
        SpawnEnemy(dashyEnemy, 10.0, 4);
    }
}

PrepareWaves :: proc()
{
    for i := 0; i < WAVES_COUNT; i += 1
    {
        if(i % 10 == 0 && i != 0)
        {
            waves[i].bigEnemyCount = i / 10;
            continue;
        }
        currentHumanIndex := i + 1;
        waves[i].bigEnemyCount = currentHumanIndex / 3;
        waves[i].fastEnemyCount = currentHumanIndex / 2;
        waves[i].dashyEnemyCount = (currentHumanIndex - 2) / 2;
        waves[i].normalEnemyCount = currentHumanIndex;// (currentHumanIndex + 1) / 2;
        waves[i].wavePrize = 50 * currentHumanIndex;
    }
}

EndWave :: proc()
{
    nextWaveTimer = NEXT_WAVE_TIMER;
    playerCash += waves[currentWaveIndex].wavePrize;
}

ReloadGame :: proc()
{
    firstFreeIndex = 0;
    nextWaveTimer = NEXT_WAVE_TIMER;
    currentWaveIndex = 0;
    enemiesCount = 0;
    playerCash = 100;
    currentHandgunUpgrade = 0;
    currentDashUpgrade = 0;
    currentMaxHealthUpgrade = 0;
    currentSharpenerMagazineUpgrade = 0;
    currentSharpenerDamageUpgrade = 0;
    currentShotgunMagazineUpgrade = 0;
    currentShotgunCooldownUpgrade = 0;
    currentShotgunBulletCountUpgrade = 0;
    currentExploderUpgrade = 0;
    index : int = 0;
    isUnlocked : ^bool = IsBought(index);
    for(isUnlocked != nil)
    {
        isUnlocked^ = false;
        index += 1;
        isUnlocked = IsBought(index);
    }
    isExploderUnlocked = false;
    inventorySecondSlot = nil;
    equippedWeapon = nil;
    equippedGrenade = nil;
    SpawnEntities();
}

SpawnEntities :: proc()
{
    playerTemp := GetPlayerTemplate();
    SetStartPosition(&playerTemp, Vector2(640, 360));
    playerTemp.damagedCooldown = 0;
    player = addEntity(playerTemp);
    handgun = addEntity(GetHandgunTemplate());
    equippedWeapon = handgun;
    sharpener = addEntity(GetSharpenerTemplate());
    shotgun = addEntity(GetShotgunTemplate());
    sniperGun = addEntity(GetSniperGunTemplate());
    inventorySecondSlot = nil;
    decoy = addEntity(GetDecoyTemplate());
    freezingGrenade = addEntity(GetFreezingGrenadeTemplate());
    explosiveGrenade = addEntity(GetExplosiveGrenadeTemplate());
    exploder = addEntity(GetExploderTemplate());
    addEntity(GetUpgraderTemplate());
    SpawnUI();
    SetUpgrades();
}

main :: proc() {
    InitializeTemplates();
    // rl.SetConfigFlags(rl.FLAG_VSYNC_HINT);
    rl.InitWindow(1280, 720, "GameRunner - Raylib - Odin")

    PrepareUpgrades();
    PrepareWaves();
    SpawnEntities();
    for !rl.WindowShouldClose()
    {
        rl.BeginDrawing()
            rl.ClearBackground(rl.SKYBLUE)
            UpdatePlayerMovement();
            UpdatePlayerDash();
            UpdatePlayerAttackCooldowns();
            UpdatePlayerEquipment();
            UpdatePlayerAttack();
            DeleteDeadEnemies();
            UpdateEnemiesTarget();
            UpdateEnemiesRegeneration();
            UpdateEnemiesMovement();
            ExecuteEnemiesFlip();
            UpdateEnemiesDash();
            ExecuteEnemiesDash();
            UpdateEnemiesAttack();
            UpdateEnemiesVelocity();
            UpdateHealthHitBoxes();
            UpdateHealthPickups();
            EnforceMapBounds();
            if(rl.IsKeyPressed(rl.KeyboardKey.K) && nextWaveTimer > 0) {
                nextWaveTimer = rl.GetFrameTime();
            }
            UpdateWaves();
            UpdateUpgrader();
            UpdateDamageTexts();
            UpdateDamagedCooldown();
            UpdateDestroyTimer();

            DrawLineVFX();
            for i : int = 0; i < firstFreeIndex; i+= 1
            {
                if !entities[i].isEnabled || entities[i].isUI { continue }
                if(entities[i].type == RADIUS_VFX) { continue; }
                startPos : rl.Vector2 = GetEntityCorner(&entities[i])
                outputColor : rl.Color = entities[i].damagedCooldown > 0 ? entities[i].damagedColor : entities[i].defaultColor;
                rl.DrawRectangleV(startPos, entities[i].size, outputColor);
            }
            DrawRadiusVFX();
            DrawPlayerHUD();
            DrawDamageTexts();
            DrawUpgraderUI();

            rl.DrawFPS(0,0);
        rl.EndDrawing();
    }

    rl.CloseWindow()
}
