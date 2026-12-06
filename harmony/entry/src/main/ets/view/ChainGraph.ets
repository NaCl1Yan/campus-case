import { common } from '@kit.AbilityKit';

/** 一条规则在证据链图上的表现（a/b 为线索 id，done 表示已成立）。 */
export class RuleEdge {
  a: string;
  b: string;
  label: string;
  done: boolean;

  constructor(a: string, b: string, label: string, done: boolean) {
    this.a = a;
    this.b = b;
    this.label = label;
    this.done = done;
  }
}

/**
 * 证据链图（Canvas）：两条链各三个节点，规则画成连线。
 * 已成立=翠绿发光实线 + 节点点亮；未成立=浅灰虚线。
 */
@Component
export struct ChainGraph {
  @Prop @Watch('onEdgesChange') edges: RuleEdge[] = [];
  @Prop chainBIds: string[] = [];
  @Prop chainAIds: string[] = [];
  @Prop fs: number = 1;
  @Prop @Watch('onEdgesChange') themeKey: number = 0;

  private settings: RenderingContextSettings = new RenderingContextSettings(true);
  private ctx: CanvasRenderingContext2D = new CanvasRenderingContext2D(this.settings);
  @State widthVp: number = 320;
  @State heightVp: number = 130;

  private graphHeight(): number {
    return this.fs > 1.2 ? 102 : 120;
  }

  onEdgesChange(): void {
    this.draw();
  }

  private colorOf(res: Resource): string {
    try {
      const ctx = getContext(this) as common.UIAbilityContext;
      const value: number = ctx.resourceManager.getColorSync(res.id as number);
      const argb: number = value >>> 0;
      const r: number = (argb >> 16) & 0xFF;
      const g: number = (argb >> 8) & 0xFF;
      const b: number = argb & 0xFF;
      const hex = (n: number): string => n.toString(16).padStart(2, '0');
      return `#${hex(r)}${hex(g)}${hex(b)}`;
    } catch (e) {
      return '#9CA3AF';
    }
  }

  private nodeX(index: number, total: number): number {
    const ratio = total <= 1 ? 0.5 : 0.22 + (index * (0.64 / (total - 1)));
    return this.widthVp * ratio;
  }

  private draw(): void {
    const w = this.widthVp;
    if (w <= 0) {
      return;
    }
    const ctx = this.ctx;
    ctx.clearRect(0, 0, w, this.heightVp);

    const cTer = this.colorOf($r('app.color.text_tertiary'));
    const cSuccess = this.colorOf($r('app.color.success_text'));
    const cBorderStrong = this.colorOf($r('app.color.border_strong'));
    const cSurface = this.colorOf($r('app.color.surface'));
    const cBrand = this.colorOf($r('app.color.brand_text'));

    const yB = 34;
    const yA = 92;
    const pos = new Map<string, number[]>();
    this.chainBIds.forEach((id: string, i: number) => {
      pos.set(id, [this.nodeX(i, this.chainBIds.length), yB]);
    });
    this.chainAIds.forEach((id: string, i: number) => {
      pos.set(id, [this.nodeX(i, this.chainAIds.length), yA]);
    });

    ctx.fillStyle = cTer;
    ctx.font = '11vp sans-serif';
    ctx.fillText('行动线', 4, yB + 4);
    ctx.fillText('动机线', 4, yA + 4);

    this.edges.forEach((edge: RuleEdge) => {
      const pa = pos.get(edge.a);
      const pb = pos.get(edge.b);
      if (pa === undefined || pb === undefined) {
        return;
      }
      ctx.save();
      ctx.beginPath();
      ctx.lineWidth = edge.done ? 2.8 : 1.2;
      ctx.strokeStyle = edge.done ? cSuccess : cBorderStrong;
      if (!edge.done) {
        ctx.setLineDash([4, 3]);
      }
      ctx.moveTo(pa[0], pa[1]);
      const midX = (pa[0] + pb[0]) / 2;
      const ctrlY = (pa[1] + pb[1]) / 2 - 16;
      ctx.quadraticCurveTo(midX, ctrlY, pb[0], pb[1]);
      ctx.stroke();
      ctx.restore();

      ctx.fillStyle = edge.done ? cSuccess : cTer;
      ctx.font = '10vp sans-serif';
      ctx.fillText(edge.label, midX - 6, ctrlY - 3);
    });

    const linkedSet = new Set<string>();
    this.edges.forEach((edge: RuleEdge) => {
      if (edge.done) {
        linkedSet.add(edge.a);
        linkedSet.add(edge.b);
      }
    });

    pos.forEach((xy: number[], id: string) => {
      const active = linkedSet.has(id);
      ctx.beginPath();
      ctx.arc(xy[0], xy[1], 13, 0, Math.PI * 2);
      ctx.fillStyle = active ? cSuccess : cSurface;
      ctx.fill();
      ctx.lineWidth = 1.8;
      ctx.strokeStyle = active ? cSuccess : cBrand;
      ctx.stroke();
      ctx.fillStyle = active ? '#FFFFFF' : cBrand;
      ctx.font = '10.5vp sans-serif';
      ctx.fillText(id, xy[0] - 7, xy[1] + 4);
    });
  }

  build() {
    Column({ space: 4 }) {
      Row() {
        Text('证据链')
          .fontSize(10.5 * this.fs)
          .fontWeight(FontWeight.Bold)
          .letterSpacing(0.8)
          .fontColor($r('app.color.brand_text'))
        Blank()
        Text('绿线＝已成立 · 虚线＝待连接')
          .fontSize(10 * this.fs)
          .fontColor($r('app.color.text_tertiary'))
      }
      .width('100%')

      Canvas(this.ctx)
        .width('100%')
        .height(this.graphHeight())
        .onReady(() => this.draw())
        .onAreaChange((_old: Area, now: Area) => {
          this.widthVp = Number(now.width);
          this.heightVp = Number(now.height);
          this.draw();
        })
        .hitTestBehavior(HitTestMode.None)
    }
    .width('100%')
    .padding({ left: 12, right: 12, top: 8, bottom: 6 })
    .backgroundColor($r('app.color.vn_box_bg'))
    .borderRadius(16)
    .border({ width: 1, color: $r('app.color.vn_box_border') })
  }
}
