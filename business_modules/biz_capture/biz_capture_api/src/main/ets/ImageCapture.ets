export enum ImageSource {
  CAMERA = 'camera',
  ALBUM = 'album',
  SHARE = 'share'
}

/** URI 指向本次选择的图片；持久化前由业务复制到自己的文件目录。 */
export interface CapturedImage {
  uri: string;
  source: ImageSource;
}

export interface ImageCaptureService {
  takePhoto(): Promise<CapturedImage | undefined>;
  selectImages(): Promise<CapturedImage[]>;
}
