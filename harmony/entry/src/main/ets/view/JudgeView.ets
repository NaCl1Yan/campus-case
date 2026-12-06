/** 判断选项数据。 */
export class JudgeOption {
  id: string;
  label: string;
  available: boolean;
  reason: string;

  constructor(id: string, label: string, available: boolean, reason: string) {
    this.id = id;
    this.label = label;
    this.available = available;
    this.reason = reason;
  }
}

/**
 * 最终判断（01 §FR-09）：
 * Galgame 关键剧情分歧抉择页——高对比磨砂分歧选项卡，锁定选项明确标出断裂的证据链原因。
 */
@Component
export struct JudgeView {
  @Prop fs: number = 1;
  @Prop options: JudgeOption[] = [];
  @Prop ready: boolean = false;

  onChoose: (choiceId: string) => void = () => {
  };

  private confirm(id: string, label: string): void {
    this.getUIContext().showAlertDialog({
      title: '确认最终抉择',
      message: `${label}\n\n此决定不可撤销，提交后将直接进入对应结局。`,
      autoCancel: true,
      primaryButton: {
        value: '再想想',
        action: () => {
        },
      },
      secondaryButton: {
        value: '确定',
        fontColor: $r('app.color.danger_text'),
        action: () => this.onChoose(id),
      },
    });
  }

  build() {
    Column({ space: 14 }) {
      Column({ space: 6 }) {
        Text('关键抉择')
          .fontSize(11 * this.fs)
          .fontWeight(FontWeight.Bold)
          .letterSpacing(1.8)
          .fontColor($r('app.color.accent_sakura'))
        Text('最终判断')
          .fontSize(26 * this.fs)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_primary'))
        Text(this.ready ? '手中的证据已足以支撑真相——选择你的处理方式。'
          : '证据尚不足以支撑判断：请先回到线索板与推理工坊补齐证据链。')
          .fontSize(12.5 * this.fs)
          .lineHeight(20 * this.fs)
          .fontColor(this.ready ? $r('app.color.text_secondary') : $r('app.color.danger_text'))
      }
      .width('100%')
      .alignItems(HorizontalAlign.Start)

      Blank()

      Column({ space: 12 }) {
        ForEach(this.options, (option: JudgeOption, idx: number) => {
          Column({ space: 6 }) {
            Row({ space: 10 }) {
              Text(`选项 0${idx + 1}`)
                .fontSize(10 * this.fs)
                .fontWeight(FontWeight.Bold)
                .letterSpacing(0.8)
                .fontColor(option.available ? $r('app.color.on_brand') : $r('app.color.text_tertiary'))
                .padding({ left: 8, right: 8, top: 3, bottom: 3 })
                .backgroundColor(option.available
                  ? (idx === 1 ? $r('app.color.accent_sakura') : $r('app.color.brand_solid'))
                  : $r('app.color.chip_bg'))
                .borderRadius(8)
              Blank()
              Text(option.available ? '✦ 可选择' : '🔒 未满足条件')
                .fontSize(10.5 * this.fs)
                .fontWeight(FontWeight.Bold)
                .fontColor(option.available ? $r('app.color.brand_text') : $r('app.color.text_tertiary'))
            }
            .width('100%')

            Text(option.label)
              .fontSize(15.5 * this.fs)
              .fontWeight(FontWeight.Bold)
              .lineHeight(23 * this.fs)
              .fontColor(option.available ? $r('app.color.text_primary') : $r('app.color.text_tertiary'))
              .width('100%')

            if (!option.available) {
              Text(option.reason)
                .fontSize(11.5 * this.fs)
                .fontColor($r('app.color.danger_text'))
                .width('100%')
            }
          }
          .width('100%')
          .padding(16)
          .backgroundColor(option.available ? $r('app.color.vn_box_bg') : $r('app.color.surface_muted'))
          .borderRadius(18)
          .border({
            width: option.available ? 1.8 : 1,
            color: option.available
              ? (idx === 1 ? $r('app.color.accent_sakura') : $r('app.color.brand_solid'))
              : $r('app.color.border'),
          })
          .shadow({ radius: option.available ? 16 : 0, color: '#260F172A', offsetY: 4 })
          .opacity(option.available ? 1 : 0.85)
          .onClick(() => {
            if (option.available) {
              this.confirm(option.id, option.label);
            }
          })
        }, (option: JudgeOption) => `${option.id}:${option.available}`)
      }
      .width('100%')

      Blank()
    }
    .width('100%')
    .height('100%')
    .padding({ left: 16, right: 16, top: 14, bottom: 12 })
    .alignItems(HorizontalAlign.Start)
  }
}
