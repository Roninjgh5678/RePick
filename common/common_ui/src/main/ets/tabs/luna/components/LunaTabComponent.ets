/**
 * 导入依赖的模块
 */
import { LunaTabDataSource } from '../datasources/LunaTabDataSource'
import { LunaBuilder, lunaNullBuilder } from '../models/LunaBuilder'
import { LunaReferenceTabBarItemInterface, LunaTabBarItemInterface } from '../models/LunaTabBarItem'
import { LunaIndicatorAnimationType, LunaTabBarOptions, LunaTabBarOptionsInterface } from '../models/LunaTabBarOptions'
import { LunaTabBar, PJTabBarController } from './LunaTabBar'
import { clampIndex } from '@repick/basic'


/**
 * PJTabComponent - 功能完整的 Tab 切换组件
 * 支持 TabBar + Page 联动切换，支持自定义内容、指示器动画、动态增删改查
 */
@Component
export struct LunaTabComponent {
  /**
   * 当前选中的 Tab 索引（状态变量，变化会触发 UI 更新）
   */
  @State index: number = 0
  /**
   * Tab 数据数组（状态变量）
   */
  @State items: LunaTabBarItemInterface[] = []
  /**
   * TabBar 配置选项（状态变量）
   */
  @State tabBarOptions: LunaTabBarOptionsInterface = new LunaTabBarOptions()
  /**
   * 外部控制器，用于外部代码控制组件行为
   */
  controller?: LunaTabComponentController | undefined
  /**
   * 点击 Tab 项时的回调函数
   * @param item 被点击的 Tab 项数据
   * @param index 被点击的 Tab 索引
   */
  onClickTabBarItem?: (item: LunaTabBarItemInterface, index: number) => void | undefined
  /**
   * Tab 项切换时的回调函数
   * @param item 新选中的 Tab 项数据
   * @param index 新选中的 Tab 索引
   */
  onChangeTabBarItem?: (item: LunaTabBarItemInterface, index: number) => void | undefined
  /**
   * 页面切换完成时的回调函数
   * @param item 新页面对应的 Tab 项数据
   * @param index 新页面对应的 Tab 索引
   */
  onChangePage?: (item: LunaTabBarItemInterface, index: number) => void | undefined
  /**
   * TabBar 滚动到边缘时的回调函数
   * @param side 滚动到的边缘位置（Start/End）
   */
  onScrollEdge?: (side: Edge) => void | undefined
  /**
   * 构建器对象，用于存储自定义构建函数
   */
  builder: LunaBuilder = new LunaBuilder()
  /**
   * 自定义页面内容视图构建函数（必填参数）
   * @param param 包含当前索引、选中索引和 Tab 项数据的引用对象
   */
  @Require @BuilderParam contentBuilder: (param: LunaReferenceTabBarItemInterface) => void = lunaNullBuilder
  /**
   * Tabs 组件的控制器（用于非回收模式）
   */
  private tabsController: TabsController = new TabsController()
  /**
   * TabBar 的控制器
   */
  private tabBarController: PJTabBarController = new PJTabBarController()
  /**
   * Swiper 组件的控制器（用于回收模式）
   */
  private swiperController: SwiperController = new SwiperController()
  /**
   * 标记组件是否已初始化
   */
  private hasInit: boolean = false
  /**
   * 数据源对象
   */
  private dataSource: LunaTabDataSource = new LunaTabDataSource()
  /**
   * 标记数据源是否已绑定（状态变量）
   */
  @State private hasBindDataSource: boolean = false
  /**
   * Tabs/Swiper 的当前索引（状态变量，与 index 分离以避免动画冲突）
   */
  @State private tabsIndex: number = 0
  /**
   * 标记是否正在执行动画中
   */
  private isOnAnimation: boolean = false
  private lastNotifiedIndex: number = 0
  private lastNotifiedId: string = ''

  /**
   * 组件即将出现时的生命周期回调
   * 用于初始化组件状态
   */
  aboutToAppear() {
    if (!this.hasInit) {
      this.hasInit = true
      // 确保 index 在有效范围内
      this.index = clampIndex(this.index, this.items.length)
      this.lastNotifiedIndex = this.index
      // 同步 tabsIndex
      this.tabsIndex = this.index.valueOf()
    }
    this.controller?.bind(this)
  }

  aboutToDisappear() {
    this.controller?.unbind(this)
  }

  /**
   * 获取当前选中的 Tab 索引
   * @returns 当前选中的索引
   */
  currentIndex(): number {
    return this.tabBarController.currentIndex()
  }

