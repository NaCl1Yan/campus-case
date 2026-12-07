import { ChainGraph, RuleEdge } from './ChainGraph';

/** 线索卡数据（owned=false 时只显示占位与方向提示，不剧透）。 */
export class ClueCardData {
  id: string;
  name: string;
  typeLabel: string;
  desc: string;
  hint: string;
  owned: boolean;
  linked: boolean;

  constructor(id: string, name: string, typeLabel: string, desc: string, hint: string,
    owned: boolean, linked: boolean) {
    this.id = id;
    this.name = name;
    this.typeLabel = typeLabel;
    this.desc = desc;
    this.hint = hint;
    this.owned = owned;
    this.linked = linked;
  }
}

/**
 * 线索板（01 §FR-07）：
 * 现代轻小说侦探桌面——证据链图 + 选中线索详情预览条 + 卡片网格 + 连线验证。
 */
@Component
export struct ClueBoardView {
  @Prop fs: number = 1;
  @Prop cards: ClueCardData[] = [];
  @Prop chainBText: string = '';
  @Prop chainAText: string = '';
  @Prop canDeduce: boolean = false;
  @Prop links: string[] = [];
  @Prop conclusions: string[] = [];
  @Prop edges: RuleEdge[] = [];
  @Prop themeKey: number = 0;
  @Prop chainBIds: string[] = [];
  @Prop chainAIds: string[] = [];
  @State selected: string[] = [];
  @State inspectedId: string = '';
  @State shakeOffset: number = 0;
  @State message: string = '';

  onLink: (a: string, b: string) => void = () => {
  };
  onDeduce: () => void = () => {
  };

  private isSelected(id: string): boolean {
    return this.selected.includes(id);
  }

  private toggle(id: string): void {
    this.inspectedId = id;
    this.message = '';
    if (this.isSelected(id)) {
      this.selected = this.selected.filter((v: string) => v !== id);
      return;
    }
    if (this.selected.length >= 2) {
      this.selected = [id];
      return;
    }
    this.selected = this.selected.concat([id]);
  }

  /** 线索网格高度：3 列，按行数算死，交给外层 Scroll 滚动，避免被压扁裁切。 */
  private gridHeight(): number {
    const rows = Math.ceil(this.cards.length / 3);
    return rows * 78 + Math.max(0, rows - 1) * 6;
  }

  private inspectedCard(): ClueCardData | undefined {
    const target = this.selected.length > 0 ? this.selected[this.selected.length - 1] : this.inspectedId;
    return this.cards.find((c: ClueCardData) => c.id === target && c.owned);
  }

  private shake(): void {
    this.getUIContext().animateTo({ duration: 80, iterations: 3, curve: Curve.Sharp }, () => {
      this.shakeOffset = this.shakeOffset === 0 ? 8 : 0;
    });
  }

