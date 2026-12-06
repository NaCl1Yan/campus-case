/** 场景卡数据（由 Index 组装，含 fx 用于展示实景缩略图）。 */
export class SceneCard {
  id: string;
  name: string;
  desc: string;
  locked: boolean;
  detail: string;
  fx: string;

  constructor(id: string, name: string, desc: string, locked: boolean, detail: string, fx: string = 'warm') {
    this.id = id;
    this.name = name;
    this.desc = desc;
    this.locked = locked;
    this.detail = detail;
    this.fx = fx;
  }
}

/**
 * 校园地图（01 §FR-03）：
 * Galgame 地点移动面板——带场景实景缩略图、状态徽标与调查进度条的磨砂横幅卡。
 */
@Component
export struct HubView {
  @Prop fs: number = 1;
  @Prop cards: SceneCard[] = [];
  onEnter: (sceneId: string) => void = () => {
  };
  onBoard: () => void = () => {
  };

  private availableCount(): number {
    return this.cards.filter((c: SceneCard) => !c.locked).length;
  }

  private thumbMedia(fx: string): Resource | null {
    if (fx === 'warm') {
      return $r('app.media.bg_warm');
    }
    if (fx === 'cold') {
      return $r('app.media.bg_cold');
    }
    if (fx === 'neon') {
      return $r('app.media.bg_neon');
    }
    return null;
  }

  @Builder
  sceneThumb(card: SceneCard, index: number) {
    Stack() {
      if (this.thumbMedia(card.fx) !== null) {
        Image(this.thumbMedia(card.fx) as Resource)
          .width(74)
          .height(74)
          .objectFit(ImageFit.Cover)
          .borderRadius(14)
      } else {
        Column() {
          Text('🕖')
            .fontSize(24)
        }
        .width(74)
        .height(74)
        .justifyContent(FlexAlign.Center)
        .linearGradient({
          angle: 145,
          colors: [['#1B2748', 0.0], ['#111624', 1.0]],
        })
        .borderRadius(14)
      }

      if (card.locked) {
        Column() {
          Text('🔒')
            .fontSize(18)
        }
        .width(74)
        .height(74)
        .justifyContent(FlexAlign.Center)
        .backgroundColor('#880F172A')
        .borderRadius(14)
      } else {
        Text(`0${index + 1}`)
          .fontSize(10 * this.fs)
          .fontWeight(FontWeight.Bold)
          .fontColor('#FFFFFF')
          .padding({ left: 6, right: 6, top: 2, bottom: 2 })
          .backgroundColor('#80141C2E')
          .borderRadius(6)
          .position({ x: 5, y: 5 })
      }
    }
    .width(74)
    .height(74)
  }

  build() {
    Column({ space: 10 }) {
      Row({ space: 8 }) {
        Column({ space: 2 }) {
          Row({ space: 6 }) {
            Rect()
              .width(3)
              .height(16)
              .fill($r('app.color.accent_sakura'))
              .borderRadius(2)
            Text('校园地图')
              .fontSize(20 * this.fs)
              .fontWeight(FontWeight.Bold)
              .fontColor($r('app.color.text_primary'))
          }
          Text('选择地点切入调查；锁定区域需获取前置关键线索')
            .fontSize(11 * this.fs)
            .fontColor($r('app.color.text_secondary'))
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)

        Text(`${this.availableCount()} / ${this.cards.length} 可去`)
          .fontSize(11 * this.fs)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.brand_text'))
          .padding({ left: 10, right: 10, top: 5, bottom: 5 })
          .backgroundColor($r('app.color.vn_hud_bg'))
          .borderRadius(10)
          .border({ width: 1, color: $r('app.color.vn_box_border') })
      }
      .width('100%')

      List({ space: 10 }) {
        ForEach(this.cards, (card: SceneCard, index: number) => {
          ListItem() {
            Row({ space: 12 }) {
              this.sceneThumb(card, index)

              Column({ space: 5 }) {
                Row({ space: 6 }) {
                  Text(card.name)
                    .fontSize(15 * this.fs)
                    .fontWeight(FontWeight.Bold)
                    .fontColor(card.locked ? $r('app.color.text_tertiary') : $r('app.color.text_primary'))
                    .layoutWeight(1)
                    .maxLines(1)
                    .textOverflow({ overflow: TextOverflow.Ellipsis })
                  Text(card.locked ? '未解锁' : card.detail)
                    .fontSize(10.5 * this.fs)
                    .fontWeight(FontWeight.Medium)
                    .fontColor(card.locked ? $r('app.color.danger_text') : $r('app.color.brand_text'))
                    .padding({ left: 7, right: 7, top: 2, bottom: 2 })
                    .backgroundColor(card.locked ? $r('app.color.accent_sakura_soft') : $r('app.color.chip_bg'))
                    .borderRadius(8)
                }
                .width('100%')

                Text(card.desc)
                  .fontSize(12 * this.fs)
                  .lineHeight(18 * this.fs)
                  .fontColor(card.locked ? $r('app.color.text_disabled') : $r('app.color.text_secondary'))
                  .maxLines(2)
                  .textOverflow({ overflow: TextOverflow.Ellipsis })
              }
              .alignItems(HorizontalAlign.Start)
              .layoutWeight(1)
            }
            .width('100%')
            .padding(10)
            .backgroundColor(card.locked ? $r('app.color.surface_muted') : $r('app.color.vn_box_bg'))
            .borderRadius(18)
            .border({ width: 1, color: card.locked ? $r('app.color.border') : $r('app.color.vn_box_border') })
            .shadow({ radius: card.locked ? 0 : 12, color: '#1A1E293B', offsetY: 3 })
            .opacity(card.locked ? 0.82 : 1)
            .onClick(() => {
              if (!card.locked) {
                this.onEnter(card.id);
              }
            })
          }
        }, (card: SceneCard) => `${card.id}:${card.locked}:${card.detail}`)
      }
      .layoutWeight(1)
      .width('100%')
      .scrollBar(BarState.Off)

      Text('整理证据 · 打开线索板')
        .width('100%')
        .height(44)
        .fontSize(14 * this.fs)
        .fontWeight(FontWeight.Medium)
        .textAlign(TextAlign.Center)
        .fontColor($r('app.color.brand_text'))
        .backgroundColor($r('app.color.vn_hud_bg'))
        .borderRadius(14)
        .border({ width: 1, color: $r('app.color.vn_box_border') })
        .onClick(() => this.onBoard())
    }
    .width('100%')
    .height('100%')
    .padding({ left: 14, right: 14, top: 6, bottom: 6 })
    .alignItems(HorizontalAlign.Start)
  }
}
