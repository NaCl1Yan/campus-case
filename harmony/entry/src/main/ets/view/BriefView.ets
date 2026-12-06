/**
 * 案件封面与简报（01 §FR-01 / FR-02）：
 * 轻小说悬疑 AVG 标题/序章画面，叠加在全屏钟楼暮色背景之上：
 * - 上方标题徽标与副标题；
 * - 下方半透明磨砂委托卷宗卡 + 经典开始/读取/鉴赏/设置入口。
 */
@Component
export struct BriefView {
  @Prop fs: number = 1;
  @Prop title: string = '';
  @Prop subtitle: string = '';
  @Prop client: string = '';
  @Prop summary: string = '';
  @Prop objectives: string[] = [];
  @Prop timeline: string[] = [];
  @Prop accepted: boolean = false;
  @State showTimeline: boolean = false;

  onAccept: () => void = () => {
  };
  onEnter: () => void = () => {
  };
  onSlots: () => void = () => {
  };
  onGallery: () => void = () => {
  };
  onSettings: () => void = () => {
  };

  @Builder
  menuChip(code: string, label: string, action: () => void) {
    Column({ space: 2 }) {
      Text(code)
        .fontSize(9.5 * this.fs)
        .fontWeight(FontWeight.Bold)
        .letterSpacing(1)
        .fontColor($r('app.color.brand_text'))
      Text(label)
        .fontSize(11.5 * this.fs)
        .fontColor($r('app.color.text_primary'))
    }
    .layoutWeight(1)
    .padding({ top: 8, bottom: 8 })
    .backgroundColor($r('app.color.vn_hud_bg'))
    .borderRadius(12)
    .border({ width: 1, color: $r('app.color.vn_box_border') })
    .onClick(() => action())
  }

