import { LunaTabComponent, LunaTabComponentController } from './luna/components/LunaTabComponent';
import { LunaReferenceTabBarItemInterface, LunaTabBarItem, LunaTabBarItemInterface } from './luna/models/LunaTabBarItem';
import { LunaTabBarOptions } from './luna/models/LunaTabBarOptions';
import { getDefaultPreset } from './luna/models/LunaTabBarPresets';

/** 业务侧统一入口；页面内容由业务提供，动态增删通过 controller 操作。 */
@Component
export struct RePickTabs {
  @Prop @Watch('onTitlesChanged') titles: ResourceStr[] = [];
  @Prop initialIndex: number = 0;
  @Prop @Watch('onOptionsChanged') options: LunaTabBarOptions = getDefaultPreset();
  controller?: LunaTabComponentController;
  @Require @BuilderParam contentBuilder: (param: LunaReferenceTabBarItemInterface) => void;
  onChange?: (index: number) => void;
  @State private items: LunaTabBarItemInterface[] = [];
  private readonly internalController: LunaTabComponentController = new LunaTabComponentController();

  aboutToAppear(): void {
    this.items = this.titles.map(title => new LunaTabBarItem(title));
  }

  private onTitlesChanged(): void {
    const controller = this.controller ?? this.internalController;
    // titles 只有位置语义：同位置重命名保留 ID/extra，不重建其他页。
    const items = this.titles.map((title: ResourceStr, index: number) => {
      const previous = controller.getItem(index);
      const item = new LunaTabBarItem(title, previous?.extra);
      item.id = previous?.id ?? '';
      return item;
    });
    controller.setItems(items, controller.currentIndex());
  }

  private onOptionsChanged(): void {
    (this.controller ?? this.internalController).setOptions(this.options);
  }

  @LocalBuilder
  private buildContent(param: LunaReferenceTabBarItemInterface) {
    this.contentBuilder(param)
  }

  build() {
    LunaTabComponent({
      index: this.initialIndex,
      items: this.items,
      tabBarOptions: this.options,
      controller: this.controller ?? this.internalController,
      contentBuilder: this.buildContent,
      onChangeTabBarItem: (_item: LunaTabBarItemInterface, index: number) => this.onChange?.(index)
    })
      .width('100%')
      .height('100%')
  }
}
