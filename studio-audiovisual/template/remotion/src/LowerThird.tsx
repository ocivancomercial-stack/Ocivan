import React from 'react';
import {AbsoluteFill, interpolate, spring, useCurrentFrame, useVideoConfig} from 'remotion';

export type LowerThirdProps = {nome: string; cargo?: string; destaque?: string};

export const LowerThird: React.FC<LowerThirdProps> = ({nome, cargo, destaque = '#f5b700'}) => {
  const frame = useCurrentFrame();
  const {fps, durationInFrames, height, width} = useVideoConfig();
  const u = height / 2160;
  const vertical = height > width;
  const ent = spring({frame, fps, config: {damping: 18, stiffness: 120}});
  const sai = spring({frame: frame - (durationInFrames - fps * 0.6), fps, config: {damping: 200}});
  const x = interpolate(ent - sai, [0, 1], [-900 * u, 0]);
  return (
    <AbsoluteFill>
      <div style={{position: 'absolute', left: (vertical ? 80 : 220) * u, bottom: (vertical ? 520 : 260) * u,
        transform: `translateX(${x}px)`, opacity: ent - sai, display: 'flex', alignItems: 'stretch',
        fontFamily: '-apple-system, "SF Pro Display", "Helvetica Neue", Inter, Arial, sans-serif'}}>
        <div style={{width: 16 * u, background: destaque, borderRadius: 4 * u}} />
        <div style={{background: 'rgba(10,10,10,0.72)', padding: `${28 * u}px ${48 * u}px`, backdropFilter: 'blur(12px)'}}>
          <div style={{color: '#fff', fontSize: 92 * u, fontWeight: 700}}>{nome}</div>
          {cargo ? <div style={{color: '#ddd', fontSize: 58 * u, marginTop: 6 * u}}>{cargo}</div> : null}
        </div>
      </div>
    </AbsoluteFill>
  );
};
