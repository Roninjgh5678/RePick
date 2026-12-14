/*
 * Copyright (C) 2022 Huawei Device Co., Ltd.
 * Licensed under the Apache License, Version 2.0 (the "License");
 * you may not use this file except in compliance with the License.
 * You may obtain a copy of the License at
 *
 *     http://www.apache.org/licenses/LICENSE-2.0
 *
 * Unless required by applicable law or agreed to in writing, software
 * distributed under the License is distributed on an "AS IS" BASIS,
 * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
 * See the License for the specific language governing permissions and
 * limitations under the License.
 */

import { clampIndex } from '@repick/basic'
import {
  LunaIndicatorAnimationType,
  LunaIndicatorPosition,
  LunaItemEqualDistributionType,
  LunaTabBarOptions,
  LunaTabBarOptionsInterface
} from '../models/LunaTabBarOptions'
import { LunaReferenceTabBarItemInterface, LunaTabBarItemInterface } from '../models/LunaTabBarItem'
import { LunaTabBarItemAttribute } from '../models/LunaTabBarItemAttribute'
import { LunaBuilder, LunaCustomerBuilderInterface, lunaNullBuilder } from '../models/LunaBuilder'
import { LunaTabDataSource } from '../datasources/LunaTabDataSource'
import { LunaTabBarItemComponent } from './LunaTabBarItemComponent'

@Component
export struct LunaTabBar {
  @Link index: number
  @Link items: LunaTabBarItemInterface[]
  dataSource: LunaTabDataSource = new LunaTabDataSource()
  // tabbar配置
  @Link @Watch('onOptionsChanged') tabBarOptions: LunaTabBarOptionsInterface
  // 指示器宽度和高度单独设置属性是因为在指示器联动模式下(this.tabBarOptions.indicatorAnimationType = PJIndicatorAnimationType.Linkage),直接使用并修改this.tabBarOptions.indicatorWidth，在快速滑动4时会导致page错乱，暂不知原因。
  @Prop indicatorWidth: number = 20
  @Prop indicatorHeight: number = 4
  controller?: PJTabBarController | undefined
  onSelectItem?: (item: LunaTabBarItemInterface, index: number) => void
  // tabbar滚动到头
  onScrollEdge?: (side: Edge) => void | undefined
  // 初始化完数据
  onInitData?: () => void | undefined
  builder: LunaBuilder = new LunaBuilder()
  // 第一次设置的index, 用于计算indicatorOffsetX
  private defaultIndex: number = 0
  private scroller: Scroller = new Scroller()
  // indicator移动的距离, 即移动到选中的item的centerX下
  @State private indicatorOffsetX: number = 0
  // item坐标数据
  private attrs: Map<number, LunaTabBarItemAttribute> = new Map<number, LunaTabBarItemAttribute>()
  private contentHeights: Map<number, number> = new Map()
  private hasInitData: boolean = false
  private hasInitTabPos: boolean = false
  @State private scrollHeight: number = 0
  // 页签的宽度，用于指示器联动时判断手势滑动距离的百分比，默认tab content是撑满屏幕宽度。
  private tabContentWidth: number = 0
  @State private layoutRevision: number = 0
  // 自定义item视图
  @BuilderParam private customerItemBuilder: (param: LunaCustomerBuilderInterface) => void = lunaNullBuilder
  // 自定义Indicator，不需要设置width和height
  @BuilderParam private customerIndicatorBuilder: (param: LunaCustomerBuilderInterface) => void = lunaNullBuilder
  // 左边附加视图
  @BuilderParam private leftItemBuilder: () => void = lunaNullBuilder
  // 右边附加视图
  @BuilderParam private rightItemBuilder: () => void = lunaNullBuilder
  private moveStartX: number = 0
  private tempOffsetX: number = 0

  aboutToAppear() {
    if (!this.hasInitData) {
      this.initData()
    } else {
      this.controller?.bind(this)
    }
  }

  aboutToDisappear() {
    this.controller?.unbind(this)
  }

  selectItemAtIndex(index: number, duration?: number) {
    if (!this.isValidIndex(index)) {
      return
    }

    this.index = index
    this.scrollIndicatorToIndex(this.index, duration)
    this.scrollItemToIndex(index, duration)
  }

