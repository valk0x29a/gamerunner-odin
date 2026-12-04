package main

import "core:fmt"
import rl "vendor:raylib"

firstFreeIndex : int = 0
capacity : int = 4
entities : [dynamic]entity

addEntity :: proc(newEntity : entity)
{
    append(&entities, newEntity);
    firstFreeIndex += 1;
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
