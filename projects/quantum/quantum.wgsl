// Quantum by XorDev, adapted for Rau
// https://x.com/XorDev/status/2135570031555514519

struct Settings {
    resolution: vec2u,
    time: f32,
    step_size: f32,
    color_frequency: f32,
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
    let rotation = mat2x2f(vec2f(cos(t), sin(t)), vec2f(-sin(t), cos(t)));
    let radius2 = dot(uv, uv);
    let stride = clamp(settings.step_size, 0.005, 1.0);
    var position = vec3f(0);
    var phase = 0.0;
    var light = vec3f(0);

    // Accumulate samples through nested spherical shells. The faint exterior
    // continues the field beyond the silhouette.
    for (var shell = 1.0; shell > 0.0; shell -= stride) {
        let distance2 = shell - radius2;
        let z = sqrt(max(distance2, -distance2 * 0.000001));
        let p = vec3f(uv, z) / (2.0 + z);
        let xz = p.xz * rotation;
        position += vec3f(xz.x, p.y, xz.y);
        phase = cos(phase) * dot(cos(position), sin(position.yzx)) / 0.3;

        let intensity = pow(z * z, 0.2) * shell * pow(0.5 * cos(phase) + 0.5, 8.0);
        let palette = sin(shell * settings.color_frequency + vec3f(0, 1, 2)) + 1.0;
        light += intensity * palette / 8.0;
    }
    return vec4f(light * light, 1);
}
