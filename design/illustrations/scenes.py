import sys;sys.path.insert(0,__import__('os').path.dirname(__import__('os').path.abspath(__file__)))
from lib import *
import icons as I
def group(f):
    a=set(objs());f();return [o for o in objs() if o not in a]
def kraft(c='#E9C79C'):return paper(c,45,.25)
def cup(p,r,s=1):
    def f():
        lathe([(.5,-1),(.7,.55)],kraft());lathe([(.572,-.56),(.68,.22)],plain('g',.3),s=(1.03,1.03,1))
        lathe([(.76,.52),(.79,.56),(.79,.64),(.75,.68),(.73,.7),(.68,.9),(.62,.93),(.58,.88),(.001,.87)],plain('#2B5F55',.28,.15));
    g=group(f);tilt(g,r,p,s);return g
def bank(p,r,s=1,c='g'):
    def f():
        ext(rrect(2.3,1.24,.12),.05,plain(c,.38),bv=.02);ext(rrect(2.06,1.0,.07),.01,plain('m',.4),(0,-.028,0),bv=.003,holes=[rrect(2.0,.94,.05)]);front(.3,.02,plain('m',.4),(0,-.03,0),.005);text('$',.44,plain('d',.4),(0,-.046,0))
        for x in(-.8,.8):front(.07,.02,plain('m',.4),(x,-.03,0),.005)
    g=group(f);tilt(g,r,p,s);return g
def coin(p,r,s=1,t='$'):
    def f():
        front(.5,.13,plain('#F26A12',.22,.35,.4),(0,0,0),.035);tor(.4,.03,plain('#FFB067',.25,.3),(0,-.066,0),(PI/2,0,0))
        if t:text(t,.56,plain('#FFE2C2',.3),(0,-.07,0),depth=.02)
    g=group(f);tilt(g,r,p,s);return g
def receipt(p,r,s=1,n=0,gap=.2):
    def f():
        W=.95;H=1.75;z=[];k=8
        for i in range(k):z+=[(W-2*W*i/k,-H),(W-2*W*(i+.5)/k,-H-.16)]
        ext([(W,H)]+z+[(-W,-H),(-W,H)],.05,paper('#FBF7EE',70,.12),bv=.015);y=-.034
        ext(rrect(1.3,.3,.08),.03,plain('g',.35),(0,y,1.35),bv=.01)
        for i,zz in enumerate((.85,.52,.19,-.14,-.47)):
            ext(rrect([.86,.62,.76,.54,.7][i],.11,.05),.02,plain('#BFD9D1',.5),(-.65+[.86,.62,.76,.54,.7][i]/2,y,zz),bv=.008);ext(rrect(.3,.11,.05),.02,plain('k',.5),(.5,y,zz),bv=.008)
        ext(rrect(1.3,.025,.01),.02,plain('#BFD9D1'),(0,y,-.78),bv=.004);ext(rrect(.62,.3,.1),.03,plain('o',.3),(.34,y,-1.12),bv=.012)
    g=group(f)
    if n:
        a=set(objs())-set(g);cut(n,gap,3.0,g);g=[o for o in objs() if o not in a]
    tilt(g,r,p,s);return g
def tag(p,r,t,c='#BFF5E4',tc='w',s=1,w=.95,h=.95,rad=.24,ts=.6,solid=False):
    def f():
        ext(rrect(w,h,rad),.12,plain(c,.25) if solid else glass(c,.28),bv=.045,holes=[arc(0,h/2-.13,.055,0,2*PI*23/24,23)]);tor(.075,.018,plain('#E8EEEC',.15,1),(0,-.06,h/2-.13),(PI/2,0,0))
        if t:text(t,ts,plain(tc,.35),(0,-.075,-.06),depth=.015)
    g=group(f);tilt(g,r,p,s);return g
