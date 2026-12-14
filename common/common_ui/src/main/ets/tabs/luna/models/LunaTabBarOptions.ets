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

/**
 * TabBar配置选项接口
 * 包含所有TabBar的配置项
 */
export interface LunaTabBarOptionsInterface {
  /**
   * 未选中时的字体大小
   */
  fontSize: number

  /**
   * 选中时的字体大小
   */
  selectedFontSize?: number

  /**
   * 未选中时的字体颜色
   */
  fontColor: ResourceColor

  /**
   * 选中时的字体颜色
   */
  selectedFontColor?: ResourceColor

  /**
   * 字体颜色变化动画的时长
   */
  selectedFontColorAnimationDuration: number

  /**
   * 未选中时的字体粗细
   */
  fontWeight: number | FontWeight | string

  /**
   * 选中时的字体粗细
   */
  selectedFontWeight?: number | FontWeight | string

  /**
   * 未选中时的字体样式
   */
  fontStyle?: FontStyle

  /**
   * 选中时的字体样式
   */
  selectedFontStyle?: FontStyle

  /**
   * 字体系列
   */
  fontFamily?: string | Resource

  /**
   * 文本对齐方式
   */
  textAlign?: TextAlign

  /**
   * 未选中时的Tab项背景颜色
   */
  itemBackgroundColor?: ResourceColor

  /**
   * 选中时的Tab项背景颜色
   */
  selectedItemBackgroundColor?: ResourceColor

  /**
   * Tab项之间的间距
   */
  itemSpace?: number

  /**
   * Tab项宽度
   */
  itemWidth?: number

  /**
   * Tab项高度
   */
  itemHeight?: number

  /**
   * 未选中时的Tab项边框
   */
  itemBorder?: BorderOptions

  /**
   * 选中时的Tab项边框
   */
  selectedItemBorder?: BorderOptions

  /**
   * Tab项外边距
   */
  itemMargin?: Margin

  /**
   * Tab项动画时长
   */
  itemAnimationDuration?: number

  /**
   * 所有Tab项的对齐方式
   */
  itemAlign?: Alignment

  /**
   * Tab项均匀分布类型
   */
  itemEqualDistributionType: LunaItemEqualDistributionType

  /**
   * TabBar的垂直对齐方式
   */
  tabBarVerticalAlign?: VerticalAlign

  /**
   * 文本最大行数
   */
  maxLines?: number

  /**
   * 指示器宽度
   */
  indicatorWidth?: number

  /**
   * 指示器高度
   */
  indicatorHeight?: number

  /**
   * 指示器圆角半径
   */
  indicatorBorderRadius?: number

  /**
   * 指示器外边距
   */
  indicatorMargin?: Margin

  /**
   * 指示器颜色
   */
  indicatorColor?: ResourceColor

  /**
   * 指示器位置（顶部、居中、底部）
   */
  indicatorPosition?: LunaIndicatorPosition

  /**
   * 指示器动画类型
   */
  indicatorAnimationType?: LunaIndicatorAnimationType

  /**
   * 指示器宽度是否与Tab项宽度一致
   */
  isSameWidthWithItem?: boolean

  /**
   * 指示器高度是否与Tab项高度一致
   */
  isSameHeightWithItem?: boolean
  /**
   * 是否允许指示器在滑动时宽度变化（仅在isSameWidthWithItem=false时有效）
   */
  allowIndicatorWidthChange?: boolean
  /**
   * 指示器动画时长
   */
  indicatorAnimationDuration?: number

  /**
   * 是否隐藏指示器
   */
  isHideIndicator?: boolean

  /**
   * TabBar可滚动方向
   */
  scrollable?: ScrollDirection

  /**
   * 左侧附加视图是否固定
   */
  isLeftItemFixed?: boolean

  /**
   * 右侧附加视图是否固定
   */
  isRightItemFixed?: boolean

  /**
   * 左侧附加视图高度是否与TabBar一致
   */
  isLeftItemSameHeightWithTabBar?: boolean

  /**
   * 右侧附加视图高度是否与TabBar一致
   */
  isRightItemSameHeightWithTabBar?: boolean

  /**
   * 是否隐藏左侧附加视图
   */
  isHideLeftItem?: boolean

  /**
   * 是否隐藏右侧附加视图
   */
  isHideRightItem?: boolean

  /**
   * 滚动边缘效果
   */
  edgeEffect?: EdgeEffect

  /**
   * TabBar背景颜色
   */
  tabBarBackGround?: ResourceColor

