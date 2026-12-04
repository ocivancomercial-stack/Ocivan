import React from 'react';
import {CalculateMetadataFunction, Composition} from 'remotion';
import {TituloAnimado, TituloProps} from './TituloAnimado';
import {LowerThird, LowerThirdProps} from './LowerThird';
import {CartelaFinal, CartelaProps} from './CartelaFinal';

// O CLI `sa` passa fps e duracaoEmFrames nas props; largura/altura vêm de --width/--height.
type Meta = {fps?: number; duracaoEmFrames?: number};

function metadata<T extends Meta>(): CalculateMetadataFunction<T> {
  return ({props}) => ({
    fps: props.fps ?? 30,
    durationInFrames: props.duracaoEmFrames ?? 120,
  });
}

export const RemotionRoot: React.FC = () => (
  <>
    <Composition
      id="TituloAnimado"
      component={TituloAnimado}
      width={3840}
      height={2160}
      fps={30}
      durationInFrames={120}
      defaultProps={{titulo: 'Título', subtitulo: 'Subtítulo', cor: '#ffffff', destaque: '#f5b700', fundo: false} as TituloProps & Meta}
      calculateMetadata={metadata<TituloProps & Meta>()}
    />
    <Composition
      id="LowerThird"
      component={LowerThird}
      width={3840}
      height={2160}
      fps={30}
      durationInFrames={150}
      defaultProps={{nome: 'Nome Sobrenome', cargo: 'Cargo · Empresa', destaque: '#f5b700'} as LowerThirdProps & Meta}
      calculateMetadata={metadata<LowerThirdProps & Meta>()}
    />
    <Composition
      id="CartelaFinal"
      component={CartelaFinal}
      width={3840}
      height={2160}
      fps={30}
      durationInFrames={150}
      defaultProps={{linha1: 'Obrigado', linha2: '@seuperfil', fundo: '#0d0d0d', destaque: '#f5b700'} as CartelaProps & Meta}
      calculateMetadata={metadata<CartelaProps & Meta>()}
    />
  </>
);
