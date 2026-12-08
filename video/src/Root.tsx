import { Composition } from 'remotion';
import { Ad, AD_FRAMES, FPS } from './Ad';
import { FPS as FILM_FPS } from './film/time';
import { Film, FILM_FRAMES, Reel, REEL_FRAMES } from './film/Film';
import { Proof, PROOF_FRAMES } from './film3d/Proof';
import { Debug } from './film3d/Debug';
import { Cascade, CASCADE_FRAMES } from './film3d/Cascade';
import { BlenderCut, BLENDER_FRAMES } from './film3d/BlenderCut';
import { Explainer, EXPLAINER_FRAMES } from './film3d/Explainer';
import { Showcase, SHOWCASE_FRAMES } from './film3d/Showcase';

// The launch film is laid out at 1920x1080 / 1080x1920; render with --scale=2 for 4K.
export const Root: React.FC = () => (
  <>
    <Composition id="Ad16x9" component={Ad} durationInFrames={AD_FRAMES} fps={FPS} width={3840} height={2160} />
    <Composition id="Ad9x16" component={Ad} durationInFrames={AD_FRAMES} fps={FPS} width={2160} height={3840} />
    <Composition id="Film16x9" component={Film} durationInFrames={FILM_FRAMES} fps={FILM_FPS} width={1920} height={1080} />
    <Composition id="Reel9x16" component={Reel} durationInFrames={REEL_FRAMES} fps={FILM_FPS} width={1080} height={1920} />
    <Composition id="Debug3D" component={Debug} durationInFrames={10} fps={60} width={1280} height={720} />
    <Composition id="Explainer16x9" component={Explainer} durationInFrames={EXPLAINER_FRAMES} fps={FILM_FPS} width={1920} height={1080} />
    <Composition id="BlenderShort" component={BlenderCut} durationInFrames={BLENDER_FRAMES} fps={FILM_FPS} width={1080} height={1920} />
    <Composition id="CascadeShort" component={Cascade} durationInFrames={CASCADE_FRAMES} fps={FILM_FPS} width={1080} height={1920} />
    <Composition id="CascadeWide" component={Cascade} durationInFrames={CASCADE_FRAMES} fps={FILM_FPS} width={1920} height={1080} />
    <Composition id="ShowcaseReel" component={Showcase} durationInFrames={SHOWCASE_FRAMES} fps={FILM_FPS} width={1080} height={1920} />
    <Composition id="ShowcaseWide" component={Showcase} durationInFrames={SHOWCASE_FRAMES} fps={FILM_FPS} width={1920} height={1080} />
    <Composition id="Proof3D" component={Proof} durationInFrames={PROOF_FRAMES} fps={FILM_FPS} width={1920} height={1080} />
  </>
);
