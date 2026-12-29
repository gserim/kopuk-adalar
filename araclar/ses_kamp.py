"""Kamp ve gelişim ekranlarının sesleri ile kamp müziği. Yardımcılar ses_uret.py'deki tanımlardan alınır,
orada hiçbir dosya yeniden yazılmaz: python3 araclar/ses_kamp.py"""
import ast, os
yol=os.path.join(os.path.dirname(os.path.abspath(__file__)),'ses_uret.py')
agac=ast.parse(open(yol,encoding='utf8').read())
tut=[d for d in agac.body if isinstance(d,(ast.Import,ast.ImportFrom,ast.FunctionDef)) or (isinstance(d,ast.Assign) and any(getattr(h,'id','') in('R','K','g','rg','T') or isinstance(h,ast.Tuple) for h in d.targets) and 'yaz(' not in ast.unparse(d))]
genel={'__file__':yol}
for d in tut:  # yalnızca tanımlar; tek harfli ara hesaplar atlanır
    if isinstance(d,ast.Assign) and getattr(d.targets[0],'id','') not in('R','K','g','rg','T'): continue
    exec(compile(ast.Module([d],[]),yol,'exec'),genel)
globals().update({k:v for k,v in genel.items() if not k.startswith('__')})
rg=genel['rg']=np.random.default_rng(404); g=genel['g']=np.random.default_rng(405)

# örse inen çekiç: iki tok vuruş ve uzun çınlama
def orsv(f,s,h): y=t(s); return (np.sin(2*np.pi*f*y)+.6*np.sin(2*np.pi*f*2.76*y)+.35*np.sin(2*np.pi*f*5.4*y))*np.exp(-y*h)+.6*zarf(bant(len(y),1200,5000),.001,60)*6*.16
def zarf(x,a,h): y=np.arange(len(x))/R; return x*np.minimum(1,y/a)*np.exp(-y*h)
genel['zarf']=zarf
x=np.zeros(int(R*1.1))
for b,k in((0,.6),(.16,1.0)): q=orsv(760,1.1-b,6.5); i=int(b*R); x[i:i+len(q)]+=q[:len(x)-i]*k
yaz('ors_ses',yanki(x,.7,.2),.5)
# şişe: mantar açılması, üç yutkunma
x=np.zeros(int(R*.75)); q=sup(300,900,.05)*z(.05,40); x[:len(q)]+=q
for i in range(3):
    q=sup(210+30*i,420+50*i,.12)*np.sin(np.pi*t(.12)/.12); k=int((.13+i*.17)*R); x[k:k+len(q)]+=q
yaz('iksir_ic',x,.45)
yaz('sise',cam(.5,7,2600,12)+.4*np.pad(sup(500,900,.12)*z(.12,14),(0,int(R*.5)-int(R*.12))),.35)
# yetenek ağacında gerilen iplik
yaz('tel_dokun',yanki(ezgi([(0,62,.8),(.07,69,.9),(.14,76,1.2)],1.4,T),1.0,.4),.42)
# kamp halkının mırıltısı
yaz('v_halk',np.concatenate([konus(210,250,.09,640,.03,20),np.zeros(500),konus(250,205,.11,820,.03,22),np.zeros(400),konus(215,235,.13,560,.03,18)]),.3)

# kamp müziği: 84 vuruş, ağır üçlü salınım, tel ve kaval; kendi ezgimiz
def m_kamp(v,a,b):
    kok=[45,45,50,45,52,50,45,45,48,50,45,52,50,48,45,45]
    ez=[(0,69,1.5),(1.5,71,.5),(2,72,2),(4,71,1),(5,69,1),(6,67,2),(8,66,1.5),(9.5,69,.5),(10,74,2),(12,72,1),(13,71,1),(14,69,2),
        (32,72,1.5),(33.5,74,.5),(34,76,2),(36,74,1),(37,72,1),(38,69,2),(40,71,1.5),(41.5,72,.5),(42,71,1),(43,67,1),(44,69,3.5)]
    for i,k in enumerate(kok):
        minor=k in(45,52)
        for m,o in((k+12,a),(k+19,b),(k+(15 if minor else 16),a)): ekle(o,i*4*v,yastik(hz(m),4.6*v),.07)
        for j,m in enumerate([0,7,12,(15 if minor else 16),12,7]): ekle(a if j%2 else b,(i*4+j*4/6)*v,tel(hz(k+m),1.5,.22),.22)
        ekle(a,i*4*v,davul(.7),.12); ekle(b,(i*4+8/3)*v,davul(.9),.08)
        for j in(1,3): ekle(b,(i*4+j)*v,tef(),.022)
    for s_,m,l in ez:
        ekle(a,s_*v,neyses(hz(m),l*v*1.02),.15); ekle(b,s_*v+.014,neyses(hz(m),l*v*1.02),.2)
        ekle(b,(s_+16)*v,tel(hz(m),1.4,.3),.24); ekle(a,(s_+16)*v+.02,tel(hz(m-12),1.4,.3),.18)
parca('muzik_kamp',84,16,m_kamp)
print('tamam')
