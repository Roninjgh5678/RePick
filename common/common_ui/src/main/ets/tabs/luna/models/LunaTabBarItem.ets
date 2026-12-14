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
 * Tab项数据接口
 * id和index由TabBar内部赋值，外部无需传入
 */
export interface LunaTabBarItemInterface {

  /**
   * 唯一标识符
   */
  id: string
  /**
   * Tab项索引
   */
  index: number
  /**
   * Tab项标题
   */
  title: ResourceStr
  /**
   * 扩展属性对象 - 各种业务场景共用
   */
  extra?: Object
}

/**
 * PJTabBarItem - Tab项数据类
 */
@Observed
export class LunaTabBarItem implements LunaTabBarItemInterface {
  /**
   * 唯一标识符
   */
  id: string = ''
  /**
   * Tab项索引
   */
  index: number = 0
  /**
   * Tab项标题
   */
  title: ResourceStr
  /**
   * 扩展属性对象
   */
  extra?: Object

  /**
   * 构造函数 - 支持可选扩展参数
   * @param title Tab项标题
   * @param extra 扩展属性对象
   */
  constructor(title: string | Resource, extra?: Object) {
    if (extra !== undefined) {
      this.extra = extra
    }
    // 让 Text 在当前组件上下文解析资源，支持应用语言和模块资源。
    this.title = title
  }
}

/**
 * Tab项引用数据接口
 * 用于在@Builder中按引用传递参数，状态变量的改变会引起UI刷新
 */
export interface LunaReferenceTabBarItemInterface {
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
}
