import { LunaTabBarItemInterface } from '../models/LunaTabBarItem'
import { util } from '@kit.ArkTS'

/**
 * PJTabDataSource - Tab数据管理器
 * 实现IDataSource接口，用于管理Tab数据和通知LazyForEach更新
 */
export class LunaTabDataSource implements IDataSource {
  /**
   * 数据变更监听器列表
   */
  private listeners: DataChangeListener[] = []

  /**
   * Tab项数据列表
   */
  private items: Array<LunaTabBarItemInterface> = []
  private revisions: Map<string, number> = new Map()

  /**
   * 获取数据总数
   * @returns 数据总数
   */
  public totalCount(): number {
    return this.items.length
  }

  /**
   * 获取指定索引的数据
   * @param atIndex 数据索引
   * @returns Tab项数据
   */
  public getData(atIndex: number): LunaTabBarItemInterface | undefined {
    if (this.isValidIndex(atIndex)) {
      return this.items[atIndex]
    }
    return undefined
  }

  /**
   * 在指定位置插入数据
   * @param atIndex 插入位置的索引
   * @param item 要插入的Tab项数据
   */
  public insert(atIndex: number, item: LunaTabBarItemInterface) {
    if (!Number.isInteger(atIndex) || atIndex < 0 || atIndex > this.items.length) {
      return
    }
    const ownedItem = this.copyItem(item, atIndex, this.availableId(item.id))
    this.items.splice(atIndex, 0, ownedItem)
    this.updateItemIndices(atIndex)
    this.notifyDataAdd(atIndex)
    // LazyForEach 的新增通知不会刷新已有页的 index 参数，显式通知移位项。
    for (let index = atIndex + 1; index < this.items.length; index++) {
      this.notifyDataChange(index)
    }
  }

  /**
   * 在末尾添加数据
   * @param items 要添加的Tab项数据数组
   * @returns 添加后的数组长度
   */
  public push(...items: LunaTabBarItemInterface[]): number {
    for (let i = 0; i < items.length; i++) {
      const item = this.copyItem(items[i], this.items.length, this.availableId(items[i].id))
      this.items.push(item)
      this.notifyDataAdd(item.index)
    }
    return this.items.length
  }

  /**
   * 更新指定索引的数据
   * @param atIndex 要更新的索引
   * @param item 新的Tab项数据
   */
  public update(atIndex: number, item: LunaTabBarItemInterface) {
    if (!this.isValidIndex(atIndex)) {
      return
    }
    const id = this.items[atIndex].id
    this.items[atIndex] = this.copyItem(item, atIndex, id)
    this.revisions.set(id, (this.revisions.get(id) ?? 0) + 1)
    this.notifyDataChange(atIndex)
  }

  /**
   * 替换所有数据
   * @param withItems 新的Tab项数组
   */
  public setItems(withItems: LunaTabBarItemInterface[]) {
    const previous = this.items
    const revisions = this.revisions
    this.items = []
    this.revisions = new Map()
    for (const item of withItems) {
      const owned = this.copyItem(item, this.items.length, this.availableId(item.id))
      const oldItem = previous.find(value => value.id === owned.id)
      const changed = oldItem !== undefined && (oldItem.title !== owned.title || oldItem.extra !== owned.extra)
      this.revisions.set(owned.id, (revisions.get(owned.id) ?? 0) + (changed ? 1 : 0))
      this.items.push(owned)
    }
    this.reloadData()
  }

  /**
   * 删除指定索引的数据
   * @param atIndex 要删除的索引
   * @returns 被删除的Tab项数据数组
   */
  public delete(atIndex: number): LunaTabBarItemInterface[] {
    if (!this.isValidIndex(atIndex)) {
      return []
    }

    let deletedItems = this.items.splice(atIndex, 1)
    this.revisions.delete(deletedItems[0].id)
    this.updateItemIndices(atIndex)
    this.notifyDataDelete(atIndex)
    for (let index = atIndex; index < this.items.length; index++) {
      this.notifyDataChange(index)
    }
    return deletedItems
  }