  handleTouch(event: TouchEvent, currentIndex: number,
    duration: number | undefined = this.tabBarOptions.itemAnimationDuration) {
    if (this.tabBarOptions.indicatorAnimationType !== LunaIndicatorAnimationType.LINKAGE ||
      !this.tabBarOptions.tabContentScrollable || this.tabContentWidth <= 0) {
      return
    }

    if (event.type === TouchType.Cancel || event.type === TouchType.Up) {
      this.scrollIndicatorToIndex(currentIndex, 200)
      if (!this.tabBarOptions.isSameWidthWithItem) {
        this.indicatorWidth = this.tabBarOptions.indicatorWidth ?? 12
      }
      return
    }
    const touch = event.touches[0]
    if (!touch) {
      return
    }
    let startX = this.moveStartX
    let offset = 0
    if (event.type === TouchType.Down) {
      this.moveStartX = touch.x
      // 保存当前指示器位置
      this.tempOffsetX = this.indicatorOffsetX
    }

    if (event.type === TouchType.Move) {
      offset = touch.x - startX
      if ((offset >= 0 && currentIndex > 0) || (offset <= 0 && currentIndex < this.items.length - 1)) {
        let isMoveToLeft: boolean = offset > 0
        let nextIndex = isMoveToLeft ? currentIndex - 1 : currentIndex + 1
        let nextCenterX = this.getItemCenterX(nextIndex)
        let currentCenterX = this.getItemCenterX(currentIndex)
        if (nextCenterX !== undefined && currentCenterX !== undefined) {
          // 计算滚动百分比, 更新指示器位置
          let movePercentage = Math.abs(offset) / this.tabContentWidth
          movePercentage = Math.min(movePercentage, 1)
          let subIndicatorOffsetX = nextCenterX - currentCenterX
          // 基于 tempOffsetX 计算，不累积
          this.indicatorOffsetX = this.tempOffsetX + subIndicatorOffsetX * movePercentage
          // 更新指示器宽度
          if (this.tabBarOptions.isSameWidthWithItem) {
            let targetWidth = this.getItemWidth(nextIndex)
            let currentWidth = this.getItemWidth(currentIndex)
            if (targetWidth && currentWidth) {
              let newIndicatorWidth = currentWidth + (targetWidth - currentWidth) * movePercentage
              this.indicatorWidth = newIndicatorWidth
            }
          } else if (this.tabBarOptions.allowIndicatorWidthChange) {
            const startWidth = this.tabBarOptions.indicatorWidth;
            let targetWidth = this.getItemWidth(nextIndex)
            let currentWidth = this.getItemWidth(currentIndex)
            // 计算变化因子: 在movePercentage=0和1时因子=0，在0.5时因子=1
            if (startWidth && currentWidth && targetWidth) {
              const maxWidth = (currentWidth + targetWidth) / 2
              const factor = 1 - 2 * Math.abs(movePercentage - 0.5)
              const newIndicatorWidth = startWidth + (maxWidth - startWidth) * factor;
              this.indicatorWidth = newIndicatorWidth;
            }
          }
        }
      }
    }

  }

  update(atIndex: number, item: LunaTabBarItemInterface) {
    if (!this.isValidIndex(atIndex)) {
      return
    }
    this.dataSource.update(atIndex, item)
    this.refreshItems()
  }

  push(...items: LunaTabBarItemInterface[]): number {
    let newLength = this.dataSource.push(...items)
    this.refreshItems()
    return newLength
  }

  insert(atIndex: number, item: LunaTabBarItemInterface) {
    if (!Number.isInteger(atIndex) || atIndex < 0 || atIndex > this.items.length) {
      return
    }

    if (this.items.length > 0 && atIndex <= this.index) {
      this.index += 1
    }

    this.dataSource.insert(atIndex, item)

    this.refreshItems()
  }

  delete(atIndex: number): LunaTabBarItemInterface | undefined {
    if (!this.isValidIndex(atIndex)) {
      return undefined
    }

    if (atIndex < this.index) {
      this.index -= 1
    } else if (atIndex === this.index) { // 如果删除的是当前选中的item,则默认重新选中第一个item。
      this.index = 0
    }

    let deletedItems = this.dataSource.delete(atIndex)

    this.refreshItems()
    return deletedItems.length > 0 ? deletedItems[0] : undefined
  }

