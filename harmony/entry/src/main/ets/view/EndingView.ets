/**
 * 结局 CG 演出页（01 §FR-10）：
 * 配合全屏事件 CG，顶部浮现结局徽标与标题，底部以轻小说尾声文本框逐段淡入。
 */
@Component
export struct EndingView {
  @Prop fs: number = 1;
  @Prop endingName: string = '';
  @Prop segments: string[] = [];
  @State shown: number = 0;
  @State nameOpacity: number = 0;

  onRestart: () => void = () => {
  };
  onHome: () => void = () => {
  };
  onGallery: () => void = () => {
  };

  aboutToAppear(): void {
    this.getUIContext().animateTo({ duration: 600, curve: Curve.EaseOut }, () => {
      this.nameOpacity = 1;
    });
    setTimeout(() => {
      this.shown = this.segments.length;
    }, 900);
  }

  build() {
    Column({ space: 12 }) {
      // 上方标题区，留白展示全屏结局 CG
      Column({ space: 6 }) {
        Text('结局达成')
          .fontSize(10.5 * this.fs)
          .fontWeight(FontWeight.Bold)
          .letterSpacing(2.5)
          .fontColor('#FFFFFF')
          .padding({ left: 10, right: 10, top: 4, bottom: 4 })
          .backgroundColor('#7A141C2E')
          .borderRadius(10)
          .border({ width: 1, color: '#66FFFFFF' })
          .opacity(this.nameOpacity)

        Text(this.endingName)
          .fontSize(32 * this.fs)
          .fontWeight(FontWeight.Bold)
          .letterSpacing(2)
          .fontColor('#FFFFFF')
          .textShadow({ radius: 14, color: '#CC0F172A', offsetY: 3 })
          .opacity(this.nameOpacity)
          .scale({ x: 0.94 + 0.06 * this.nameOpacity, y: 0.94 + 0.06 * this.nameOpacity })
      }
      .width('100%')
      .alignItems(HorizontalAlign.Start)
      .padding({ left: 6, right: 6, top: 10 })

      Blank()

      // 下方轻小说半透明尾声框
      Column({ space: 12 }) {
        Row({ space: 6 }) {
          Rect()
            .width(3)
            .height(14)
            .fill($r('app.color.accent_sakura'))
            .borderRadius(2)
          Text('尾声')
            .fontSize(11 * this.fs)
            .fontWeight(FontWeight.Bold)
            .letterSpacing(1.2)
            .fontColor($r('app.color.brand_text'))
        }

        Scroll() {
          Column({ space: 10 }) {
            ForEach(this.segments, (seg: string, index: number) => {
              Text(seg)
                .fontSize(14 * this.fs)
                .lineHeight(23 * this.fs)
                .fontColor($r('app.color.text_primary'))
                .opacity(index < this.shown ? 1 : 0)
                .animation({ duration: 500, delay: index * 240 })
                .width('100%')
            }, (seg: string, index: number) => `${index}:${seg}`)
          }
          .width('100%')
          .alignItems(HorizontalAlign.Start)
        }
        .constraintSize({ maxHeight: 240 })
        .scrollBar(BarState.Off)
        .align(Alignment.TopStart)

        Row({ space: 8 }) {
          Text('结局鉴赏')
            .layoutWeight(1)
            .height(44)
            .fontSize(13.5 * this.fs)
            .fontWeight(FontWeight.Medium)
            .textAlign(TextAlign.Center)
            .fontColor($r('app.color.brand_text'))
            .backgroundColor($r('app.color.chip_bg'))
            .borderRadius(12)
            .onClick(() => this.onGallery())
          Text('再来一次')
            .layoutWeight(1)
            .height(44)
            .fontSize(13.5 * this.fs)
            .fontWeight(FontWeight.Medium)
            .textAlign(TextAlign.Center)
            .fontColor($r('app.color.brand_text'))
            .backgroundColor($r('app.color.chip_bg'))
            .borderRadius(12)
            .onClick(() => this.onRestart())
          Text('回主页')
            .layoutWeight(1)
            .height(44)
            .fontSize(13.5 * this.fs)
            .fontWeight(FontWeight.Bold)
            .textAlign(TextAlign.Center)
            .fontColor($r('app.color.on_brand'))
            .backgroundColor($r('app.color.brand_solid'))
            .borderRadius(12)
            .onClick(() => this.onHome())
        }
        .width('100%')
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 16, bottom: 16 })
      .backgroundColor($r('app.color.vn_box_bg'))
      .borderRadius(22)
      .border({ width: 1.5, color: $r('app.color.vn_box_border') })
      .shadow({ radius: 22, color: '#400F172A', offsetY: 6 })
      .alignItems(HorizontalAlign.Start)
    }
    .width('100%')
    .height('100%')
    .padding({ left: 14, right: 14, top: 8, bottom: 16 })
    .alignItems(HorizontalAlign.Start)
  }
}
