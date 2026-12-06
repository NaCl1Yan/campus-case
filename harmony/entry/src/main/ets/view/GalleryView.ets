/** 收集册一行（endingId / 显示名 / 是否已解锁 / 解锁时间文案）。 */
export class GalleryRow {
  endingId: string;
  name: string;
  unlocked: boolean;
  detail: string;

  constructor(endingId: string, name: string, unlocked: boolean, detail: string) {
    this.endingId = endingId;
    this.name = name;
    this.unlocked = unlocked;
    this.detail = detail;
  }
}

/**
 * 结局收集册（01 §FR-10 / FR-14）：
 * Galgame「CG & 结局鉴赏室」——已解锁结局展示对应 Event CG 缩略图与解锁时间，未解锁给出方向提示。
 */
@Component
export struct GalleryView {
  @Prop fs: number = 1;
  @Prop rows: GalleryRow[] = [];

  private cgThumb(index: number): Resource {
    return index === 0 ? $r('app.media.cg_ending_a') : $r('app.media.cg_ending_b');
  }

  build() {
    Column({ space: 10 }) {
      Row({ space: 6 }) {
        Rect()
          .width(3)
          .height(16)
          .fill($r('app.color.accent_sakura'))
          .borderRadius(2)
        Column({ space: 2 }) {
          Text('结局鉴赏')
            .fontSize(19 * this.fs)
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.text_primary'))
          Text('换个选择，会走向另一段尾声')
            .fontSize(11 * this.fs)
            .fontColor($r('app.color.text_secondary'))
        }
        .alignItems(HorizontalAlign.Start)
      }
      .width('100%')

      List({ space: 12 }) {
        ForEach(this.rows, (row: GalleryRow, index: number) => {
          ListItem() {
            Column({ space: 10 }) {
              if (row.unlocked) {
                Image(this.cgThumb(index))
                  .width('100%')
                  .height(145)
                  .objectFit(ImageFit.Cover)
                  .borderRadius(14)
              } else {
                Column({ space: 4 }) {
                  Text('🔒')
                    .fontSize(22)
                  Text('结局未解锁')
                    .fontSize(10.5 * this.fs)
                    .letterSpacing(1.5)
                    .fontColor($r('app.color.text_tertiary'))
                }
                .width('100%')
                .height(100)
                .justifyContent(FlexAlign.Center)
                .backgroundColor($r('app.color.surface_muted'))
                .borderRadius(14)
              }

              Row() {
                Text(row.unlocked ? row.name : '? ? ?')
                  .fontSize(16 * this.fs)
                  .fontWeight(row.unlocked ? FontWeight.Bold : FontWeight.Normal)
                  .fontColor(row.unlocked ? $r('app.color.text_primary') : $r('app.color.text_tertiary'))
                Blank()
                Text(row.unlocked ? '✦ 已解锁' : '未解锁')
                  .fontSize(10.5 * this.fs)
                  .fontWeight(FontWeight.Bold)
                  .fontColor(row.unlocked ? $r('app.color.success_text') : $r('app.color.text_tertiary'))
                  .padding({ left: 8, right: 8, top: 3, bottom: 3 })
                  .backgroundColor(row.unlocked ? $r('app.color.success_soft') : $r('app.color.chip_bg'))
                  .borderRadius(8)
              }
              .width('100%')

              Text(row.detail)
                .fontSize(12 * this.fs)
                .fontColor($r('app.color.text_secondary'))
                .width('100%')
            }
            .width('100%')
            .padding(12)
            .backgroundColor(row.unlocked ? $r('app.color.vn_box_bg') : $r('app.color.surface_muted'))
            .borderRadius(18)
            .border({ width: 1, color: row.unlocked ? $r('app.color.vn_box_border') : $r('app.color.border') })
          }
        }, (row: GalleryRow) => `${row.endingId}:${row.unlocked}`)
      }
      .layoutWeight(1)
      .width('100%')
      .scrollBar(BarState.Off)
    }
    .width('100%')
    .height('100%')
    .padding({ left: 14, right: 14, top: 8, bottom: 8 })
    .alignItems(HorizontalAlign.Start)
  }
}
