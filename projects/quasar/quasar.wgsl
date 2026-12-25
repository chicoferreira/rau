// Quasar by XorDev, adapted for Rau
// https://x.com/XorDev/status/2136168950535012642

struct Settings {
    resolution: vec2u,
    time: f32,
    variant: u32,
    shear: f32,
    waves: u32,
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
    let ray = normalize(vec3f(uv, -1));
    let t = settings.time * settings.speed;
    let mode = settings.variant;
    let axis = vec3f(0.57);
    var depth = 0.0;
    var shear_angle = 0.0;
    var light = vec3f(0);

    for (var i = 0; i < 100; i++) {
        var p = ray * depth + vec3f(0, 0, 9);
        if mode == 4u { // Voxels
            p = round(p * 2.0) * 0.5;
        } else if mode == 6u { // Twins
            p.x = abs(p.x) - 3.0;
        }

        // The radius from the previous step controls the rotation of this one.
        let angle = shear_angle - t;
        let axial = dot(axis, p) * axis;
        var cloud = mix(axial, p, cos(angle)) - sin(angle) * cross(axis, p);
        shear_angle = length(cloud) * settings.shear;
        for (var n = 2u; n <= min(settings.waves, 16u); n++) {
            cloud += sin(cloud.yzx * f32(n) - t) / f32(n);
        }

        var jet = length(p.xy - p.z);
        switch mode {
            case 2u: { jet = length(vec2f(length(p.xy) - 4.0, p.z)); } // Ring
            case 3u: { jet = length(abs(p.xy) - abs(p.z)); } // Starburst
            case 5u: { jet = length(p.xz - 2.0 * cos(p.y + vec2f(0, 11))); } // Helix
            case 7u: { cloud *= 5.0; } // Sparks
            case 8u: { jet = length(p.xy + p.z); } // Comet
            default: {}
        }

        let stride = max(length(sin(cloud - t) + 0.7) * jet / 40.0, 0.00001);
        depth += stride;
        var color = vec3f(depth, 4, 1);
        switch mode {
            case 1u, 5u: { color = vec3f(1, 4, depth); } // Ice and Helix
            case 2u: { color = vec3f(depth, 1, 14); }
            case 6u: { color = vec3f(depth, 2, 7); }
            case 7u: { color = vec3f(depth - 4.0, 14, 6); }
            default: {}
        }
        light += color / stride;
    }
    return vec4f(tanh(light * (settings.brightness / 20000.0)), 1);
}
