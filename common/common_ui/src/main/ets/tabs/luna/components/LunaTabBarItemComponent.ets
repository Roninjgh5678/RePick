/**
 * 导入依赖的模块
 */
import { LunaCustomerBuilderInterface, lunaNullBuilder } from '../models/LunaBuilder'
import { LunaTabBarItemInterface } from '../models/LunaTabBarItem'
import { LunaTabBarOptionsInterface } from '../models/LunaTabBarOptions'

/**
 * Tab项文本的通用样式扩展
 * @param isSelected 是否选中
 * @param options TabBar配置选项
 */
@Extend(Text)
function itemTextCommonExtend(isSelected: boolean, options: LunaTabBarOptionsInterface) {
  .fontColor(isSelected ? options.selectedFontColor : options.fontColor)
  .animation({ duration: options.selectedFontColorAnimationDuration, curve: Curve.Linear })
  .fontSize(isSelected ? options.selectedFontSize : options.fontSize)
  .fontWeight(isSelected ? options.selectedFontWeight : options.fontWeight)
  .fontStyle(isSelected ? options.selectedFontStyle : options.fontStyle)
  .fontFamily(options.fontFamily)
  .textAlign(options.textAlign)
}

/**
 * PJTabBarItemComponent - Tab项组件
 * 负责显示单个Tab项，支持自定义样式
 */
@Component
export struct LunaTabBarItemComponent {
  /**
   * 当前Tab项的索引
   */
  @Require @Prop currentItemIndex: number

  /**
   * 选中的Tab项索引
   */
  @Require @Prop selectedItemIndex: number

  /**
   * Tab项数据
   */
  @State item: LunaTabBarItemInterface = { id: '', index: 0, title: '' }

  /**
   * TabBar配置选项
   */
  @Prop tabBarOptions: LunaTabBarOptionsInterface

  /**
   * 自定义Tab项视图
   */
  @BuilderParam customerItemBuilder: (param: LunaCustomerBuilderInterface) => void = lunaNullBuilder

  /**
   * 判断当前Tab项是否被选中
   * @returns 是否被选中
   */
  private isSelectedItem(): boolean {
    return this.selectedItemIndex === this.currentItemIndex
  }

  /**
   * Tab项文本构建器
   */
  @Builder private textBuilder() {
    if (this.customerItemBuilder !== lunaNullBuilder) {
      // 使用外部自定义的Tab项视图
      this.customerItemBuilder({
        currentItemIndex: this.currentItemIndex,
        selectedItemIndex: this.selectedItemIndex,
        item: this.item,
        tabBarOptions: this.tabBarOptions
      })
    } else {
      // 使用默认的文本样式
      Text(this.item.title)
        .itemTextCommonExtend(this.isSelectedItem(), this.tabBarOptions)
        .backgroundColor(this.isSelectedItem() ? this.tabBarOptions.selectedItemBackgroundColor : this.tabBarOptions.itemBackgroundColor)
        .border(this.isSelectedItem() ? this.tabBarOptions.selectedItemBorder : this.tabBarOptions.itemBorder)
        .margin(this.tabBarOptions.itemMargin)
        .maxLines(this.tabBarOptions.maxLines)
        .width(this.tabBarOptions.itemWidth)
        .height(this.tabBarOptions.itemHeight)
    }
  }

  /**
   * 构建Tab项UI
   */
  build() {
    this.textBuilder()
  }
}
