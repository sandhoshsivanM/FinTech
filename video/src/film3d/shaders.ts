/**
 * GLSL for the 3D film. Kept as plain strings so three's ShaderMaterial can
 * use them without a loader.
 */

/** A UI card: rounded corners from an SDF, a faint warm rim, and blur by mip bias for depth of field. */
export const CARD_VERT = /* glsl */ `
  varying vec2 vUv;
  void main() {
    vUv = uv;
    gl_Position = projectionMatrix * modelViewMatrix * vec4(position, 1.0);
  }
`;

export const CARD_FRAG = /* glsl */ `
  uniform sampler2D map;
  uniform vec2 uSize;      // card size in world units
  uniform vec4 uCrop;      // uv offset.xy, scale.zw
  uniform float uRadius;
  uniform float uOpacity;
  uniform float uBlur;     // mip bias: 0 sharp, ~5 very soft
  uniform float uRim;
  uniform float uLift;     // brightness lift for screens
  varying vec2 vUv;

  float sdRound(vec2 p, vec2 b, float r) {
    vec2 q = abs(p) - b + r;
    return length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - r;
  }

  void main() {
    vec2 p = (vUv - 0.5) * uSize;
    float d = sdRound(p, uSize * 0.5, uRadius);
    float aa = fwidth(d) * 1.2;
    float a = 1.0 - smoothstep(-aa, aa, d);
    vec4 c = texture2D(map, uCrop.xy + vUv * uCrop.zw, uBlur);
    float rim = (1.0 - smoothstep(0.0, uRadius * 0.35, abs(d))) * uRim;
    vec3 col = c.rgb * uLift + rim * vec3(1.0, 0.9, 0.7) * 0.25;
    gl_FragColor = vec4(col, a * uOpacity);
    #include <colorspace_fragment>
  }
`;

/** Full-screen light field: emerald and blue currents with a gold core. */
export const AURORA_VERT = /* glsl */ `
  varying vec2 vUv;
  void main() {
    vUv = uv;
    gl_Position = vec4(position.xy, 0.9999, 1.0);
  }
`;

export const AURORA_FRAG = /* glsl */ `
  uniform float uTime;
  uniform float uIntensity;
  uniform float uGold;
  uniform float uRadius;
  uniform vec2 uCenter;
  uniform vec2 uRes;
  varying vec2 vUv;

  vec2 hash(vec2 p) {
    p = vec2(dot(p, vec2(127.1, 311.7)), dot(p, vec2(269.5, 183.3)));
    return -1.0 + 2.0 * fract(sin(p) * 43758.5453123);
  }
  float noise(vec2 p) {
    vec2 i = floor(p), f = fract(p);
    vec2 u = f * f * (3.0 - 2.0 * f);
    return mix(mix(dot(hash(i), f), dot(hash(i + vec2(1, 0)), f - vec2(1, 0)), u.x),
               mix(dot(hash(i + vec2(0, 1)), f - vec2(0, 1)), dot(hash(i + vec2(1, 1)), f - vec2(1, 1)), u.x), u.y) * 0.5 + 0.5;
  }
  float fbm(vec2 p) {
    float v = 0.0, a = 0.5;
    for (int i = 0; i < 5; i++) { v += a * noise(p); p *= 2.03; a *= 0.5; }
    return v;
  }

  void main() {
    float asp = uRes.x / uRes.y;
    vec2 p = (vUv - 0.5) * vec2(asp, 1.0);
    vec2 c = (uCenter - 0.5) * vec2(asp, 1.0);
    float t = uTime * 0.06;
    vec2 q = vec2(fbm(p * 1.3 + t), fbm(p * 1.3 - t + 3.7));
    float f = fbm(p * 1.1 + q * 1.8 + t * 0.6);
    float d = length((p - c) * vec2(0.8, 1.0));
    float bloom = exp(-d * d / max(uRadius * uRadius, 1e-4));

    vec3 emerald = vec3(0.05, 0.42, 0.30);
    vec3 blue = vec3(0.10, 0.32, 0.95);
    vec3 gold = vec3(0.98, 0.78, 0.40);
    vec3 col = mix(emerald, blue, smoothstep(0.35, 0.75, q.y)) * pow(f, 1.6) * 1.9;
    col = mix(col, gold * f * 1.4, smoothstep(0.5, 0.85, f) * uGold);
    col *= bloom * uIntensity;
    col += gold * pow(bloom, 8.0) * 0.55 * uIntensity * uGold;

    // dither, so the gradients never band after h264
    col += (fract(sin(dot(vUv * uRes, vec2(12.9898, 78.233))) * 43758.5453) - 0.5) / 160.0;
    gl_FragColor = vec4(max(col, 0.0), 1.0);
  }
`;