  /**
   * 更新指定位置开始的所有数据的索引
   * @param fromIndex 起始索引
   */
  private updateItemIndices(fromIndex: number = 0) {
    for (let index = fromIndex; index < this.items.length; index++) {
      this.items[index].index = index
    }
  }

  /**
   * 根据条件查找数据的索引
   * @param predicate 查找条件函数
   * @param thisArg this上下文
   * @returns 找到的索引，未找到返回-1
   */
  findIndex(predicate: (value: LunaTabBarItemInterface, index: number, obj: LunaTabBarItemInterface[]) => boolean,
    thisArg?: undefined): number {
    return this.items.findIndex(predicate, thisArg)
  }

  /**
   * 根据条件查找数据
   * @param predicate 查找条件函数
   * @param thisArg this上下文
   * @returns 找到的Tab项数据
   */
  find(predicate: (value: LunaTabBarItemInterface, index: number, obj: LunaTabBarItemInterface[]) => boolean,
    thisArg?: undefined): LunaTabBarItemInterface | undefined {
    return this.items.find(predicate, thisArg)
  }

  /**
   * 重新加载所有数据
   */
  public reloadData() {
    this.notifyDataReload()
  }

  /**
   * 注册数据变更监听器（框架调用）
   * @param listener 数据变更监听器
   */
  registerDataChangeListener(listener: DataChangeListener) {
    if (this.listeners.indexOf(listener) < 0) {
      this.listeners.push(listener)
    }
  }

  /**
   * 注销数据变更监听器（框架调用）
   * @param listener 数据变更监听器
   */
  unregisterDataChangeListener(listener: DataChangeListener) {
    const pos = this.listeners.indexOf(listener)
    if (pos >= 0) {
      this.listeners.splice(pos, 1)
    }
  }

  /**
   * 通知所有监听器数据已重新加载
   */
  notifyDataReload() {
    this.listeners.forEach(listener => {
      listener.onDataReloaded()
    })
  }

  /**
   * 通知所有监听器数据已添加
   * @param index 添加的数据索引
   */
  notifyDataAdd(index: number) {
    this.listeners.forEach(listener => {
      listener.onDataAdd(index)
    })
  }

  /**
   * 通知所有监听器数据已变更
   * @param index 变更的数据索引
   */
  notifyDataChange(index: number) {
    this.listeners.forEach(listener => {
      listener.onDataChange(index)
    })
  }

  /**
   * 通知所有监听器数据已删除
   * @param index 删除的数据索引
   */
  notifyDataDelete(index: number) {
    this.listeners.forEach(listener => {
      listener.onDataDelete(index)
    })
  }

  /**
   * 生成唯一ID
   * @returns 唯一ID字符串
   */
  private generateId(): string {
    return util.generateRandomUUID(false)
  }

  /**
   * 获取指定索引的唯一标识符
   * @param index 数据索引
   * @returns 唯一标识符
   */
  public identifier(index: number): string {
    let item = this.getData(index)
    if (item) {
      return item.id
    }
    return ''
  }

  /** 内容更新或位置变化时刷新构建参数，其他条目的页面不重建。 */
  public renderKey(index: number): string {
    const item = this.getData(index)
    return item ? `${item.id}:${index}:${this.revisions.get(item.id) ?? 0}` : ''
  }

  public snapshot(): LunaTabBarItemInterface[] {
    return this.items.slice()
  }

  private isValidIndex(index: number): boolean {
    return Number.isInteger(index) && index >= 0 && index < this.items.length
  }

  private availableId(id: string): string {
    return id && !this.items.some(item => item.id === id) ? id : this.generateId()
  }

  private copyItem(item: LunaTabBarItemInterface, index: number, id: string): LunaTabBarItemInterface {
    return { id: id, index: index, title: item.title, extra: item.extra }
  }
}
