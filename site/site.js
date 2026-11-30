const reduce=matchMedia('(prefers-reduced-motion: reduce)').matches;
const $=id=>document.getElementById(id);
const store=(k,v)=>{try{if(v===undefined)return localStorage.getItem(k);if(v===null)localStorage.removeItem(k);else localStorage.setItem(k,v)}catch(e){return null}};

/* theme: same setting and same wipe as kenwu.is-a.dev. Follows the system until the visitor picks one */
const mq=matchMedia('(prefers-color-scheme: dark)'),sysTheme=()=>mq.matches?'dark':'light';
function setTheme(t){const d=t==='dark';document.documentElement.dataset.theme=t;
  $('theme').innerHTML=d?'<b aria-hidden="true">陽</b>LIGHT':'<b aria-hidden="true">陰</b>DARK';$('theme').title=d?'Switch to light mode':'Switch to dark mode'}
setTheme(document.documentElement.dataset.theme);
mq.addEventListener('change',()=>{if(!store('kw-theme'))setTheme(sysTheme())});
$('theme').onclick=()=>{const next=document.documentElement.dataset.theme==='dark'?'light':'dark';store('kw-theme',next===sysTheme()?null:next);
  if(reduce)return setTheme(next);wipe(()=>setTheme(next))};
function wipe(mid){const w=$('wipe'),[r,k,l]=w.children,sk=' skewX(-22deg)',x=v=>({transform:`translateX(${v})`+sk});
  w.classList.add('go');
  r.animate([x('-110%'),x('0')],{duration:280,easing:'cubic-bezier(.6,0,.9,.5)',fill:'forwards'}).finished.then(()=>{mid();
    r.animate([x('0'),x('115%')],{duration:420,easing:'cubic-bezier(.15,.7,.3,1)',fill:'forwards'});
    k.animate([x('-150%'),x('1300%')],{duration:520,delay:40,easing:'cubic-bezier(.3,.6,.4,1)',fill:'forwards'});
    l.animate([x('-400%'),x('4200%')],{duration:560,delay:90,easing:'cubic-bezier(.3,.6,.4,1)',fill:'forwards'}).finished.then(()=>{w.classList.remove('go');[r,k,l].forEach(e=>e.getAnimations().forEach(a=>a.cancel()))})})}

