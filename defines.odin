package main

Vector2Two :: proc(x: f32, y: f32) -> [2]f32 {
    return [2]f32{x, y};
}

Vector2One :: proc(value: f32) -> [2]f32 {
    return [2]f32{value, value};
}

Vector2 :: proc{
    Vector2Two,
    Vector2One,
}

SetStartPosition :: proc(e : ^entity, position : [2]f32)
{
    e^.position = position;
    e^.previousPosition = e^.position;
}

SetStartPositionAndSize :: proc(e : ^entity, position : [2]f32, size : [2]f32)
{
    e^.position = position;
    e^.previousPosition = e^.position;
    e^.size = size;
}

GetEntityCorner :: proc(entity : ^entity) -> [2]f32
{
    offset : [2]f32 = entity^.pivot * entity^.size;
    return entity^.position - offset;
}
