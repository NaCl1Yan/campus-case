/**
 * Galgame 全屏视觉背景层：
 * - 根据场景 fx / 界面类型展示对应日系校园悬疑插画或结局 CG；
 * - `'dim'`（旧钟楼等无静态大图时）用 Canvas 实时绘制月夜钟楼阁楼与发光表盘；
 * - `frosted=true` 时叠加柔和半透明遮罩，用于地图/线索板/推理/设置等功能页。
 */
@Component
export struct VnBackdrop {
  @Prop fx: string = 'title';
  @Prop frosted: boolean = false;
  @Prop vignette: boolean = true;

  private settings: RenderingContextSettings = new RenderingContextSettings(true);
  private ctx: CanvasRenderingContext2D = new CanvasRenderingContext2D(this.settings);
  @State wVp: number = 360;
  @State hVp: number = 780;

  private mediaForFx(): Resource | null {
    if (this.fx === 'warm') {
      return $r('app.media.bg_warm');
    }
    if (this.fx === 'cold') {
      return $r('app.media.bg_cold');
    }
    if (this.fx === 'neon') {
      return $r('app.media.bg_neon');
    }
    if (this.fx === 'ending_a') {
      return $r('app.media.cg_ending_a');
    }
    if (this.fx === 'ending_b') {
      return $r('app.media.cg_ending_b');
    }
    if (this.fx === 'dim') {
      return null;
    }
    return $r('app.media.bg_title');
  }

