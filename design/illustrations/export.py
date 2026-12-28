from PIL import Image,ImageDraw,ImageFilter;import os,json,shutil,glob
import sys;F=sys.argv[1].rstrip('/')+'/'
M={'bank':'bank','bell':'bell','cat-coffee':'coffee','cat-dining':'bowl','cat-flight':'plane','cat-fun':'mountain','cat-general':'tag','cat-gifts':'gift','cat-groceries':'basket','cat-health':'health','cat-internet':'router','cat-lodging':'key','cat-movies':'popcorn','cat-payment':'cash','cat-taxi':'taxi','cat-transport':'scooter','cat-utilities':'bulb','charts':'charts','cheers':'cheers','couple':'couple','crown':'crown','empty':'empty','home':'house','lock':'lock','loose':'wallet','mail':'mail','other':'tent','pizza':'pizza','receipt':'receipt','scan':'scan','search':'search','trip':'suitcase'}
S={'welcome':'welcome','pay':'pay','why':'why','done':'done','one':'one'}
for d in glob.glob('*.imageset'): shutil.rmtree(d)
def put(n,im,ext,**k):
    os.makedirs(n+'.imageset');im.save(f'{n}.imageset/{n}.{ext}',**k)
    json.dump({"images":[{"filename":f"{n}.{ext}","idiom":"universal"}],"info":{"author":"xcode","version":1}},open(f'{n}.imageset/Contents.json','w'),indent=2)
for n,f in M.items():
    z=900 if n=='trip' else 460 if n in('home','couple','other','pizza') else 420
    put(n,Image.open(F+f+'.png').convert('RGBA').resize((z,z),Image.LANCZOS),'png')
for n,f in S.items():
    if not os.path.exists(F+f+'.png'): print('missing',n);continue
    im=Image.open(F+f+'.png').convert('RGB');put(n,im,'jpg',quality=90)
# The wall: lit without the roof above the eaves, in the roof's shadow below them.
a,b=[Image.open(F+f'house-{n}.png').convert('RGBA') for n in('open','base')];k=Image.new('L',a.size,0);ImageDraw.Draw(k).rectangle((0,a.height*.452,a.width,a.height),fill=255)
Image.composite(b,a,k.filter(ImageFilter.GaussianBlur(a.height*.004))).save(F+'house-wall.png')
# Layers from parts.py. The scene stays full size; the icon parts are only used on small tiles.
L={'trip-handle':'suitcase-handle','trip-body':'suitcase-body','home-roof':'house-roof','home-base':'house-wall','couple-green':'couple-green','couple-orange':'couple-orange','other-flag':'tent-flag','other-body':'tent-body'}
for n,f in L.items():put(n,Image.open(F+f+'.png').convert('RGBA').resize((300,300),Image.LANCZOS),'png')
for n in('suitcase','coin','pin','cup','ticket'):put('start-'+n,Image.open(F+f'start-{n}.png').convert('RGBA'),'png',optimize=True)
put('start-back',Image.open(F+'start-back.png').convert('RGB'),'jpg',quality=92)
put('logo',Image.open(glob.glob('../AppIcon.appiconset/*.png')[0]).convert('RGB').resize((132,132),Image.LANCZOS),'png')
