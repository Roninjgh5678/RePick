/**
 * 每个根页面持有自己的 Router，避免多个窗口共享全局导航栈。
 * 页面通过系统 route_map 按需构建，业务层不需要依赖目标页面。
 */
export class AppRouter {
  readonly pathStack: NavPathStack = new NavPathStack();
  private readonly canOpen: (route: string) => boolean;

  constructor(canOpen: (route: string) => boolean = () => true) {
    this.canOpen = canOpen;
  }

  push(route: string): void {
    if (!this.canOpen(route)) {
      return;
    }
    this.pathStack.pushPath({ name: route }, {
      launchMode: LaunchMode.MOVE_TO_TOP_SINGLETON
    });
  }

  back(): void {
    this.pathStack.pop();
  }
}
