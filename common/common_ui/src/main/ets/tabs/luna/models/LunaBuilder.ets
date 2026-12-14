/**
 * 导入依赖的模块
 */
import { LunaTabBarItemInterface } from './LunaTabBarItem'
import { LunaTabBarOptionsInterface } from './LunaTabBarOptions'

/**
 * 空的构建函数，用于默认值
 */
@Builder
export function lunaNullBuilder() {
}

/**
 * 自定义构建函数的参数接口
 * 用于在@Builder之间传递引用数据
 */
export interface LunaCustomerBuilderInterface {
  /**
   * 当前Tab项的索引
   */
  currentItemIndex: number

  /**
   * 当前选中的Tab项索引
   */
  selectedItemIndex: number

  /**
   * Tab项数据
   */
  item: LunaTabBarItemInterface

  /**
   * TabBar配置选项
   */
  tabBarOptions: LunaTabBarOptionsInterface
}

/**
 * PJBuilder - 构建器类
 * 用于存储各种自定义构建函数
 */
export class LunaBuilder {
  /**
   * 自定义Tab项视图构建函数
   */
  customerItemBuilder?: (param: LunaCustomerBuilderInterface) => void | undefined

  /**
   * 自定义指示器构建函数（不需要设置width和height）
   */
  customerIndicatorBuilder?: (param: LunaCustomerBuilderInterface) => void | undefined

  /**
   * 左侧附加视图构建函数
   */
  leftItemBuilder?: () => void | undefined

  /**
   * 右侧附加视图构建函数
   */
  rightItemBuilder?: () => void | undefined
}
