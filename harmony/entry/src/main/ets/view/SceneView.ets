/** 热点数据（含归一化 0-1000 空间坐标 x / y / r）。 */
export class HotspotItem {
  nodeId: string;
  title: string;
  state: string;
  hint: string;
  done: boolean;
  x: number;
  y: number;
  r: number;

  constructor(nodeId: string, title: string, state: string, hint: string, done: boolean,
    x: number = 500, y: number = 500, r: number = 85) {
    this.nodeId = nodeId;
    this.title = title;
    this.state = state;
    this.hint = hint;
    this.done = done;
    this.x = x;
    this.y = y;
    this.r = r;
  }
}

/** 对话履历条目（LOG 弹窗展示）。 */
export class DialogueLogEntry {
  sceneName: string;
  speaker: string;
  text: string;

  constructor(sceneName: string, speaker: string, text: string) {
    this.sceneName = sceneName;
    this.speaker = speaker;
    this.text = text;
  }
}

/**
 * 悬疑 ADV 交互场景页（01 §FR-03 / §FR-05）：
 * - 归一化坐标空间热点图钉（支持切换热点一览抽屉）；
 * - 经典 Galgame 底部半透明名牌对话框（打字机可点击跳过 + 闪烁推进三角）；
 * - 快捷功能条（HIDE 纯净观景 / LOG 对话履历 / 线索板 / 推理 / 地图）。
 */
@Component
export struct SceneView {
  @Prop fs: number = 1;

  /** 图钉文字随字号放大但设上限，避免 1.5 档把标题截成「值班表上…」。 */
  private pinFs(): number {
    return Math.min(this.fs, 1.2);
  }
  @Prop reduceMotion: boolean = false;
  @Prop sceneName: string = '';
  @Prop sceneDesc: string = '';
  @Prop hotspots: HotspotItem[] = [];
  @Prop @Watch('onBodyChange') bodyText: string = '';
  @Prop @Watch('onBodyChange') bodyTitle: string = '';
  @Prop @Watch('onBodyChange') bodySeq: number = 0;
  @Prop logs: DialogueLogEntry[] = [];

  @State shown: string = '';
  @State typing: boolean = false;
  /** 正文按空行拆页：一页一段，点击推进到下一页。 */
  @State pages: string[] = [];
  @State pageIndex: number = 0;
  @State hideUi: boolean = false;
  @State listMode: boolean = false;
  @State showLog: boolean = false;
  @State stageW: number = 340;
  @State stageH: number = 360;
  @State pulseOn: boolean = false;
  private timer: number = -1;
  private pulseTimer: number = -1;

  onTap: (nodeId: string) => void = () => {
  };
  onDismissBody: () => void = () => {
  };
  onBackMap: () => void = () => {
  };
  onOpenBoard: () => void = () => {
  };
  onOpenDeduce: () => void = () => {
  };
  onToggleHide: (hidden: boolean) => void = () => {
  };

  aboutToAppear(): void {
    this.startTypewriter();
    if (!this.reduceMotion) {
      this.pulseTimer = setInterval(() => {
        this.pulseOn = !this.pulseOn;
      }, 900);
    }
  }

  aboutToDisappear(): void {
    this.clearTypewriter();
    if (this.pulseTimer !== -1) {
      clearInterval(this.pulseTimer);
      this.pulseTimer = -1;
    }
    this.onToggleHide(false);
  }

  onBodyChange(): void {
    if (this.hideUi) {
      this.hideUi = false;
      this.onToggleHide(false);
    }
    this.pages = this.bodyText.split('\n\n')
      .map((s: string) => s.trim())
      .filter((s: string) => s.length > 0);
    this.pageIndex = 0;
    this.startTypewriter();
  }

  /** 当前页的完整文本（没有分页时退回整段）。 */
  private currentPage(): string {
    if (this.pages.length === 0) {
      return this.bodyText;
    }
    const idx = Math.min(this.pageIndex, this.pages.length - 1);
    return this.pages[idx];
  }

  private hasNextPage(): boolean {
    return this.pageIndex < this.pages.length - 1;
  }

  private clearTypewriter(): void {
    if (this.timer !== -1) {
      clearInterval(this.timer);
      this.timer = -1;
    }
  }

