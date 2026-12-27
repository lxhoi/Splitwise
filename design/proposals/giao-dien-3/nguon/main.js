import * as T from 'three';
import {RoundedBoxGeometry as RB} from 'three/examples/jsm/geometries/RoundedBoxGeometry.js';
import {RoomEnvironment} from 'three/examples/jsm/environments/RoomEnvironment.js';
import {Brush,Evaluator,INTERSECTION} from 'three-bvh-csg';
const C={g:'#1CC29F',d:'#0F8A70',e:'#147965',m:'#ACE4D6',w:'#FFFFFF',k:'#373B3F',o:'#F2600C',l:'#FFB27D',c:'#FBE6C6',n:'#F6D9A6',b:'#8A5A3C'};
const mats={};const mat=(c,o={})=>{const k=c+JSON.stringify(o);return mats[k]??=new T.MeshPhysicalMaterial({color:C[c]??c,roughness:.42,clearcoat:.35,clearcoatRoughness:.35,side:T.DoubleSide,...o})};
const V=(x,y)=>new T.Vector2(x,y),V3=(x,y,z)=>new T.Vector3(x,y,z);
const M=(geo,c,p=[0,0,0],r=[0,0,0],s=1)=>{const m=new T.Mesh(geo,typeof c=='string'?mat(c):c);m.position.set(...p);m.rotation.set(...r);if(Array.isArray(s))m.scale.set(...s);else m.scale.setScalar(s);m.castShadow=m.receiveShadow=true;return m};
const box=(w,h,d,r,c,p,rot)=>M(new RB(w,h,d,6,Math.min(r,w/2,h/2,d/2)),c,p,rot);
const cyl=(a,b,h,c,p,r)=>M(new T.CylinderGeometry(a,b,h,64),c,p,r);
const sph=(r,c,p,s)=>M(new T.SphereGeometry(r,48,32),c,p,[0,0,0],s);
const tor=(R,r,c,p,rot,arc=Math.PI*2)=>M(new T.TorusGeometry(R,r,24,72,arc),c,p,rot);
const lathe=(pts,c,p)=>M(new T.LatheGeometry(pts.map(a=>V(...a)),72),c,p);
const turned=(pts,c,p)=>M(new T.LatheGeometry(new T.SplineCurve(pts.map(a=>V(...a))).getPoints(70),96),c,p);
const tube=(pts,r,c,p)=>M(new T.TubeGeometry(new T.CatmullRomCurve3(pts.map(a=>V3(...a))),64,r,16),c,p);
const cap=(r,l,c,p,rot,s)=>M(new T.CapsuleGeometry(r,l,16,32),c,p,rot,s??1);
const shape=f=>{const s=new T.Shape();f(s);return s};
const ext=(s,d,c,p,rot,b=.06)=>{const g=new T.ExtrudeGeometry(s,{depth:d,bevelEnabled:b>0,bevelSize:b,bevelThickness:b,bevelSegments:8,curveSegments:32});g.translate(0,0,-d/2);return M(g,c,p,rot)};
const poly=a=>shape(s=>{a.forEach((q,i)=>i?s.lineTo(...q):s.moveTo(...q));s.closePath()});
const rr=(x,y,w,h,r)=>shape(s=>{s.moveTo(x+r,y);s.lineTo(x+w-r,y);s.absarc(x+w-r,y+r,r,-Math.PI/2,0);s.lineTo(x+w,y+h-r);s.absarc(x+w-r,y+h-r,r,0,Math.PI/2);s.lineTo(x+r,y+h);s.absarc(x+r,y+h-r,r,Math.PI/2,Math.PI);s.lineTo(x,y+r);s.absarc(x+r,y+r,r,Math.PI,Math.PI*1.5)});
const G=(...a)=>{const g=new T.Group();a.flat().forEach(x=>g.add(x));return g};
const bow=(y,z,s,c)=>[tor(.2*s,.075*s,c,[-.2*s,y,z],[.3,.5,.5]),tor(.2*s,.075*s,c,[.2*s,y,z],[.3,-.5,-.5]),sph(.1*s,c,[0,y-.06*s,z])];
const I={
 suitcase(){const b=[box(1.55,1.8,.78,.26,'g',[0,0,0])];
  for(const x of [-.46,-.23,0,.23,.46])b.push(box(.07,1.5,.06,.03,'d',[x,0,.385]));
  b.push(box(.2,1.84,.82,.08,'m',[-.36,0,0]),box(.2,1.84,.82,.08,'m',[.36,0,0]));
  b.push(box(.3,.2,.1,.05,'w',[-.36,.1,.42]),box(.3,.2,.1,.05,'w',[.36,.1,.42]));
  b.push(tube([[-.3,.86,0],[-.3,1.22,0],[-.22,1.3,0],[.22,1.3,0],[.3,1.22,0],[.3,.86,0]],.065,'k'));
  for(const x of [-.5,.5])b.push(cyl(.13,.13,.2,'k',[x,-.96,.2],[0,0,Math.PI/2]),cyl(.13,.13,.2,'k',[x,-.96,-.2],[0,0,Math.PI/2]));
  b.push(cyl(.2,.2,.1,'o',[0,-.35,.42],[Math.PI/2,0,0]));return G(b)},
 house(){const prism=poly([[-1.12,0],[1.12,0],[0,.92]]);
  return G(box(1.6,1.15,1.2,.1,'c',[0,-.4,0]),ext(prism,1.35,'g',[0,.16,0],[0,0,0],.08),box(.28,.6,.28,.06,'m',[.52,.72,-.1]),box(.42,.72,.1,.06,'o',[-.32,-.6,.6]),sph(.045,'w',[-.2,-.6,.67]),box(.48,.44,.08,.05,'d',[.38,-.42,.6]),box(.05,.44,.1,.02,'w',[.38,-.42,.62]),box(.48,.05,.1,.02,'w',[.38,-.42,.62]),cyl(.15,.15,.08,'w',[0,.5,.76],[Math.PI/2,0,0]),box(2.1,.12,1.6,.06,'m',[0,-1.02,0]))},
 bowl(){const b=[lathe([[.001,-.8],[.42,-.8],[.45,-.66],[.75,-.5],[1.02,-.12],[1.12,.22],[1.05,.24],[.95,-.05],[.7,-.35],[.001,-.45]],'g'),tor(1.085,.05,'m',[0,.22,0],[Math.PI/2,0,0]),cyl(.98,.9,.1,'n',[0,.06,0])];
  for(let i=0;i<9;i++)b.push(tor(.2+.07*i,.05,'c',[-.12+.03*(i%3),.13+.012*(8-i),.1],[Math.PI/2+.08*Math.sin(i*2),.09*Math.cos(i*3),0]));
  b.push(sph(.33,'w',[.5,.24,.3],[1,.5,1]),sph(.17,'o',[.5,.36,.32],[1,.6,1]));
  b.push(box(.34,.05,.5,.02,'d',[-.55,.3,-.25],[.5,.6,.3]),box(.34,.05,.5,.02,'e',[-.35,.36,-.4],[.8,.3,.2]));
  b.push(cyl(.045,.06,2.1,'k',[.38,.85,-.35],[.45,0,-.75]),cyl(.045,.06,2.1,'k',[.18,.9,-.5],[.45,0,-.68]));return G(b)},
 coffee(){return G(cyl(.72,.52,1.5,'w',[0,-.15,0]),cyl(.695,.59,.72,'g',[0,-.13,0],[0,0,0]).translateY(0),M(new T.CylinderGeometry(.7,.6,.62,64),'g',[0,-.12,0],[0,0,0],1.02),cyl(.78,.78,.14,'k',[0,.66,0]),cyl(.6,.68,.2,'k',[0,.8,0]),cap(.05,.16,'w',[0,.91,.36],[0,0,Math.PI/2],[1,1,.6]))},
 basket(){const b=[];const f=(s,z)=>{for(let i=-3;i<=3;i++)b.push(box(.12,.86,.07,.03,'g',[i*.27*1,-.42,z],[z>0?.12:-.12,0,-i*.03]))};f(1,.58);f(-1,-.58);
  for(const x of [-1,1])for(let i=-1;i<=1;i++)b.push(box(.07,.86,.12,.03,'g',[x*.95,-.42,i*.34],[0,0,-x*.12]));
  b.push(box(1.75,.1,1.1,.04,'d',[0,-.85,0]),box(1.8,.86,.03,.01,'e',[0,-.42,.5]),box(2.12,.16,.12,.06,'g',[0,.05,.64]),box(2.12,.16,.12,.06,'g',[0,.05,-.64]),box(.12,.16,1.3,.06,'g',[-1.02,.05,0]),box(.12,.16,1.3,.06,'g',[1.02,.05,0]));
  b.push(cyl(.2,.22,.9,'m',[-.55,.35,-.15]),cyl(.08,.16,.25,'m',[-.55,.92,-.15]),cyl(.1,.1,.12,'o',[-.55,1.08,-.15]),box(.43,.3,.43,.1,'w',[-.55,.35,-.15]),sph(.32,'o',[.0,.24,.25]),cyl(.02,.02,.1,'e',[.0,.57,.25]),cap(.17,.95,'l',[.55,.5,-.1],[0,0,-.4]));
  for(let i=0;i<3;i++)b.push(box(.2,.04,.06,.02,'c',[.42+.1*i,.4+.24*i,.06],[0,0,.3]));
  return G(b)},
 scooter(){const body=shape(s=>{s.moveTo(-1.05,-.12);s.quadraticCurveTo(-1.1,.34,-.75,.36);s.lineTo(-.15,.34);s.quadraticCurveTo(-.05,-.3,.12,-.36);s.lineTo(.42,-.36);s.quadraticCurveTo(.52,.2,.56,.72);s.lineTo(.78,.72);s.quadraticCurveTo(.86,.1,.78,-.52);s.lineTo(-.4,-.6);s.quadraticCurveTo(-.55,-.1,-1.05,-.12)});
  const w=x=>[tor(.3,.13,'k',[x,-.72,0]),cyl(.2,.2,.16,'w',[x,-.72,0],[Math.PI/2,0,0]),cyl(.08,.08,.2,'d',[x,-.72,0],[Math.PI/2,0,0])];
  return G(ext(body,.42,'g',[0,0,0],[0,0,0],.07),w(-.75),w(.82),box(.95,.17,.5,.08,'k',[-.52,.47,0]),cyl(.05,.05,.7,'k',[.72,1.0,0],[0,0,.12]),cyl(.05,.05,.95,'k',[.68,1.28,0],[Math.PI/2,0,0]),cyl(.075,.075,.22,'o',[.68,1.28,.42],[Math.PI/2,0,0]),cyl(.075,.075,.22,'o',[.68,1.28,-.42],[Math.PI/2,0,0]),sph(.17,'c',[.86,.86,0]),ext(shape(s=>{s.absarc(0,0,.46,.25,Math.PI*.85);s.absarc(0,0,.36,Math.PI*.85,.25,true)}),.3,'m',[.82,-.72,0],[0,0,0],.03),box(.52,.46,.52,.09,'o',[-.92,.78,0]),box(.54,.07,.54,.03,'c',[-.92,.84,0]))},
 key(){const ring=shape(s=>{s.absarc(0,0,.62,0,Math.PI*2)});const h=new T.Path();h.absarc(0,.2,.2,0,Math.PI*2,true);ring.holes.push(h);
  const bl=poly([[-.16,-.5],[-.16,-1.75],[0,-1.92],[.16,-1.75],[.16,-1.6],[.4,-1.6],[.4,-1.36],[.16,-1.36],[.16,-1.2],[.34,-1.2],[.34,-.98],[.16,-.98],[.16,-.5]]);
  const k=G(ext(ring,.16,'g',[0,0,0]),ext(bl,.12,'g',[0,0,0],[0,0,0],.05),ext(shape(s=>s.absarc(0,-.02,.42,Math.PI*1.12,Math.PI*1.88)),.24,'d',[0,0,0],[0,0,0],.01));k.position.set(-.3,.62,0);k.rotation.z=.55;
  const tag=ext(rr(-.36,-1.15,.72,1.15,.16),.1,'o',[-.42,.62,-.2],[0,0,-.5]);
  return G(k,tag,tor(.3,.045,'k',[-.34,.88,-.06],[.2,.5,0]),cyl(.15,.15,.16,'c',[-.78,-.05,-.2],[Math.PI/2,0,0]))},
 mountain(){const cone=(r,h,c,p,s=5)=>{const g=new T.ConeGeometry(r,h,s);const m=M(g,mat(c,{flatShading:true}),p,[0,.5,0]);return m};
  const snow=(r,h,p,k)=>cone(r*k*1.05,h*k*1.03,'w',[p[0],p[1]+h/2-h*k/2+.02,p[2]]);
  return G(sph(.34,'o',[.72,.9,-.7]),cone(1.05,1.9,'g',[-.35,.05,0]),snow(1.05,1.9,[-.35,.05,0],.34),cone(.78,1.25,'d',[.62,-.27,.25]),snow(.78,1.25,[.62,-.27,.25],.32),cyl(1.45,1.45,.16,'m',[0,-.95,0]),cone(.2,.5,'e',[-.95,-.6,.75],8),cone(.16,.4,'e',[-.65,-.67,.95],8))},
 receipt(){const p=[];p.push([-.68,1.05],[-.68,-1]);for(let i=0;i<=6;i++)p.push([-.68+1.36*(i+.5)/7,-.84],[-.68+1.36*(i+1)/7,-1]);p.push([.68,1.05]);
  return G(ext(poly(p),.08,'w',[0,0,0],[0,0,0],.03),box(.9,.2,.06,.03,'g',[0,.72,.08]),...[.38,.12,-.14].flatMap((y,i)=>[box(.5,.09,.05,.02,'m',[-.2,y,.08]),box(.22,.09,.05,.02,'k',[.34,y,.08])]),box(.9,.04,.05,.02,'m',[0,-.34,.08]),box(.4,.14,.06,.03,'o',[.25,-.56,.08]),ext(poly(p),.08,'m',[.17,-.05,-.22],[0,0,-.12],.03))},
 cash(){const n=(y,r,c='g')=>box(2.05,.13,1.08,.05,c,[0,y,0],[0,r,0]);
  return G(n(-.5,.05,'d'),n(-.35,-.04),n(-.2,.03,'d'),n(-.05,-.02),n(.1,.0),box(.42,.72,1.14,.04,'c',[0,-.2,0]),cyl(.26,.26,.04,'m',[-.62,.18,0]),cyl(.26,.26,.04,'m',[.62,.18,0]),...[0,1,2].map(i=>G(cyl(.42,.42,.13,i%2?'l':'o',[.98,-.5+.15*i,.72]))),(()=>{const c=G(cyl(.46,.46,.14,'o',[0,0,0],[Math.PI/2,0,0]),cyl(.33,.33,.17,'l',[0,0,0],[Math.PI/2,0,0]));c.position.set(.1,.68,.1);c.rotation.set(-.1,.35,.1);return c})())},
 plane(){const w=poly([[0,.28],[1.5,-.42],[1.5,-.62],[0,-.32]]),wl=poly([[0,.28],[-1.5,-.42],[-1.5,-.62],[0,-.32]]),t=poly([[0,.16],[.62,-.18],[.62,-.32],[0,-.16]]),tl=poly([[0,.16],[-.62,-.18],[-.62,-.32],[0,-.16]]);
  const f=G(cap(.29,1.75,'w',[0,0,0]),ext(w,.07,'g',[0,.1,-.06],[0,0,0],.03),ext(wl,.07,'g',[0,.1,-.06],[0,0,0],.03),ext(t,.05,'g',[0,-.85,.04],[0,0,0],.02),ext(tl,.05,'g',[0,-.85,.04],[0,0,0],.02),ext(poly([[0,-.35],[0,.3],[.66,-.3],[.66,-.5]]),.06,'o',[0,-.78,.18],[0,-Math.PI/2,0],.03),sph(.2,'k',[0,.98,.13],[.95,.6,.8]),cap(.11,.3,'d',[.62,-.02,-.18]),cap(.11,.3,'d',[-.62,-.02,-.18]));f.rotation.set(-.72,.35,-.75);return G(f)},
 gift(){return G(box(1.5,1.15,1.5,.1,'m',[0,-.4,0]),box(1.66,.34,1.66,.09,'g',[0,.22,0]),box(.3,1.17,1.53,.04,'o',[0,-.4,0]),box(1.53,1.17,.3,.04,'o',[0,-.4,0]),box(.3,.37,1.69,.05,'o',[0,.22,0]),box(1.69,.37,.3,.05,'o',[0,.22,0]),bow(.55,0,1.45,'o'))},
 popcorn(){const b=[];const n=14;for(let i=0;i<n;i++){const g=new T.CylinderGeometry(.82,.55,1.5,8,1,true,i/n*Math.PI*2,Math.PI*2/n);b.push(M(g,i%2?'w':'g',[0,-.3,0]))}b.push(cyl(.55,.55,.05,'d',[0,-1.05,0]),tor(.82,.045,'w',[0,.45,0],[Math.PI/2,0,0]));let s=7;const R=()=>(s=(s*16807)%2147483647)/2147483647;
  for(let i=0;i<46;i++){const a=R()*6.28,r=Math.sqrt(R())*.72,y=.48+(.72-r)*.75*R()+.1;b.push(sph(.15+.07*R(),i%5==0?'l':'c',[Math.cos(a)*r,y,Math.sin(a)*r]))}return G(b)},
 bulb(){return G(turned([[.001,1.05],[.35,.98],[.66,.72],[.76,.36],[.68,.02],[.46,-.28],[.36,-.58]],mat('l',{roughness:.2,clearcoat:1})),cyl(.37,.37,.14,'k',[0,-.62,0]),cyl(.35,.35,.14,'g',[0,-.76,0]),cyl(.33,.31,.14,'k',[0,-.9,0]),sph(.2,'k',[0,-1.0,0],[1,.6,1]),ext(poly([[.1,.5],[-.28,-.08],[-.02,-.08],[-.12,-.5],[.28,.1],[.02,.1]]),.08,'o',[0,.36,.74],[-.02,0,0],.03))},
 bell(){return G(turned([[.001,1],[.22,.96],[.48,.74],[.6,.34],[.68,-.16],[.8,-.42],[.97,-.6]],'g'),cyl(.95,.95,.06,'d',[0,-.62,0]),sph(.24,'o',[0,-.74,0]),tor(.16,.06,'k',[0,1.08,0]),tor(.94,.06,'d',[0,-.62,0],[Math.PI/2,0,0]),sph(.27,'o',[.62,.72,.45]))},
 pizza(){const b=[];b.push(cyl(1.2,1.16,.2,'l',[0,-.05,0]),tor(1.13,.13,'#F0A36B',[0,.05,0],[Math.PI/2,0,0]),cyl(1.05,1.05,.08,'c',[0,.08,0]));
  [[.45,.35],[-.4,.5],[-.55,-.35],[.3,-.55],[.0,-.02],[.78,-.12],[-.05,.85],[-.85,.12],[-.12,-.85]].forEach(([x,z],i)=>b.push(cyl(.17,.17,.07,'o',[x,.13,z])));
  [[.1,.42],[-.2,-.42],[.55,-.4],[.55,.68],[-.68,.75]].forEach(([x,z],i)=>b.push(sph(.1,'g',[x,.14,z],[1.4,.4,.8])));const g=G(b);return g},
};
const RX={suitcase:[.18,-.5],house:[.32,-.55],bowl:[.52,-.2],coffee:[.28,-.3],basket:[.5,-.42],scooter:[.2,-.55],key:[.08,-.35],mountain:[.3,-.2],receipt:[.05,-.42],cash:[.62,-.5],plane:[0,0],gift:[.42,-.6],popcorn:[.32,-.2],bulb:[.12,-.25],bell:[.18,-.3],pizza:[.85,0]};
// real cuts at 30 degrees: intersect every part with one slab per person
function cut(g,n,gap,h=1.05){g.updateMatrixWorld(true);const ev=new Evaluator();ev.attributes=['position','normal'];ev.useGroups=false;const out=new T.Group(),a=Math.PI/6,step=2*h/n*.86;
 for(let i=0;i<n;i++){const lo=i==0?-6:(i-n/2)*step,hi=i==n-1?6:(i+1-n/2)*step;const s=new T.Group();const S=new Brush(new T.BoxGeometry(12,hi-lo,12));S.rotation.z=a;S.position.set(-Math.sin(a)*(hi+lo)/2,Math.cos(a)*(hi+lo)/2,0);S.updateMatrixWorld(true);
  g.traverse(m=>{if(!m.isMesh)return;let q=m.geometry.clone();q.applyMatrix4(m.matrixWorld);for(const k of Object.keys(q.attributes))if(!['position','normal'].includes(k))q.deleteAttribute(k);const B=new Brush(q,m.material);B.updateMatrixWorld(true);try{const r=ev.evaluate(B,S,INTERSECTION);if(r.geometry.attributes.position.count){r.material=m.material;r.castShadow=r.receiveShadow=true;s.add(r)}}catch(e){console.log('cut',e.message)}});
  const k=i-(n-1)/2,sl=(i%2?1:-1)*gap*.45;s.position.set(-Math.sin(a)*k*gap+Math.cos(a)*sl,Math.cos(a)*k*gap+Math.sin(a)*sl,0);out.add(s)}
 return out}