  setItems(withItems: LunaTabBarItemInterface[], selectIndex: number = this.index) {
    this.dataSource.setItems(withItems)
    this.index = clampIndex(selectIndex, withItems.length)
    this.refreshItems()
  }

  private refreshItems() {
    this.items = this.dataSource.snapshot()
    this.index = clampIndex(this.index, this.items.length)
    this.attrs.clear()
    this.contentHeights.clear()
    this.defaultIndex = 0
    this.hasInitTabPos = false
    this.layoutRevision += 1
    // 指示器位置在新布局测量完成后更新，不使用固定延时。
  }

  private onOptionsChanged() {
    this.indicatorWidth = this.tabBarOptions.indicatorWidth ?? 12
    this.indicatorHeight = this.tabBarOptions.indicatorHeight ?? 2
    if (this.hasInitData) {
      this.refreshItems()
    }
  }

  findIndex(predicate: (value: LunaTabBarItemInterface, index: number, obj: LunaTabBarItemInterface[]) => boolean,
    thisArg?: undefined): number {
    return this.dataSource.findIndex(predicate, thisArg)
  }

  find(predicate: (value: LunaTabBarItemInterface, index: number, obj: LunaTabBarItemInterface[]) => boolean,
    thisArg?: undefined): LunaTabBarItemInterface | undefined {
    return this.dataSource.find(predicate, thisArg)
  }

  getItem(atIndex: number): LunaTabBarItemInterface | undefined {
    if (!this.isValidIndex(atIndex)) {
      return undefined
    }
    return this.dataSource.getData(atIndex)
  }

  getFlexAlign(): FlexAlign {
    switch (this.tabBarOptions.itemEqualDistributionType) {
      case LunaItemEqualDistributionType.NONE:
        return FlexAlign.Start
      case LunaItemEqualDistributionType.SPACE_BETWEEN:
        return FlexAlign.SpaceBetween
      case LunaItemEqualDistributionType.SPACE_AROUND:
        return FlexAlign.SpaceAround
      case LunaItemEqualDistributionType.SPACE_EVENLY:
        return FlexAlign.SpaceEvenly
      default:
        return FlexAlign.Start
    }
  }

  /// CRUD Actions

  syncTabContentWidth(width: number) {
    this.tabContentWidth = width
  }

  build() {
    Row() {
      // 左侧固定住的附加视图
      if (this.leftItemBuilder !== lunaNullBuilder && this.tabBarOptions.isLeftItemFixed) {
        Column() {
          this.leftItemBuilder()
        }
        .height(this.tabBarOptions.isLeftItemSameHeightWithTabBar ? this.scrollHeight : undefined)
        .visibility(this.tabBarOptions.isHideLeftItem ? Visibility.None : Visibility.Visible)
        .layoutWeight(this.tabBarOptions.isTabBarWidthFillParent ? 0 : 1)
      }

      // tabbar主体
      Scroll(this.scroller) {
        Row({ space: this.tabBarOptions.itemSpace }) {
          // 左侧附加视图
          if (this.leftItemBuilder !== lunaNullBuilder && !this.tabBarOptions.isLeftItemFixed) {
            Column() {
              this.leftItemBuilder()
            }
            .height(this.tabBarOptions.isLeftItemSameHeightWithTabBar ? this.scrollHeight : undefined)
            .visibility(this.tabBarOptions.isHideLeftItem ? Visibility.None : Visibility.Visible)
          }

          ForEach(this.items, (item: LunaTabBarItemInterface) => {
            this.itemBuilder(item, item.index)
          }, (item: LunaTabBarItemInterface) => `${item.id}:${this.layoutRevision}`)

          // 右侧附加视图
          if (this.rightItemBuilder !== lunaNullBuilder && !this.tabBarOptions.isRightItemFixed) {
            Column() {
              this.rightItemBuilder()
            }
            .height(this.tabBarOptions.isRightItemSameHeightWithTabBar ? this.scrollHeight : undefined)
            .visibility(this.tabBarOptions.isHideRightItem ? Visibility.None : Visibility.Visible)
          }
        }
        .width(this.tabBarOptions.itemEqualDistributionType === LunaItemEqualDistributionType.NONE ? undefined : '100%')
        .justifyContent(this.getFlexAlign())
      }
      .backgroundColor(this.tabBarOptions.tabBarBackGround)
      .scrollBar(BarState.Off)
      .scrollable(this.tabBarOptions.scrollable)
      .width(this.tabBarOptions.isTabBarWidthFillParent ? '100%' : undefined)
      .layoutWeight(this.tabBarOptions.isTabBarWidthFillParent ? 1 : 0)
      // 这里控制item的位置，比如居左居右
      .align(this.tabBarOptions.itemAlign)
      .edgeEffect(this.tabBarOptions.edgeEffect)
      .padding(this.tabBarOptions.tabBarContentMargin)
      .border(this.tabBarOptions.tabBarBorder)
      .onAreaChange((oldArea: Area, newArea: Area) => {
        this.handleScrollAreaChanged(oldArea, newArea)
      })
      .onScrollEdge((side: Edge) => {
        if (this.onScrollEdge) {
          this.onScrollEdge(side)
        }
      })

      // 右侧固定住的附加视图
      if (this.rightItemBuilder !== lunaNullBuilder && this.tabBarOptions.isRightItemFixed) {
        Column() {
          this.rightItemBuilder()
        }
        .height(this.tabBarOptions.isRightItemSameHeightWithTabBar ? this.scrollHeight : undefined)
        .visibility(this.tabBarOptions.isHideRightItem ? Visibility.None : Visibility.Visible)
        .layoutWeight(this.tabBarOptions.isTabBarWidthFillParent ? 0 : 1)
      }
    }
    // 这里控制scroll的位置，比如居上居下居中
    .alignItems(this.tabBarOptions.tabBarVerticalAlign)
  }

