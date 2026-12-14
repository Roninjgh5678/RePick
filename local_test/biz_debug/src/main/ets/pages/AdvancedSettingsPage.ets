import BuildProfile from 'BuildProfile';
import { DebugRoute } from '../DebugRoute';

@Builder
export function buildAdvancedSettingsPage(): void {
  if (BuildProfile.DEBUG) {
    AdvancedSettingsPage()
  }
}

@Component
struct AdvancedSettingsPage {
  private pathStack: NavPathStack = new NavPathStack();
  @Builder
  private infoRow(label: Resource, value: string) {
    Row({ space: 16 }) {
      Text(label)
        .fontSize(16)
        .fontColor($r('app.color.text_primary'))
        .layoutWeight(1)
      Text(value)
        .fontSize(14)
        .fontColor($r('app.color.text_secondary'))
    }
    .width('100%')
    .padding({ top: 16, bottom: 16 })
  }

  build() {
    NavDestination() {
      Scroll() {
        Column({ space: 24 }) {
          Column() {
            Text($r('app.string.debug_runtime_title'))
              .fontSize(18)
              .fontWeight(FontWeight.Medium)
              .fontColor($r('app.color.text_primary'))
              .alignSelf(ItemAlign.Start)
              .margin({ bottom: 8 })
            this.infoRow($r('app.string.debug_build_mode'), BuildProfile.BUILD_MODE_NAME)
            this.infoRow($r('app.string.debug_build_target'), BuildProfile.TARGET_NAME)
          }
          .width('100%')
          .padding(20)
          .backgroundColor($r('app.color.card_background'))
          .borderRadius(16)
          Column({ space: 12 }) {
            Text($r('app.string.debug_tools_title'))
              .fontSize(18)
              .fontWeight(FontWeight.Medium)
              .fontColor($r('app.color.text_primary'))
            Text($r('app.string.debug_tools_description'))
              .fontSize(15)
              .fontColor($r('app.color.text_secondary'))
              .lineHeight(24)
            Button('LunaTab')
              .id('luna_playground')
              .onClick(() => {
                this.pathStack.pushPath({ name: DebugRoute.LUNA_TAB });
              })
          }
          .alignItems(HorizontalAlign.Start)
          .width('100%')
          .padding(20)
          .backgroundColor($r('app.color.card_background'))
          .borderRadius(16)
        }
        .width('100%')
        .constraintSize({ maxWidth: 640 })
        .padding(20)
      }
      .width('100%')
      .height('100%')
      .scrollBar(BarState.Auto)
    }
    .title($r('app.string.advanced_settings_title'))
    .backgroundColor($r('app.color.page_background'))
    .onReady((context: NavDestinationContext) => {
      this.pathStack = context.pathStack;
    })
  }
}
