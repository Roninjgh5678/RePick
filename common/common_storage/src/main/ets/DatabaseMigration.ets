import { relationalStore } from '@kit.ArkData';

/** 数据库基础契约；业务表和迁移步骤由所属业务提供。 */
export interface DatabaseMigration {
  version: number;
  migrate(store: relationalStore.RdbStore): Promise<void>;
}