  private initData() {
    this.index = clampIndex(this.index, this.items.length)
    // 绑定TabBar数据源
    this.dataSource.setItems(this.items)
    this.items = this.dataSource.snapshot()
    this.customerItemBuilder = this.builder.customerItemBuilder ?? lunaNullBuilder
    this.customerIndicatorBuilder = this.builder.customerIndicatorBuilder ?? lunaNullBuilder
    this.leftItemBuilder = this.builder.leftItemBuilder ?? lunaNullBuilder
    this.rightItemBuilder = this.builder.rightItemBuilder ?? lunaNullBuilder

    if (!this.tabBarOptions) {
      this.tabBarOptions = new LunaTabBarOptions()
    }

    this.indicatorWidth = this.tabBarOptions.indicatorWidth ?? 20
    this.indicatorHeight = this.tabBarOptions.indicatorHeight ?? 20
    this.hasInitData = true
    this.defaultIndex = 0

    if (this.controller) {
      this.controller.bind(this)
    }

    if (this.tabBarOptions.indicatorPosition === LunaIndicatorPosition.CENTER) {
      this.tabBarOptions.indicatorMargin = {
        top: 0,
        bottom: 0,
        left: 0,
        right: 0
      }
    }

    if (this.onInitData) {
      this.onInitData()
    }
  }

  // item坐标大小变化
  private didAreaChange(ofIndex: number, newArea: Area) {
    // 更新保存所有item的position
    this.updateItemAttribute(ofIndex, new LunaTabBarItemAttribute(newArea))
    // 第一次加载出来滚动到默认选中的item位置
    if (!this.hasInitTabPos && this.index === ofIndex) {
      this.hasInitTabPos = true
      this.scrollItemToIndex(this.index)
      if (this.tabBarOptions.isSameWidthWithItem) {
        this.indicatorWidth = newArea.width as number
      }
    }

    if (this.index === ofIndex || ofIndex === this.defaultIndex) {
      this.scrollIndicatorToIndex(this.index)
    }
  }

  private updateItemAttribute(index: number, attr: LunaTabBarItemAttribute) {
    this.attrs.set(index, attr)
  }