  private startTypewriter(): void {
    this.clearTypewriter();
    const full = this.currentPage();
    this.shown = '';
    if (full.length === 0) {
      this.typing = false;
      return;
    }
    if (this.reduceMotion) {
      this.shown = full;
      this.typing = false;
      return;
    }
    this.typing = true;
    let index = 0;
    this.timer = setInterval(() => {
      index += 2;
      if (index >= full.length) {
        this.shown = full;
        this.typing = false;
        this.clearTypewriter();
      } else {
        this.shown = full.substring(0, index);
      }
    }, 22);
  }

  private handleDialogueTap(): void {
    if (this.typing) {
      this.clearTypewriter();
      this.shown = this.currentPage();
      this.typing = false;
      return;
    }
    if (this.hasNextPage()) {
      this.pageIndex++;
      this.startTypewriter();
      return;
    }
    this.onDismissBody();
  }

  private setHide(hidden: boolean): void {
    this.hideUi = hidden;
    this.onToggleHide(hidden);
  }

  private pinX(item: HotspotItem): number {
    const raw = (item.x / 1000) * this.stageW - 64;
    return Math.max(8, Math.min(Math.max(8, this.stageW - 138), raw));
  }

  private pinY(item: HotspotItem): number {
    const raw = (item.y / 1000) * this.stageH - 24;
    return Math.max(8, Math.min(Math.max(8, this.stageH - 56), raw));
  }

  private doneCount(): number {
    return this.hotspots.filter((h: HotspotItem) => h.done).length;
  }

  private availableCount(): number {
    return this.hotspots.filter((h: HotspotItem) => h.state === 'AVAILABLE').length;
  }

  private stateBadgeIcon(state: string): string {
    if (state === 'AVAILABLE') {
      return '✦';
    }
    if (state === 'DONE') {
      return '✓';
    }
    if (state === 'CLOSED') {
      return '✕';
    }
    return '🔒';
  }

  private stateText(state: string): string {
    if (state === 'AVAILABLE') {
      return '可调查';
    }
    if (state === 'DONE') {
      return '已调查';
    }
    if (state === 'CLOSED') {
      return '已封锁';
    }
    return '未解锁';
  }

  private stateColor(state: string): ResourceColor {
    if (state === 'AVAILABLE') {
      return $r('app.color.vn_pin_active');
    }
    if (state === 'DONE') {
      return $r('app.color.success_text');
    }
    if (state === 'CLOSED') {
      return $r('app.color.danger_text');
    }
    return $r('app.color.text_tertiary');
  }

  @Builder
  quickBtn(label: string, accent: boolean, action: () => void) {
    Text(label)
      .fontSize(10.5 * this.fs)
      .fontWeight(FontWeight.Bold)
      .letterSpacing(0.5)
      .fontColor(accent ? $r('app.color.on_brand') : $r('app.color.vn_hud_text'))
      .padding({ left: 9, right: 9, top: 4, bottom: 4 })
      .backgroundColor(accent ? $r('app.color.brand_solid') : $r('app.color.vn_hud_bg'))
      .borderRadius(9)
      .border({ width: 1, color: accent ? $r('app.color.brand_solid') : $r('app.color.vn_box_border') })
      .onClick(() => action())
  }

  @Builder
  logSheet() {
    Column({ space: 10 }) {
      Row() {
        Text('调查履历')
          .fontSize(12 * this.fs)
          .fontWeight(FontWeight.Bold)
          .letterSpacing(1.2)
          .fontColor($r('app.color.brand_text'))
        Blank()
        Text(`共 ${this.logs.length} 条`)
          .fontSize(11 * this.fs)
          .fontColor($r('app.color.text_tertiary'))
      }
      .width('100%')

      if (this.logs.length === 0) {
        Text('尚未记录调查文本，点击画面上的坐标热点即可展开记录。')
          .fontSize(13 * this.fs)
          .fontColor($r('app.color.text_secondary'))
          .padding({ top: 18, bottom: 24 })
      } else {
        List({ space: 10 }) {
          ForEach(this.logs, (entry: DialogueLogEntry, index: number) => {
            ListItem() {
              Column({ space: 4 }) {
                Row({ space: 6 }) {
                  Text(entry.speaker)
                    .fontSize(12 * this.fs)
                    .fontWeight(FontWeight.Bold)
                    .fontColor($r('app.color.brand_text'))
                  Text(entry.sceneName)
                    .fontSize(10.5 * this.fs)
                    .fontColor($r('app.color.text_tertiary'))
                }
                Text(entry.text)
                  .fontSize(13 * this.fs)
                  .lineHeight(20 * this.fs)
                  .fontColor($r('app.color.text_body'))
              }
              .width('100%')
              .padding(12)
              .backgroundColor($r('app.color.surface_alt'))
              .borderRadius(12)
              .border({ width: 1, color: $r('app.color.border') })
              .alignItems(HorizontalAlign.Start)
            }
          }, (entry: DialogueLogEntry, index: number) => `${index}:${entry.speaker}`)
        }
        .width('100%')
        .constraintSize({ maxHeight: 380 })
        .scrollBar(BarState.Off)
      }
    }
    .width('100%')
    .padding({ left: 16, right: 16, top: 6, bottom: 24 })
    .alignItems(HorizontalAlign.Start)
  }