/** Glints: soft four-point stars that twinkle. */
export const GLINT_VERT = /* glsl */ `
  attribute float aSeed;
  uniform float uTime;
  uniform float uScale;
  varying float vTw;
  void main() {
    vec3 p = position;
    p.y += sin(uTime * 0.4 + aSeed * 6.28) * 0.08;
    vec4 mv = modelViewMatrix * vec4(p, 1.0);
    vTw = 0.35 + 0.65 * pow(0.5 + 0.5 * sin(uTime * (1.2 + aSeed * 2.0) + aSeed * 40.0), 3.0);
    gl_PointSize = uScale * (0.6 + aSeed) / -mv.z;
    gl_Position = projectionMatrix * mv;
  }
`;

export const GLINT_FRAG = /* glsl */ `
  uniform float uOpacity;
  varying float vTw;
  void main() {
    vec2 p = gl_PointCoord - 0.5;
    float star = 0.012 / (abs(p.x * p.y) + 0.01) * smoothstep(0.5, 0.0, length(p));
    float core = smoothstep(0.18, 0.0, length(p));
    float a = clamp(star * 0.25 + core, 0.0, 1.0) * vTw * uOpacity;
    gl_FragColor = vec4(vec3(1.0, 0.9, 0.68) * a, a);
  }
`;

/** Bright silk: mint-to-emerald folds that drift slowly, with soft light bands. */
export const SILK_FRAG = /* glsl */ `
  uniform float uTime;
  uniform vec2 uRes;
  uniform float uGlow;
  varying vec2 vUv;

  vec2 hash(vec2 p) {
    p = vec2(dot(p, vec2(127.1, 311.7)), dot(p, vec2(269.5, 183.3)));
    return -1.0 + 2.0 * fract(sin(p) * 43758.5453123);
  }
  float noise(vec2 p) {
    vec2 i = floor(p), f = fract(p);
    vec2 u = f * f * (3.0 - 2.0 * f);
    return mix(mix(dot(hash(i), f), dot(hash(i + vec2(1, 0)), f - vec2(1, 0)), u.x),
               mix(dot(hash(i + vec2(0, 1)), f - vec2(0, 1)), dot(hash(i + vec2(1, 1)), f - vec2(1, 1)), u.x), u.y) * 0.5 + 0.5;
  }
  float fbm(vec2 p) {
    float v = 0.0, a = 0.5;
    for (int i = 0; i < 4; i++) { v += a * noise(p); p *= 2.0; a *= 0.5; }
    return v;
  }

  void main() {
    float asp = uRes.x / uRes.y;
    vec2 p = vec2(vUv.x * asp, vUv.y);
    float t = uTime * 0.12;
    float warp = fbm(p * 1.4 + vec2(t, -t * 0.7));
    // Long diagonal folds, like light across satin.
    float fold = sin((p.x * 1.6 - p.y * 2.4) * 3.0 + warp * 4.0 + t * 2.0);
    float band = smoothstep(0.2, 1.0, fold) * 0.22 + smoothstep(0.85, 1.0, fold) * 0.18;
    float shade = smoothstep(-1.0, -0.2, fold) * 0.10;

    vec3 deep = vec3(0.16, 0.62, 0.50);   // emerald
    vec3 mint = vec3(0.62, 0.90, 0.80);
    vec3 pale = vec3(0.90, 0.98, 0.95);
    float g = clamp(vUv.y * 0.75 + warp * 0.45, 0.0, 1.0);
    vec3 col = mix(deep, mint, smoothstep(0.0, 0.6, g));
    col = mix(col, pale, smoothstep(0.55, 1.0, g));
    col += band * vec3(1.0, 1.0, 0.97) - shade;
    // A faint gold warmth where the brand light sits.
    col += vec3(0.20, 0.13, 0.0) * uGlow * exp(-pow(length(vUv - vec2(0.62, 0.62)) * 2.2, 2.0));

    col += (fract(sin(dot(vUv * uRes, vec2(12.9898, 78.233))) * 43758.5453) - 0.5) / 200.0;
    gl_FragColor = vec4(col, 1.0); // already display-referred; no colour-space step
  }
`;