  count(): number {
    return this.items.length
  }

  /**
   * 切换到指定索引的 Tab
   * @param index 目标索引
   * @param duration 动画时长，默认使用 tabBarOptions.itemAnimationDuration
   */
  changeIndex(index: number, duration?: number) {
    if (!Number.isInteger(index) || index < 0 || index >= this.items.length) {
      return
    }
    // 让 TabBar 选中指定索引
    this.tabBarController.selectItemAtIndex(index, duration)
    this.tabsIndex = index
    // 根据是否启用回收模式，选择对应的控制器切换页面
    if (this.tabBarOptions.enableRecycling) {
      this.swiperController.changeIndex(index, true)
    } else {
      this.tabsController.changeIndex(index)
    }
  }

  /**
   * 更新指定索引的 Tab 项
   * @param index 要更新的 Tab 索引
   * @param item 新的 Tab 项数据
   */
  update(index: number, item: LunaTabBarItemInterface) {
    this.tabBarController.update(index, item)
  }

  setOptions(options: LunaTabBarOptionsInterface) {
    this.tabBarOptions = options
  }

  /**
   * ==================== CRUD 操作方法 ====================
   */

  /**
   * 在末尾添加一个或多个 Tab 项
   * @param items 要添加的 Tab 项数据数组
   * @returns 添加后的数组长度
   */
  push(...items: LunaTabBarItemInterface[]): number {
    const count = this.tabBarController.push(...items)
    this.notifySelection()
    return count
  }

  /**
   * 在指定位置插入一个 Tab 项
   * @param atIndex 插入位置的索引
   * @param item 要插入的 Tab 项数据
   */
  insert(atIndex: number, item: LunaTabBarItemInterface) {
    if (!Number.isInteger(atIndex) || atIndex < 0 || atIndex > this.items.length) {
      return
    }
    // 如果插入位置在当前选中项之前，需要调整 tabsIndex
    if (this.items.length > 0 && atIndex <= this.index) {
      this.tabsIndex = this.index + 1
    }
    this.tabBarController.insert(atIndex, item)
    this.notifySelection()
  }

  /**
   * 删除指定位置的 Tab 项
   * @param atIndex 要删除的 Tab 索引
   * @returns 被删除的 Tab 项数据，删除失败返回 undefined
   */
  delete(atIndex: number): LunaTabBarItemInterface | undefined {
    // 如果索引有效
    if (Number.isInteger(atIndex) && atIndex < this.dataSource.totalCount() && atIndex >= 0) {
      // 如果删除的是当前选中项之前的项，调整 tabsIndex
      if (atIndex < this.index) {
        this.tabsIndex = this.index - 1
      } else if (atIndex === this.index) {
        // 如果删除的是当前选中的项，默认选中第一个
        this.tabsIndex = 0
      }
    }
    const removed = this.tabBarController.delete(atIndex)
    this.notifySelection()
    return removed
  }

  /**
   * 替换所有 Tab 项
   * @param withItems 新的 Tab 项数组
   * @param selectIndex 新选中的索引，默认使用当前索引
   */
  setItems(withItems: LunaTabBarItemInterface[], selectIndex: number = this.currentIndex()) {
    // 计算有效的选中索引
    let defaultIndex = clampIndex(selectIndex, withItems.length)
    this.tabsIndex = defaultIndex
    // 更新 TabBar 的数据
    this.tabBarController.setItems(withItems, selectIndex)
    // Tabs/Swiper 的 index 属性在新数据渲染时应用，不抢先调用旧页面控制器。
    this.notifySelection()
  }

  /**
   * 根据条件查找 Tab 项的索引
   * @param predicate 查找条件函数
   * @param thisArg this 上下文
   * @returns 找到的索引，未找到返回 -1
   */
  findIndex(predicate: (value: LunaTabBarItemInterface, index: number, obj: LunaTabBarItemInterface[]) => boolean,
    thisArg?: undefined): number {
    return this.tabBarController.findIndex(predicate, thisArg)
  }

  /**
   * 根据条件查找 Tab 项数据
   * @param predicate 查找条件函数
   * @param thisArg this 上下文
   * @returns 找到的 Tab 项数据，未找到返回 undefined
   */
  find(predicate: (value: LunaTabBarItemInterface, index: number, obj: LunaTabBarItemInterface[]) => boolean,
    thisArg?: undefined): LunaTabBarItemInterface | undefined {
    return this.tabBarController.find(predicate, thisArg)
  }

