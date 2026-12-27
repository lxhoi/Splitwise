from PIL import Image;import os,json,shutil,glob
import sys;F=sys.argv[1].rstrip('/')+'/'
M={'bank':'bank','bell':'bell','cat-coffee':'coffee','cat-dining':'bowl','cat-flight':'plane','cat-fun':'mountain','cat-general':'tag','cat-gifts':'gift','cat-groceries':'basket','cat-health':'health','cat-internet':'router','cat-lodging':'key','cat-movies':'popcorn','cat-payment':'cash','cat-taxi':'taxi','cat-transport':'scooter','cat-utilities':'bulb','charts':'charts','cheers':'cheers','couple':'couple','crown':'crown','empty':'empty','home':'house','lock':'lock','loose':'wallet','mail':'mail','other':'tent','pizza':'pizza','receipt':'receipt','scan':'scan','search':'search','trip':'suitcase'}
S={'welcome':'welcome','pay':'pay','start':'trip','why':'why','done':'done','one':'one'}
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
put('logo',Image.open(glob.glob('../AppIcon.appiconset/*.png')[0]).convert('RGB').resize((132,132),Image.LANCZOS),'png')
