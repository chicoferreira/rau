// 3D Fire by XorDev, adapted for Rau
// https://x.com/XorDev/status/2135570031555514519

struct Settings {
    resolution: vec2u,
    time: f32,
    taper: f32,
    twist: f32,
    waves: f32,
    brightness: f32,
    speed: f32,
}

@group(0) @binding(0) var<uniform> settings: Settings;

@vertex
fn vertex_main(@builtin(vertex_index) index: u32) -> @builtin(position) vec4f {
    let corners = array(vec2f(-1, -1), vec2f(3, -1), vec2f(-1, 3));
    return vec4f(corners[index], 0, 1);
}

@fragment
fn fragment_main(@builtin(position) pixel: vec4f) -> @location(0) vec4f {
    let size = vec2f(settings.resolution);
    let uv = (2.0 * pixel.xy - size) * vec2f(1, -1) / size.y;
    let t = settings.time * settings.speed;
    let ray = normalize(vec3f(uv, -1));
    var depth = 0.0;
    var light = vec3f(0);
    for (var i = 0; i < 50; i++) {
        var p = ray * depth + vec3f(0, 0, 5.0 + cos(t));

        // Twist the flame about its vertical axis before adding rising waves.
        let rotation = cos(p.y * settings.twist + vec4f(0, 33, 11, 0));
        let base = p.xz * mat2x2f(rotation.xy, rotation.zw) / max(p.y * 0.1 + 1.0, 0.1);
        p = vec3f(base.x, p.y, base.y);
        for (var f = 2.0; f < min(settings.waves, 40.0); f /= 0.6) {
            p += cos((p.yzx - vec3f(t / 0.1, t, f)) * f) / f;
        }
        let stride = 0.01 + abs(length(p.xz) + p.y * settings.taper - 0.5) / 7.0;
        depth += stride;
        light += (sin(depth / 3.0 + vec3f(7, 2, 3)) + 1.1) / stride;
    }
    return vec4f(tanh(light * (settings.brightness / 1000.0)), 1);
}
