import BuildProfile from 'BuildProfile';
import { uiObserver } from '@kit.ArkUI';
import { AppRouter } from '@repick/common_router';
import { HomePage } from '@repick/biz_home';
import { DebugFloatingEntry, DebugRoute } from '@repick/biz_debug';

@Entry
@Component
struct Index {
  private readonly router: AppRouter = new AppRouter(
    (route: string) => BuildProfile.DEBUG || !route.startsWith('debug/')
  );
  private readonly navigationOptions: uiObserver.NavDestinationSwitchObserverOptions = {
    navigationId: 'repick_root_navigation'
  };
  @State private containerWidth: number = 0;
  @State private containerHeight: number = 0;
  @State private isDebugPage: boolean = false;

  // 在根路由统一跟踪实际栈顶，系统返回、replace 和 clear 都会同步显隐。
  private readonly onNavigationSwitch = (_info: uiObserver.NavDestinationSwitchInfo): void => {
    const paths = this.router.pathStack.getAllPathName();
    this.isDebugPage = paths.length > 0 && paths[paths.length - 1].startsWith('debug/');
  };

  aboutToAppear(): void {
    if (BuildProfile.DEBUG) {
      this.getUIContext().getUIObserver()
        .on('navDestinationSwitch', this.navigationOptions, this.onNavigationSwitch);
    }
  }

  aboutToDisappear(): void {
    if (BuildProfile.DEBUG) {
      this.getUIContext().getUIObserver()
        .off('navDestinationSwitch', this.navigationOptions, this.onNavigationSwitch);
    }
  }

  build() {
    Stack({ alignContent: Alignment.TopStart }) {
      Navigation(this.router.pathStack) {
        HomePage({ appName: $r('app.string.app_name') })
      }
      .width('100%')
      .height('100%')
      .backgroundColor($r('app.color.page_background'))
      .mode(NavigationMode.Stack)
      .id('repick_root_navigation')
      .hideTitleBar(true)
      .hideToolBar(true)

      // 根层只装配一次，子页面跳转后仍然可用；构建开关由 Hvigor 生成。
      if (BuildProfile.DEBUG) {
        DebugFloatingEntry({
          containerWidth: this.containerWidth,
          containerHeight: this.containerHeight,
          onOpen: () => this.router.push(DebugRoute.ADVANCED_SETTINGS)
        })
          // 隐藏而非销毁，返回业务页面时保留用户拖动后的入口位置。
          .visibility(this.isDebugPage ? Visibility.Hidden : Visibility.Visible)
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.page_background'))
    .onAreaChange((_oldArea: Area, newArea: Area) => {
      this.containerWidth = Number(newArea.width);
      this.containerHeight = Number(newArea.height);
    })
  }
}
