import {Config} from '@remotion/cli/config';

Config.setVideoImageFormat('png');
Config.setConcurrency(null); // usa todos os núcleos do Apple Silicon
Config.setChromiumOpenGlRenderer('angle');