  /// 滚动indicator到新选中的item位置
  private scrollIndicatorToIndex(newIndex: number,
    duration: number | undefined = this.tabBarOptions.indicatorAnimationDuration ??
      this.tabBarOptions.itemAnimationDuration) {
    if (!this.isValidIndex(newIndex)) {
      return
    }

    {
      let oldArea = this.attrs.get(this.defaultIndex)
      let newArea = this.attrs.get(newIndex)
      if (newArea && oldArea) {
        let newIndicatorOffseX: number = 0
        if (newIndex === this.defaultIndex) {
          newIndicatorOffseX = 0
        } else {
          let newItemX = (newArea.area.position.x ?? 0) as number
          let newItemCenterX = newItemX + (newArea.area.width as number) / 2
          let oldItemX = (oldArea.area.position.x ?? 0) as number
          let oldItemCenterX = oldItemX + (oldArea.area.width as number) / 2
          newIndicatorOffseX = newItemCenterX - oldItemCenterX
        }

        if (this.indicatorOffsetX !== newIndicatorOffseX) {
          this.tempOffsetX = newIndicatorOffseX
          this.getUIContext().animateTo({ duration: duration, curve: Curve.Linear }, () => {
            this.indicatorOffsetX = newIndicatorOffseX
          })
        }

        const contentHeight = this.contentHeights.get(newIndex)
        if (this.tabBarOptions.isSameHeightWithItem && contentHeight !== undefined) {
          this.indicatorHeight = contentHeight
        }

        if (this.tabBarOptions.isSameWidthWithItem) {
          // 更新indicatorWidth
          let nextWidth = (newArea?.area.width ?? 0) as number
          if (nextWidth !== this.indicatorWidth) {
            // 更新indicatorWidth
            this.getUIContext().animateTo({ duration: duration, curve: Curve.Linear }, () => {
              this.indicatorWidth = nextWidth
            })
          }
        }
      }
    }
  }

  /// 滚动item到指定index
  private scrollItemToIndex(index: number, duration: number | undefined = this.tabBarOptions.itemAnimationDuration) {
    if (!this.isValidIndex(index)) {
      return
    }

    {
      let attr = this.attrs.get(index)
      if (attr) {
        let optimizeOffsetX = this.tabBarOptions.optimizeOffsetX ?? 0
        // 使item尽量滚到中间位置
        this.scroller.scrollTo({
          xOffset: (attr.area.position.x as number) - optimizeOffsetX,
          yOffset: this.scroller.currentOffset().yOffset,
          animation: { duration: duration, curve: Curve.Linear }
        })
      }
    }
  }

  private getItemCenterX(index: number): number | undefined {
    let targetArea = this.attrs.get(index)
    if (targetArea) {
      let newItemX = (targetArea.area.position.x ?? 0) as number
      let newItemCenterX = newItemX + (targetArea.area.width as number) / 2
      return newItemCenterX
    }
    return undefined
  }

  private getItemWidth(index: number): number | undefined {
    let targetArea = this.attrs.get(index)
    if (targetArea) {
      return targetArea.area.width as number
    }
    return undefined
  }

  private isValidIndex(index: number): boolean {
    return Number.isInteger(index) && index >= 0 && index < this.dataSource.totalCount()
  }

  @Builder
  private itemBuilder(item: LunaTabBarItemInterface, index: number) {
    Column() {
      if (this.tabBarOptions.indicatorPosition === LunaIndicatorPosition.CENTER) {
        Stack() {
          this.indicatorBuilder(item, index)
          this.itemContentBuilder({ currentItemIndex: index, selectedItemIndex: this.index, item: item })
        }
        .alignContent(Alignment.Center)
      } else {
        // 滚动条位置在Text上
        if (this.tabBarOptions.indicatorPosition === LunaIndicatorPosition.TOP) {
          this.indicatorBuilder(item, index)
        }

        this.itemContentBuilder({ currentItemIndex: index, selectedItemIndex: this.index, item: item })

        // 滚动条位置在Text下
        if (this.tabBarOptions.indicatorPosition === LunaIndicatorPosition.BOTTOM) {
          this.indicatorBuilder(item, index)
        }
      }
    }
    .onAreaChange((_, newArea) => {
      this.didAreaChange(index, newArea)
    })
    .onClick(() => {
      this.selectItemAtIndex(index)
      if (this.onSelectItem) {
        let selectedItem = this.getItem(index)
        if (selectedItem) {
          this.onSelectItem(selectedItem, index)
        }
      }
    })
    // 处理indicator挡住text问题
    .zIndex(this.defaultIndex !== index ? 1 : 0)
  }

