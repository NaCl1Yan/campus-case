/** 存档槽行数据。 */
export class SlotRow {
  slotId: number;
  title: string;
  detail: string;
  empty: boolean;

  constructor(slotId: number, title: string, detail: string, empty: boolean) {
    this.slotId = slotId;
    this.title = title;
    this.detail = detail;
    this.empty = empty;
  }
}

/**
 * 存档/读档/重开（01 §FR-13）：
 * Galgame「SAVE / LOAD 书签档案」界面——自动槽 + 3 手动书签槽，覆盖与删除二次确认。
 */
@Component
export struct SlotsView {
  @Prop fs: number = 1;
  @Prop rows: SlotRow[] = [];
  @Prop canSave: boolean = true;

  onSave: (slotId: number) => void = () => {
  };
  onLoad: (slotId: number) => void = () => {
  };
  onDelete: (slotId: number) => void = () => {
  };
  onRestart: () => void = () => {
  };

  private confirmSave(slotId: number, title: string): void {
    this.getUIContext().showAlertDialog({
      title: '覆盖存档',
      message: `${title} 已有内容，覆盖后无法恢复。`,
      primaryButton: {
        value: '取消',
        action: () => {
        },
      },
      secondaryButton: {
        value: '覆盖',
        fontColor: $r('app.color.danger_text'),
        action: () => this.onSave(slotId),
      },
    });
  }

  private confirmDelete(slotId: number, title: string): void {
    this.getUIContext().showAlertDialog({
      title: '删除存档',
      message: `${title} 将被删除，无法恢复。`,
      primaryButton: {
        value: '取消',
        action: () => {
        },
      },
      secondaryButton: {
        value: '删除',
        fontColor: $r('app.color.danger_text'),
        action: () => this.onDelete(slotId),
      },
    });
  }

  build() {
    Column({ space: 10 }) {
      Row({ space: 6 }) {
        Rect()
          .width(3)
          .height(16)
          .fill($r('app.color.brand_solid'))
          .borderRadius(2)
        Column({ space: 2 }) {
          Text('档案读写')
            .fontSize(19 * this.fs)
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.text_primary'))
          Text('自动存档在每次调查后更新；手动存档槽 01–03 用于回溯')
            .fontSize(11 * this.fs)
            .fontColor($r('app.color.text_secondary'))
        }
        .alignItems(HorizontalAlign.Start)
      }
      .width('100%')

      List({ space: 10 }) {
        ForEach(this.rows, (row: SlotRow) => {
          ListItem() {
            Column({ space: 10 }) {
              Row({ space: 8 }) {
                Text(row.slotId === 0 ? '自动' : `0${row.slotId}`)
                  .fontSize(10.5 * this.fs)
                  .fontWeight(FontWeight.Bold)
                  .fontColor(row.slotId === 0 ? $r('app.color.on_brand') : $r('app.color.brand_text'))
                  .padding({ left: 8, right: 8, top: 3, bottom: 3 })
                  .backgroundColor(row.slotId === 0 ? $r('app.color.accent_cyan') : $r('app.color.chip_bg'))
                  .borderRadius(7)
                Text(row.title)
                  .fontSize(14.5 * this.fs)
                  .fontWeight(FontWeight.Bold)
                  .fontColor($r('app.color.text_primary'))
                Blank()
                Text(row.empty ? '空' : row.detail)
                  .fontSize(11 * this.fs)
                  .fontColor(row.empty ? $r('app.color.text_tertiary') : $r('app.color.brand_text'))
              }
              .width('100%')

              Row({ space: 8 }) {
                if (row.slotId > 0) {
                  Button(row.empty ? '存档' : '覆盖')
                    .height(34)
                    .fontSize(11.5 * this.fs)
                    .backgroundColor($r('app.color.chip_bg'))
                    .fontColor($r('app.color.brand_text'))
                    .borderRadius(10)
                    .enabled(this.canSave)
                    .onClick(() => {
                      if (row.empty) {
                        this.onSave(row.slotId);
                      } else {
                        this.confirmSave(row.slotId, row.title);
                      }
                    })
                }
                Button('读取')
                  .height(34)
                  .fontSize(11.5 * this.fs)
                  .backgroundColor($r('app.color.brand_solid'))
                  .fontColor($r('app.color.on_brand'))
                  .borderRadius(10)
                  .enabled(!row.empty)
                  .onClick(() => this.onLoad(row.slotId))
                if (!row.empty) {
                  Button('删除')
                    .height(34)
                    .fontSize(11.5 * this.fs)
                    .backgroundColor($r('app.color.accent_sakura_soft'))
                    .fontColor($r('app.color.danger_text'))
                    .borderRadius(10)
                    .onClick(() => this.confirmDelete(row.slotId, row.title))
                }
              }
              .width('100%')
            }
            .width('100%')
            .padding(14)
            .backgroundColor($r('app.color.vn_box_bg'))
            .borderRadius(18)
            .border({ width: 1, color: $r('app.color.vn_box_border') })
          }
        }, (row: SlotRow) => `${row.slotId}:${row.empty}:${row.detail}`)
      }
      .layoutWeight(1)
      .width('100%')
      .scrollBar(BarState.Off)

      Button('重开本局（清空当前进度）')
        .width('100%')
        .height(44)
        .fontSize(13.5 * this.fs)
        .backgroundColor($r('app.color.vn_box_bg'))
        .fontColor($r('app.color.danger_text'))
        .borderRadius(14)
        .border({ width: 1, color: $r('app.color.danger_soft_border') })
        .onClick(() => this.onRestart())
    }
    .width('100%')
    .height('100%')
    .padding({ left: 14, right: 14, top: 8, bottom: 8 })
    .alignItems(HorizontalAlign.Start)
  }
}