  /**
   * 获取指定索引的 Tab 项数据
   * @param atIndex 要获取的 Tab 索引
   * @returns Tab 项数据，索引无效返回 undefined
   */
  getItem(atIndex: number): LunaTabBarItemInterface | undefined {
    return this.tabBarController.getItem(atIndex)
  }

  /**
   * 预加载指定索引的页面内容（仅在非回收模式下有效）
   * @param indices 要预加载的索引数组
   * @returns Promise 对象
   */
  preloadItems(indices: Optional<Array<number>>): Promise<void> {
    if (this.tabBarOptions.enableRecycling) {
      // 回收模式下不支持预加载
      return Promise.reject("enableRecycling is true and preloadItems doesn't work. Set enableRecycling to false if want using preloadItems.")
    } else {
      return this.tabsController.preloadItems(indices)
    }
  }

  /**
   * 同步 Tab 内容的宽度到 TabBar
   * 用于指示器联动时计算手势滑动的百分比
   * @param width Tab 内容的宽度
   */
  syncTabContentWidth(width: number) {
    this.tabBarController.syncTabContentWidth(width)
  }

  /**
   * 构建组件 UI
   */
  build() {
    Column() {
      // ==================== TabBar 组件 ====================
      LunaTabBar({
        index: $index,
        items: $items,
        tabBarOptions: $tabBarOptions,
        controller: this.tabBarController,
        builder: this.builder,
        // 点击 Tab 项的回调
        onSelectItem: (item: LunaTabBarItemInterface, index: number) => {
          this.handleOnSelectItem(index, item)
        },
        // 滚动到边缘的回调
        onScrollEdge: (side) => {
          if (this.onScrollEdge) {
            this.onScrollEdge(side)
          }
        },
        // 数据初始化完成的回调
        onInitData: () => {
          this.bindDataSource()
        }
      })

      // ==================== 页面内容区域 ====================
      if (this.hasBindDataSource) {
        if (this.tabBarOptions.enableRecycling) {
          // 回收模式：使用 Swiper + LazyForEach，按需渲染，节省内存
          Swiper(this.swiperController) {
            LazyForEach(this.dataSource, (item: LunaTabBarItemInterface, index: number) => {
              // 使用自定义构建函数渲染页面内容
              this.contentBuilder({ currentItemIndex: item.index, selectedItemIndex: this.index, item: item })
            }, (item: LunaTabBarItemInterface) => this.dataSource.renderKey(item.index))
          }
          .cachedCount(this.tabBarOptions.cachedCount)
          .index(this.tabsIndex)
          .autoPlay(false)
          .indicator(false)
          .loop(false)
          .duration(this.tabBarOptions.tabsAnimationDuration)
          .itemSpace(0)
          .curve(Curve.Linear)
          .disableSwipe(this.tabBarOptions.disableSwipe)
          .displayArrow(this.tabBarOptions.displayArrow[0], this.tabBarOptions.displayArrow[1])
          .layoutWeight(1)
          // 页面切换完成回调
          .onChange((index: number) => {
            this.handleOnChange(index)
          })
          // 动画开始回调
          .onAnimationStart((index: number, targetIndex: number, extraInfo: SwiperAnimationEvent) => {
            this.handleOnAnimationStart(index, targetIndex, extraInfo)
          })
          // 动画结束回调
          .onAnimationEnd((index: number, extraInfo: SwiperAnimationEvent) => {
            this.handleOnAnimationEnd(index, extraInfo)
          })
          // 触摸事件回调
          .onTouch((event) => {
            this.handleOnTouch(event)
          })
          // 区域变化回调，同步宽度
          .onAreaChange((_, newArea: Area) => {
            this.syncTabContentWidth(newArea.width.valueOf() as number)
          })
        } else {
          // 非回收模式：使用系统 Tabs + TabContent，按系统缓存策略管理页面。
          // 注意：这里不直接绑定 this.index，避免动画冲突
          Tabs({ controller: this.tabsController, index: this.tabsIndex }) {
            ForEach(this.items, (item: LunaTabBarItemInterface, index: number) => {
              TabContent() {
                // 使用自定义构建函数渲染页面内容
                this.contentBuilder({ currentItemIndex: item.index, selectedItemIndex: this.index, item: item })
              }
              .align(Alignment.TopStart)
            }, (item: LunaTabBarItemInterface) => this.dataSource.renderKey(item.index))
          }
          .barHeight(0)
          .scrollable(this.tabBarOptions.tabContentScrollable)
          .animationDuration(this.tabBarOptions.tabsAnimationDuration)
          .layoutWeight(1)
          // 页面切换完成回调
          .onChange((index: number) => {
            this.handleOnChange(index)
          })
          // 动画开始回调
          .onAnimationStart((index: number, targetIndex: number, extraInfo: SwiperAnimationEvent) => {
            this.handleOnAnimationStart(index, targetIndex, extraInfo)
          })
          // 动画结束回调
          .onAnimationEnd((index: number, extraInfo: SwiperAnimationEvent) => {
            this.handleOnAnimationEnd(index, extraInfo)
          })
          // 触摸事件回调
          .onTouch((event) => {
            this.handleOnTouch(event)
          })
          // 区域变化回调，同步宽度
          .onAreaChange((_, newArea: Area) => {
            this.syncTabContentWidth(newArea.width.valueOf() as number)
          })
        }
      }
    }
    .alignItems(HorizontalAlign.Start)
    .width('100%')
    .height('100%')
  }