  build() {
    Column({ space: 10 }) {
      // 上方标题 Logo 区，留白展示钟楼暮色插画
      Column({ space: 6 }) {
        Row({ space: 6 }) {
          Text('校园谜案 · 案件 001')
            .fontSize(10 * this.fs)
            .fontWeight(FontWeight.Bold)
            .letterSpacing(1.5)
            .fontColor('#FFFFFF')
            .padding({ left: 10, right: 10, top: 4, bottom: 4 })
            .backgroundColor('#661A243B')
            .borderRadius(10)
            .border({ width: 1, color: '#66FFFFFF' })
          Text(this.client)
            .fontSize(10 * this.fs)
            .fontColor('#FFFFFF')
            .padding({ left: 9, right: 9, top: 4, bottom: 4 })
            .backgroundColor('#99E87A90')
            .borderRadius(10)
        }

        Text(this.title)
          .fontSize(32 * this.fs)
          .fontWeight(FontWeight.Bold)
          .letterSpacing(3)
          .fontColor('#FFFFFF')
          .textShadow({ radius: 14, color: '#B80F172A', offsetY: 3 })

        Text(`── ${this.subtitle} ──`)
          .fontSize(12.5 * this.fs)
          .letterSpacing(1.2)
          .fontColor('#F1F5F9')
          .textShadow({ radius: 10, color: '#A80F172A', offsetY: 2 })
      }
      .width('100%')
      .alignItems(HorizontalAlign.Start)
      .padding({ left: 6, right: 6, top: 6 })

      Blank()

      // 下方半透明磨砂委托卷宗卡
      Column({ space: 10 }) {
        Row() {
          Row({ space: 6 }) {
            Rect()
              .width(3)
              .height(14)
              .fill($r('app.color.accent_sakura'))
              .borderRadius(2)
            Text('委托档案')
              .fontSize(11 * this.fs)
              .fontWeight(FontWeight.Bold)
              .letterSpacing(1.2)
              .fontColor($r('app.color.brand_text'))
          }
          Blank()
          Text(this.showTimeline ? '收起时间线 ▲' : '查看时间线 ▼')
            .fontSize(11 * this.fs)
            .fontColor($r('app.color.brand_text'))
            .padding({ left: 8, right: 8, top: 3, bottom: 3 })
            .backgroundColor($r('app.color.chip_bg'))
            .borderRadius(8)
            .onClick(() => {
              this.showTimeline = !this.showTimeline;
            })
        }
        .width('100%')

        Scroll() {
          Column({ space: 10 }) {
            Text(this.summary)
              .fontSize(13 * this.fs)
              .lineHeight(21 * this.fs)
              .fontColor($r('app.color.text_body'))

            Column({ space: 6 }) {
              Text('核心目标')
                .fontSize(11 * this.fs)
                .fontWeight(FontWeight.Bold)
                .fontColor($r('app.color.text_tertiary'))
              ForEach(this.objectives, (item: string, index: number) => {
                Row({ space: 8 }) {
                  Text(`0${index + 1}`)
                    .fontSize(10 * this.fs)
                    .fontWeight(FontWeight.Bold)
                    .fontColor($r('app.color.on_brand'))
                    .padding({ left: 6, right: 6, top: 2, bottom: 2 })
                    .backgroundColor(index === 0 ? $r('app.color.accent_sakura') : $r('app.color.brand_solid'))
                    .borderRadius(6)
                  Text(item)
                    .fontSize(12.5 * this.fs)
                    .lineHeight(19 * this.fs)
                    .fontColor($r('app.color.text_primary'))
                    .layoutWeight(1)
                }
                .width('100%')
                .alignItems(VerticalAlign.Top)
              }, (item: string, index: number) => `${index}:${item}`)
            }
            .width('100%')
            .padding(10)
            .backgroundColor($r('app.color.surface_alt'))
            .borderRadius(12)
            .border({ width: 1, color: $r('app.color.border') })
            .alignItems(HorizontalAlign.Start)

            if (this.showTimeline) {
              Column({ space: 6 }) {
                Text('已知时间线')
                  .fontSize(11 * this.fs)
                  .fontWeight(FontWeight.Bold)
                  .fontColor($r('app.color.text_tertiary'))
                ForEach(this.timeline, (item: string) => {
                  Row({ space: 8 }) {
                    Circle({ width: 6, height: 6 })
                      .fill($r('app.color.accent_cyan'))
                      .margin({ top: 6 })
                    Text(item)
                      .fontSize(12 * this.fs)
                      .lineHeight(18 * this.fs)
                      .fontColor($r('app.color.text_secondary'))
                      .layoutWeight(1)
                  }
                  .width('100%')
                  .alignItems(VerticalAlign.Top)
                }, (item: string) => item)
              }
              .width('100%')
              .padding(10)
              .backgroundColor($r('app.color.surface_alt'))
              .borderRadius(12)
              .border({ width: 1, color: $r('app.color.border') })
              .alignItems(HorizontalAlign.Start)
            }
          }
          .width('100%')
          .alignItems(HorizontalAlign.Start)
        }
        .constraintSize({ maxHeight: 240 })
        .scrollBar(BarState.Off)
        .align(Alignment.TopStart)

        Text(this.accepted ? '▶ 继续调查 · 进入校园地图' : '▶ 接下委托 · 开始调查')
          .width('100%')
          .height(46)
          .fontSize(15 * this.fs)
          .fontWeight(FontWeight.Bold)
          .letterSpacing(0.8)
          .textAlign(TextAlign.Center)
          .fontColor($r('app.color.on_brand'))
          .backgroundColor($r('app.color.brand_solid'))
          .borderRadius(14)
          .onClick(() => {
            if (this.accepted) {
              this.onEnter();
            } else {
              this.onAccept();
            }
          })

        Row({ space: 8 }) {
          this.menuChip('读取', '读取档案', () => this.onSlots())
          this.menuChip('鉴赏', '结局鉴赏', () => this.onGallery())
          this.menuChip('设置', '系统设置', () => this.onSettings())
        }
        .width('100%')
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 14, bottom: 14 })
      .backgroundColor($r('app.color.vn_box_bg'))
      .borderRadius(22)
      .border({ width: 1.5, color: $r('app.color.vn_box_border') })
      .shadow({ radius: 20, color: '#330F172A', offsetY: 6 })
    }
    .width('100%')
    .height('100%')
    .padding({ left: 14, right: 14, top: 6, bottom: 14 })
  }
}
