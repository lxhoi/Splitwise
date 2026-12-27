import * as T from 'three';
import {RoundedBoxGeometry as RB} from 'three/examples/jsm/geometries/RoundedBoxGeometry.js';
import {RoomEnvironment} from 'three/examples/jsm/environments/RoomEnvironment.js';
import {Brush,Evaluator,INTERSECTION} from 'three-bvh-csg';
const C={g:'#1CC29F',d:'#0F8A70',e:'#147965',m:'#ACE4D6',w:'#FFFFFF',k:'#373B3F',o:'#F2600C',l:'#FFB27D',c:'#FBE6C6',n:'#F6D9A6',b:'#8A5A3C'};
// three flat tones per colour, no gloss: top light, left middle, right dark
const RAMP={g:['#3FD9B8','#1CC29F','#12957A'],d:['#1CA98A','#0F8A70','#0A6653'],e:['#1F8B73','#147965','#0D5547'],m:['#D3F4EA','#ACE4D6','#7CCBB8'],w:['#FFFFFF','#E9F2EF','#C6D8D2'],k:['#565C62','#373B3F','#23262A'],o:['#FF8440','#EC5600','#B94200'],l:['#FFD0A8','#FFB27D','#E68E55'],c:['#FFF6E6','#FBE6C6','#E3C391'],n:['#FFE9BF','#F6D9A6','#DDB673'],s1:['#F9CFAE','#F0B48A','#D68F62'],s2:['#DB9A70','#C98257','#A5643D'],s3:['#A66A48','#8D5535','#6B3D24'],h:['#4A403D','#2B2626','#1B1717'],b:['#A8714D','#8A5A3C','#6B4129']};
const mats={};const LD=new T.Vector3(-.42,.82,.5).normalize();
const mat=(c)=>mats[c]??=(()=>{const R=(RAMP[c]??[c,c,c]).map(x=>new T.Color(x).convertLinearToSRGB());
 const m=new T.ShaderMaterial({lights:true,side:T.DoubleSide,uniforms:T.UniformsUtils.merge([T.UniformsLib.lights,{a:{value:null},b:{value:null},c:{value:null},ld:{value:null}}]),
 vertexShader:`#include <common>
#include <shadowmap_pars_vertex>
varying vec3 vn;void main(){
#include <beginnormal_vertex>
#include <defaultnormal_vertex>
#include <begin_vertex>
#include <project_vertex>
#include <worldpos_vertex>
#include <shadowmap_vertex>
vn=mat3(modelMatrix)*normal;}`,
 fragmentShader:`#include <common>
#include <packing>
#include <lights_pars_begin>
#include <shadowmap_pars_fragment>
#include <shadowmask_pars_fragment>
uniform vec3 a,b,c,ld;varying vec3 vn;void main(){vec3 n=normalize(vn)*(gl_FrontFacing?1.:-1.);float d=dot(n,ld);float w=fwidth(d)*.7+.002;vec3 col=mix(c,b,smoothstep(.1-w,.1+w,d));col=mix(col,a,smoothstep(.74-w,.74+w,d));float s=getShadowMask();col=mix(d>.74?b:c,col,s);gl_FragColor=vec4(col,1.);}`});
 m.uniforms.a.value=R[0];m.uniforms.b.value=R[1];m.uniforms.c.value=R[2];m.uniforms.ld.value=LD;return m})();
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
  return G(box(1.6,1.15,1.2,.1,'c',[0,-.4,0]),ext(prism,1.35,'g',[0,.16,0],[0,0,0],.08),ext(poly([[-.78,0],[.78,0],[0,.66]]),.1,'c',[0,.16,.72],[0,0,0],.01),box(.28,.6,.28,.06,'m',[.52,.72,-.1]),box(.42,.72,.1,.06,'o',[-.32,-.6,.6]),sph(.045,'w',[-.2,-.6,.67]),box(.48,.44,.08,.05,'d',[.38,-.42,.6]),box(.05,.44,.1,.02,'w',[.38,-.42,.62]),box(.48,.05,.1,.02,'w',[.38,-.42,.62]),cyl(.15,.15,.08,'d',[0,.42,.79],[Math.PI/2,0,0]),box(2.1,.12,1.6,.06,'m',[0,-1.02,0]))},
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
 mountain(){const cone=(r,h,c,p,s=5)=>{const g=new T.ConeGeometry(r,h,s).toNonIndexed();g.computeVertexNormals();const m=M(g,mat(c),p,[0,.5,0]);return m};
  const snow=(r,h,p,k)=>cone(r*k*1.05,h*k*1.03,'w',[p[0],p[1]+h/2-h*k/2+.02,p[2]]);
  return G(sph(.34,'o',[.72,.9,-.7]),cone(1.05,1.9,'g',[-.35,.05,0]),snow(1.05,1.9,[-.35,.05,0],.34),cone(.78,1.25,'d',[.62,-.27,.25]),snow(.78,1.25,[.62,-.27,.25],.32),cyl(1.45,1.45,.16,'m',[0,-.95,0]),cone(.2,.5,'e',[-.95,-.6,.75],8),cone(.16,.4,'e',[-.65,-.67,.95],8))},
 receipt(){const p=[];p.push([-.68,1.05],[-.68,-1]);for(let i=0;i<=6;i++)p.push([-.68+1.36*(i+.5)/7,-.84],[-.68+1.36*(i+1)/7,-1]);p.push([.68,1.05]);
  return G(ext(poly(p),.08,'w',[0,0,0],[0,0,0],.03),box(.9,.2,.06,.03,'g',[0,.72,.08]),...[.38,.12,-.14].flatMap((y,i)=>[box(.5,.09,.05,.02,'m',[-.2,y,.08]),box(.22,.09,.05,.02,'k',[.34,y,.08])]),box(.9,.04,.05,.02,'m',[0,-.34,.08]),box(.4,.14,.06,.03,'o',[.25,-.56,.08]),ext(poly(p),.08,'m',[.17,-.05,-.22],[0,0,-.12],.03))},
 cash(){const n=(y,r,c='g')=>box(2.05,.13,1.08,.05,c,[0,y,0],[0,r,0]);
  return G(n(-.5,.05,'d'),n(-.35,-.04),n(-.2,.03,'d'),n(-.05,-.02),n(.1,.0),box(.42,.72,1.14,.04,'c',[0,-.2,0]),cyl(.26,.26,.04,'m',[-.62,.18,0]),cyl(.26,.26,.04,'m',[.62,.18,0]),...[0,1,2].map(i=>G(cyl(.42,.42,.13,i%2?'l':'o',[.98,-.5+.15*i,.72]))),(()=>{const c=G(cyl(.46,.46,.14,'o',[0,0,0],[Math.PI/2,0,0]),cyl(.33,.33,.17,'l',[0,0,0],[Math.PI/2,0,0]));c.position.set(.1,.68,.1);c.rotation.set(-.1,.35,.1);return c})())},
 plane(){const w=poly([[0,.28],[1.5,-.42],[1.5,-.62],[0,-.32]]),wl=poly([[0,.28],[-1.5,-.42],[-1.5,-.62],[0,-.32]]),t=poly([[0,.16],[.62,-.18],[.62,-.32],[0,-.16]]),tl=poly([[0,.16],[-.62,-.18],[-.62,-.32],[0,-.16]]);
  const f=G(cap(.29,1.75,'w',[0,0,0]),ext(w,.07,'g',[0,.1,-.06],[0,0,0],.03),ext(wl,.07,'g',[0,.1,-.06],[0,0,0],.03),ext(t,.05,'g',[0,-.85,.04],[0,0,0],.02),ext(tl,.05,'g',[0,-.85,.04],[0,0,0],.02),ext(poly([[0,-.35],[0,.3],[.66,-.3],[.66,-.5]]),.06,'o',[0,-.78,.18],[0,-Math.PI/2,0],.03),sph(.2,'k',[0,.98,.13],[.95,.6,.8]),cap(.11,.3,'d',[.62,-.02,-.18]),cap(.11,.3,'d',[-.62,-.02,-.18]));f.rotation.set(-Math.PI/2+.25,0,-.25);return G(f)},
 gift(){return G(box(1.5,1.15,1.5,.1,'m',[0,-.4,0]),box(1.66,.34,1.66,.09,'g',[0,.22,0]),box(.3,1.17,1.53,.04,'o',[0,-.4,0]),box(1.53,1.17,.3,.04,'o',[0,-.4,0]),box(.3,.37,1.69,.05,'o',[0,.22,0]),box(1.69,.37,.3,.05,'o',[0,.22,0]),bow(.55,0,1.45,'o'))},
 popcorn(){const b=[];const n=14;for(let i=0;i<n;i++){const g=new T.CylinderGeometry(.82,.55,1.5,8,1,true,i/n*Math.PI*2,Math.PI*2/n);b.push(M(g,i%2?'w':'g',[0,-.3,0]))}b.push(cyl(.55,.55,.05,'d',[0,-1.05,0]),tor(.82,.045,'w',[0,.45,0],[Math.PI/2,0,0]));let s=7;const R=()=>(s=(s*16807)%2147483647)/2147483647;
  for(let i=0;i<46;i++){const a=R()*6.28,r=Math.sqrt(R())*.72,y=.48+(.72-r)*.75*R()+.1;b.push(sph(.15+.07*R(),i%5==0?'l':'c',[Math.cos(a)*r,y,Math.sin(a)*r]))}return G(b)},
 bulb(){return G(turned([[.001,1.05],[.35,.98],[.66,.72],[.76,.36],[.68,.02],[.46,-.28],[.36,-.58]],'l'),cyl(.37,.37,.14,'k',[0,-.62,0]),cyl(.35,.35,.14,'g',[0,-.76,0]),cyl(.33,.31,.14,'k',[0,-.9,0]),sph(.2,'k',[0,-1.0,0],[1,.6,1]),ext(poly([[.1,.5],[-.28,-.08],[-.02,-.08],[-.12,-.5],[.28,.1],[.02,.1]]),.08,'o',[0,.36,.74],[-.02,0,0],.03))},
 bell(){return G(turned([[.001,1],[.22,.96],[.48,.74],[.6,.34],[.68,-.16],[.8,-.42],[.97,-.6]],'g'),cyl(.95,.95,.06,'d',[0,-.62,0]),sph(.24,'o',[0,-.74,0]),tor(.16,.06,'k',[0,1.08,0]),tor(.94,.06,'d',[0,-.62,0],[Math.PI/2,0,0]),sph(.27,'o',[.62,.78,-.35]))},
 pizza(){const b=[];b.push(cyl(1.2,1.16,.2,'l',[0,-.05,0]),tor(1.13,.13,'l',[0,.05,0],[Math.PI/2,0,0]),cyl(1.05,1.05,.08,'c',[0,.08,0]));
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

const person=({x=0,z=0,y=0,f=0,shirt='o',skin='s1',hair='short',legs='k',sit=0,arms=[[.5,.9,.7],[-.5,.9,.7]],scale=1})=>{
 const b=[turned([[.001,1.32],[.16,1.3],[.3,1.2],[.36,.95],[.36,.6],[.4,.36],[.38,.3],[.001,.3]],shirt),cyl(.12,.13,.2,skin,[0,1.36,0]),M(new RB(.62,.68,.6,8,.27),skin,[0,1.74,0]),sph(.075,skin,[.32,1.7,0]),sph(.075,skin,[-.32,1.7,0]),
  sph(.036,'h',[-.12,1.74,.3]),sph(.036,'h',[.12,1.74,.3]),sph(.045,skin,[0,1.67,.32]),tor(.075,.017,'h',[0,1.6,.285],[-.15,0,Math.PI],Math.PI)];
 if(hair=='short')b.push(M(new T.SphereGeometry(.385,40,24,0,6.2832,0,1.45),'h',[0,1.8,-.05],[-.32,0,0],[.98,.92,.98]));
 if(hair=='beard')b.push(M(new T.SphereGeometry(.385,40,24,0,6.2832,0,1.4),'h',[0,1.8,-.05],[-.32,0,0],[.98,.92,.98]),M(new T.SphereGeometry(.335,40,24,0,6.2832,1.95,1.2),'h',[0,1.74,.02],[0,0,0],[1,1.12,1]));
 if(hair=='long')b.push(M(new T.SphereGeometry(.41,40,24,0,6.2832,0,1.5),'h',[0,1.78,-.04],[-.38,0,0]),M(new RB(.8,.92,.34,8,.16),'h',[0,1.46,-.25]));
 if(hair=='curly')for(const [a,c,d,e] of [[0,2.12,-.02,.24],[.24,2.04,0,.21],[-.24,2.04,0,.21],[.34,1.84,-.08,.2],[-.34,1.84,-.08,.2],[0,2.0,-.26,.27],[.2,1.8,-.3,.22],[-.2,1.8,-.3,.22],[.12,2.08,.16,.17],[-.13,2.08,.16,.17]])b.push(sph(e,'h',[a,c,d]));
 if(hair=='bun')b.push(M(new T.SphereGeometry(.39,40,24,0,6.2832,0,1.5),'h',[0,1.79,-.05],[-.36,0,0]),sph(.19,'h',[0,2.2,-.12]));
 for(const [i,a] of arms.entries()){const sx=i?-.33:.33;const el=[(sx+a[0])/2+(i?-.12:.12),(1.12+a[1])/2-.1,a[2]/2-.02];b.push(tube([[sx,1.12,0],el,a],.105,shirt),sph(.115,skin,[a[0],a[1],a[2]]))}
 if(sit)b.push(cap(.14,.4,legs,[.17,.32,.3],[Math.PI/2,0,0]),cap(.14,.4,legs,[-.17,.32,.3],[Math.PI/2,0,0]),cap(.12,.35,legs,[.17,.02,.58]),cap(.12,.35,legs,[-.17,.02,.58]),box(.24,.13,.36,.06,'w',[.17,-.27,.64]),box(.24,.13,.36,.06,'w',[-.17,-.27,.64]));
 else b.push(cyl(.15,.12,.75,legs,[.17,-.02,0]),cyl(.15,.12,.75,legs,[-.17,-.02,0]),box(.24,.14,.4,.06,'w',[.17,-.42,.06]),box(.24,.14,.4,.06,'w',[-.17,-.42,.06]));
 const g=G(b);g.position.set(x,y,z);g.rotation.y=f;g.scale.setScalar(scale);return g};
const put=(o,p,s=1,r=[0,0,0])=>{o.position.set(...p);o.scale.setScalar(s);o.rotation.set(...r);return o};
const S={
 table(){const p=pie(I.pizza(),4,.13);put(p,[0,.78,0],.92);const st=(x,z)=>cyl(.36,.36,.14,'c',[x,-.05,z]);const leg=(x,z)=>cyl(.07,.07,.5,'n',[x,-.33,z]);const q=2.0;
  const cupq=(x,z,c)=>put(I.coffee(),[x,.92,z],.2);
  return G(cyl(2.8,2.8,.2,'m',[0,-.68,0]),cyl(1.5,1.5,.14,'c',[0,.6,0]),cyl(.2,.2,1.1,'n',[0,.02,0]),cyl(.7,.75,.12,'n',[0,-.52,0]),cyl(1.22,1.22,.05,'k',[0,.69,0]),p,
   ...[[0,-q],[-q,0],[q,0],[0,q]].flatMap(([x,z])=>[st(x,z),leg(x,z)]),
   person({x:0,z:-q,f:0,y:-.18,sit:1,shirt:'w',skin:'s3',hair:'curly',arms:[[.32,1.05,.98],[-.62,1.62,.5]]}),
   person({x:-q,z:0,f:Math.PI/2,y:-.18,sit:1,shirt:'o',skin:'s1',hair:'long',arms:[[.3,1.05,.98],[-.35,1.05,.95]]}),
   person({x:q,z:0,f:-Math.PI/2,y:-.18,sit:1,shirt:'k',legs:'e',skin:'s2',hair:'beard',arms:[[.3,1.05,.98],[-.3,1.05,.98]]}),
   person({x:0,z:q,f:Math.PI,y:-.18,sit:1,shirt:'d',skin:'s1',hair:'bun',arms:[[.32,1.05,.98],[-.32,1.05,.98]]}),
   cupq(-.95,-.98),cupq(1.02,.92))},
pay(){const q=Math.SQRT1_2,at=(k,y,f=0)=>[k*q+f*q,y,-k*q+f*q];
  const reach=(p,f,t)=>{const x=t[0]-p[0],z=t[2]-p[2];return [x*Math.cos(f)-z*Math.sin(f),t[1],x*Math.sin(f)+z*Math.cos(f)]};
  const note=G(box(1.62,.09,.84,.03,'d',[.07,-.11,.05],[0,.1,0]),box(1.62,.09,.84,.03,'g'),cyl(.25,.25,.11,'m'),cyl(.14,.14,.13,'g'),box(.09,.11,.5,.02,'m',[-.62,0,0]),box(.09,.11,.5,.02,'m',[.62,0,0]));
  const nh=new T.Group();note.rotation.x=.62;nh.add(note);nh.rotation.y=Math.PI/4;nh.position.set(...at(0,1.12,.35));
  const L=at(-1.55,0),R_=at(1.55,0),fl=1.62,fr=-.05;
  const coin=(k,y,r)=>put(G(cyl(.25,.25,.1,'o',[0,0,0],[Math.PI/2,0,0]),cyl(.17,.17,.12,'l',[0,0,0],[Math.PI/2,0,0])),at(k,y,0),1,[0,Math.PI/4+r,.1]);
  return G(cyl(1.25,1.25,.34,'m',[L[0],-.66,L[2]]),cyl(1.25,1.25,.34,'g',[R_[0],-.66,R_[2]]),
   person({x:L[0],z:L[2],f:fl,shirt:'o',skin:'s1',hair:'long',arms:[reach(L,fl,at(-.78,1.05,.62)),reach(L,fl,at(-.74,1.2,.12))].reverse().reverse()}),
   person({x:R_[0],z:R_[2],f:fr,shirt:'e',skin:'s2',hair:'beard',arms:[reach(R_,fr,at(.74,1.2,.12)),reach(R_,fr,at(.78,1.05,.62))]}),nh,coin(-.5,2.35,.5),coin(.05,2.75,-.3),coin(.55,2.3,.25))},
 trip(){return G(cyl(3,3,.2,'m',[0,-.7,0]),put(I.scooter(),[.95,.42,.55],1.02,[0,.5,0]),put(I.suitcase(),[-.55,.02,1.35],.56,[0,.4,0]),put(I.mountain(),[.45,.52,-1.45],1.15),person({x:-1.45,z:.25,f:.75,y:-.12,shirt:'o',skin:'s1',hair:'bun',arms:[[.62,.95,.42],[-.62,1.95,.25]]}),person({x:-.35,z:-.35,f:.75,y:-.12,shirt:'w',legs:'e',skin:'s3',hair:'curly',arms:[[.62,1.9,.25],[-.42,.95,.45]]}))}
};
// one isometric camera for everything
const ISO=[.6155,-.7854];const TURN={key:[-.25,.5,0],receipt:[0,.42,0],bowl:[0,.5,0],bulb:[0,.785,0],bell:[0,0,0]};
window.scenes=Object.keys(S);
let cur;
window.draw=function(name,px,opt={}){
 const SS=2;const wpx=(opt.w??px)*SS,hpx=px*SS;
 R??=new T.WebGLRenderer({antialias:true,alpha:true,preserveDrawingBuffer:true});R.setPixelRatio(1);R.setSize(wpx,hpx);R.outputColorSpace=T.LinearSRGBColorSpace;R.shadowMap.enabled=true;R.shadowMap.type=T.PCFShadowMap;
 const s=new T.Scene();let o=(I[name]??S[name])();if(opt.cut){if(name=='pizza')o=pie(o,opt.cut,opt.gap??.2);else{const cm=new T.Object3D();cm.rotation.set(-ISO[0],-ISO[1],0,'YXZ');cm.updateMatrixWorld(true);const h=new T.Group();h.add(o);h.quaternion.copy(cm.quaternion).invert();o=cut(h,opt.cut,opt.gap??.2,name=='house'?1.45:1.25);const u=new T.Group();u.add(o);u.quaternion.copy(cm.quaternion);o=u}}
 if(TURN[name])o.rotation.set(...TURN[name]);
 const w=new T.Group();w.add(o);s.add(w);w.updateMatrixWorld(true);
 const L=new T.DirectionalLight('#fff',1);L.position.copy(LD).multiplyScalar(14);L.castShadow=true;L.shadow.mapSize.set(4096,4096);Object.assign(L.shadow.camera,{left:-5,right:5,top:5,bottom:-5,near:1,far:30});L.shadow.bias=-.0008;L.shadow.normalBias=.03;L.shadow.radius=1;
 // light stays with the object, the camera turns
 const cam=new T.OrthographicCamera(-1,1,1,-1,.1,100);const d=20,p=ISO[0];cam.position.set(Math.sin(-ISO[1])*Math.cos(p)*d*(opt.flip?-1:1),Math.sin(p)*d,Math.cos(ISO[1])*Math.cos(p)*d);cam.lookAt(0,0,0);cam.updateMatrixWorld(true);cam.updateMatrixWorld();
 s.add(L);const inv=cam.matrixWorld.clone().invert(),bb=new T.Box3(),v=V3(0,0,0);w.traverse(m=>{if(m.isMesh){const a=m.geometry.attributes.position;for(let i=0;i<a.count;i+=1){v.fromBufferAttribute(a,i).applyMatrix4(m.matrixWorld).applyMatrix4(inv);bb.expandByPoint(v)}}});
 const c=bb.getCenter(V3(0,0,0)),z=bb.getSize(V3(0,0,0)),asp=wpx/hpx,pad=opt.pad??1.08,h=Math.max(z.y,z.x/asp)*pad/2;Object.assign(cam,{left:c.x-h*asp,right:c.x+h*asp,top:c.y+h,bottom:c.y-h});cam.updateProjectionMatrix();R.render(s,cam);
 const cv=document.createElement('canvas');cv.width=wpx/SS;cv.height=hpx/SS;const g=cv.getContext('2d');g.imageSmoothingQuality='high';g.drawImage(R.domElement,0,0,cv.width,cv.height);return cv.toDataURL('image/png')};
window.ready=1;
