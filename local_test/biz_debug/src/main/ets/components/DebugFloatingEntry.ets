/** 仅占据自身点击区域；在窗口可见区域内自由拖动。 */
@Component
export struct DebugFloatingEntry {
  @Prop @Watch('onContainerSizeChanged') containerWidth: number = 0;
  @Prop @Watch('onContainerSizeChanged') containerHeight: number = 0;
  onOpen: () => void = () => {};
  @State private positionX: number = 8;
  @State private positionY: number = 160;
  private dragStartX: number = 8;
  private dragStartY: number = 160;
  private readonly entryWidth: number = 64;
  private readonly entryHeight: number = 44;
  private readonly edgeInset: number = 12;

  private clampX(value: number): number {
    const maxX = Math.max(this.edgeInset, this.containerWidth - this.entryWidth - this.edgeInset);
    return Math.max(this.edgeInset, Math.min(value, maxX));
  }

  private clampY(value: number): number {
    const maxY = Math.max(this.edgeInset, this.containerHeight - this.entryHeight - this.edgeInset);
    return Math.max(this.edgeInset, Math.min(value, maxY));
  }

  private onContainerSizeChanged(): void {
    if (this.containerWidth <= 0 || this.containerHeight <= 0) {
      return;
    }
    this.positionX = this.clampX(this.positionX);
    this.positionY = this.clampY(this.positionY);
    this.dragStartX = this.positionX;
    this.dragStartY = this.positionY;
  }

  build() {
    Button('DEV', { type: ButtonType.Capsule })
      .id('repick_debug_entry')
      .width(this.entryWidth)
      .height(this.entryHeight)
      .fontSize(12)
      .fontWeight(FontWeight.Bold)
      .fontColor($r('app.color.brand'))
      .backgroundColor($r('app.color.card_background'))
      .border({ width: 1, color: $r('app.color.brand') })
      .shadow({ radius: 8, color: '#18000000', offsetY: 2 })
      .position({ x: this.positionX, y: this.positionY })
      .accessibilityText($r('app.string.debug_entry_accessibility'))
      .onClick(() => this.onOpen())
      .gesture(
        PanGesture({ direction: PanDirection.All, distance: 8 })
          .onActionStart(() => {
            this.dragStartX = this.positionX;
            this.dragStartY = this.positionY;
          })
          .onActionUpdate((event: GestureEvent) => {
            this.positionX = this.clampX(this.dragStartX + event.offsetX);
            this.positionY = this.clampY(this.dragStartY + event.offsetY);
          })
      )
  }
}