  private drawClocktower(): void {
    const w = this.wVp;
    const h = this.hVp;
    if (w <= 0 || h <= 0) {
      return;
    }
    const ctx = this.ctx;
    ctx.clearRect(0, 0, w, h);

    // 月夜靛蓝渐变底
    const bg = ctx.createLinearGradient(0, 0, 0, h);
    bg.addColorStop(0, '#0D1326');
    bg.addColorStop(0.55, '#19233D');
    bg.addColorStop(1, '#121520');
    ctx.fillStyle = bg;
    ctx.fillRect(0, 0, w, h);

    // 巨大玻璃钟面与柔和月光晕
    const cx = w * 0.52;
    const cy = h * 0.34;
    const radius = Math.min(w, h) * 0.31;

    const glow = ctx.createRadialGradient(cx, cy, radius * 0.15, cx, cy, radius * 1.45);
    glow.addColorStop(0, 'rgba(218, 232, 255, 0.32)');
    glow.addColorStop(0.6, 'rgba(130, 165, 230, 0.12)');
    glow.addColorStop(1, 'rgba(13, 19, 38, 0)');
    ctx.fillStyle = glow;
    ctx.beginPath();
    ctx.arc(cx, cy, radius * 1.45, 0, Math.PI * 2);
    ctx.fill();

    // 钟盘外环与刻度
    ctx.beginPath();
    ctx.arc(cx, cy, radius, 0, Math.PI * 2);
    ctx.fillStyle = 'rgba(230, 240, 255, 0.11)';
    ctx.fill();
    ctx.lineWidth = 3;
    ctx.strokeStyle = 'rgba(210, 224, 250, 0.38)';
    ctx.stroke();

    ctx.beginPath();
    ctx.arc(cx, cy, radius * 0.86, 0, Math.PI * 2);
    ctx.lineWidth = 1.2;
    ctx.strokeStyle = 'rgba(210, 224, 250, 0.25)';
    ctx.stroke();

    for (let i = 0; i < 12; i++) {
      const ang = (i * Math.PI) / 6 - Math.PI / 2;
      const x1 = cx + Math.cos(ang) * radius * 0.78;
      const y1 = cy + Math.sin(ang) * radius * 0.78;
      const x2 = cx + Math.cos(ang) * radius * 0.90;
      const y2 = cy + Math.sin(ang) * radius * 0.90;
      ctx.beginPath();
      ctx.lineWidth = i % 3 === 0 ? 2.5 : 1.2;
      ctx.strokeStyle = 'rgba(238, 244, 255, 0.55)';
      ctx.moveTo(x1, y1);
      ctx.lineTo(x2, y2);
      ctx.stroke();
    }

    // 指针（定格七点）
    const hourAng = (7 * Math.PI) / 6 - Math.PI / 2;
    const minAng = -Math.PI / 2;
    ctx.lineCap = 'round';
    ctx.beginPath();
    ctx.lineWidth = 4;
    ctx.strokeStyle = 'rgba(248, 224, 178, 0.75)';
    ctx.moveTo(cx, cy);
    ctx.lineTo(cx + Math.cos(hourAng) * radius * 0.48, cy + Math.sin(hourAng) * radius * 0.48);
    ctx.stroke();

    ctx.beginPath();
    ctx.lineWidth = 2.5;
    ctx.strokeStyle = 'rgba(235, 242, 255, 0.75)';
    ctx.moveTo(cx, cy);
    ctx.lineTo(cx + Math.cos(minAng) * radius * 0.70, cy + Math.sin(minAng) * radius * 0.70);
    ctx.stroke();

    // 齿轮剪影
    const gx = cx - radius * 0.55;
    const gy = cy + radius * 0.55;
    ctx.beginPath();
    ctx.arc(gx, gy, radius * 0.28, 0, Math.PI * 2);
    ctx.lineWidth = 4;
    ctx.strokeStyle = 'rgba(20, 26, 44, 0.65)';
    ctx.stroke();

    // 阁楼木梁剪影与老式播音台桌面
    ctx.fillStyle = 'rgba(12, 14, 22, 0.85)';
    ctx.beginPath();
    ctx.moveTo(0, h * 0.14);
    ctx.lineTo(w * 0.42, 0);
    ctx.lineTo(0, 0);
    ctx.closePath();
    ctx.fill();

    ctx.beginPath();
    ctx.moveTo(w, h * 0.18);
    ctx.lineTo(w * 0.58, 0);
    ctx.lineTo(w, 0);
    ctx.closePath();
    ctx.fill();

    // 底部播音木桌与复古话筒轮廓
    ctx.fillStyle = '#141722';
    ctx.fillRect(0, h * 0.66, w, h * 0.34);
    ctx.fillStyle = '#232838';
    ctx.fillRect(0, h * 0.66, w, 3);

    // 话筒与收音机暖色指示灯
    const mx = w * 0.48;
    const my = h * 0.66;
    ctx.strokeStyle = '#3B445E';
    ctx.lineWidth = 3;
    ctx.beginPath();
    ctx.moveTo(mx, my);
    ctx.lineTo(mx, my - 56);
    ctx.stroke();

    ctx.fillStyle = '#313950';
    ctx.beginPath();
    ctx.arc(mx, my - 68, 13, 0, Math.PI * 2);
    ctx.fill();

    ctx.fillStyle = 'rgba(244, 184, 96, 0.85)';
    ctx.beginPath();
    ctx.arc(w * 0.24, my + 24, 5, 0, Math.PI * 2);
    ctx.fill();
  }

  build() {
    Stack() {
      if (this.mediaForFx() !== null) {
        Image(this.mediaForFx() as Resource)
          .width('100%')
          .height('100%')
          .objectFit(ImageFit.Cover)
      } else {
        Canvas(this.ctx)
          .width('100%')
          .height('100%')
          .onReady(() => this.drawClocktower())
          .onAreaChange((_old: Area, now: Area) => {
            this.wVp = Number(now.width);
            this.hVp = Number(now.height);
            this.drawClocktower();
          })
      }

      if (this.vignette) {
        Column()
          .width('100%')
          .height('100%')
          .linearGradient({
            angle: 180,
            colors: [
              [$r('app.color.vn_scrim_top'), 0.0],
              ['#00000000', 0.28],
              ['#00000000', 0.62],
              [$r('app.color.vn_scrim_bottom'), 1.0],
            ],
          })
      }

      if (this.frosted) {
        Column()
          .width('100%')
          .height('100%')
          .backgroundColor($r('app.color.page_bg'))
          .opacity(0.84)
      }
    }
    .width('100%')
    .height('100%')
    .hitTestBehavior(HitTestMode.None)
  }
}