function pie(g,n,gap){g.updateMatrixWorld(true);const ev=new Evaluator();ev.attributes=['position','normal'];ev.useGroups=false;const out=new T.Group();
 for(let i=0;i<n;i++){const a0=i/n*6.28318+.5,a1=(i+1)/n*6.28318+.5,sh=shape(q=>{q.moveTo(0,0);for(let k=0;k<=12;k++){const a=a0+(a1-a0)*k/12;q.lineTo(5*Math.cos(a),5*Math.sin(a))}q.closePath()});const wg=new T.ExtrudeGeometry(sh,{depth:6,bevelEnabled:false});wg.translate(0,0,-3);wg.rotateX(Math.PI/2);wg.deleteAttribute('uv');const S=new Brush(wg);S.updateMatrixWorld(true);const s=new T.Group();
  g.traverse(m=>{if(!m.isMesh)return;const q=m.geometry.clone();q.applyMatrix4(m.matrixWorld);for(const k of Object.keys(q.attributes))if(!['position','normal'].includes(k))q.deleteAttribute(k);const B=new Brush(q,m.material);B.updateMatrixWorld(true);const r=ev.evaluate(B,S,INTERSECTION);if(r.geometry.attributes.position.count){r.material=m.material;r.castShadow=r.receiveShadow=true;s.add(r)}});
  const a=(a0+a1)/2;s.position.set(Math.cos(a)*gap,0,Math.sin(a)*gap);out.add(s)}return out}
