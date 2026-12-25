// Maelstrom by XorDev, adapted for Rau
// https://x.com/XorDev/status/2135570031555514519

struct Settings {
    resolution: vec2u,
    time: f32,
    tunnel_radius: f32,
    waves: u32,
    color_shift: f32,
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
    let palette = vec3f(0, 1, 2) * settings.color_shift;
    var depth = 0.0;
    var light = vec3f(0);

    // In cylindrical coordinates the tunnel wall sits at p.z = 0.
    var angle = 0.0;
    if any(uv != vec2f(0)) {
        angle = atan2(uv.y, uv.x);
    }
    for (var i = 1; i <= 90; i++) {
        let point = ray * depth;
        var p = vec3f(angle, point.z / 8.0 - t, length(point.xy) - settings.tunnel_radius);
        let phase = t + f32(i) * 0.2;
        for (var n = 1u; n <= min(settings.waves, 16u); n++) {
            p += sin(p.yzx * f32(n) + phase) / f32(n);
        }
        let stride = max(0.2 * length(vec4f(0.2 * cos(6.0 * p) - 0.2, p.z)), 0.00001);
        depth += stride;
        light += (cos(p.x + palette) + 1.0) / (stride * depth);
    }
    return vec4f(tanh(light * light / 300.0), 1);
}
