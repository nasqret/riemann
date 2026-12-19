// A numerical illustration only. Euler–Maclaurin with tail starting at 18,
// through B_12. Sample -4 ≤ Re s ≤ 4 and -10 ≤ Im s ≤ 10.
// Heights are min(log(1+|ζ|), log(13)). Never evaluate ζ at the pole.
(() => {
  const canvas = document.getElementById('surface');
  const g = canvas.getContext('2d');
  const initial = 0.58, N = 120, width = 660, height = 484;
  let angle = initial, last = null, frame;
  const logs = Array.from({length: 19}, (_,i) => Math.log(i || 1));
  function magnitude(x,y) {
    if (x === 1 && y === 0) return Infinity;
    let a = 0, b = 0;
    for (let n=1; n<18; n++) {
      const t = -y*logs[n], r = Math.exp(-x*logs[n]);
      a += r*Math.cos(t); b += r*Math.sin(t);
    }
    const r = Math.exp(-x*logs[18]);
    const re = r*Math.cos(-y*logs[18]), im = r*Math.sin(-y*logs[18]);
    const d = (x-1)**2 + y*y;
    let u = .5+18*(x-1)/d, v = -18*y/d;
    let p=1, q=0;
    const c = [1/12,-1/720,1/30240,-1/1209600,1/47900160,-691/1307674368000];
    for(let j=0;j<11;j++) {
      const m = (p*(x+j)-q*y)/18;
      q = (q*(x+j)+p*y)/18; p = m;
      if(j%2===0) { u+=p*c[j/2]; v+=q*c[j/2]; }
    }
    return Math.hypot(a+re*u-im*v,b+im*u+re*v);
  }
  const mesh = Array.from({length:N+1},(_,i)=> Array.from({length:N+1},(_,j)=>{
    const x=8*i/N-4, y=20*j/N-10;
    return Math.min(1, Math.log1p(magnitude(x,y))/Math.log(13));
  }));
  function render() {
    const dpr = Math.min(3, Math.max(1.7,window.devicePixelRatio || 1));
    canvas.width = width*dpr; canvas.height = height*dpr;
    g.scale(dpr,dpr);
    const c=Math.cos(angle), s=Math.sin(angle);
    const at = (u,v,z=0)=>[330+208*c*u-214*s*v,344-85*s*u-88*c*v-254*z];
    function line(a,b,color,stroke=.75,dash=[]) {
      g.beginPath(); g.setLineDash(dash); g.moveTo(...a); g.lineTo(...b);
      g.strokeStyle=color; g.lineWidth=stroke; g.stroke();g.setLineDash([]);
    }
    function label(str,x,y,size,color,italic=false,align='center') {
      g.textAlign=align;g.fillStyle=color;
      g.font = italic?'italic '+size+'px "Source Serif", Georgia, serif':size+'px "IBM Plex Mono", monospace';
      g.fillText(str,x,y);
    }
    const ink='#536183', faint='#b8c5e1';
    for(let i=-6;i<=6;i++){
      line(at(i/5,-1.2),at(i/5,1.2),'#ccd5e5',.7,[1,3]);
      line(at(-1.2,i/5),at(1.2,i/5),'#ccd5e5',.7,[1,3]);
    }
    line(at(-1.35,0),at(1.35,0),faint,1,[4,3]);
    line(at(0,-1.4),at(0,1.4),faint,1,[4,3]);
    const P = mesh.map((row,i)=>row.map((z,j)=>at(i*2/N-1,j*2/N-1,z)));
    // Back-to-front painter order for the orthographic projection.
    for(let u=0;u<N;u++)for(let v=0;v<N;v++){
      const i = s>0?N-1-u:u,j=c>0?N-1-v:v;
      const z=mesh[i][j], light=Math.min(1,Math.max(0,.27+5*(mesh[i+1][j]-mesh[i][j])+z*.38));
      const A=P[i][j], B=P[i+1][j], C=P[i+1][j+1], D=P[i][j+1];
      g.beginPath();g.moveTo(...A);g.lineTo(...B);g.lineTo(...C);g.lineTo(...D);g.closePath();
      g.fillStyle='rgb('+(250-light*44)+','+(251-light*30)+',255)';g.fill();
      g.lineWidth=.68;g.strokeStyle='rgba(25,65,215,'+(.56+.36*light)+')';g.stroke();
    }
    // Place axis labels just outside the front edges.
    const us=s>=0?-1:1, vs=c>=0?-1:1;
    const re = at(0,vs*1.25), im=at(us*1.26,0);
    label('Re(s)',re[0],re[1]+15,19,ink,true);
    label('Im(s)',im[0],im[1]+15,19,ink,true);
    for(const i of [-.8,.8]){
      const [x,y]=at(i,1.08*vs);
      label(i<0?'−3.2':'3.2',x,y+12,11,ink);
      const [w,h]=at(1.1*us,i);
      label(i<0?'−8':'8',w,h+10,11,ink);
    }
    const peak=at(.25,0,1);
    line(peak,[peak[0]+37,peak[1]-36],ink,.85);
    line([peak[0]+37,peak[1]-36],[peak[0]+70,peak[1]-36],ink,.85);
    g.beginPath();g.arc(...peak,5,0,Math.PI*2);g.fillStyle='#e85734';g.fill();g.lineWidth=2;g.strokeStyle='#fcfbf7';g.stroke();
    label('s = 1',peak[0]+78,peak[1]-30,20,'#1c2438',true,'left');
    label('POLE',peak[0]+80,peak[1]-12,10,ink,false,'left');
  }
  function draw(){cancelAnimationFrame(frame);frame=requestAnimationFrame(render)}
  canvas.addEventListener('pointerdown',e=>{canvas.setPointerCapture(e.pointerId);last=e.clientX});
  canvas.addEventListener('pointermove',e=>{
    if(last===null)return;
    angle+=(e.clientX-last)*4/canvas.clientWidth;last=e.clientX;draw();
  });
  canvas.addEventListener('lostpointercapture',()=>{last=null});
  canvas.addEventListener('keydown',e=>{
    if(!['ArrowLeft','ArrowRight','Home'].includes(e.key))return;
    e.preventDefault();angle=e.key==='Home'?initial:angle+(e.key==='ArrowRight'?.2:-.2);draw();
  });
  document.querySelector('.reset').onclick=()=>{angle=initial;draw()};
  window.addEventListener('resize',draw);
  draw(); document.fonts.ready.then(draw);
})();
