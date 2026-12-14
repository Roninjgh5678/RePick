export interface ImportResult {
  importedProducts: number;
  importedPurchases: number;
  skippedDuplicates: number;
}

export interface BackupService {
  exportArchive(): Promise<string>;
  exportCsv(): Promise<string>;
  importArchive(uri: string): Promise<ImportResult>;
}
