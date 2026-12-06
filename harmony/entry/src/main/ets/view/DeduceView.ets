/** 推理关卡卡数据。 */
export class ProveCard {
  id: string;
  question: string;
  answerHint: string;
  passed: boolean;
  hints: string[];
  pool: string[];

  constructor(id: string, question: string, answerHint: string, passed: boolean, hints: string[],
    pool: string[]) {
    this.id = id;
    this.question = question;
    this.answerHint = answerHint;
    this.passed = passed;
    this.hints = hints;
    this.pool = pool;
  }
}

/**
 * 推理工坊（01 §FR-08）：
 * 悬疑 ADV「逻辑推演 / 证据呈递」界面——两道推演可同时展开，提供双证据槽位、累计提示便签与即时反馈。
 */
@Component
export struct DeduceView {
  @Prop fs: number = 1;
  @Prop cards: ProveCard[] = [];
  @Prop clueNames: string[] = [];
  @Prop clueIds: string[] = [];

  @State activeIds: string[] = [];
  @State pickedCardIds: string[] = [];
  @State pickedLists: string[][] = [];
  @State hintCardIds: string[] = [];
  @State hintLevels: number[] = [];
  @State feedbackCardIds: string[] = [];
  @State feedbackTexts: string[] = [];

  onSubmit: (stageId: string, picked: string[]) => void = () => {
  };

  private isActive(cardId: string): boolean {
    return this.activeIds.includes(cardId);
  }

  private toggleOpen(cardId: string): void {
    if (this.isActive(cardId)) {
      this.activeIds = this.activeIds.filter((v: string) => v !== cardId);
    } else {
      this.activeIds = this.activeIds.concat([cardId]);
    }
  }

  private pickedOf(cardId: string): string[] {
    const i = this.pickedCardIds.indexOf(cardId);
    return i >= 0 ? this.pickedLists[i] : [];
  }

  private setPicked(cardId: string, list: string[]): void {
    const i = this.pickedCardIds.indexOf(cardId);
    if (i >= 0) {
      const all: string[][] = this.pickedLists.slice();
      all[i] = list;
      this.pickedLists = all;
      return;
    }
    this.pickedCardIds = this.pickedCardIds.concat([cardId]);
    this.pickedLists = this.pickedLists.concat([list]);
  }

  private toggleClue(cardId: string, clueId: string): void {
    const current: string[] = this.pickedOf(cardId);
    if (current.includes(clueId)) {
      this.setPicked(cardId, current.filter((v: string) => v !== clueId));
      return;
    }
    if (current.length >= 2) {
      this.setPicked(cardId, [clueId]);
      return;
    }
    this.setPicked(cardId, current.concat([clueId]));
  }

  private levelOf(cardId: string): number {
    const i = this.hintCardIds.indexOf(cardId);
    return i >= 0 ? this.hintLevels[i] : 0;
  }

  private setLevel(cardId: string, level: number): void {
    const i = this.hintCardIds.indexOf(cardId);
    if (i >= 0) {
      const levels: number[] = this.hintLevels.slice();
      levels[i] = level;
      this.hintLevels = levels;
      return;
    }
    this.hintCardIds = this.hintCardIds.concat([cardId]);
    this.hintLevels = this.hintLevels.concat([level]);
  }

  private feedbackOf(cardId: string): string {
    const i = this.feedbackCardIds.indexOf(cardId);
    return i >= 0 ? this.feedbackTexts[i] : '';
  }

  private setFeedback(cardId: string, text: string): void {
    const i = this.feedbackCardIds.indexOf(cardId);
    if (i >= 0) {
      const texts: string[] = this.feedbackTexts.slice();
      texts[i] = text;
      this.feedbackTexts = texts;
      return;
    }
    this.feedbackCardIds = this.feedbackCardIds.concat([cardId]);
    this.feedbackTexts = this.feedbackTexts.concat([text]);
  }

  private revealedHints(card: ProveCard): string[] {
    const level = this.levelOf(card.id);
    return card.hints.slice(0, level);
  }

  private clueName(id: string): string {
    const index = this.clueIds.indexOf(id);
    return index >= 0 ? this.clueNames[index] : id;
  }

  private gridHeight(card: ProveCard): number {
    const rows = Math.ceil(card.pool.length / 2);
    return rows * 40 + Math.max(0, rows - 1) * 8;
  }

