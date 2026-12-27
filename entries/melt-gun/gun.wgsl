// The guns are painted in their mesh. What shines has its place in the right half
// of the texture.
value light: color = #66b3ff;  // Of the parts that shine

fn surface(at: Place, look: Look) -> Look {
    var out = look;
    out.glow = light.rgb * 1.7 * step(0.5, at.uv.x);
    return out;
}
