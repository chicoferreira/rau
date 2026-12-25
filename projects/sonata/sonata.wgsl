// Sonata by XorDev, adapted for Rau
// https://x.com/XorDev/status/2135570031555514519

struct Settings {
    resolution: vec2u,
    time: f32,
    moon_height: f32,
    light_color: vec3f,
    waves: u32,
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
    let ray = vec3f(uv, -1);
    var depth = 0.0;
    var light = 0.0;
    var point = vec3f(0);
    var wave = vec3f(0);
    for (var i = 0; i < 30; i++) {
        point = ray * depth;
        wave = point;
        wave.x *= settings.moon_height;
        for (var n = 1u; n <= min(settings.waves, 12u); n++) {
            let f = f32(n) + settings.moon_height;
            wave += cos(wave.yzx * f + depth + settings.time) / max(f, 0.001);
        }

        wave += point;
        let stride = abs(wave.y + 7.0) * 0.5 + 0.2;
        depth += stride;
        light += 1.0 / (stride * (depth * 0.3 + wave.x * wave.x));
    }

    // Project the last sample back onto the sky to place the moon over its reflection.
    let sky = point.xy / min(wave.z, -0.0001) + vec2f(0, settings.moon_height);
    let color = settings.light_color * (0.1 * light / max(length(sky), 0.0001));
    return vec4f(tanh(color), 1);
}