  build() {
    Column({ space: 10 }) {
      Row({ space: 8 }) {
        Row({ space: 6 }) {
          Rect()
            .width(3)
            .height(16)
            .fill($r('app.color.accent_cyan'))
            .borderRadius(2)
          Column({ space: 1 }) {
            Text('推理工坊')
              .fontSize(18 * this.fs)
              .fontWeight(FontWeight.Bold)
              .fontColor($r('app.color.text_primary'))
            Text('呈递两条关键证物，失误不惩罚，提示可逐条展开')
              .fontSize(11 * this.fs)
              .fontColor($r('app.color.text_secondary'))
          }
          .alignItems(HorizontalAlign.Start)
        }
        .layoutWeight(1)

        Text(`${this.cards.filter((c: ProveCard) => c.passed).length} / ${this.cards.length} 通过`)
          .fontSize(11 * this.fs)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.brand_text'))
          .padding({ left: 9, right: 9, top: 5, bottom: 5 })
          .backgroundColor($r('app.color.vn_hud_bg'))
          .borderRadius(10)
          .border({ width: 1, color: $r('app.color.vn_box_border') })
      }
      .width('100%')

      List({ space: 12 }) {
        ForEach(this.cards, (card: ProveCard, idx: number) => {
          ListItem() {
            Column({ space: 10 }) {
              Row({ space: 8 }) {
                Text(`0${idx + 1}`)
                  .fontSize(10.5 * this.fs)
                  .fontWeight(FontWeight.Bold)
                  .fontColor($r('app.color.on_brand'))
                  .padding({ left: 7, right: 7, top: 3, bottom: 3 })
                  .backgroundColor(card.passed ? $r('app.color.success_solid') : $r('app.color.brand_solid'))
                  .borderRadius(7)
                Text(card.question)
                  .fontSize(14.5 * this.fs)
                  .fontWeight(FontWeight.Bold)
                  .fontColor($r('app.color.text_primary'))
                  .layoutWeight(1)
                Text(card.passed ? '✓ 已成立' : '待呈递')
                  .fontSize(10.5 * this.fs)
                  .fontWeight(FontWeight.Bold)
                  .fontColor(card.passed ? $r('app.color.success_text') : $r('app.color.accent_sakura'))
                  .padding({ left: 8, right: 8, top: 3, bottom: 3 })
                  .backgroundColor(card.passed ? $r('app.color.success_soft') : $r('app.color.accent_sakura_soft'))
                  .borderRadius(8)
              }
              .width('100%')
              .alignItems(VerticalAlign.Top)

              if (this.isActive(card.id) && !card.passed) {
                // 证据槽位预览条
                Row({ space: 8 }) {
                  ForEach([0, 1], (slotIdx: number) => {
                    Text(this.pickedOf(card.id).length > slotIdx
                      ? this.clueName(this.pickedOf(card.id)[slotIdx]) : `证物槽 ${slotIdx + 1}`)
                      .fontSize(11.5 * this.fs)
                      .fontWeight(FontWeight.Medium)
                      .fontColor(this.pickedOf(card.id).length > slotIdx
                        ? $r('app.color.brand_text') : $r('app.color.text_tertiary'))
                      .layoutWeight(1)
                      .height(32)
                      .textAlign(TextAlign.Center)
                      .maxLines(1)
                      .textOverflow({ overflow: TextOverflow.Ellipsis })
                      .backgroundColor($r('app.color.surface_alt'))
                      .borderRadius(10)
                      .border({
                        width: 1,
                        style: this.pickedOf(card.id).length > slotIdx ? BorderStyle.Solid : BorderStyle.Dashed,
                        color: this.pickedOf(card.id).length > slotIdx
                          ? $r('app.color.brand_solid') : $r('app.color.border_strong'),
                      })
                  }, (slotIdx: number) => `${card.id}:slot:${slotIdx}`)
                }
                .width('100%')

                Grid() {
                  ForEach(card.pool, (clueId: string) => {
                    GridItem() {
                      Text(this.clueName(clueId))
                        .fontSize(12 * this.fs)
                        .maxLines(1)
                        .textOverflow({ overflow: TextOverflow.Ellipsis })
                        .fontColor(this.pickedOf(card.id).includes(clueId)
                          ? $r('app.color.on_brand') : $r('app.color.brand_text'))
                        .backgroundColor(this.pickedOf(card.id).includes(clueId)
                          ? $r('app.color.brand_solid') : $r('app.color.chip_bg'))
                        .width('100%')
                        .height(38)
                        .textAlign(TextAlign.Center)
                        .padding({ left: 6, right: 6 })
                        .borderRadius(11)
                        .onClick(() => this.toggleClue(card.id, clueId))
                    }
                  }, (clueId: string) => `${card.id}:${clueId}`)
                }
                .columnsTemplate('1fr 1fr')
                .rowsGap(8)
                .columnsGap(8)
                .height(this.gridHeight(card))
                .width('100%')

                Row({ space: 8 }) {
                  Button(this.pickedOf(card.id).length === 2 ? '✦ 呈递证物' : `已选 ${this.pickedOf(card.id).length} / 2`)
                    .height(36)
                    .layoutWeight(1)
                    .fontSize(12.5 * this.fs)
                    .fontColor(this.pickedOf(card.id).length === 2
                      ? $r('app.color.on_brand') : $r('app.color.text_tertiary'))
                    .backgroundColor(this.pickedOf(card.id).length === 2
                      ? $r('app.color.brand_solid') : $r('app.color.surface_muted'))
                    .borderRadius(10)
                    .enabled(this.pickedOf(card.id).length === 2)
                    .onClick(() => {
                      this.onSubmit(card.id, this.pickedOf(card.id));
                      this.setFeedback(card.id, '已呈递，请核对上方提示与证据链状态。');
                    })
                  Button('提示')
                    .height(36)
                    .fontSize(12 * this.fs)
                    .backgroundColor($r('app.color.accent_sakura_soft'))
                    .fontColor(this.levelOf(card.id) >= card.hints.length
                      ? $r('app.color.text_tertiary') : $r('app.color.danger_text'))
                    .borderRadius(10)
                    .enabled(this.levelOf(card.id) < card.hints.length)
                    .onClick(() => {
                      const next = Math.min(this.levelOf(card.id) + 1, card.hints.length);
                      this.setLevel(card.id, next);
                    })
                  Button('收起')
                    .height(36)
                    .fontSize(12 * this.fs)
                    .backgroundColor($r('app.color.chip_bg'))
                    .fontColor($r('app.color.text_secondary'))
                    .borderRadius(10)
                    .onClick(() => this.toggleOpen(card.id))
                }
                .width('100%')
              } else if (card.passed) {
                Text(`✦ 结论成立：${card.answerHint}`)
                  .fontSize(12 * this.fs)
                  .fontColor($r('app.color.success_text'))
                  .lineHeight(19 * this.fs)
              } else {
                Button('展开推演面板')
                  .height(36)
                  .fontSize(12.5 * this.fs)
                  .backgroundColor($r('app.color.brand_solid'))
                  .fontColor($r('app.color.on_brand'))
                  .borderRadius(10)
                  .onClick(() => {
                    this.toggleOpen(card.id);
                    this.setLevel(card.id, 0);
                    this.setFeedback(card.id, '');
                  })
              }

              if (this.revealedHints(card).length > 0) {
                Column({ space: 4 }) {
                  ForEach(this.revealedHints(card), (hint: string, index: number) => {
                    Text(`提示 ${index + 1}/${card.hints.length}：${hint}`)
                      .fontSize(11.5 * this.fs)
                      .lineHeight(18 * this.fs)
                      .width('100%')
                      .fontColor($r('app.color.text_body'))
                  }, (hint: string, index: number) => `${card.id}:${index}`)
                }
                .width('100%')
                .padding({ left: 10, right: 10, top: 8, bottom: 8 })
                .backgroundColor($r('app.color.warm_soft'))
                .borderRadius(10)
                .alignItems(HorizontalAlign.Start)
              }

              if (this.feedbackOf(card.id).length > 0) {
                Text(this.feedbackOf(card.id))
                  .fontSize(11.5 * this.fs)
                  .fontColor($r('app.color.text_secondary'))
                  .width('100%')
                  .padding({ left: 10, right: 10, top: 6, bottom: 6 })
                  .backgroundColor($r('app.color.surface_alt'))
                  .borderRadius(10)
              }
            }
            .width('100%')
            .padding(14)
            .backgroundColor($r('app.color.vn_box_bg'))
            .borderRadius(18)
            .border({ width: 1.2, color: card.passed ? $r('app.color.success_solid') : $r('app.color.vn_box_border') })
          }
        }, (card: ProveCard) => `${card.id}:${card.passed}:${this.levelOf(card.id)}`)
      }
      .layoutWeight(1)
      .width('100%')
      .scrollBar(BarState.Off)
    }
    .width('100%')
    .height('100%')
    .padding({ left: 14, right: 14, top: 6, bottom: 6 })
    .alignItems(HorizontalAlign.Start)
  }
}
