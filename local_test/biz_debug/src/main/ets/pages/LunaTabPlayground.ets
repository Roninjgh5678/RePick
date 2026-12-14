import BuildProfile from 'BuildProfile';
import {
  RePickTabs, LunaTabComponentController, LunaTabBarItem, LunaTabBarOptions,
  LunaReferenceTabBarItemInterface, LunaTabDataSource, getDefaultPreset
} from '@repick/common_ui';

@Builder
export function buildLunaTabPlayground(): void {
  if (BuildProfile.DEBUG) {
    LunaTabPlayground()
  }
}

/** 本页只用于组件交互验证，不决定产品主 Tab 的内容和布局。 */
@Component
struct LunaTabPlayground {
  private readonly controller: LunaTabComponentController = new LunaTabComponentController();
  @State private selectedIndex: number = 1;
  @State private dataChecks: string = '';
  @State private recycling: boolean = false;
  @State private titles: string[] = ['Alpha', 'Beta', 'Gamma'];
  @State private tabOptions: LunaTabBarOptions = getDefaultPreset();

  aboutToAppear(): void {
    const source = new LunaTabDataSource();
    const added: number[] = [];
    const listener: DataChangeListener = {
      onDataReloaded: () => {},
      onDataAdd: (index: number) => { added.push(index); },
      onDataChange: (_index: number) => {},
      onDataDelete: (_index: number) => {},
      onDataAdded: (_index: number) => {},
      onDataDeleted: (_index: number) => {},
      onDataChanged: (_index: number) => {},
      onDataMoved: (_from: number, _to: number) => {},
      onDataMove: (_from: number, _to: number) => {},
      onDatasetChange: (_operations: DataOperation[]) => {}
    };
    source.registerDataChangeListener(listener);
    source.push(new LunaTabBarItem('A'), new LunaTabBarItem('B'));
    const originalId = source.getData(1)?.id;
    const checks: boolean[] = [
      added.length === 2 && added[0] === 0 && added[1] === 1,
      source.delete(-1).length === 0 && source.totalCount() === 2,
      source.getData(-1) === undefined
    ];
    source.insert(0, new LunaTabBarItem('C'));
    checks.push(source.getData(2)?.id === originalId && source.getData(2)?.index === 2);
    source.delete(0);
    checks.push(source.getData(1)?.id === originalId);
    source.update(1, new LunaTabBarItem('Updated', 'extra'));
    checks.push(source.getData(1)?.title === 'Updated' && source.getData(1)?.extra === 'extra');
    const first = new LunaTabBarItem('D');
    const second = new LunaTabBarItem('E');
    first.id = 'duplicate';
    second.id = 'duplicate';
    source.setItems([first, second]);
    checks.push(source.getData(0)?.id !== source.getData(1)?.id);
    checks.push(first.id === 'duplicate' && second.id === 'duplicate');
    const repeated = new LunaTabBarItem('Repeated');
    source.setItems([repeated, repeated]);
    checks.push(source.getData(0)?.id !== source.getData(1)?.id &&
      source.getData(0)?.index === 0 && source.getData(1)?.index === 1);
    const renderKey = source.renderKey(0);
    source.update(0, new LunaTabBarItem('Changed'));
    checks.push(source.renderKey(0) !== renderKey);
    source.unregisterDataChangeListener(listener);
    this.dataChecks = `Data checks: ${checks.filter(value => value).length}/${checks.length}`;
  }

  private options(recycling: boolean): LunaTabBarOptions {
    const options = getDefaultPreset();
    options.enableRecycling = recycling;
    options.indicatorHeight = 3;
    return options;
  }

  @Builder
  private tabPage(param: LunaReferenceTabBarItemInterface) {
    Column() {
      Text(param.item.title)
        .fontSize(28)
        .fontColor($r('app.color.text_primary'))
      Text(`Page index: ${param.item.index}`)
        .fontSize(16)
        .fontColor($r('app.color.text_secondary'))
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
  }

  build() {
    NavDestination() {
      Column({ space: 12 }) {
        Text(this.dataChecks).id('luna_data_checks')
        Text(`Selected index: ${this.selectedIndex}`).id('luna_selected_index')
        Row({ space: 12 }) {
          Button('Next').id('luna_next').onClick(() => {
            const count = this.controller.count();
            if (count > 0) {
              this.controller.changeIndex((this.controller.currentIndex() + 1) % count);
            }
          })
          Button('Add').id('luna_add').onClick(() => {
            this.controller.push(new LunaTabBarItem('Delta'));
          })
          Button('Insert').id('luna_insert').onClick(() => {
            this.controller.insert(0, new LunaTabBarItem('First'));
          })
        }
        Row({ space: 12 }) {
          Button('Delete').id('luna_delete').onClick(() => {
            this.controller.delete(this.controller.currentIndex());
          })
          Button('Empty').id('luna_empty').onClick(() => {
            this.controller.setItems([]);
          })
          Button('Restore').id('luna_restore').onClick(() => {
            this.controller.setItems(this.titles.map(title => new LunaTabBarItem(title)), 1);
          })
        }
        Row({ space: 12 }) {
          Button('Titles').id('luna_titles').onClick(() => {
            this.titles = this.titles[1] === 'Beta'
              ? ['Alpha', 'Beta renamed', 'Gamma']
              : ['Solo'];
          })
          Button('Style').id('luna_style').onClick(() => {
            const options = this.options(this.recycling);
            options.selectedFontColor = '#CC1133';
            options.indicatorColor = '#CC1133';
            options.indicatorWidth = 60;
            options.isSameHeightWithItem = true;
            this.tabOptions = options;
          })
          Button('Update').id('luna_update').onClick(() => {
            this.controller.update(this.controller.currentIndex(), new LunaTabBarItem('Renamed'));
          })
        }
        Row({ space: 12 }) {
          Text('Swiper mode')
          Toggle({ type: ToggleType.Switch, isOn: this.recycling })
            .id('luna_recycling')
            .onChange((value: boolean) => {
              this.recycling = value;
              this.tabOptions = this.options(value);
              this.selectedIndex = this.titles.length > 1 ? 1 : 0;
            })
        }
        // 两个实例分别覆盖 Tabs 和 Swiper，切换模式时释放旧控制器绑定。
        if (this.recycling) {
          RePickTabs({
            titles: this.titles, initialIndex: 1, controller: this.controller,
            options: this.tabOptions, contentBuilder: this.tabPage,
            onChange: (index: number) => { this.selectedIndex = index; }
          }).layoutWeight(1)
        } else {
          RePickTabs({
            titles: this.titles, initialIndex: 1, controller: this.controller,
            options: this.tabOptions, contentBuilder: this.tabPage,
            onChange: (index: number) => { this.selectedIndex = index; }
          }).layoutWeight(1)
        }
      }
      .width('100%')
      .height('100%')
      .padding(16)
    }
    .title('LunaTab')
    .backgroundColor($r('app.color.page_background'))
  }
}