let R;
window.names=Object.keys(I);
window.draw=function(name,px,opt={}){
 R??=new T.WebGLRenderer({antialias:true,alpha:true,preserveDrawingBuffer:true});R.setPixelRatio(1);R.setSize(px,px);R.toneMapping=T.NoToneMapping;R.shadowMap.enabled=true;R.shadowMap.type=T.PCFShadowMap;
 const s=new T.Scene();const pm=new T.PMREMGenerator(R);s.environment=pm.fromScene(new RoomEnvironment(),.05).texture;s.environmentIntensity=.5;
 let o=I[name]();const [rx,ry]=RX[name];if(opt.cut)o=name=='pizza'?pie(o,opt.cut,opt.gap??.2):cut(o,opt.cut,opt.gap??.2);
 const w=new T.Group();w.add(o);w.rotation.set(rx,opt.ry??ry,0,'XYZ');s.add(w);w.updateMatrixWorld(true);
 const bb=new T.Box3().setFromObject(w,true),ce=bb.getCenter(V3(0,0,0)),sz=bb.getSize(V3(0,0,0));w.position.sub(ce);
 const L=new T.DirectionalLight('#fff',1.55);L.position.set(-3,5,5);L.castShadow=true;L.shadow.mapSize.set(2048,2048);Object.assign(L.shadow.camera,{left:-3,right:3,top:3,bottom:-3});L.shadow.radius=7;L.shadow.bias=-.0006;L.shadow.normalBias=.02;s.add(L);
 const F=new T.DirectionalLight('#CFF5EC',.5);F.position.set(5,1,3);s.add(F);
 const span=Math.max(sz.x,sz.y)*(opt.pad??1.12);const cam=new T.PerspectiveCamera(18,1,.1,50);cam.position.z=span/2/Math.tan(Math.PI*9/180)+sz.z/2*.6;s.add(cam);R.render(s,cam);
 return R.domElement.toDataURL('image/png')};
window.ready=1;