  build() {
    Column({ space: 8 }) {
      Row({ space: 8 }) {
        Row({ space: 6 }) {
          Rect()
            .width(3)
            .height(16)
            .fill($r('app.color.accent_sakura'))
            .borderRadius(2)
          Column({ space: 1 }) {
            Text('线索板')
              .fontSize(18 * this.fs)
              .fontWeight(FontWeight.Bold)
              .fontColor($r('app.color.text_primary'))
            Text('选两条线索连线验证，查看下方线索详情')
              .fontSize(11 * this.fs)
              .fontColor($r('app.color.text_secondary'))
          }
          .alignItems(HorizontalAlign.Start)
        }
        .layoutWeight(1)

        Text(`行动线 ${this.chainBText} · 动机线 ${this.chainAText}`)
          .fontSize(10.5 * this.fs)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.brand_text'))
          .padding({ left: 8, right: 8, top: 4, bottom: 4 })
          .backgroundColor($r('app.color.vn_hud_bg'))
          .borderRadius(10)
          .border({ width: 1, color: $r('app.color.vn_box_border') })
      }
      .width('100%')

      Scroll() {
        Column({ space: 8 }) {
      ChainGraph({
        edges: this.edges,
        chainBIds: this.chainBIds,
        chainAIds: this.chainAIds,
        themeKey: this.themeKey,
        fs: this.fs,
      })

      Grid() {
        ForEach(this.cards, (card: ClueCardData) => {
          GridItem() {
            Column({ space: 4 }) {
              Row() {
                Text(card.owned ? card.typeLabel : '未获')
                  .fontSize(9 * this.fs)
                  .fontWeight(FontWeight.Bold)
                  .fontColor(card.owned ? $r('app.color.brand_text') : $r('app.color.text_tertiary'))
                  .padding({ left: 5, right: 5, top: 1, bottom: 1 })
                  .backgroundColor($r('app.color.chip_bg'))
                  .borderRadius(5)
                Blank()
                if (card.linked) {
                  Text('已连')
                    .fontSize(9 * this.fs)
                    .fontWeight(FontWeight.Bold)
                    .fontColor('#FFFFFF')
                    .backgroundColor($r('app.color.success_solid'))
                    .padding({ left: 5, right: 5, top: 1, bottom: 1 })
                    .borderRadius(5)
                }
              }
              .width('100%')

              Text(card.owned ? card.name : '? ? ?')
                .fontSize(12 * this.fs)
                .fontWeight(FontWeight.Bold)
                .fontColor(card.owned ? $r('app.color.text_primary') : $r('app.color.text_tertiary'))
                .maxLines(2)
                .textOverflow({ overflow: TextOverflow.Ellipsis })
                .width('100%')

              if (!card.owned) {
                Text(card.hint)
                  .fontSize(9.5 * this.fs)
                  .fontColor($r('app.color.text_tertiary'))
                  .maxLines(2)
                  .textOverflow({ overflow: TextOverflow.Ellipsis })
                  .width('100%')
              }
            }
            .width('100%')
            .height(78)
            .padding(7)
            .justifyContent(FlexAlign.SpaceBetween)
            .backgroundColor(card.owned ? $r('app.color.vn_box_bg') : $r('app.color.surface_muted'))
            .borderRadius(14)
            .border({
              width: this.isSelected(card.id) ? 2 : 1,
              color: this.isSelected(card.id) ? $r('app.color.accent_sakura') : $r('app.color.vn_box_border'),
            })
            .onClick(() => {
              if (!card.owned) {
                this.message = '还没拿到这条线索，先把方向提示记住。';
                this.shake();
                return;
              }
              this.toggle(card.id);
            })
          }
        }, (card: ClueCardData) => `${card.id}:${card.owned}:${card.linked}:${this.isSelected(card.id)}`)
      }
      .columnsTemplate('1fr 1fr 1fr')
      .rowsGap(6)
      .columnsGap(8)
      .height(this.gridHeight())
      .width('100%')
      .translate({ x: this.shakeOffset })

      if (this.conclusions.length > 0) {
        Column({ space: 3 }) {
          Text('✦ 已成立结论')
            .fontSize(11 * this.fs)
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.success_text'))
          Scroll() {
            Column({ space: 2 }) {
              ForEach(this.conclusions, (text: string, index: number) => {
                Text(`${index + 1}. ${text}`)
                  .fontSize(11 * this.fs)
                  .lineHeight(17 * this.fs)
                  .fontColor($r('app.color.text_body'))
                  .width('100%')
              }, (text: string, index: number) => `${index}:${text}`)
            }
            .width('100%')
          }
          .constraintSize({ maxHeight: 72 * this.fs })
          .scrollBar(BarState.Off)
          .width('100%')
        }
        .width('100%')
        .padding({ left: 10, right: 10, top: 7, bottom: 7 })
        .backgroundColor($r('app.color.success_soft'))
        .borderRadius(12)
        .alignItems(HorizontalAlign.Start)
      }


        }
        .width('100%')
      }
      .layoutWeight(1)
      .width('100%')
      .scrollBar(BarState.Off)
      .align(Alignment.Top)

      // 线索详情预览条 / 错误提示 / 已成立结论
      if (this.message.length > 0) {
        Text(this.message)
          .fontSize(11.5 * this.fs)
          .fontColor($r('app.color.danger_text'))
          .width('100%')
          .padding({ left: 10, right: 10, top: 6, bottom: 6 })
          .backgroundColor($r('app.color.accent_sakura_soft'))
          .borderRadius(10)
      } else if (this.inspectedCard() !== undefined) {
        Column({ space: 3 }) {
          Row({ space: 6 }) {
            Text(this.inspectedCard()?.typeLabel ?? '')
              .fontSize(9.5 * this.fs)
              .fontWeight(FontWeight.Bold)
              .fontColor($r('app.color.on_brand'))
              .padding({ left: 6, right: 6, top: 2, bottom: 2 })
              .backgroundColor($r('app.color.accent_cyan'))
              .borderRadius(6)
            Text(this.inspectedCard()?.name ?? '')
              .fontSize(12 * this.fs)
              .fontWeight(FontWeight.Bold)
              .fontColor($r('app.color.text_primary'))
          }
          Text(this.inspectedCard()?.desc ?? '')
            .fontSize(11.5 * this.fs)
            .lineHeight(17 * this.fs)
            .fontColor($r('app.color.text_body'))
            .maxLines(3)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
        }
        .width('100%')
        .padding({ left: 12, right: 12, top: 8, bottom: 8 })
        .backgroundColor($r('app.color.vn_box_bg'))
        .borderRadius(12)
        .border({ width: 1, color: $r('app.color.vn_box_border') })
        .alignItems(HorizontalAlign.Start)
      }

      Row({ space: 8 }) {
        Text(this.selected.length === 2 ? '✦ 连线验证' : `连线 (${this.selected.length}/2)`)
          .fontSize(13.5 * this.fs)
          .fontWeight(FontWeight.Bold)
          .fontColor(this.selected.length === 2 ? $r('app.color.on_brand') : $r('app.color.text_tertiary'))
          .layoutWeight(1)
          .height(42)
          .textAlign(TextAlign.Center)
          .backgroundColor(this.selected.length === 2 ? $r('app.color.brand_solid') : $r('app.color.surface_muted'))
          .borderRadius(12)
          .onClick(() => {
            if (this.selected.length !== 2) {
              return;
            }
            this.onLink(this.selected[0], this.selected[1]);
            this.selected = [];
          })
        if (this.selected.length > 0) {
          Text('清空')
            .fontSize(12.5 * this.fs)
            .fontColor($r('app.color.text_secondary'))
            .height(46)
            .padding({ left: 14, right: 14 })
            .textAlign(TextAlign.Center)
            .backgroundColor($r('app.color.surface_muted'))
            .borderRadius(14)
            .onClick(() => {
              this.selected = [];
            })
        }
        Text('进入推理 ›')
          .fontSize(13.5 * this.fs)
          .fontWeight(FontWeight.Bold)
          .fontColor(this.canDeduce ? $r('app.color.on_brand') : $r('app.color.text_tertiary'))
          .layoutWeight(1)
          .height(42)
          .textAlign(TextAlign.Center)
          .backgroundColor(this.canDeduce ? $r('app.color.success_solid') : $r('app.color.surface_muted'))
          .borderRadius(12)
          .onClick(() => {
            if (this.canDeduce) {
              this.onDeduce();
            }
          })
      }
      .width('100%')
    }
    .width('100%')
    .height('100%')
    .padding({ left: 14, right: 14, top: 6, bottom: 6 })
    .alignItems(HorizontalAlign.Start)
  }
}
