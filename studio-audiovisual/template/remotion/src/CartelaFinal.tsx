import React from 'react';
import {AbsoluteFill, interpolate, spring, useCurrentFrame, useVideoConfig} from 'remotion';

export type CartelaProps = {linha1: string; linha2?: string; fundo?: string; destaque?: string};

export const CartelaFinal: React.FC<CartelaProps> = ({linha1, linha2, fundo = '#0d0d0d', destaque = '#f5b700'}) => {
  const frame = useCurrentFrame();
  const {fps, height} = useVideoConfig();
  const u = height / 2160;
  const s = spring({frame, fps, config: {damping: 14}});
  const o2 = interpolate(frame, [fps * 0.6, fps * 1.2], [0, 1], {extrapolateLeft: 'clamp', extrapolateRight: 'clamp'});
  return (
    <AbsoluteFill style={{background: fundo, justifyContent: 'center', alignItems: 'center',
      fontFamily: '-apple-system, "SF Pro Display", "Helvetica Neue", Inter, Arial, sans-serif'}}>
      <div style={{color: '#fff', fontSize: 220 * u, fontWeight: 800, transform: `scale(${0.85 + 0.15 * s})`, opacity: s}}>{linha1}</div>
      {linha2 ? <div style={{color: destaque, fontSize: 96 * u, fontWeight: 600, marginTop: 30 * u, opacity: o2}}>{linha2}</div> : null}
    </AbsoluteFill>
  );
};