  /**
   * 绑定数据源
   * 从 TabBar 控制器获取数据源并绑定
   */
  private bindDataSource() {
    let dataSource = this.tabBarController.dataSource()
    if (dataSource) {
      this.dataSource = dataSource
      this.hasBindDataSource = true
      this.lastNotifiedId = this.getItem(this.index)?.id ?? ''
    }
  }

  /**
   * 处理点击 Tab 项的事件
   * @param index 点击的索引
   * @param item 点击的 Tab 项数据
   */
  private handleOnSelectItem(index: number, item: LunaTabBarItemInterface) {
    // 切换对应的页面
    if (this.tabBarOptions.enableRecycling) {
      this.swiperController.changeIndex(index, true)
    } else {
      this.tabsController.changeIndex(index)
    }

    // 回调点击事件
    if (this.onClickTabBarItem) {
      this.onClickTabBarItem(item, index)
    }

  }

  /**
   * 处理页面切换动画开始事件
   * @param index 当前索引
   * @param targetIndex 目标索引
   * @param extraInfo 动画额外信息
   */
  private handleOnAnimationStart(index: number, targetIndex: number, extraInfo: SwiperAnimationEvent) {
    this.isOnAnimation = true
    if (index !== targetIndex) {
      // 切换 TabBar 选中状态
      this.tabBarController.selectItemAtIndex(targetIndex)
    } else if (this.tabBarOptions.indicatorAnimationType === LunaIndicatorAnimationType.LINKAGE) {
      // 联动模式下，更新指示器
      this.tabBarController.selectItemAtIndex(index, this.tabBarOptions.tabsAnimationDuration)
    }
  }

  /**
   * 处理页面切换动画结束事件
   * @param index 最终索引
   * @param extraInfo 动画额外信息
   */
  private handleOnAnimationEnd(index: number, extraInfo: SwiperAnimationEvent) {
    this.isOnAnimation = false
    this.tabBarController.selectItemAtIndex(index)
  }

  /**
   * 处理触摸事件
   * @param event 触摸事件对象
   */
  private handleOnTouch(event: TouchEvent) {
    if (!this.isOnAnimation) {
      // 非动画中时，传递触摸事件给 TabBar 处理手势联动
      this.tabBarController.handleTouch(event, this.index)
    }
  }

  /**
   * 处理页面切换完成事件
   * @param index 新的索引
   */
  private handleOnChange(index: number) {
    if (!Number.isInteger(index) || index < 0 || index >= this.items.length) {
      return
    }
    this.tabsIndex = index
    this.tabBarController.selectItemAtIndex(index)
    this.notifySelection()
    if (this.onChangePage) {
      let item = this.getItem(index)
      if (item) {
        this.onChangePage(item, index)
      }
    }
  }

  private notifySelection() {
    const item = this.getItem(this.index)
    if (!item) {
      this.lastNotifiedIndex = -1
      this.lastNotifiedId = ''
    } else if (this.lastNotifiedIndex !== this.index || this.lastNotifiedId !== item.id) {
      this.lastNotifiedIndex = this.index
      this.lastNotifiedId = item.id
      this.onChangeTabBarItem?.(item, this.index)
    }
  }
}

/**
 * 控制器键类，用于 WeakMap 的键
 */
class LunaTabComponentControllerKey {
}

/**
 * PJTabComponent 的外部控制器类
 * 用于外部代码控制组件行为，使用 WeakMap 避免内存泄漏
 */