  @Builder
  spatialPin(item: HotspotItem) {
    Row({ space: 6 }) {
      Stack() {
        if (item.state === 'AVAILABLE') {
          Circle({ width: 26, height: 26 })
            .fill('#00000000')
            .stroke($r('app.color.vn_pin_active'))
            .strokeWidth(1.5)
            .scale({ x: this.pulseOn ? 1.25 : 0.92, y: this.pulseOn ? 1.25 : 0.92 })
            .opacity(this.pulseOn ? 0.25 : 0.85)
            .animation({ duration: 800, curve: Curve.EaseInOut })
        }
        Circle({ width: 22, height: 22 })
          .fill(item.state === 'AVAILABLE' ? $r('app.color.vn_pin_active') :
            (item.state === 'DONE' ? $r('app.color.success_solid') :
              (item.state === 'CLOSED' ? $r('app.color.danger_solid') : $r('app.color.surface_muted'))))
        Text(this.stateBadgeIcon(item.state))
          .fontSize(10.5 * this.pinFs())
          .fontWeight(FontWeight.Bold)
          .fontColor(item.state === 'LOCKED' ? $r('app.color.text_tertiary') : '#FFFFFF')
      }
      .width(26)
      .height(26)

      Column({ space: 1 }) {
        Text(item.title)
          .fontSize(11.5 * this.pinFs())
          .fontWeight(item.state === 'AVAILABLE' ? FontWeight.Bold : FontWeight.Medium)
          .fontColor(item.state === 'LOCKED' ? $r('app.color.text_tertiary') : $r('app.color.text_primary'))
          .decoration({ type: item.state === 'CLOSED' ? TextDecorationType.LineThrough : TextDecorationType.None })
          .maxLines(2)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
        Text(this.stateText(item.state))
          .fontSize(9.5 * this.pinFs())
          .fontColor(this.stateColor(item.state))
      }
      .alignItems(HorizontalAlign.Start)
      .constraintSize({ maxWidth: 104 + (this.pinFs() - 1) * 70 })
    }
    .padding({ left: 6, right: 10, top: 5, bottom: 5 })
    .backgroundColor($r('app.color.vn_pin_bg'))
    .borderRadius(18)
    .border({
      width: item.state === 'AVAILABLE' ? 1.5 : 1,
      color: item.state === 'AVAILABLE' ? $r('app.color.vn_pin_active') : $r('app.color.vn_box_border'),
    })
    .shadow({ radius: 10, color: '#330F172A', offsetY: 3 })
    .opacity(item.state === 'LOCKED' ? 0.82 : 1)
    .position({ x: this.pinX(item), y: this.pinY(item) })
    .onClick(() => this.onTap(item.nodeId))
  }

