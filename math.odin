package main

import "core:fmt"
import rl "vendor:raylib"
import math "core:math"

RayCastHitResult :: struct
{
    colliding : bool,
    hitPosition : rl.Vector2,
    entityIndex : int,
}

RayCastAllHitsResult :: struct
{
    indexesCount : int,
    hitPositions : [dynamic]rl.Vector2,
    entityIndexes : [dynamic]int,
}

isMouseInside :: proc(e : ^entity) -> bool
{
    position := e.position;
    size := e.size;
    mousePosition := rl.GetMousePosition();
    a : bool = mousePosition.x > position.x;
    b : bool = mousePosition.x < position.x + size.x;
    c : bool = mousePosition.y > position.y;
    d : bool = mousePosition.y < position.y + size.y;
    return a && b && c && d;
}

getSqrDistance :: proc(a : rl.Vector2, b : rl.Vector2) -> f32
{
    return (a.x - b.x)*(a.x - b.x) + (a.y - b.y)*(a.y - b.y);
}

areEntitiesColliding :: proc(entityA : ^entity, entityB : ^entity) -> bool
{
    entityACorner := GetEntityCorner(entityA);
    entityBCorner := GetEntityCorner(entityB);
   isInsideOnXAxis : bool = entityACorner.x + entityA^.size.x >= entityBCorner.x && entityACorner.x <= entityBCorner.x + entityB^.size.x;
    isInsideOnYAxis : bool = entityACorner.y + entityA^.size.y >= entityBCorner.y && entityACorner.y <= entityBCorner.y + entityB^.size.y;
    return isInsideOnXAxis && isInsideOnYAxis;
}

isEntityColliding :: proc(entityIndex : int, entityTypeMask : uint) -> bool
{
    for i := 0; i < firstFreeIndex; i += 1
    {
        if(i == entityIndex) { continue; }
        if((entities[i].type & entityTypeMask) == 0) { continue; }
        if(areEntitiesColliding(&entities[entityIndex], &entities[i])) { return true; }
    }
    return false;
}

RayCastHit :: proc(r1 : rl.Vector2, r2 : rl.Vector2, entityTypeMask : uint) -> (result: RayCastHitResult)
{
    closestHit : rl.Vector2 = Vector2(0, 0);
    closestDistance : f32 = math.F32_MAX;
    closestEntityIndex : int = -1;
    for i:= 0; i < firstFreeIndex; i +=1
    {
        if((entities[i].type & entityTypeMask) == 0) { continue; }

        // A----B
        // |    |
        // |    |
        // D----C
        entityCornerA : rl.Vector2 = GetEntityCorner(&entities[i]);
        entityCornerB : rl.Vector2 = { entityCornerA.x + entities[i].size.x, entityCornerA.y };
        entityCornerC : rl.Vector2 = { entityCornerA.x + entities[i].size.x, entityCornerA.y + entities[i].size.y };
        entityCornerD : rl.Vector2 = { entityCornerA.x, entityCornerA.y + entities[i].size.y };

        results: [4]rl.Vector2;
        colliding : [4]bool;
        colliding[0] = rl.CheckCollisionLines(entityCornerA, entityCornerB, r1, r2, &results[0]);
        colliding[1] = rl.CheckCollisionLines(entityCornerB, entityCornerC, r1, r2, &results[1]);
        colliding[2] = rl.CheckCollisionLines(entityCornerC, entityCornerD, r1, r2, &results[2]);
        colliding[3] = rl.CheckCollisionLines(entityCornerD, entityCornerA, r1, r2, &results[3]);
        distance : f32;
        for j := 0; j < 4; j += 1
        {
            if(!colliding[j]) { continue; }
            distance = getSqrDistance(r1, results[j]);
            fmt.println("result index: %d, pos x: %f , y: %f\n", j, results[j].x, results[j].y);
            if(distance < closestDistance)
            {
                closestHit = results[j];
                closestDistance = distance;
                closestEntityIndex = i;
            }
        }
    }

    result.colliding = closestDistance != math.F32_MAX;
    result.hitPosition = closestHit;
    result.entityIndex = closestEntityIndex;
    return;
}

RayCastAllHits :: proc(r1 : rl.Vector2, r2 : rl.Vector2, entityTypeMask : uint, sqrMaxDistance : f32) -> (result : RayCastAllHitsResult)
{
    hitPositions : [dynamic]rl.Vector2
    entityIndexes : [dynamic]int;
    indexesCount : int = 0;
    for i := 0; i < firstFreeIndex; i += 1
    {
        if((entities[i].type & entityTypeMask) == 0) { continue; }

        // A----B
        // |    |
        // |    |
        // D----C
        entityCornerA : rl.Vector2 = GetEntityCorner(&entities[i]);
        entityCornerB : rl.Vector2 = { entityCornerA.x + entities[i].size.x, entityCornerA.y };
        entityCornerC : rl.Vector2 = { entityCornerA.x + entities[i].size.x, entityCornerA.y + entities[i].size.y };
        entityCornerD : rl.Vector2 = { entityCornerA.x, entityCornerA.y + entities[i].size.y };

        results : [4]rl.Vector2;
        colliding : [4]bool;
        colliding[0] = rl.CheckCollisionLines(entityCornerA, entityCornerB, r1, r2, &results[0]);
        colliding[1] = rl.CheckCollisionLines(entityCornerB, entityCornerC, r1, r2, &results[1]);
        colliding[2] = rl.CheckCollisionLines(entityCornerC, entityCornerD, r1, r2, &results[2]);
        colliding[3] = rl.CheckCollisionLines(entityCornerD, entityCornerA, r1, r2, &results[3]);

        for j := 0; j < 4; j += 1
        {
            if(!colliding[j]) { continue; }
            if(getSqrDistance(r1, results[j]) > sqrMaxDistance) { continue; }
            append(&hitPositions, results[j]);
            append(&entityIndexes, i);
            indexesCount += 1;
            // if(indexesCount == capacity)
            // {
            //     capacity *= 2;
            //     hitPositions = realloc(hitPositions, sizeof(Vector2) * capacity);
            //     entityIndexes = realloc(entityIndexes, sizeof(int) * capacity);
            // }
        }
    }

    result.indexesCount = indexesCount;
    result.hitPositions = hitPositions;
    result.entityIndexes = entityIndexes;
    return;
}
