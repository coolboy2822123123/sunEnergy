#import bevy_pbr::forward_io::VertexOutput

@group(2) @binding(0) var<uniform> time: f32;
@group(2) @binding(1) var<uniform> base_color: vec4<f32>;
@group(2) @binding(2) var<uniform> hot_color: vec4<f32>;

fn hash(p: vec3<f32>) -> f32 {
    let p3 = fract(p * vec3<f32>(0.1031, 0.1030, 0.0973));
    let p3_xy = p3.x + p3.y;
    let p3_xyz = p3.y + p3.z;
    let p3_xyz_x = p3.x + p3_xyz;
    return fract((p3_xy + p3_xyz) * p3_xyz_x);
}

fn noise(p: vec3<f32>) -> f32 {
    let i = floor(p);
    let f = fract(p);
    let u = f * f * (3.0 - 2.0 * f);
    return mix(
        mix(mix(hash(i + vec3<f32>(0.0, 0.0, 0.0)), hash(i + vec3<f32>(1.0, 0.0, 0.0)), u.x),
            mix(hash(i + vec3<f32>(0.0, 1.0, 0.0)), hash(i + vec3<f32>(1.0, 1.0, 0.0)), u.x), u.y),
        mix(mix(hash(i + vec3<f32>(0.0, 0.0, 1.0)), hash(i + vec3<f32>(1.0, 0.0, 1.0)), u.x),
            mix(hash(i + vec3<f32>(0.0, 1.0, 1.0)), hash(i + vec3<f32>(1.0, 1.0, 1.0)), u.x), u.y),
        u.z
    );
}

fn fbm(p: vec3<f32>) -> f32 {
    var value = 0.0;
    var amplitude = 0.5;
    var pos = p;
    for (var i = 0; i < 5; i++) {
        value += amplitude * noise(pos);
        pos *= 2.0;
        amplitude *= 0.5;
    }
    return value;
}

@fragment
fn fragment(in: VertexOutput) -> @location(0) vec4<f32> {
    // Локальная позиция как направление от центра
    let local_pos = in.world_position.xyz;
    let dir = normalize(local_pos);

    let t = time * 0.3;
    let n1 = fbm(dir * 4.0 + vec3<f32>(t, 0.0, 0.0));
    let n2 = fbm(dir * 8.0 - vec3<f32>(0.0, t * 1.3, t * 0.7));
    let n = n1 * 0.6 + n2 * 0.4;

    let c = mix(base_color.rgb, hot_color.rgb, smoothstep(0.3, 0.7, n));
    let emission = c * (3.0 + n * 5.0);

    return vec4<f32>(emission, 1.0);
}