  /**
   * TabBar整个内容的边距
   */
  tabBarContentMargin?: Margin

  /**
   * TabBar边框
   */
  tabBarBorder?: BorderOptions

  /**
   * TabBar宽度是否填充父容器
   */
  isTabBarWidthFillParent?: boolean

  /**
   * TabBar宽度变化时是否滚动到当前选中的Tab项
   */
  shouldScrollToCurrentIndexWhenTabBarWidthChanged?: boolean

  /**
   * 优化的偏移量，使Tab项尽量滚动到中间位置
   */
  optimizeOffsetX?: number

  /**
   * 页面切换动画时长
   */
  tabsAnimationDuration: number

  /**
   * 页面内容是否可滚动
   */
  tabContentScrollable: boolean

  /**
   * 是否启用内容回收（使用Swiper）
   */
  enableRecycling: boolean

  /**
   * 回收模式下的缓存数量
   */
  cachedCount: number

  /**
   * 是否禁止滑动
   */
  disableSwipe: boolean

  /**
   * 是否显示箭头
   */
  displayArrow: [ArrowStyle | boolean, boolean]
}

/**
 * PJTabBarOptions - TabBar配置选项类
 * 提供所有配置项的默认值
 */
@Observed
export class LunaTabBarOptions implements LunaTabBarOptionsInterface {
  /**
   * 未选中时的字体大小
   */
  fontSize: number = 15

  /**
   * 选中时的字体大小
   */
  selectedFontSize: number = 15

  /**
   * 未选中时的字体颜色
   */
  fontColor: ResourceColor = $r('app.color.text_secondary')

  /**
   * 选中时的字体颜色
   */
  selectedFontColor: ResourceColor = $r('app.color.brand')

  /**
   * 字体颜色变化动画的时长
   */
  selectedFontColorAnimationDuration: number = 200

  /**
   * 未选中时的字体粗细
   */
  fontWeight: number | FontWeight | string = FontWeight.Regular

  /**
   * 选中时的字体粗细
   */
  selectedFontWeight: number | FontWeight | string = FontWeight.Regular

  /**
   * 未选中时的字体样式
   */
  fontStyle: FontStyle = FontStyle.Normal

  /**
   * 选中时的字体样式
   */
  selectedFontStyle: FontStyle = FontStyle.Normal

  /**
   * 字体系列
   */
  fontFamily: string | Resource = ''

  /**
   * 文本对齐方式
   */
  textAlign: TextAlign = TextAlign.Center

  /**
   * 未选中时的Tab项背景颜色
   */
  itemBackgroundColor: ResourceColor = Color.Transparent

  /**
   * 选中时的Tab项背景颜色
   */
  selectedItemBackgroundColor: ResourceColor = Color.Transparent

  /**
   * Tab项之间的间距
   */
  itemSpace: number = 0

  /**
   * Tab项宽度
   */
  itemWidth?: number = undefined

  /**
   * Tab项高度
   */
  itemHeight?: number = undefined

  /**
   * 未选中时的Tab项边框
   */
  itemBorder: BorderOptions = { radius: 0, width: 0, color: Color.White }

  /**
   * 选中时的Tab项边框
   */
  selectedItemBorder: BorderOptions = { radius: 0, width: 0, color: Color.White }

  /**
   * Tab项外边距
   */
  itemMargin: Margin = { top: 0, bottom: 0, left: 0, right: 0 }

  /**
   * Tab项动画时长
   */
  itemAnimationDuration: number = 300

  /**
   * 所有Tab项的对齐方式
   */
  itemAlign: Alignment = Alignment.Start

  /**
   * Tab项均匀分布类型
   */
  itemEqualDistributionType: LunaItemEqualDistributionType = LunaItemEqualDistributionType.NONE

  /**
   * TabBar的垂直对齐方式
   */
  tabBarVerticalAlign?: VerticalAlign = VerticalAlign.Top

  /**
   * 文本最大行数
   */
  maxLines: number = 1

  /**
   * 指示器宽度
   */
  indicatorWidth: number = 12

  /**
   * 指示器高度
   */
  indicatorHeight: number = 2

  /**
   * 指示器圆角半径
   */
  indicatorBorderRadius: number = 2

  /**
   * 指示器外边距
   */
  indicatorMargin: Margin = { top: 10, bottom: 0, left: 0, right: 0 }

  /**
   * 指示器颜色
   */
  indicatorColor: ResourceColor = $r('app.color.brand')

  /**
   * 指示器动画时长
   */
  indicatorAnimationDuration: number = 300

