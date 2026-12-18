import { Config } from '@remotion/cli/config';

// H.264 in MP4 with AAC sound: what Steam takes. The sizes come from the edit's format (src/Root.tsx).
Config.setVideoImageFormat('jpeg');
Config.setJpegQuality(92);
Config.setCodec('h264');
Config.setPixelFormat('yuv420p');
Config.setCrf(17);
Config.setOverwriteOutput(true);
