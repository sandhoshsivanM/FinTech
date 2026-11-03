import React, { useEffect, useMemo, useState } from 'react';
import { useThree } from '@react-three/fiber';
import { cancelRender, continueRender, delayRender, staticFile, useCurrentFrame, useVideoConfig } from 'remotion';
import * as THREE from 'three';
import { RoomEnvironment } from 'three/examples/jsm/environments/RoomEnvironment.js';
import { AURORA_FRAG, AURORA_VERT, CARD_FRAG, CARD_VERT, GLINT_FRAG, GLINT_VERT } from './shaders';

/* ---------------------------------------------------------------- textures */

const cache = new Map<string, Promise<THREE.Texture>>();

const load = (path: string) =>
  new Promise<THREE.Texture>((ok, fail) =>
    new THREE.TextureLoader().load(staticFile(path), (t) => {
      t.colorSpace = THREE.SRGBColorSpace;
      t.anisotropy = 8;
      t.generateMipmaps = true;
      t.minFilter = THREE.LinearMipmapLinearFilter;
      ok(t);
    }, undefined, fail),
  );

/**
 * Loads an image from public/ as a texture. The render is held until the
 * texture is loaded *and* drawn: Remotion's canvas only redraws on frame
 * changes, so we advance it ourselves before the frame is captured. `path`
 * may change every frame (video frames); stills are cached.
 */
export function useImage(path: string, keep = true): THREE.Texture | null {
  const [state, setState] = useState<{ path: string; tex: THREE.Texture } | null>(null);
  const advance = useThree((st) => st.advance);
  const pending = React.useRef<{ path: string; handle: number } | null>(null);
  React.useLayoutEffect(() => {
    const handle = delayRender(`texture ${path}`);
    pending.current = { path, handle };
    let p = keep ? cache.get(path) : undefined;
    if (!p) {
      p = load(path);
      if (keep) cache.set(path, p);
    }
    let live = true;
    p.then((tex) => live && setState({ path, tex })).catch((e) => cancelRender(e));
    return () => {
      live = false;
      continueRender(handle);
    };
  }, [path, keep]);
  React.useLayoutEffect(() => {
    if (!state || pending.current?.path !== state.path) return;
    advance(performance.now());
    continueRender(pending.current.handle);
  }, [state, advance]);
  // Free video frames once they're replaced.
  const prev = React.useRef<THREE.Texture | null>(null);
  React.useEffect(() => {
    if (!keep && prev.current && prev.current !== state?.tex) prev.current.dispose();
    prev.current = state?.tex ?? null;
  }, [state, keep]);
  return state?.tex ?? null;
}

/* -------------------------------------------------------------- environment */

/** Studio reflections for the phone's metal and glass, from three's RoomEnvironment. */
export const Studio: React.FC = () => {
  const { gl, scene } = useThree();
  useMemo(() => {
    const pmrem = new THREE.PMREMGenerator(gl);
    scene.environment = pmrem.fromScene(new RoomEnvironment(), 0.04).texture;
    scene.environmentIntensity = 0.55;
    gl.toneMapping = THREE.ACESFilmicToneMapping;
    gl.toneMappingExposure = 1.0;
  }, [gl, scene]);
  return (
    <>
      <ambientLight intensity={0.15} />
      <directionalLight position={[3, 4, 5]} intensity={1.6} color="#fff4e2" />
      <directionalLight position={[-4, -1, 2]} intensity={0.7} color="#9fd8c2" />
    </>
  );
};

/** Places the camera every frame. */
export const Camera: React.FC<{ pos: [number, number, number]; look: [number, number, number]; fov?: number; roll?: number }> = ({ pos, look, fov = 32, roll = 0 }) => {
  const { camera } = useThree();
  const cam = camera as THREE.PerspectiveCamera;
  cam.fov = fov;
  cam.near = 0.05;
  cam.far = 100;
  cam.position.set(...pos);
  cam.up.set(Math.sin(roll), Math.cos(roll), 0);
  cam.lookAt(...look);
  cam.updateProjectionMatrix();
  return null;
};

/* ------------------------------------------------------------------- aurora */

