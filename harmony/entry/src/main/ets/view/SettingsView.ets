/** 设置页（01 §FR-15）：Galgame「CONFIG 环境设置」风格。 */
@Component
export struct SettingsView {
  @Prop fs: number = 1;
  @Prop reduceMotion: boolean = false;
  @Prop contentVersion: number = 1;
  @Prop validationText: string = '通过';
  @Prop fontScale: number = 1;
  @Prop restoredFrom: string = '';
  @Prop themeMode: string = 'follow';

  onToggleReduceMotion: (value: boolean) => void = () => {
  };
  onFontScale: (value: number) => void = () => {
  };
  onThemeMode: (mode: string) => void = () => {
  };
  onClearProgress: () => void = () => {
  };

  private restoredLabel(): string {
    if (this.restoredFrom === 'autoSlot') {
      return '自动存档槽';
    }
    if (this.restoredFrom === 'snapshot') {
      return 'Preferences 快照';
    }
    if (this.restoredFrom === 'eventLog') {
      return '事件流水回放';
    }
    return '新局';
  }

  @Builder
  sectionTitle(text: string, desc: string) {
    Column({ space: 2 }) {
      Text(text)
        .fontSize(14 * this.fs)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.text_primary'))
      if (desc.length > 0) {
        Text(desc)
          .fontSize(11 * this.fs)
          .fontColor($r('app.color.text_secondary'))
      }
    }
    .alignItems(HorizontalAlign.Start)
  }

  @Builder
  segment(label: string, value: string, action: (v: string) => void) {
    Text(label)
      .fontSize(12.5 * this.fs)
      .fontWeight(this.themeMode === value ? FontWeight.Bold : FontWeight.Normal)
      .fontColor(this.themeMode === value ? $r('app.color.on_brand') : $r('app.color.brand_text'))
      .layoutWeight(1)
      .height(34)
      .textAlign(TextAlign.Center)
      .backgroundColor(this.themeMode === value ? $r('app.color.brand_solid') : $r('app.color.chip_bg'))
      .borderRadius(10)
      .onClick(() => action(value))
  }

  build() {
    Scroll() {
      Column({ space: 12 }) {
        Row({ space: 6 }) {
          Rect()
            .width(3)
            .height(16)
            .fill($r('app.color.brand_solid'))
            .borderRadius(2)
          Text('系统设置')
            .fontSize(19 * this.fs)
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.text_primary'))
        }
        .width('100%')

        Column({ space: 10 }) {
          this.sectionTitle('画面基调 · APPEARANCE', '深浅色随时切换，对话窗与面板随主题联动')
          Row({ space: 8 }) {
            this.segment('跟随系统', 'follow', (v: string) => this.onThemeMode(v))
            this.segment('浅色 · 晴昼', 'light', (v: string) => this.onThemeMode(v))
            this.segment('深色 · 夜幕', 'dark', (v: string) => this.onThemeMode(v))
          }
          .width('100%')
        }
        .width('100%')
        .padding(14)
        .backgroundColor($r('app.color.vn_box_bg'))
        .borderRadius(18)
        .border({ width: 1, color: $r('app.color.vn_box_border') })
        .alignItems(HorizontalAlign.Start)

        Row({ space: 8 }) {
          this.sectionTitle('动画减弱 · MOTION', '关闭位移与脉冲特效，立即显示对话文本')
          Blank()
          Toggle({ type: ToggleType.Switch, isOn: this.reduceMotion })
            .selectedColor($r('app.color.brand_solid'))
            .onChange((isOn: boolean) => this.onToggleReduceMotion(isOn))
        }
        .width('100%')
        .padding(14)
        .backgroundColor($r('app.color.vn_box_bg'))
        .borderRadius(18)
        .border({ width: 1, color: $r('app.color.vn_box_border') })

        Column({ space: 10 }) {
          this.sectionTitle('字号缩放 · TEXT SIZE', '调节对话与界面字号（1.0 / 1.2 / 1.5）')
          Row({ space: 8 }) {
            ForEach([1, 1.2, 1.5], (value: number) => {
              Text(value === 1 ? '标准' : (value === 1.2 ? '大' : '特大'))
                .fontSize(12.5 * this.fs)
                .fontWeight(this.fontScale === value ? FontWeight.Bold : FontWeight.Normal)
                .fontColor(this.fontScale === value ? $r('app.color.on_brand') : $r('app.color.brand_text'))
                .layoutWeight(1)
                .height(34)
                .textAlign(TextAlign.Center)
                .backgroundColor(this.fontScale === value ? $r('app.color.brand_solid') : $r('app.color.chip_bg'))
                .borderRadius(10)
                .onClick(() => this.onFontScale(value))
            }, (value: number) => `${value}`)
          }
          .width('100%')
        }
        .width('100%')
        .padding(14)
        .backgroundColor($r('app.color.vn_box_bg'))
        .borderRadius(18)
        .border({ width: 1, color: $r('app.color.vn_box_border') })
        .alignItems(HorizontalAlign.Start)

        Column({ space: 6 }) {
          Text('引擎与数据')
            .fontSize(13 * this.fs)
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.text_primary'))
          Text(`内容版本 v${this.contentVersion} · 内容校验：${this.validationText}`)
            .fontSize(12 * this.fs)
            .fontColor(this.validationText === '通过' ? $r('app.color.success_text') : $r('app.color.danger_text'))
          Text(`本次进度来源：${this.restoredLabel()}`)
            .fontSize(12 * this.fs)
            .fontColor($r('app.color.text_secondary'))
          Text('纯离线单机运行 · 不请求任何网络或系统权限')
            .fontSize(12 * this.fs)
            .fontColor($r('app.color.text_secondary'))
        }
        .width('100%')
        .padding(14)
        .backgroundColor($r('app.color.vn_box_bg'))
        .borderRadius(18)
        .border({ width: 1, color: $r('app.color.vn_box_border') })
        .alignItems(HorizontalAlign.Start)

        Button('清空本局进度（保留存档槽）')
          .width('100%')
          .height(46)
          .fontSize(14 * this.fs)
          .backgroundColor($r('app.color.vn_box_bg'))
          .fontColor($r('app.color.danger_text'))
          .borderRadius(14)
          .border({ width: 1, color: $r('app.color.danger_soft_border') })
          .onClick(() => this.onClearProgress())

        Blank().height(8)
      }
      .width('100%')
      .padding({ left: 14, right: 14, top: 8, bottom: 16 })
      .alignItems(HorizontalAlign.Start)
    }
    .width('100%')
    .height('100%')
    .scrollBar(BarState.Off)
    .align(Alignment.Top)
  }
}
