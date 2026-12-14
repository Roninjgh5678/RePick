export interface Product {
  id: string;
  name: string;
  brand?: string;
  specification?: string;
  categoryId?: string;
  imageUris: string[];
}

export interface Purchase {
  id: string;
  productId: string;
  purchasedAt?: string;
  platform?: string;
  shop?: string;
  quantity?: number;
  /** 已确认的商品实付金额，人民币分；整单金额不可直接写入。 */
  paidMinor?: number;
}

export interface ProductReview {
  productId: string;
  decision: 'unknown' | 'rebuy' | 'avoid';
  reason: string;
}

export interface PurchaseService {
  save(product: Product, purchase: Purchase): Promise<void>;
  findProducts(query: string): Promise<Product[]>;
  getPurchases(productId: string): Promise<Purchase[]>;
  saveReview(review: ProductReview): Promise<void>;
}