  build() {
    Stack() {
      if (this.hideUi) {
        Column() {
          Blank()
          Text('纯净观景模式 · 轻触屏幕恢复界面')
            .fontSize(11 * this.fs)
            .fontColor('#FFFFFF')
            .padding({ left: 14, right: 14, top: 6, bottom: 6 })
            .backgroundColor('#660F172A')
            .borderRadius(14)
            .margin({ bottom: 26 })
        }
        .width('100%')
        .height('100%')
        .onClick(() => this.setHide(false))
      } else {
      Column({ space: 6 }) {
        // 场景地点铭牌 + 实景/列表切换
        Row({ space: 8 }) {
          Row({ space: 6 }) {
            Rect()
              .width(3)
              .height(14)
              .fill($r('app.color.accent_sakura'))
              .borderRadius(2)
            Text(this.sceneName)
              .fontSize(12.5 * this.fs)
              .fontWeight(FontWeight.Bold)
              .fontColor($r('app.color.vn_hud_text'))
            Text(`${this.doneCount()}/${this.hotspots.length}`)
              .fontSize(10.5 * this.fs)
              .fontWeight(FontWeight.Bold)
              .fontColor($r('app.color.brand_text'))
              .padding({ left: 6, right: 6, top: 2, bottom: 2 })
              .backgroundColor($r('app.color.chip_bg'))
              .borderRadius(8)
          }
          .padding({ left: 10, right: 10, top: 5, bottom: 5 })
          .backgroundColor($r('app.color.vn_hud_bg'))
          .borderRadius(12)
          .border({ width: 1, color: $r('app.color.vn_box_border') })

          Blank()

          Text(this.listMode ? '✦ 实景定位' : '☰ 热点一览')
            .fontSize(11 * this.fs)
            .fontWeight(FontWeight.Medium)
            .fontColor($r('app.color.brand_text'))
            .padding({ left: 10, right: 10, top: 5, bottom: 5 })
            .backgroundColor($r('app.color.vn_hud_bg'))
            .borderRadius(12)
            .border({ width: 1, color: $r('app.color.vn_box_border') })
            .onClick(() => {
              this.listMode = !this.listMode;
            })
        }
        .width('100%')
        .padding({ left: 14, right: 14, top: 4 })

        // 中部空间热区舞台
        if (this.listMode) {
          List({ space: 8 }) {
            ForEach(this.hotspots, (item: HotspotItem) => {
              ListItem() {
                Row({ space: 10 }) {
                  Text(this.stateBadgeIcon(item.state))
                    .fontSize(13 * this.fs)
                    .fontWeight(FontWeight.Bold)
                    .fontColor(this.stateColor(item.state))
                    .width(28)
                    .height(28)
                    .textAlign(TextAlign.Center)
                    .backgroundColor($r('app.color.chip_bg'))
                    .borderRadius(14)

                  Column({ space: 2 }) {
                    Text(item.title)
                      .fontSize(14 * this.fs)
                      .fontWeight(item.done ? FontWeight.Normal : FontWeight.Medium)
                      .fontColor(item.state === 'LOCKED' ? $r('app.color.text_tertiary') : $r('app.color.text_primary'))
                      .decoration({ type: item.state === 'CLOSED' ? TextDecorationType.LineThrough : TextDecorationType.None })
                    Text(item.hint)
                      .fontSize(11 * this.fs)
                      .fontColor($r('app.color.text_secondary'))
                      .maxLines(1)
                      .textOverflow({ overflow: TextOverflow.Ellipsis })
                  }
                  .alignItems(HorizontalAlign.Start)
                  .layoutWeight(1)

                  Text(this.stateText(item.state))
                    .fontSize(10.5 * this.fs)
                    .fontColor(this.stateColor(item.state))
                    .padding({ left: 8, right: 8, top: 3, bottom: 3 })
                    .backgroundColor($r('app.color.surface_alt'))
                    .borderRadius(8)
                }
                .width('100%')
                .padding({ left: 12, right: 12, top: 10, bottom: 10 })
                .backgroundColor($r('app.color.vn_box_bg'))
                .borderRadius(14)
                .border({
                  width: item.state === 'AVAILABLE' ? 1.5 : 1,
                  color: item.state === 'AVAILABLE' ? $r('app.color.vn_pin_active') : $r('app.color.vn_box_border'),
                })
                .onClick(() => {
                  this.onTap(item.nodeId);
                  this.listMode = false;
                })
              }
            }, (item: HotspotItem) => `${item.nodeId}:${item.state}`)
          }
          .layoutWeight(1)
          .width('100%')
          .padding({ left: 14, right: 14, top: 4 })
          .scrollBar(BarState.Off)
        } else {
          Stack() {
            ForEach(this.hotspots, (item: HotspotItem) => {
              this.spatialPin(item)
            }, (item: HotspotItem) => `${item.nodeId}:${item.state}:${this.pulseOn}`)
          }
          .layoutWeight(1)
          .width('100%')
          .onAreaChange((_old: Area, now: Area) => {
            this.stageW = Number(now.width);
            this.stageH = Number(now.height);
          })
        }

        // 底部：Galgame 快捷功能条 + 经典半透明名牌对话框
        Column({ space: 6 }) {
          Row({ space: 6 }) {
            this.quickBtn('记录', false, () => {
              this.showLog = true;
            })
            this.quickBtn('隐藏', false, () => this.setHide(true))
            Blank()
            this.quickBtn('线索板', false, () => this.onOpenBoard())
            this.quickBtn('推理', false, () => this.onOpenDeduce())
            this.quickBtn('地图', true, () => this.onBackMap())
          }
          .width('100%')
          .bindSheet($$this.showLog, this.logSheet(), {
            height: SheetSize.FIT_CONTENT,
            dragBar: true,
            showClose: false,
            backgroundColor: $r('app.color.surface'),
          })

          if (this.bodyTitle.length > 0) {
            Stack({ alignContent: Alignment.TopStart }) {
              Column({ space: 6 }) {
                Scroll() {
                  Text(this.shown)
                    .fontSize(14.5 * this.fs)
                    .lineHeight(23 * this.fs)
                    .fontColor($r('app.color.text_primary'))
                    .width('100%')
                }
                .constraintSize({ minHeight: 72, maxHeight: 236 })
                .scrollBar(BarState.Off)
                .align(Alignment.TopStart)

                Row() {
                  Text(this.typing ? '轻触跳过打字' : (this.hasNextPage() ? `轻触继续（${this.pageIndex + 1}/${this.pages.length}）` : '轻触收起 · 框内可滑动看全文'))
                    .fontSize(10 * this.fs)
                    .fontColor($r('app.color.text_tertiary'))
                  Blank()
                  Text(this.typing ? '⋯' : '▼')
                    .fontSize(12 * this.fs)
                    .fontWeight(FontWeight.Bold)
                    .fontColor($r('app.color.accent_sakura'))
                }
                .width('100%')
              }
              .width('100%')
              .padding({ left: 16, right: 16, top: 24, bottom: 12 })
              .margin({ top: 14 })
              .backgroundColor($r('app.color.vn_box_bg'))
              .borderRadius(18)
              .border({ width: 1.5, color: $r('app.color.vn_box_border') })
              .shadow({ radius: 18, color: '#330F172A', offsetY: 5 })

              Row({ space: 6 }) {
                Rect()
                  .width(3)
                  .height(12)
                  .fill($r('app.color.accent_sakura'))
                  .borderRadius(2)
                Text(this.bodyTitle)
                  .fontSize(12.5 * this.fs)
                  .fontWeight(FontWeight.Bold)
                  .fontColor($r('app.color.vn_nameplate_text'))
              }
              .padding({ left: 12, right: 14, top: 5, bottom: 5 })
              .margin({ left: 14 })
              .backgroundColor($r('app.color.vn_nameplate_bg'))
              .borderRadius(10)
              .shadow({ radius: 8, color: '#280F172A', offsetY: 2 })
            }
            .width('100%')
            .transition(TransitionEffect.OPACITY.animation({ duration: 200 }))
            .onClick(() => this.handleDialogueTap())
          } else {
            Column({ space: 6 }) {
              Text(this.sceneDesc)
                .fontSize(13 * this.fs)
                .lineHeight(20 * this.fs)
                .fontColor($r('app.color.text_body'))
              Text(this.availableCount() > 0
                ? `还有 ${this.availableCount()} 处可调查点，点画面上的「✦」展开调查`
                : '此处可查点位已全部搜证完毕，可返回地图或前往线索板')
                .fontSize(11 * this.fs)
                .fontColor(this.availableCount() > 0 ? $r('app.color.brand_text') : $r('app.color.success_text'))
            }
            .width('100%')
            .padding({ left: 16, right: 16, top: 13, bottom: 13 })
            .backgroundColor($r('app.color.vn_box_bg'))
            .borderRadius(18)
            .border({ width: 1.5, color: $r('app.color.vn_box_border') })
            .shadow({ radius: 16, color: '#280F172A', offsetY: 4 })
            .alignItems(HorizontalAlign.Start)
          }
        }
        .width('100%')
        .padding({ left: 14, right: 14, bottom: 14 })
      }
      .width('100%')
      .height('100%')
      }
    }
    .width('100%')
    .height('100%')
  }
}