  /**
   * 指示器位置（顶部、居中、底部）
   */
  indicatorPosition: LunaIndicatorPosition = LunaIndicatorPosition.BOTTOM

  /**
   * 指示器动画类型
   */
  indicatorAnimationType: LunaIndicatorAnimationType = LunaIndicatorAnimationType.LINKAGE

  /**
   * 指示器宽度是否与Tab项宽度一致
   */
  isSameWidthWithItem: boolean = false

  /**
   * 指示器高度是否与Tab项高度一致
   */
  isSameHeightWithItem: boolean = false

  /**
   * 是否允许指示器在滑动时宽度变化（仅在isSameWidthWithItem=false时有效）
   * 默认为 true，保持原有行为；设置为 false 则禁用宽度变化
   */
  allowIndicatorWidthChange: boolean = false

  /**
   * 是否隐藏指示器
   */
  isHideIndicator: boolean = false

  /**
   * TabBar可滚动方向
   */
  scrollable: ScrollDirection = ScrollDirection.Horizontal

  /**
   * 左侧附加视图是否固定
   */
  isLeftItemFixed: boolean = true

  /**
   * 右侧附加视图是否固定
   */
  isRightItemFixed: boolean = true

  /**
   * 左侧附加视图高度是否与TabBar一致
   */
  isLeftItemSameHeightWithTabBar: boolean = true

  /**
   * 右侧附加视图高度是否与TabBar一致
   */
  isRightItemSameHeightWithTabBar: boolean = true

  /**
   * 是否隐藏左侧附加视图
   */
  isHideLeftItem: boolean = false

  /**
   * 是否隐藏右侧附加视图
   */
  isHideRightItem: boolean = false

  /**
   * 滚动边缘效果
   */
  edgeEffect: EdgeEffect = EdgeEffect.Spring

  /**
   * TabBar背景颜色
   */
  tabBarBackGround: ResourceColor = $r('app.color.page_background')

  /**
   * TabBar整个内容的边距
   */
  tabBarContentMargin: Margin = { top: 0, bottom: 0, left: 0, right: 0 }

  /**
   * TabBar边框
   */
  tabBarBorder?: BorderOptions = undefined

  /**
   * TabBar宽度是否填充父容器
   */
  isTabBarWidthFillParent?: boolean = true

  /**
   * TabBar宽度变化时是否滚动到当前选中的Tab项
   */
  shouldScrollToCurrentIndexWhenTabBarWidthChanged?: boolean = true

  /**
   * 优化的偏移量，使Tab项尽量滚动到中间位置
   */
  optimizeOffsetX: number = 120

  /**
   * 页面切换动画时长
   */
  tabsAnimationDuration: number = 300

  /**
   * 页面内容是否可滚动
   */
  tabContentScrollable: boolean = true

  /**
   * 是否（使用Swiper）
   */
  enableRecycling: boolean = false

  /**
   * 回收模式下的缓存数量
   */
  cachedCount: number = 1

  /**
   * 是否禁止滑动
   */
  disableSwipe: boolean = false

  /**
   * 是否显示箭头
   */
  displayArrow: [ArrowStyle | boolean, boolean] = [false, false]
}

/**
 * 指示器位置枚举
 */
export enum LunaIndicatorPosition {
  /**
   * 指示器在顶部
   */
  TOP,

  /**
   * 指示器居中
   */
  CENTER,

  /**
   * 指示器在底部
   */
  BOTTOM
}

/**
 * 指示器动画类型枚举
 */
export enum LunaIndicatorAnimationType {
  /**
   * 线性动画，切换完成后才移动指示器
   */
  LINEAR,

  /**
   * 联动动画，指示器跟随手势滑动实时更新
   */
  LINKAGE
}

/**
 * Tab项均匀分布类型枚举
 */
export enum LunaItemEqualDistributionType {
  /**
   * Tab项不均匀分布
   */
  NONE,

  /**
   * Flex主轴方向均匀分布，相邻元素之间距离相同，第一个元素与行首对齐，最后一个元素与行尾对齐
   */
  SPACE_BETWEEN,

  /**
   * Flex主轴方向均匀分布，相邻元素之间距离相同，第一个元素到行首的距离和最后一个元素到行尾的距离是相邻元素之间距离的一半
   */
  SPACE_AROUND,

  /**
   * Flex主轴方向均匀分布，相邻元素之间的距离、第一个元素与行首的间距、最后一个元素到行尾的间距都完全一样
   */
  SPACE_EVENLY
}