export const Aurora: React.FC<{ intensity: number; radius: number; gold?: number; center?: [number, number] }> = ({ intensity, radius, gold = 1, center = [0.5, 0.5] }) => {
  const frame = useCurrentFrame();
  const { width, height, fps } = useVideoConfig();
  const mat = useMemo(
    () =>
      new THREE.ShaderMaterial({
        vertexShader: AURORA_VERT,
        fragmentShader: AURORA_FRAG,
        depthWrite: false,
        depthTest: false,
        uniforms: {
          uTime: { value: 0 },
          uIntensity: { value: 0 },
          uGold: { value: 1 },
          uRadius: { value: 0.5 },
          uCenter: { value: new THREE.Vector2(0.5, 0.5) },
          uRes: { value: new THREE.Vector2(width, height) },
        },
      }),
    [width, height],
  );
  mat.uniforms.uTime.value = frame / fps;
  mat.uniforms.uIntensity.value = intensity;
  mat.uniforms.uGold.value = gold;
  mat.uniforms.uRadius.value = radius;
  mat.uniforms.uCenter.value.set(center[0], center[1]);
  return (
    <mesh renderOrder={-10} frustumCulled={false} material={mat}>
      <planeGeometry args={[2, 2]} />
    </mesh>
  );
};

/* ------------------------------------------------------------------- glints */

export const Glints: React.FC<{ count?: number; spread?: [number, number, number]; opacity: number; seed?: number }> = ({ count = 140, spread = [9, 5, 8], opacity, seed = 7 }) => {
  const frame = useCurrentFrame();
  const { fps, height } = useVideoConfig();
  const geo = useMemo(() => {
    let s = seed;
    const rnd = () => ((s = (s * 16807) % 2147483647) / 2147483647);
    const pos = new Float32Array(count * 3);
    const seeds = new Float32Array(count);
    for (let i = 0; i < count; i++) {
      pos[i * 3] = (rnd() - 0.5) * spread[0];
      pos[i * 3 + 1] = (rnd() - 0.5) * spread[1];
      pos[i * 3 + 2] = -rnd() * spread[2] + 1.5;
      seeds[i] = rnd();
    }
    const g = new THREE.BufferGeometry();
    g.setAttribute('position', new THREE.BufferAttribute(pos, 3));
    g.setAttribute('aSeed', new THREE.BufferAttribute(seeds, 1));
    return g;
  }, [count, spread, seed]);
  const mat = useMemo(
    () =>
      new THREE.ShaderMaterial({
        vertexShader: GLINT_VERT,
        fragmentShader: GLINT_FRAG,
        transparent: true,
        depthWrite: false,
        blending: THREE.AdditiveBlending,
        uniforms: { uTime: { value: 0 }, uOpacity: { value: 1 }, uScale: { value: 1 } },
      }),
    [],
  );
  mat.uniforms.uTime.value = frame / fps;
  mat.uniforms.uOpacity.value = opacity;
  mat.uniforms.uScale.value = height * 0.035;
  return <points geometry={geo} material={mat} frustumCulled={false} />;
};

/* -------------------------------------------------------------------- cards */

export type CardSpec = { src: string; px: [number, number]; crop?: [number, number, number, number] };

const cardMaterial = () =>
  new THREE.ShaderMaterial({
    vertexShader: CARD_VERT,
    fragmentShader: CARD_FRAG,
    transparent: true,
    depthWrite: false,
    uniforms: {
      map: { value: null },
      uSize: { value: new THREE.Vector2(1, 1) },
      uCrop: { value: new THREE.Vector4(0, 0, 1, 1) },
      uRadius: { value: 0.06 },
      uOpacity: { value: 1 },
      uBlur: { value: 0 },
      uRim: { value: 0.15 },
      uLift: { value: 1 },
    },
  });

/** Distance from the camera to a point, for the depth-of-field blur. */
const useCameraDistance = (p: THREE.Vector3) => {
  const { camera } = useThree();
  return camera.position.distanceTo(p);
};

/**
 * A real UI card from the app, floating in space. `width` in world units;
 * blur grows with distance from the focus plane.
 */
export const Card: React.FC<{
  spec: CardSpec;
  width: number;
  position: [number, number, number];
  rotation?: [number, number, number];
  opacity?: number;
  focus?: number;
  dof?: number;
}> = ({ spec, width, position, rotation = [0, 0, 0], opacity = 1, focus = 5, dof = 1.4 }) => {
  const tex = useImage(spec.src);
  const mat = useMemo(cardMaterial, []);
  const crop = spec.crop ?? [0, 0, 1, 1];
  const aspect = (spec.px[1] * crop[3]) / (spec.px[0] * crop[2]);
  const h = width * aspect;
  const dist = useCameraDistance(new THREE.Vector3(...position));
  mat.uniforms.map.value = tex;
  mat.uniforms.uSize.value.set(width, h);
  mat.uniforms.uCrop.value.set(crop[0], 1 - crop[1] - crop[3], crop[2], crop[3]);
  // The app's card radius is 24 CSS px; the stills are 3x.
  mat.uniforms.uRadius.value = (width * 72) / (spec.px[0] * crop[2]);
  mat.uniforms.uOpacity.value = opacity;
  mat.uniforms.uBlur.value = Math.min(5, Math.abs(dist - focus) * dof);
  if (!tex) return null;
  return (
    <mesh position={position} rotation={rotation} material={mat}>
      <planeGeometry args={[width, h]} />
    </mesh>
  );
};

