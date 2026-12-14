import { CapturedImage } from '@repick/biz_capture_api';

/** 坐标使用原始图片像素，裁剪或缩放后必须换算回同一坐标系。 */
export interface TextRegion {
  text: string;
  left: number;
  top: number;
  width: number;
  height: number;
}

export interface FieldCandidate {
  value?: string;
  evidence: TextRegion[];
}

export interface ItemDraft {
  name: FieldCandidate;
  specification: FieldCandidate;
  quantity: FieldCandidate;
  amount: FieldCandidate;
  amountKind: 'unknown' | 'listed' | 'itemPaid';
}

/** 仅为候选值；整单金额与商品金额分开，确认前不写入购买事实。 */
export interface RecognitionDraft {
  source: CapturedImage;
  platform: FieldCandidate;
  shop: FieldCandidate;
  purchasedAt: FieldCandidate;
  orderPaid: FieldCandidate;
  items: ItemDraft[];
}

export interface RecognitionService {
  recognize(source: CapturedImage): Promise<RecognitionDraft>;
}
