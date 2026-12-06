/**
 * 悬浮轻 HUD（01 §FR-11）：
 * 收敛为悬疑 ADV 顶部悬浮胶囊栏，保留全部 8 项实时状态（阶段、目标、线索、双链、可推理、进度环、存档时间、工具入口），
 * 不再用三行实心大色块挤压视觉舞台。
 */
@Component
export struct HudBar {
  @Prop fs: number = 1;

  /** HUD 是固定高度条：字号上限 1.15，避免 1.5 档时胶囊被挤出屏幕。 */
  private hfs(): number {
    return Math.min(this.fs, 1.15);
  }
  @Prop stageText: string = '';
  @Prop objective: string = '';
  @Prop clueText: string = '';
  @Prop progress: number = 0;
  @Prop chainBText: string = '';
  @Prop chainAText: string = '';
  @Prop ready: boolean = false;
  @Prop savedText: string = '';
  @Prop showBack: boolean = false;
  @Prop floating: boolean = false;
  @State showMore: boolean = false;
  @State expandObj: boolean = false;

  onBack: () => void = () => {
  };
  onBoard: () => void = () => {
  };
  onSlots: () => void = () => {
  };
  onGallery: () => void = () => {
  };
  onBrief: () => void = () => {
  };
  onSettings: () => void = () => {
  };
  onRestart: () => void = () => {
  };

  @Builder
  sheetItem(code: string, label: string, hint: string, danger: boolean, action: () => void) {
    Row({ space: 12 }) {
      Text(code)
        .fontSize(10 * this.hfs())
        .fontWeight(FontWeight.Bold)
        .fontColor(danger ? $r('app.color.danger_text') : $r('app.color.brand_text'))
        .width(44)
        .height(26)
        .textAlign(TextAlign.Center)
        .backgroundColor(danger ? $r('app.color.accent_sakura_soft') : $r('app.color.chip_bg'))
        .borderRadius(8)
      Column({ space: 2 }) {
        Text(label)
          .fontSize(14.5 * this.hfs())
          .fontWeight(FontWeight.Medium)
          .fontColor(danger ? $r('app.color.danger_text') : $r('app.color.text_primary'))
        if (hint.length > 0) {
          Text(hint)
            .fontSize(11 * this.hfs())
            .fontColor($r('app.color.text_tertiary'))
        }
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)

      Text('›')
        .fontSize(17 * this.hfs())
        .fontColor($r('app.color.text_tertiary'))
    }
    .width('100%')
    .padding({ left: 12, right: 14, top: 11, bottom: 11 })
    .borderRadius(14)
    .backgroundColor($r('app.color.surface_alt'))
    .border({ width: 1, color: $r('app.color.border') })
    .onClick(() => {
      this.showMore = false;
      action();
    })
  }

  @Builder
  moreSheet() {
    Column({ space: 8 }) {
      Row() {
        Text('系统菜单')
          .fontSize(11 * this.hfs())
          .fontWeight(FontWeight.Bold)
          .letterSpacing(1.4)
          .fontColor($r('app.color.brand_text'))
        Blank()
        Text(this.savedText)
          .fontSize(10.5 * this.hfs())
          .fontColor($r('app.color.text_tertiary'))
      }
      .width('100%')
      .padding({ bottom: 4 })

      this.sheetItem('案件', '案件简报', '回看委托摘要、目标与时间线', false, () => this.onBrief())
      this.sheetItem('档案', '档案读写', '自动档与 3 个手动书签槽位', false, () => this.onSlots())
      this.sheetItem('CG', '结局鉴赏室', '已解锁结局 CG 与分支条件', false, () => this.onGallery())
      this.sheetItem('环境设置', '环境设置', '深浅色主题 / 字号 / 动效减弱', false, () => this.onSettings())
      this.sheetItem('重来', '重开本局', '清空当前进度（保留历史档案）', true, () => this.onRestart())
    }
    .width('100%')
    .padding({ left: 16, right: 16, top: 4, bottom: 22 })
    .alignItems(HorizontalAlign.Start)
  }

