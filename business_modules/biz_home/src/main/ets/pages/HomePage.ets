import { EmptyState } from '@repick/common_ui';

@Component
export struct HomePage {
  @Prop appName: ResourceStr = 'RePick';

  build() {
    Column() {
      Column({ space: 16 }) {
        Text(this.appName)
          .fontSize(36)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.brand'))
        Text($r('app.string.home_tagline'))
          .fontSize(16)
          .fontColor($r('app.color.text_secondary'))
          .textAlign(TextAlign.Center)
        EmptyState({
          title: $r('app.string.home_empty_title'),
          description: $r('app.string.home_empty_description')
        })
          .margin({ top: 24 })
      }
      .width('100%')
      .constraintSize({ maxWidth: 560 })
      .padding(24)
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
  }
}