  @Builder
  private indicatorBuilder(item: LunaTabBarItemInterface, index: number) {
    if (!this.tabBarOptions.isHideIndicator) {
      if (this.defaultIndex === index) {
        Column() {
          Row() {
            if (this.customerIndicatorBuilder !== lunaNullBuilder) {
              Column() {
                this.customerIndicatorBuilder({
                  currentItemIndex: index,
                  selectedItemIndex: this.index,
                  item: item,
                  tabBarOptions: this.tabBarOptions
                })
              }
              .width(this.indicatorWidth)
              .height(this.indicatorHeight)
              .margin(this.tabBarOptions.indicatorMargin)
            } else {
              Text('')
                .width(this.indicatorWidth)
                .height(this.indicatorHeight)
                .borderRadius(this.tabBarOptions.indicatorBorderRadius)
                .margin(this.tabBarOptions.indicatorMargin)
                .backgroundColor(this.tabBarOptions.indicatorColor)
            }
          }
          .width(this.indicatorWidth)
        }
        /// 这里控制indicator的位置, indicatorOffsetX的值为被选中的item的centerX
        .offset({ x: this.indicatorOffsetX, y: 0 })
        .width(1)
        .clip(false)
        .backgroundColor(Color.Transparent)
      } else {
        Text('')
          .width(0)
          .height(this.indicatorHeight)
          .margin(this.tabBarOptions.indicatorMargin)
          .backgroundColor(Color.Transparent)
      }
    }
  }

  @Builder
  private itemContentBuilder(param: LunaReferenceTabBarItemInterface) {
    LunaTabBarItemComponent({
      selectedItemIndex: param.selectedItemIndex,
      currentItemIndex: param.currentItemIndex,
      item: param.item,
      tabBarOptions: this.tabBarOptions,
      customerItemBuilder: this.customerItemBuilder
    })
      .onAreaChange((_oldArea: Area, newArea: Area) => {
        const height = Number(newArea.height)
        this.contentHeights.set(param.currentItemIndex, height)
        if (this.tabBarOptions.isSameHeightWithItem && param.currentItemIndex === this.index) {
          // 只测内容，不把指示器本身计入高度，避免 TOP/BOTTOM 自我增高。
          this.indicatorHeight = height
        }
      })
  }

  private handleScrollAreaChanged(oldArea: Area, newArea: Area) {
    if (oldArea.height !== newArea.height) {
      this.scrollHeight = newArea.height as number
    }

    if (oldArea.width !== newArea.width) {
      if (this.tabBarOptions.shouldScrollToCurrentIndexWhenTabBarWidthChanged) {
        let selectedIndexArea = this.attrs.get(this.index)
        // 如果当前选中的item已经可见则不需要滚动item的位置
        if (selectedIndexArea) {
          const x = Number(selectedIndexArea.area.position.x)
          const viewportStart = this.scroller.currentOffset().xOffset
          if (x < viewportStart || x + Number(selectedIndexArea.area.width) >
            viewportStart + Number(newArea.width)) {
            this.scrollItemToIndex(this.index)
          }
        }
      }
    }
  }
}

class PJTabBarControllerKey {
}

export class PJTabBarController {
  private weakMap = new WeakMap<object, LunaTabBar>()
  private key: PJTabBarControllerKey = {}

  /**
   * Return the current selected item index.
   */
  currentIndex(): number {
    return this.weakMap.get(this.key)?.index ?? 0
  }

  /**
   * Select the item at index. And will also scroll the indicator to the selected item.
   * @param index The new selected item index.
   */
  selectItemAtIndex(index: number,
    duration?: number) {
    this.weakMap.get(this.key)?.selectItemAtIndex(index, duration)
  }

  /**
   * Linkage indicator and page.
   */
  handleTouch(event: TouchEvent, currentIndex: number,
    duration: number | undefined = this.weakMap.get(this.key)?.tabBarOptions.itemAnimationDuration) {
    this.weakMap.get(this.key)?.handleTouch(event, currentIndex, duration)
  }

  /**
   * Bind the `PJTabBar` as delegate.
   * @param tabBar Used to bind with PJTabBarController as delegate.
   */
  bind(tabBar: LunaTabBar) {
    this.weakMap.set(this.key, tabBar)
  }

