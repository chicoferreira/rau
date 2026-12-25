// Blackhole by XorDev, adapted for Rau
// https://x.com/XorDev/status/2135570031555514519

struct Settings {
    resolution: vec2u,
    time: f32,
    ring_radius: f32,
    lensing: f32,
    turbulence: f32,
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
    let p = uv / 0.7;
    let diagonal = vec2f(-1, 1);
    let offset = 5.0 * p - diagonal;
    let radius2 = dot(offset, offset);
    let lens = radius2 / max(0.1 * radius2 + settings.lensing, 0.00001);
    let c = vec2f(p.x + p.y, dot(p, diagonal) * lens);

    // Wind the lensed coordinates into a turbulent accretion disk.
    let angle = log(max(length(c), 0.00001)) + t * 0.2;
    let rotation = cos(angle + vec4f(0, 33, 11, 0));
    var v = c * mat2x2f(rotation.xy, rotation.zw) * 5.0;
    var density = vec3f(0);
    for (var i = 1; i <= 9; i++) {
        v += settings.turbulence * sin(v.yx * f32(i) + t) / f32(i) + 0.5;
        density += sin(v.xyy) + 1.0;
    }

    let disk = length(sin(v / 0.3) * 0.2 + c * vec2f(1, 2)) - 1.0;
    let shadow = 1.0 + 7.0 * exp(0.3 * c.y - dot(c, c));
    let ring = 0.03 + abs(length(p) - settings.ring_radius);
    let tint = exp(c.x * vec3f(0.6, -0.4, -1.0) * settings.color_shift);
    let light = tint * 0.2 / max(density, vec3f(0.00001)) / (0.1 + 0.1 * disk * disk) / shadow / ring;
    return vec4f(1.0 - exp(-light), 1);
}