  build() {
    Column({ space: 6 }) {
      // 第一行：返回 / 阶段胶囊 / 进度环 / 档案 / 系统菜单
      Row({ space: 6 }) {
        if (this.showBack) {
          Text('‹ 返回')
            .fontSize(12 * this.hfs())
            .fontWeight(FontWeight.Medium)
            .fontColor($r('app.color.brand_text'))
            .padding({ left: 9, right: 10, top: 5, bottom: 5 })
            .backgroundColor($r('app.color.vn_hud_bg'))
            .borderRadius(12)
            .border({ width: 1, color: $r('app.color.border') })
            .onClick(() => this.onBack())
        }

        Row({ space: 5 }) {
          Circle({ width: 6, height: 6 })
            .fill($r('app.color.accent_sakura'))
          Text(this.stageText)
            .fontSize(11.5 * this.hfs())
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.vn_hud_text'))
        }
        .padding({ left: 9, right: 10, top: 5, bottom: 5 })
        .backgroundColor($r('app.color.vn_hud_bg'))
        .borderRadius(12)
        .border({ width: 1, color: $r('app.color.border') })
        .onClick(() => {
          this.expandObj = !this.expandObj;
        })

        Blank()

        Stack() {
          Progress({ value: this.progress, total: 100, type: ProgressType.Ring })
            .width(30)
            .height(30)
            .color($r('app.color.brand_solid'))
            .backgroundColor($r('app.color.track'))
            .style({ strokeWidth: 3.5 })
          Text(`${Math.round(this.progress)}`)
            .fontSize(9.5 * this.hfs())
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.vn_hud_text'))
        }
        .backgroundColor($r('app.color.vn_hud_bg'))
        .borderRadius(15)

        Text('存档')
          .fontSize(11 * this.hfs())
          .fontWeight(FontWeight.Bold)
          .letterSpacing(0.6)
          .fontColor($r('app.color.brand_text'))
          .padding({ left: 9, right: 9, top: 5, bottom: 5 })
          .backgroundColor($r('app.color.vn_hud_bg'))
          .borderRadius(12)
          .border({ width: 1, color: $r('app.color.border') })
          .onClick(() => this.onSlots())

        Text('⋯ 菜单')
          .fontSize(11 * this.hfs())
          .fontWeight(FontWeight.Bold)
          .letterSpacing(0.6)
          .fontColor($r('app.color.vn_hud_text'))
          .padding({ left: 9, right: 9, top: 5, bottom: 5 })
          .backgroundColor($r('app.color.vn_hud_bg'))
          .borderRadius(12)
          .border({ width: 1, color: $r('app.color.border') })
          .onClick(() => {
            this.showMore = true;
          })
          .bindSheet($$this.showMore, this.moreSheet(), {
            height: SheetSize.FIT_CONTENT,
            dragBar: true,
            showClose: false,
            backgroundColor: $r('app.color.surface'),
          })
      }
      .width('100%')

      // 第二行：状态微胶囊（直接内联渲染，确保 @Prop 更新实时响应）
      Row({ space: 5 }) {
        Text(`线索 ${this.clueText}`)
          .fontSize(10.5 * this.hfs())
          .fontWeight(FontWeight.Medium)
          .fontColor($r('app.color.vn_hud_text'))
          .padding({ left: 8, right: 8, top: 3, bottom: 3 })
          .backgroundColor($r('app.color.vn_hud_bg'))
          .borderRadius(10)
          .border({ width: 1, color: $r('app.color.border') })
        Text(`行动 ${this.chainBText}`)
          .fontSize(10.5 * this.hfs())
          .fontWeight(FontWeight.Medium)
          .fontColor($r('app.color.vn_hud_text'))
          .padding({ left: 8, right: 8, top: 3, bottom: 3 })
          .backgroundColor($r('app.color.vn_hud_bg'))
          .borderRadius(10)
          .border({ width: 1, color: $r('app.color.border') })
        Text(`动机 ${this.chainAText}`)
          .fontSize(10.5 * this.hfs())
          .fontWeight(FontWeight.Medium)
          .fontColor($r('app.color.vn_hud_text'))
          .padding({ left: 8, right: 8, top: 3, bottom: 3 })
          .backgroundColor($r('app.color.vn_hud_bg'))
          .borderRadius(10)
          .border({ width: 1, color: $r('app.color.border') })
        if (this.ready) {
          Text('✦ 可推理')
            .fontSize(10.5 * this.hfs())
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.on_brand'))
            .padding({ left: 8, right: 8, top: 3, bottom: 3 })
            .backgroundColor($r('app.color.accent_sakura'))
            .borderRadius(10)
            .border({ width: 1, color: $r('app.color.accent_sakura') })
        }
        Blank()
        Text(this.savedText)
          .fontSize(9.5 * this.hfs())
          .fontColor(this.floating ? $r('app.color.on_brand') : $r('app.color.text_tertiary'))
          .padding({ left: 6, right: 6, top: 2, bottom: 2 })
          .backgroundColor(this.floating ? '#4D141C2E' : '#00000000')
          .borderRadius(8)
      }
      .width('100%')

      // 精简目标条（始终可见且不占大面积；点击阶段胶囊或目标条可展开2行）
      Row({ space: 6 }) {
        Text('◎')
          .fontSize(11 * this.hfs())
          .fontColor($r('app.color.accent_sakura'))
        Text(this.objective)
          .fontSize(11.5 * this.hfs())
          .fontColor($r('app.color.vn_hud_text'))
          .maxLines(this.expandObj ? 2 : 1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .layoutWeight(1)
      }
      .width('100%')
      .padding({ left: 10, right: 10, top: 5, bottom: 5 })
      .backgroundColor($r('app.color.vn_hud_bg'))
      .borderRadius(10)
      .border({ width: 1, color: $r('app.color.border') })
      .onClick(() => {
        this.expandObj = !this.expandObj;
      })
    }
    .width('100%')
    .padding({ left: 14, right: 14, top: 8, bottom: 6 })
  }
}