  unbind(tabBar: LunaTabBar) {
    if (this.weakMap.get(this.key) === tabBar) {
      this.weakMap.delete(this.key)
    }
  }

  dataSource(): LunaTabDataSource | undefined {
    return this.weakMap.get(this.key)?.dataSource
  }

  /// CRUD Actions

  /**
   * Update the item with `item` at `atIndex`.
   * @param atIndex Index of the item to be updated.
   * @param item The new item used to update the current item at `atIndex`.
   */
  update(index: number, item: LunaTabBarItemInterface) {
    this.weakMap.get(this.key)?.update(index, item)
  }

  /**
   * Appends new elements to the end of an array, and returns the new length of the array.
   * @param items New elements to add to the array.
   */
  push(...items: LunaTabBarItemInterface[]): number {
    return this.weakMap.get(this.key)?.push(...items) ?? -1
  }

  /**
   * Insert the new item at `atIndex`.
   * @param atIndex Index of the new item to be inserted.
   * @param item The new item used to insert at `atIndex`.
   */
  insert(atIndex: number, item: LunaTabBarItemInterface) {
    this.weakMap.get(this.key)?.insert(atIndex, item)
  }

  /**
   * Delete the item at `atIndex`.
   * @param atIndex Delete the item at `atIndex` and return the deleted item. And return undefined if the `atIndex` is out of range.
   */
  delete(atIndex: number): LunaTabBarItemInterface | undefined {
    let tabBar = this.weakMap.get(this.key)
    if (tabBar) {
      return tabBar.delete(atIndex)
    }
    return undefined
  }

  /**
   * Replace current items with `withItems` and select item at `selectIndex`.
   * @param withItems Used to replace current items.
   * @param selectIndex If provided, will select the item at `selectIndex`. If it is not provided, the current index is used instead.
   */
  setItems(withItems: LunaTabBarItemInterface[], selectIndex: number = this.currentIndex()) {
    this.weakMap.get(this.key)?.setItems(withItems, selectIndex)
  }

  /**
   * Returns the index of the first element in the array where predicate is true, and -1
   * otherwise.
   * @param predicate find calls predicate once for each element of the array, in ascending
   * order, until it finds one where predicate returns true. If such an element is found,
   * findIndex immediately returns that element index. Otherwise, findIndex returns -1.
   * @param thisArg If provided, it will be used as the this value for each invocation of
   * predicate. If it is not provided, undefined is used instead.
   */
  findIndex(predicate: (value: LunaTabBarItemInterface, index: number, obj: LunaTabBarItemInterface[]) => boolean,
    thisArg?: undefined): number {
    return this.weakMap.get(this.key)?.findIndex(predicate, thisArg) ?? -1
  }

  /**
   * Returns the value of the first element in the array where predicate is true, and undefined
   * otherwise.
   * @param predicate find calls predicate once for each element of the array, in ascending
   * order, until it finds one where predicate returns true. If such an element is found, find
   * immediately returns that element value. Otherwise, find returns undefined.
   * @param thisArg If provided, it will be used as the this value for each invocation of
   * predicate. If it is not provided, undefined is used instead.
   */
  find(predicate: (value: LunaTabBarItemInterface, index: number, obj: LunaTabBarItemInterface[]) => boolean,
    thisArg?: undefined): LunaTabBarItemInterface | undefined {
    return this.weakMap.get(this.key)?.find(predicate, thisArg)
  }

  /**
   * Returns the value of the atIndex in the array where predicate is true, and undefined
   * otherwise.
   * @param atIndex Index of the element in the array.
   */
  getItem(atIndex: number): LunaTabBarItemInterface | undefined {
    return this.weakMap.get(this.key)?.getItem(atIndex)
  }

  /**
   * Set the tab content width to tabbar. And the linkpage indicator will use it to calculate the percentage of gesture sliding.
   * The default value is the width of the device.
   * Note: If PJTabComponent does not fully fill the screen, this interface needs to be called to set the tab content width.
   * @param width used to set the tab content width.
   */
  syncTabContentWidth(width: number) {
    this.weakMap.get(this.key)?.syncTabContentWidth(width)
  }
}