export class LunaTabComponentController {
  /**
   * 使用 WeakMap 存储组件引用，避免内存泄漏
   */
  private weakMap = new WeakMap<object, LunaTabComponent>()
  /**
   * 唯一键对象
   */
  private key: LunaTabComponentControllerKey = {}

  /**
   * 获取当前选中的索引
   * @returns 当前选中的索引
   */
  currentIndex(): number {
    return this.weakMap.get(this.key)?.currentIndex() ?? 0
  }

  count(): number {
    return this.weakMap.get(this.key)?.count() ?? 0
  }

  /**
   * 切换到指定索引
   * @param index 目标索引
   * @param duration 动画时长
   */
  changeIndex(index: number,
    duration?: number) {
    this.weakMap.get(this.key)?.changeIndex(index, duration)
  }

  /**
   * 绑定组件实例
   * @param tabComponent 要绑定的 PJTabComponent 实例
   */
  bind(tabComponent: LunaTabComponent) {
    this.weakMap.set(this.key, tabComponent)
  }

  unbind(tabComponent: LunaTabComponent) {
    if (this.weakMap.get(this.key) === tabComponent) {
      this.weakMap.delete(this.key)
    }
  }

  /**
   * 更新指定索引的 Tab 项
   * @param index 要更新的索引
   * @param item 新的 Tab 项数据
   */
  update(index: number, item: LunaTabBarItemInterface) {
    this.weakMap.get(this.key)?.update(index, item)
  }

  setOptions(options: LunaTabBarOptionsInterface) {
    this.weakMap.get(this.key)?.setOptions(options)
  }

  /**
   * 在末尾添加 Tab 项
   * @param items 要添加的 Tab 项数据
   * @returns 添加后的数组长度
   */
  push(...items: LunaTabBarItemInterface[]): number {
    return this.weakMap.get(this.key)?.push(...items) ?? -1
  }

  /**
   * 在指定位置插入 Tab 项
   * @param atIndex 插入位置的索引
   * @param item 要插入的 Tab 项数据
   */
  insert(atIndex: number, item: LunaTabBarItemInterface) {
    this.weakMap.get(this.key)?.insert(atIndex, item)
  }

  /**
   * 删除指定索引的 Tab 项
   * @param atIndex 要删除的索引
   * @returns 被删除的 Tab 项数据
   */
  delete(atIndex: number): LunaTabBarItemInterface | undefined {
    let tabBar = this.weakMap.get(this.key)
    if (tabBar) {
      return tabBar.delete(atIndex)
    }
    return undefined
  }

  /**
   * 替换所有 Tab 项
   * @param withItems 新的 Tab 项数组
   * @param selectIndex 新选中的索引
   */
  setItems(withItems: LunaTabBarItemInterface[], selectIndex: number = this.currentIndex()) {
    this.weakMap.get(this.key)?.setItems(withItems, selectIndex)
  }

  /**
   * 根据条件查找 Tab 项的索引
   * @param predicate 查找条件函数
   * @param thisArg this 上下文
   * @returns 找到的索引，未找到返回 -1
   */
  findIndex(predicate: (value: LunaTabBarItemInterface, index: number, obj: LunaTabBarItemInterface[]) => boolean,
    thisArg?: undefined): number {
    return this.weakMap.get(this.key)?.findIndex(predicate, thisArg) ?? -1
  }

  /**
   * 根据条件查找 Tab 项数据
   * @param predicate 查找条件函数
   * @param thisArg this 上下文
   * @returns 找到的 Tab 项数据
   */
  find(predicate: (value: LunaTabBarItemInterface, index: number, obj: LunaTabBarItemInterface[]) => boolean,
    thisArg?: undefined): LunaTabBarItemInterface | undefined {
    return this.weakMap.get(this.key)?.find(predicate, thisArg)
  }

  /**
   * 获取指定索引的 Tab 项数据
   * @param atIndex 要获取的索引
   * @returns Tab 项数据
   */
  getItem(atIndex: number): LunaTabBarItemInterface | undefined {
    return this.weakMap.get(this.key)?.getItem(atIndex)
  }

  /**
   * 预加载指定索引的页面内容
   * @param indices 要预加载的索引数组
   * @returns Promise 对象
   */
  preloadItems(indices: Optional<Array<number>>): Promise<void> | undefined {
    return this.weakMap.get(this.key)?.preloadItems(indices)
  }

  /**
   * 同步 Tab 内容的宽度
   * @param width Tab 内容的宽度
   */
  syncTabContentWidth(width: number) {
    this.weakMap.get(this.key)?.syncTabContentWidth(width)
  }
}
