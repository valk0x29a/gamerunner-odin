package main
import rl "vendor:raylib"

DEFAULT :: 0
PLAYER :: 1 << 1
UPGRADER :: 1 << 2
ENEMY :: 1 << 3
HEALTH_HITBOX :: 1 << 4
HEALTH_PICKUP :: 1 << 5
UI_UPGRADER_BUTTON :: 1 << 6
UI_UPGRADER_IMAGE :: 1 << 7
UI_DAMAGE_TEXT :: 1 << 8
UI_UPGRADER_BUY_BUTTON :: 1 << 9
DECOY :: 1 << 10
RADIUS_VFX :: 1 << 11
LINE_VFX :: 1 << 12

entity :: struct
{
    position, size, pivot, previousPosition : rl.Vector2,
    defaultColor : rl.Color,
    type : uint,
    speed : f32,
    dashDistance : int,
    numberOfDashes : int,
    dashCooldown : f32,
    dashDirection : rl.Vector2,
    dashingEnemy : bool,
    health : int,
    attackDamage : int,
    attackCooldown : f32,
    attackRange : f32,
    damagedCooldown : f32,
    damagedColor : rl.Color,
    stamina : f32,
    isRegenerating : bool,
    staminaRegenerationSpeed : f32,
    parent : ^entity,
    child : ^entity,
    flipTimer : f32,
    isFlipped : bool,
    isEnabled : bool,
    isUI : bool,
    buttonCallback : proc(thisButton : ^entity),
    cashDropAmount : int,
    buttonIndex : int,
    destroyTimer : f32,
    ammoCount : int,
    reloadCooldown : f32,
    isAutomatic : bool,
    canBeEquipped : bool,
    count : int,
    target : ^entity,
    templateIndex : int,
    velocity : rl.Vector2,
    drag : f32,
}