/* WebGL particle kanji, in the red block of the index */
function particles(blk){
  const cvs=$('gl'),gl=cvs.getContext('webgl',{alpha:true,premultipliedAlpha:false,antialias:false});
  if(!gl){blk.insertAdjacentHTML('beforeend',`<div class="bigk">${blk.dataset.k}</div>`);return ()=>{}}
  const N=6500;let W,H,CX,CY,SC;
  const vs=`attribute vec4 a;uniform float u;varying float c;varying float d;void main(){gl_Position=vec4(a.xy,0.,1.);gl_PointSize=a.z*u;c=a.w;d=a.z;}`;
  const fs=`precision mediump float;uniform vec3 ki;uniform vec3 kr;uniform float ka;varying float c;varying float d;void main(){float r=length(gl_PointCoord-.5);if(r>.5)discard;float s=smoothstep(.5,.15,r);
    vec3 k=c>.5?kr:ki;gl_FragColor=vec4(k,s*(c>.5?.9:(.18+.22*(d-1.))*ka));}`;
  const sh=(t,src)=>{const s=gl.createShader(t);gl.shaderSource(s,src);gl.compileShader(s);return s};
  const pr=gl.createProgram();gl.attachShader(pr,sh(gl.VERTEX_SHADER,vs));gl.attachShader(pr,sh(gl.FRAGMENT_SHADER,fs));gl.linkProgram(pr);gl.useProgram(pr);
  const buf=gl.createBuffer();gl.bindBuffer(gl.ARRAY_BUFFER,buf);const loc=gl.getAttribLocation(pr,'a');gl.enableVertexAttribArray(loc);gl.vertexAttribPointer(loc,4,gl.FLOAT,false,0,0);
  const uLoc=gl.getUniformLocation(pr,'u'),kiLoc=gl.getUniformLocation(pr,'ki'),krLoc=gl.getUniformLocation(pr,'kr'),kaLoc=gl.getUniformLocation(pr,'ka');
  gl.uniform3f(kiLoc,1,1,1);gl.uniform3f(krLoc,.04,.04,.043);gl.uniform1f(kaLoc,2.4);gl.enable(gl.BLEND);gl.blendFunc(gl.SRC_ALPHA,gl.ONE_MINUS_SRC_ALPHA);
  const P=new Float32Array(N*3),T=new Float32Array(N*3),SP=new Float32Array(N),RED=new Float32Array(N),O=new Float32Array(N*4),out=new Float32Array(N*4);
  for(let i=0;i<N;i++){const u=Math.random()*2-1,th=Math.random()*6.283,r=2.2+Math.random()*2.5,q=Math.sqrt(1-u*u);
    P[i*3]=r*q*Math.cos(th);P[i*3+1]=r*u;P[i*3+2]=r*q*Math.sin(th);T.set(P.subarray(i*3,i*3+3),i*3);SP[i]=.035+Math.random()*.08;RED[i]=Math.random()<.07?1:0}
  const cache={};
  function sample(ch){if(cache[ch])return cache[ch];const S=240,c=document.createElement('canvas');c.width=c.height=S;const x=c.getContext('2d');
    x.fillStyle='#000';x.textAlign='center';x.textBaseline='middle';x.font=`800 ${S*.9}px "Shippori Mincho","Hiragino Mincho ProN",serif`;x.fillText(ch,S/2,S/2+S*.03);
    const d=x.getImageData(0,0,S,S).data,pts=[];for(let y=0;y<S;y+=1)for(let k=0;k<S;k+=1)if(d[(y*S+k)*4+3]>140)pts.push(k,y);
    const res=new Float32Array(N*3),m=pts.length/2;for(let i=0;i<N;i++){const j=(Math.random()*m|0)*2;
      res[i*3]=(pts[j]+Math.random()-.5-S/2)/(S/2);res[i*3+1]=(pts[j+1]+Math.random()-.5-S/2)/(S/2);res[i*3+2]=(Math.random()-.5)*.3}
    return cache[ch]=res}
  let cur,mx=-1e4,my=-1e4,nx=0,ny=0,yaw=0,pitch=0,raf=0,seen=false;const t0=performance.now();
  addEventListener('pointermove',e=>{const r=cvs.getBoundingClientRect();mx=e.clientX-r.left;my=e.clientY-r.top;nx=e.clientX/innerWidth*2-1;ny=e.clientY/innerHeight*2-1});
  document.documentElement.addEventListener('pointerleave',()=>{mx=my=-1e4;nx=ny=0});
  function morph(ch){if(ch===cur)return;cur=ch;T.set(sample(ch));if(reduce)P.set(T)}
  /* 430x448 and 185 are the block and the kanji radius of the portfolio */
  function resize(){const dpr=Math.min(devicePixelRatio||1,2);W=blk.clientWidth;H=blk.clientHeight;CX=W/2;CY=H/2;SC=185*Math.min(W/430,H/448);
    cvs.width=Math.round(W*dpr);cvs.height=Math.round(H*dpr);gl.viewport(0,0,cvs.width,cvs.height);gl.uniform1f(uLoc,dpr*SC/205)}
  function frame(now){const t=(now-t0)/1000;
    const ty=reduce?.25:Math.sin(t*.32)*.38+nx*.55,tp=reduce?-.08:Math.cos(t*.23)*.12+ny*.28;yaw+=(ty-yaw)*.06;pitch+=(tp-pitch)*.06;
    const cy=Math.cos(yaw),sy=Math.sin(yaw),cx=Math.cos(pitch),sx=Math.sin(pitch);
    for(let i=0;i<N;i++){const k=i*3,q=i*4;
      P[k]+=(T[k]-P[k])*SP[i];P[k+1]+=(T[k+1]-P[k+1])*SP[i];P[k+2]+=(T[k+2]-P[k+2])*SP[i];
      const x=P[k],y=P[k+1],z=P[k+2],x1=x*cy+z*sy,z1=-x*sy+z*cy,y1=y*cx-z1*sx,z2=y*sx+z1*cx,f=3.4/(3.4+z2);
      const px=CX+x1*SC*f,py=CY+y1*SC*f;
      let ox=O[q],oy=O[q+1],vx=O[q+2],vy=O[q+3];
      const dx=px+ox-mx,dy=py+oy-my,d2=dx*dx+dy*dy;
      if(d2<8100&&!reduce){const d=Math.sqrt(d2)||1,p=(1-d/90)*2.4;vx+=dx/d*p;vy+=dy/d*p}
      vx=(vx-ox*.045)*.86;vy=(vy-oy*.045)*.86;ox+=vx;oy+=vy;O[q]=ox;O[q+1]=oy;O[q+2]=vx;O[q+3]=vy;
      out[q]=(px+ox)/W*2-1;out[q+1]=1-(py+oy)/H*2;out[q+2]=1.15+f*1.35;out[q+3]=RED[i]}
    gl.clearColor(0,0,0,0);gl.clear(gl.COLOR_BUFFER_BIT);gl.bufferData(gl.ARRAY_BUFFER,out,gl.DYNAMIC_DRAW);gl.drawArrays(gl.POINTS,0,N);
    raf=requestAnimationFrame(frame)}
  function run(){cancelAnimationFrame(raf);if(seen&&!document.hidden)raf=requestAnimationFrame(frame)}
  new ResizeObserver(resize).observe(blk);resize();
  new IntersectionObserver(([e])=>{seen=e.isIntersecting;run()}).observe(blk);
  document.addEventListener('visibilitychange',run);
  return morph}

