import React from 'react';
import { ThreeCanvas } from '@remotion/three';
import { AbsoluteFill, useVideoConfig } from 'remotion';
import { Camera, Card, Phone3D, Screen, Studio, useImage } from './parts';

const Plain: React.FC = () => {
  const t = useImage('cards/category.png');
  return t ? (<mesh position={[-0.8, 0, 0]}><planeGeometry args={[1, 1.27]} /><meshBasicMaterial map={t} /></mesh>) : null;
};

export const Debug: React.FC = () => {
  const { width, height } = useVideoConfig();
  return (
    <AbsoluteFill style={{ background: '#333' }}>
      <ThreeCanvas width={width} height={height}>
        <Camera pos={[0, 0, 3]} look={[0, 0, 0]} />
        <Plain />
        <Studio />
        <Phone3D position={[1.6, 0, -1.5]} rotation={[0, -0.4, 0]} screen={<Screen src="phone-board" from={300} />} />
        <Card spec={{ src: 'cards/category.png', px: [1098, 1398] }} width={1} position={[0.8, 0, 0]} focus={3} />
      </ThreeCanvas>
    </AbsoluteFill>
  );
};
