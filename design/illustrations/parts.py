"""Pictures in separate layers, so the app can move one part at a time.
The camera and the light are the same as in the whole picture, and hidden parts still cast shadows: at rest, the layers add up to it."""
import sys,os;sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from lib import *
import icons as I,more as B,scenes as C
from scenes import plate
def layers(out,name,groups,pad,**k):
    """Finds the camera with one tiny render of everything, then renders each layer."""
    s=bpy.context.scene;s.render.resolution_percentage=2;shoot(f'{out}/tmp.png',**k,**pad);s.render.resolution_percentage=100
    for n,g in groups.items():
        for o in objs():o.visible_camera=o in g
        # The wall under the roof sees no light, so it is also rendered without the roof. export.py joins the two.
        for o in objs():o.hide_render=n=='open' and o not in g
        s.render.filepath=f'{out}/{name}-{n}.png';bpy.ops.render.render(write_still=True);print(name,n,flush=True)
def start(out,res,sm):
    s=reset(res,sm);w=s.world.node_tree.nodes['Background'];w.inputs[0].default_value=(.80,.96,.92,1);w.inputs[1].default_value=.55
    # The same five things as in scenes.trip, caught one by one as they are placed.
    seen=[];keep=C.tilt
    def catch(obs,*a,**k):keep(obs,*a,**k);seen.append(list(obs))
    C.tilt=catch;C.trip();C.tilt=keep
    g=dict(zip(('suitcase','ticket','pin','cup','coin'),seen))
    light((-4,-5,6),410,3,'#FFFFFF');light((5,-2.5,.5),230,2.5,'#19D3A6');light((-5,-1,-3),190,3,'#FF9A5A');light((1,5,5),420,3,'#FFFFFF');light((2,-6,2),50,5,'#FFFFFF')
    import __main__;real=plate;made=[]
    __main__.plate=lambda *a:made.append(real(*a)) or made[-1]
    g['back']=made
    layers(out,'start',g,dict(pad=C.SZ['trip'][2]),elev=.12,persp=True,bg=C.BG['trip'])
def icon(name,build,split):
    def f(out,res,sm):
        reset(res,sm);build();o=objs();g=split(o);I.lights();layers(out,name,g,{},elev=.1)
    return f
def box_of(o):
    q=[o.matrix_world@v.co for v in o.data.vertices];return [min(v[i] for v in q) for i in range(3)],[max(v[i] for v in q) for i in range(3)]
def suitcase(o):
    h=[x for x in o if box_of(x)[1][2]>1.1]
    # Longer legs inside the case, so the handle can be pulled out.
    legs=[cap(.066,.6,'k',(x,0,.55)) for x in(-.27,.27)]
    return dict(handle=h+legs,body=[x for x in o if x not in h])
def house(o):
    r=[x for x in o if box_of(x)[1][2]>.3];b=[x for x in o if x not in r];return dict(roof=r,base=b,open=b)
def couple(o):
    a=[x for x in o if sum(e[1] for e in box_of(x))>0];return dict(green=a,orange=[x for x in o if x not in a])
def tent(o):
    f=[x for x in o if box_of(x)[0][2]>1.0];return dict(flag=f,body=[x for x in o if x not in f])
P=dict(start=start,suitcase=icon('suitcase',I.suitcase,suitcase),house=icon('house',I.house,house),couple=icon('couple',B.couple,couple),tent=icon('tent',B.tent,tent))
if __name__=='__main__':
    out=sys.argv[1];os.makedirs(out,exist_ok=True)
    for n in sys.argv[4].split(','):P[n](out,int(sys.argv[2]),int(sys.argv[3]))
