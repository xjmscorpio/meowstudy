// components/ConfettiOverlay.ets

interface ParticleData {
  x: number;
  y: number;
  vx: number;
  vy: number;
  size: number;
  rotation: number;
  rotateSpeed: number;
  opacity: number;
  life: number;
  maxLife: number;
  wobble: number;
  wobbleSpeed: number;
  color: string;
  type: 'rect' | 'circle' | 'triangle';
}

interface CannonData {
  x: number;
}

@Component
export struct ConfettiOverlay {
  @Prop show: boolean = false;
  private ctx: CanvasRenderingContext2D = new CanvasRenderingContext2D();
  private particles: ParticleData[] = [];
  private intervalId: number = -1;

  aboutToDisappear(): void {
    this.stopAnimation();
  }

  startAnimation(): void {
    this.stopAnimation();
    this.particles = [];

    const width: number = this.ctx.width || 360;
    const height: number = this.ctx.height || 800;

    const colors: string[] = [
      '#FF6B6B', '#FFD93D', '#6BCB77', '#4D96FF', '#FF8FAB',
      '#C77DFF', '#00C2A8', '#F4A261', '#E76F51'
    ];

    const cannons: CannonData[] = [
      { x: width * 0.2 },
      { x: width * 0.5 },
      { x: width * 0.8 }
    ];

    for (let c = 0; c < cannons.length; c++) {
      const cannon: CannonData = cannons[c];
      for (let i = 0; i < 70; i++) {
        const angle: number = -Math.PI / 2 + (Math.random() - 0.5) * 1.8;
        const speed: number = 10 + Math.random() * 8;
        const typeRandom: number = Math.random();
        let type: 'rect' | 'circle' | 'triangle' = 'rect';
        if (typeRandom > 0.7) type = 'triangle';
        if (typeRandom > 0.9) type = 'circle';

        const particle: ParticleData = {
          x: cannon.x + (Math.random() - 0.5) * 20,
          y: height - 40,
          vx: Math.cos(angle) * speed,
          vy: Math.sin(angle) * speed,
          size: 6 + Math.random() * 10,
          rotation: Math.random() * 360,
          rotateSpeed: (Math.random() - 0.5) * 16,
          opacity: 1,
          life: 70 + Math.random() * 30,
          maxLife: 100,
          wobble: Math.random() * Math.PI * 2,
          wobbleSpeed: 0.05 + Math.random() * 0.08,
          color: colors[Math.floor(Math.random() * colors.length)],
          type: type
        };
        this.particles.push(particle);
      }
    }

    setTimeout(() => {
      this.intervalId = setInterval(() => {
        this.draw();
        if (this.particles.length <= 0) {
          this.stopAnimation();
        }
      }, 16);
    }, 500);
  }

  draw(): void {
    const width: number = this.ctx.width || 360;
    const height: number = this.ctx.height || 800;

    this.ctx.clearRect(0, 0, width, height);

    const aliveParticles: ParticleData[] = [];

    for (let i = 0; i < this.particles.length; i++) {
      const p: ParticleData = this.particles[i];
      p.life--;
      if (p.life <= 0) continue;

      p.vx *= 0.985;
      p.vy *= 0.985;
      p.vy += 0.22;
      p.wobble += p.wobbleSpeed;
      p.x += p.vx + Math.sin(p.wobble) * 0.5;
      p.y += p.vy;
      p.rotation += p.rotateSpeed;
      p.opacity = Math.max(p.life / p.maxLife, 0);

      this.ctx.save();
      this.ctx.translate(p.x, p.y);
      this.ctx.rotate(p.rotation * Math.PI / 180);

      if (p.type === 'rect') {
        this.ctx.scale(1, Math.sin(p.rotation * Math.PI / 180));
      }

      this.ctx.globalAlpha = p.opacity;
      this.ctx.fillStyle = p.color;

      if (p.type === 'circle') {
        this.ctx.beginPath();
        this.ctx.arc(0, 0, p.size / 2, 0, Math.PI * 2);
        this.ctx.fill();
      } else if (p.type === 'triangle') {
        this.ctx.beginPath();
        this.ctx.moveTo(0, -p.size / 2);
        this.ctx.lineTo(-p.size / 2, p.size / 2);
        this.ctx.lineTo(p.size / 2, p.size / 2);
        this.ctx.closePath();
        this.ctx.fill();
      } else {
        this.ctx.fillRect(-p.size / 2, -p.size / 5, p.size, p.size / 2.5);
      }

      this.ctx.restore();
      aliveParticles.push(p);
    }

    this.particles = aliveParticles;
  }

  stopAnimation(): void {
    if (this.intervalId !== -1) {
      clearInterval(this.intervalId);
      this.intervalId = -1;
    }
    this.particles = [];
    this.ctx.clearRect(0, 0, this.ctx.width || 360, this.ctx.height || 800);
  }

  build() {
    if (this.show) {
      Stack() {
        Canvas(this.ctx)
          .width('100%')
          .height('100%')
          .onReady(() => { this.startAnimation(); })
      }
      .width('100%')
      .height('100%')
      .hitTestBehavior(HitTestMode.Transparent)
      .zIndex(100)
    }
  }
}