/* -------------------------------------------------------------------- phone */

// Screen is the 390x844 capture; the body adds a thin bezel.
export const PHONE = { screenW: 0.9, screenH: 0.9 * (844 / 390), bezel: 0.045, depth: 0.085 };

/**
 * App footage on the phone's screen, frame by frame from public/frames/<src>/
 * (extracted from the flow clips by scripts/frames.mjs). `from` is the clip
 * frame shown at the start of the parent sequence.
 */
const ScreenVideo: React.FC<{ src: string; from: number; rate: number; frames: number; w: number; h: number }> = ({ src, from, rate, frames, w, h }) => {
  const frame = useCurrentFrame();
  const n = Math.min(frames - 1, Math.max(0, Math.round(from + frame * rate)));
  const tex = useImage(`frames/${src}/${String(n + 1).padStart(4, '0')}.jpg`, false);
  const mat = useMemo(cardMaterial, []);
  mat.uniforms.map.value = tex;
  mat.uniforms.uSize.value.set(w, h);
  mat.uniforms.uRadius.value = 0.1;
  mat.uniforms.uRim.value = 0;
  mat.uniforms.uLift.value = 1.06;
  if (!tex) return null;
  return (
    <mesh position={[0, 0, PHONE.depth / 2 + 0.004]} material={mat}>
      <planeGeometry args={[w, h]} />
    </mesh>
  );
};

/** Rounded-rectangle outline, centred on the origin. */
const roundedRect = (w: number, h: number, r: number) => {
  const s = new THREE.Shape();
  const x = -w / 2;
  const y = -h / 2;
  s.moveTo(x + r, y);
  s.lineTo(x + w - r, y);
  s.quadraticCurveTo(x + w, y, x + w, y + r);
  s.lineTo(x + w, y + h - r);
  s.quadraticCurveTo(x + w, y + h, x + w - r, y + h);
  s.lineTo(x + r, y + h);
  s.quadraticCurveTo(x, y + h, x, y + h - r);
  s.lineTo(x, y + r);
  s.quadraticCurveTo(x, y, x + r, y);
  return s;
};

/** A phone with a bevelled metal frame and a glass front; the screen plays app footage. */
export const Phone3D: React.FC<{
  position?: [number, number, number];
  rotation?: [number, number, number];
  scale?: number;
  screen?: React.ReactNode;
}> = ({ position = [0, 0, 0], rotation = [0, 0, 0], scale = 1, screen }) => {
  const { screenW, screenH, bezel, depth } = PHONE;
  const W = screenW + bezel * 2;
  const H = screenH + bezel * 2;
  const body = useMemo(() => {
    const bevel = 0.022;
    const g = new THREE.ExtrudeGeometry(roundedRect(W - bevel * 2, H - bevel * 2, 0.13), {
      depth: depth - bevel * 2,
      bevelEnabled: true,
      bevelThickness: bevel,
      bevelSize: bevel,
      bevelSegments: 8,
      curveSegments: 32,
    });
    g.center();
    return g;
  }, [W, H, depth]);
  const glass = useMemo(() => new THREE.ShapeGeometry(roundedRect(W - 0.02, H - 0.02, 0.135), 32), [W, H]);
  return (
    <group position={position} rotation={rotation} scale={scale}>
      <mesh geometry={body}>
        <meshPhysicalMaterial color="#3a3a40" metalness={1} roughness={0.22} clearcoat={0.8} clearcoatRoughness={0.15} />
      </mesh>
      <mesh geometry={glass} position={[0, 0, depth / 2 + 0.001]}>
        <meshPhysicalMaterial color="#020203" metalness={0.2} roughness={0.03} clearcoat={1} clearcoatRoughness={0.02} />
      </mesh>
      {screen}
    </group>
  );
};

export const Screen: React.FC<{ src: string; from?: number; rate?: number }> = ({ src, from = 0, rate = 1 }) => (
  <ScreenVideo src={src} from={from} rate={rate} frames={FRAME_COUNTS[src] ?? 1} w={PHONE.screenW} h={PHONE.screenH} />
);

// Frames per clip, from the capture logs (public/flows/*.json).
const FRAME_COUNTS: Record<string, number> = {
  'phone-board': 402, 'phone-wallet': 176, 'phone-add': 396, 'phone-import': 324, 'phone-score': 282,
  'phone-safety': 252, 'phone-ghost': 180, 'phone-lock': 200, 'phone-montage': 960,
};