def suitcase(p,r,s=1,n=0):
    def f():
        box(1.5,.66,1.9,.24,plain('#12B892',.3,0,.4))
        for x in(-.5,-.3,-.1,.1,.3,.5):cap(.035,1.35,plain('#0A8C71',.35),(x,-.325,0))
        for x in(-.66,.66):
            for z in(-.86,.86):box(.3,.72,.3,.13,plain('#2B5F55',.3),(x*.95,0,z*.97))
        tube([(-.3,.05,.9),(-.3,.05,1.35),(-.2,.05,1.47),(.2,.05,1.47),(.3,.05,1.35),(.3,.05,.9)],.05,plain('#DDE7E4',.18,1));cap(.085,.34,plain('#2B5F55',.35),(0,.05,1.47),(0,PI/2,0))
        for x in(-.5,.5):cap(.12,.08,plain('k',.3),(x,0,-1.05),(0,PI/2,0))
    g=group(f)
    if n:
        a=set(objs())-set(g);cut(n,.18,2.1,g);g=[o for o in objs() if o not in a]
    tilt(g,r,p,s);return g
def welcome():
    receipt((.15,.5,.15),(0,.16,.16),1.12,4,.2);cup((-1.55,-.35,-.75),(.12,-.24,0),.92)
    coin((1.5,-.6,-1.35),(.1,.1,-.5),.95);coin((-1.45,.3,1.45),(0,-.2,.6),.62)
    tag((1.42,-.45,.75),(0,.2,-.32),'÷4','#A9F0DA',s=1.25);tube([(1.28,-.5,1.36),(1.1,-.7,1.75),(.62,-.4,1.75),(.42,.2,1.5)],.03,plain('o',.3))
def pay():
    bank((-.1,.5,.25),(.05,-.28,.22),1.32,'#0A8C71');bank((.05,0,-.05),(.05,-.1,.18),1.32);coin((-1.45,-.7,-.85),(.1,-.1,.5),1.15);coin((1.62,.2,1.05),(0,.2,-.6),.62)
    g=group(lambda:(ext(arc(0,0,.62,0,2*PI*63/64,63),.16,glass('#A9F0DA',.25),bv=.07),tube([(-.27,-.12,.0),(-.07,-.12,-.2),(.3,-.12,.24)],.062,plain('w',.3),curve=False)));tilt(g,(0,.1,-.3),(1.3,-.8,-.55),1.12)
def trip():
    suitcase((-.1,.3,-.1),(.05,.12,.42),1.15)
    def f():
        ext(rrect(1.9,.95,.14),.05,paper('#FBF7EE',70,.1),bv=.018);ext(rrect(1.9,.26,.1),.055,plain('o',.3),(0,-.004,.35),bv=.018);y=-.034
        for i,(x,w,z) in enumerate([(-.55,.5,.05),(-.6,.4,-.13),(.1,.5,.05),(.05,.4,-.13),(-.45,.7,-.31)]):ext(rrect(w,.09,.04),.02,plain(['k','#BFD9D1'][i%2],.5),(x,y,z),bv=.006)
        for i in range(7):box(.03+.015*(i%3),.02,.4,.003,plain('k'),(.55+i*.055,y,-.12))
    g=group(f);tilt(g,(.05,-.28,.1),(.95,-.65,-.75),1.0)
    g=group(lambda:(ext(roundpoly(arc(0,.25,.5,-.45,PI+.45,32)+[(0,-.75)],.03),.18,glass('#A9F0DA',.25),bv=.07),front(.2,.24,plain('w',.3),(0,-.02,.25),.05)));tilt(g,(0,-.16,.2),(-1.35,-.5,.75),1.1)
    cup((-1.35,-.6,-.95),(.1,.2,0),.66);coin((1.25,.3,1.15),(0,.2,-.5),.58)
def why():
    receipt((-.15,.5,.1),(0,-.12,-.12),1.1)
    g=group(lambda:(tor(.78,.13,plain('#12B892',.25,0,.4),r=(PI/2,0,0)),front(.72,.1,glass('#CFF7EA',.08),(0,0,0),.02),cap(.14,.95,plain('o',.3),(.95,0,-.95),(0,-PI/4,0)),cap(.16,.1,plain('#E8EEEC',.15,1),(.63,0,-.63),(0,-PI/4,0))));tilt(g,(0,.1,.1),(.75,-.7,-.15),1.12)
    coin((-1.5,-.4,-1.25),(.1,.1,.5),.95);coin((1.5,.2,1.4),(0,.2,-.6),.62);bank((-1.55,.1,.95),(.05,-.35,.4),.62)