const blk=$('blk');
if(blk){const morph=particles(blk),home=blk.dataset.k,rows=[...document.querySelectorAll('.post')];let idle;
  const on=e=>{const r=e.target.closest('.post');if(r){clearTimeout(idle);morph(r.dataset.k)}};
  const off=e=>{if(e.relatedTarget?.closest?.('.post'))return;clearTimeout(idle);idle=setTimeout(()=>morph(home),700)};
  for(const t of ['pointerover','focusin'])document.querySelector('main').addEventListener(t,on);
  for(const t of ['pointerout','focusout'])document.querySelector('main').addEventListener(t,off);
  const chars=home+rows.map(r=>r.dataset.k).join('');
  Promise.race([document.fonts.load('800 200px "Shippori Mincho"',chars),new Promise(r=>setTimeout(r,2500))]).catch(()=>{}).then(()=>morph(home))}

/* search and filters. The URL holds the state, so a filtered list can be shared and Back returns to it */
const find=$('find');
if(find){const rows=[...document.querySelectorAll('.post')],q=find.elements.q,buttons=[...find.querySelectorAll('.f button')];
  const norm=s=>s.normalize('NFKD').replace(/\p{M}/gu,'').toLowerCase();
  const groupOf=b=>b.dataset.kind?'kind':'topic',pressed=g=>buttons.find(b=>groupOf(b)===g&&b.ariaPressed==='true')?.dataset[g]??'';
  const items=rows.map(el=>({el,kind:el.closest('section').id.slice(0,-1),topics:el.dataset.topics.split(' '),text:norm(el.textContent+' '+el.dataset.words)}));
  const sections=[...document.querySelectorAll('section')].map(el=>({el,count:el.querySelector('.label span')}));
  function press(g,value){for(const b of buttons)if(groupOf(b)===g)b.ariaPressed=String(b.dataset[g]===value)}
  function apply(){const state={q:q.value.trim(),kind:pressed('kind'),topic:pressed('topic')},words=norm(state.q).split(/\s+/),active=Object.values(state).some(Boolean);
    let n=0;for(const it of items){const ok=(!state.kind||it.kind===state.kind)&&(!state.topic||it.topics.includes(state.topic))&&words.every(w=>it.text.includes(w));it.el.hidden=!ok;n+=ok}
    for(const s of sections){const k=s.el.querySelectorAll('.post:not([hidden])').length;s.count.textContent=k;s.el.hidden=!k}
    $('none').hidden=n>0;$('shown').textContent=active?`${n} / ${items.length}`:'';find.querySelector('[type=reset]').hidden=!active;
    const u=new URL(location);for(const [k,v] of Object.entries(state))v?u.searchParams.set(k,v):u.searchParams.delete(k);history.replaceState(null,'',u)}
  /* a hidden row would replay its entrance when it comes back */
  function change(){for(const r of rows)r.classList.remove('rise');apply()}
  find.addEventListener('click',e=>{const b=e.target.closest('.f button');if(!b)return;const g=groupOf(b);press(g,b.ariaPressed==='true'?'':b.dataset[g]);change()});
  q.addEventListener('input',change);
  find.addEventListener('submit',e=>e.preventDefault());
  find.addEventListener('reset',e=>{e.preventDefault();q.value='';press('kind','');press('topic','');change();q.focus()});
  const p=new URLSearchParams(location.search);q.value=p.get('q')??'';press('kind',p.get('kind'));press('topic',p.get('topic'));apply()}
