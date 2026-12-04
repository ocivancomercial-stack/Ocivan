import React from 'react';
import {AbsoluteFill, Easing, interpolate, spring, useCurrentFrame, useVideoConfig} from 'remotion';

export type TituloProps = {
  titulo: string;
  subtitulo?: string;
  cor?: string;
  destaque?: string;
  fundo?: boolean; // false = transparente (para sobrepor ao vídeo)
};

export const TituloAnimado: React.FC<TituloProps> = ({titulo, subtitulo, cor = '#fff', destaque = '#f5b700', fundo = false}) => {
  const frame = useCurrentFrame();
  const {fps, durationInFrames, height} = useVideoConfig();
  const entrada = spring({frame, fps, config: {damping: 200}});
  const saida = interpolate(frame, [durationInFrames - fps * 0.5, durationInFrames], [1, 0], {
    extrapolateLeft: 'clamp', extrapolateRight: 'clamp', easing: Easing.in(Easing.cubic),
  });
  const linha = interpolate(frame, [fps * 0.2, fps * 0.9], [0, 1], {extrapolateLeft: 'clamp', extrapolateRight: 'clamp', easing: Easing.out(Easing.cubic)});
  const sub = interpolate(frame, [fps * 0.5, fps * 1.1], [0, 1], {extrapolateLeft: 'clamp', extrapolateRight: 'clamp'});
  const u = height / 2160;
  return (
    <AbsoluteFill style={{backgroundColor: fundo ? '#0d0d0d' : 'transparent', justifyContent: 'center', alignItems: 'center', opacity: saida}}>
      <div style={{textAlign: 'center', fontFamily: '-apple-system, "SF Pro Display", "Helvetica Neue", Inter, Arial, sans-serif'}}>
        <div style={{
          color: cor, fontSize: 190 * u, fontWeight: 800, letterSpacing: -2 * u,
          transform: `translateY(${(1 - entrada) * 80 * u}px)`, opacity: entrada,
          textShadow: fundo ? 'none' : `0 ${6 * u}px ${30 * u}px rgba(0,0,0,0.55)`,
        }}>{titulo}</div>
        <div style={{height: 10 * u, width: `${linha * 60}%`, margin: `${30 * u}px auto`, background: destaque, borderRadius: 5 * u}} />
        {subtitulo ? (
          <div style={{color: cor, fontSize: 80 * u, fontWeight: 500, opacity: sub * 0.9,
            textShadow: fundo ? 'none' : `0 ${4 * u}px ${20 * u}px rgba(0,0,0,0.55)`}}>{subtitulo}</div>
        ) : null}
      </div>
    </AbsoluteFill>
  );
};