def one():
    suitcase((-.05,.3,0),(.02,-.1,.3),1.2,4);coin((1.45,-.4,-1.25),(.1,.1,-.5),.95);coin((-1.35,.3,1.2),(0,-.2,.6),.6)
    tag((1.3,-.45,.75),(0,.2,-.3),'÷4','#A9F0DA',s=1.2);cup((-1.4,-.5,-.95),(.1,.2,0),.7)
def done():
    suitcase((0,.3,0),(.02,-.1,.35),1.2);coin((-1.45,-.4,-1.2),(.1,.1,.5),.95);coin((1.4,.2,1.35),(0,.2,-.6),.6)
    g=group(lambda:(ext(arc(0,0,.62,0,2*PI*63/64,63),.16,glass('#A9F0DA',.25),bv=.07),tube([(-.27,-.12,.0),(-.07,-.12,-.2),(.3,-.12,.24)],.062,plain('w',.3),curve=False)));tilt(g,(0,.1,-.3),(1.15,-.8,-.75),1.2)
def plate(a,b,c,ry):
    m=bpy.data.materials.new('bg');m.use_nodes=True;nt=m.node_tree;nt.nodes.clear();o=N(nt,'ShaderNodeOutputMaterial');e=N(nt,'ShaderNodeEmission');t=N(nt,'ShaderNodeTexCoord');rp=N(nt,'ShaderNodeValToRGB');d=N(nt,'ShaderNodeVectorMath',operation='DOT_PRODUCT');d.inputs[1].default_value=(-.45,.75,0);ad=N(nt,'ShaderNodeMath',operation='ADD');ad.inputs[1].default_value=.35
    L=nt.links.new;L(t.outputs['Window'],d.inputs[0]);L(d.outputs['Value'],ad.inputs[0]);L(ad.outputs[0],rp.inputs[0]);L(rp.outputs[0],e.inputs[0]);L(e.outputs[0],o.inputs[0]);cr=rp.color_ramp;cr.interpolation='EASE';cr.elements[0].color=lin(a);cr.elements[1].color=lin(c);q=cr.elements.new(.5);q.color=lin(b)
    bm=bmesh.new();bmesh.ops.create_grid(bm,size=40);p=add(from_bm(bm),m,(0,9,0),(PI/2+.0,0,0));p.visible_diffuse=False;p.visible_glossy=False;p.visible_shadow=False;return p
BG=dict(welcome=('#12B08D','#3CCFAF','#C6F0E3'),pay=('#A5E3D3','#C9F0E5','#F1FBF7'),trip=('#A5E3D3','#C9F0E5','#F1FBF7'),one=('#A5E3D3','#C9F0E5','#F1FBF7'),why=('#A5E3D3','#C9F0E5','#F1FBF7'),done=('#12B08D','#3CCFAF','#C6F0E3'))
SZ=dict(welcome=(1,1.09,1.5),pay=(1.34,1,1.12),trip=(1,1,1.16),one=(1,1.07,1.3),why=(1,1.07,1.3),done=(1,1.07,1.36))
S=dict(welcome=welcome,pay=pay,trip=trip,one=one,why=why,done=done)
if __name__=='__main__':
    out,res,sm=sys.argv[1],int(sys.argv[2]),int(sys.argv[3])
    for n in sys.argv[4].split(','):
        s=reset(res,sm);w=s.world.node_tree.nodes['Background'];w.inputs[0].default_value=(.80,.96,.92,1);w.inputs[1].default_value=.55
        S[n]();s.render.resolution_x=int(res*SZ[n][0]);s.render.resolution_y=int(res*SZ[n][1]);light((-4,-5,6),410,3,'#FFFFFF');light((5,-2.5,.5),230,2.5,'#19D3A6');light((-5,-1,-3),190,3,'#FF9A5A');light((1,5,5),420,3,'#FFFFFF');light((2,-6,2),50,5,'#FFFFFF')
        shoot(f'{out}/{n}.png',elev=.12,persp=True,pad=SZ[n][2],bg=BG[n],lift=.045 if n in('welcome','one','why','done') else 0)
