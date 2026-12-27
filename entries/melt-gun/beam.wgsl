// A beam that waves a little between its ends: a band that is turned to the camera
// and fades to both sides, so that it looks round and soft. fire.lua says where it is.
value start: vec3 = (0, 0, 0);
value finish: vec3 = (0, 0, -1);
value eye: vec3 = (0, 1, 0);         // Where the camera is
value light: vec3 = (0.5, 0.8, 1);
value width: f32 = 0.07;             // In meters
value wave: f32 = 0.0;               // How far it waves

fn surface(at: Place, look: Look) -> Look {
    var out = look;
    out.glow = light;
    return out;
}

fn vertex(point: Point) -> Point {
    var out = point;
    let along = point.uv.y;
    let way = finish - start;
    let far = max(length(way), 0.001);
    let ahead = way / far;
    let side = normalize(cross(ahead, select(vec3(0.0, 1.0, 0.0), vec3(1.0, 0.0, 0.0), abs(ahead.y) > 0.9)));
    let up = cross(side, ahead);
    let high = sin(along * 3.14159) * wave * min(far, 10.0) * 0.1;
    let moved = side * sin(along * 23.0 - point.time * 40.0) + up * cos(along * 17.0 - point.time * 33.0);
    let middle = start + way * along + moved * high;
    let seen = normalize(eye - middle + up * 0.0001);
    let across = cross(ahead, seen);
    let right = across / max(length(across), 0.0001);
    // Thinner where it comes out, which is close to the eye.
    let begin = min(along * far / 1.5, 1.0);
    let wide = width * (0.3 + 0.7 * begin * (2.0 - begin));
    out.position = middle + right * (point.uv.x - 0.5) * wide;
    out.normal = seen;
    return out;
}
