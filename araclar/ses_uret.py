"""Oyunun bütün seslerini ve müziğini matematikle üretir (numpy). Hazır örnek kullanılmaz."""
import numpy as np, wave, os
R=22050; K=os.path.join(os.path.dirname(__file__),'..','sesler'); g=np.random.default_rng(7)
def yaz(ad,x,tepe=.8):
    x=x/max(1e-9,abs(x).max())*tepe
    with wave.open(f'{K}/{ad}.wav','wb') as w:
        w.setnchannels(1);w.setsampwidth(2);w.setframerate(R);w.writeframes((x*32767).astype('<i2').tobytes())
def t(s): return np.arange(int(R*s))/R
def sup(f0,f1,s): x=t(s); return np.sin(2*np.pi*np.cumsum(np.geomspace(f0,f1,len(x)))/R)
def gur(s,n=6): return np.convolve(g.normal(size=int(R*s)),np.ones(n)/n,'same')
def z(s,h): return np.exp(-t(s)*h)
yaz('savur',gur(.18,5)*np.sin(np.pi*t(.18)/.18)**2,.35)
yaz('vur',sup(230,60,.16)*z(.16,22)+.5*gur(.16,3)*z(.16,45),.8)
yaz('ok',gur(.14,2)*z(.14,30)*.6+sup(900,300,.14)*z(.14,28)*.5,.4)
a=np.zeros(int(R*.3));b=np.sin(2*np.pi*1175*t(.3))*z(.3,16);a+=b;n=int(R*.06);a[n:]+=np.sin(2*np.pi*1568*t(.3))[:-n]*z(.3,14)[:-n];yaz('altin',a,.35)
def dizi(fs,ad_s,h,s):
    o=np.zeros(int(R*s))
    for i,f in enumerate(fs):
        k=int(i*ad_s*R);y=t(s-i*ad_s);o[k:k+len(y)]+=(np.sin(2*np.pi*f*y)+.3*np.sin(4*np.pi*f*y))*np.exp(-y*h)
    return o
yaz('sandik',dizi([392,523,659,784,1047],.09,5,1.1),.55)
yaz('seviye',dizi([330,440,554,659,880],.07,4,1.1),.55)
yaz('aci',sup(420,150,.2)*z(.2,14)+.3*gur(.2,4)*z(.2,20),.6)
yaz('kapi',sup(120,55,.4)*z(.4,8)+.6*gur(.4,9)*z(.4,12),.7)
x=t(1.0);yaz('kukreme',np.tanh(3*np.sin(2*np.pi*(85-25*x)*x+2*np.sin(2*np.pi*23*x)))*np.sin(np.pi*x)**.6+.5*gur(1.0,12)*np.sin(np.pi*x),.8)
yaz('patla',sup(150,32,.7)*z(.7,6)+.8*gur(.7,8)*z(.7,9),.9)
yaz('ates',gur(.6,7)*np.sin(np.pi*t(.6)/.6)*(1+.5*np.sin(2*np.pi*17*t(.6))),.5)
yaz('buz',(np.sin(2*np.pi*2100*t(.25))+np.sin(2*np.pi*2870*t(.25)))*z(.25,22)+.4*gur(.25,1)*z(.25,40),.4)
yaz('tik',sup(700,500,.05)*z(.05,50),.4)
# ikinci aşama kahramanlarının sesleri
def ney(f,s,h): 
    y=t(s); v=1+.012*np.sin(2*np.pi*5.5*y)*np.minimum(1,y*6)
    ph=2*np.pi*np.cumsum(f*v)/R
    return (np.sin(ph)+.35*np.sin(2*ph)+.12*np.sin(3*ph)+.12*gur(s,3))*np.minimum(1,y*40)*np.exp(-y*h)
yaz('ney',ney(587,.32,8),.4)
x=np.zeros(int(R*1.2))
for i,f in enumerate([440,523,659]):
    k=int(i*.18*R); n=ney(f,1.2-i*.18,2.6); x[k:k+len(n)]+=n
yaz('sifa',x,.5)
yaz('fisek',sup(500,1500,.3)*np.sin(np.pi*t(.3)/.3)*.5+gur(.3,3)*z(.3,9),.4)
yaz('kur',np.concatenate([sup(300,500,.07)*z(.07,20),gur(.05,2)*.3,sup(600,900,.12)*z(.12,18)]),.5)
yaz('civi',sup(1400,400,.07)*z(.07,45)+.6*gur(.07,1)*z(.07,60),.35)
yaz('kalkan',(np.sin(2*np.pi*640*t(.4))+.7*np.sin(2*np.pi*1013*t(.4))+.4*np.sin(2*np.pi*1690*t(.4)))*z(.4,10),.45)

# üçüncü aşama
yaz('kilic',gur(.2,2)*np.sin(np.pi*t(.2)/.2)**2*.6+(np.sin(2*np.pi*2300*t(.2))+np.sin(2*np.pi*3170*t(.2)))*z(.2,18)*.35,.4)
yaz('yildiz',dizi([1319,1760,2093],.04,12,.35),.35)
x=t(.16); yaz('hav',np.tanh(3*np.sin(2*np.pi*np.cumsum(np.geomspace(420,240,len(x)))/R))*np.sin(np.pi*x/.16)+.4*gur(.16,4)*np.sin(np.pi*x/.16),.4)
yaz('elmas',dizi([1568,2093,2637],.07,8,.6),.4)

# ---------------- dördüncü aşama: ortam, adımlar, canavarlar, müzik ----------------
rg=np.random.default_rng(99)
def bant(n,f1,f2,egim=1.0):
    """Başı sonuna bağlanan (döngüye uygun) süzülmüş gürültü."""
    F=np.fft.rfftfreq(n,1/R); H=np.exp(-((np.log(F+1e-6)-np.log((f1*f2)**.5))/(np.log(f2/f1)/2))**2/2)
    return np.fft.irfft(H*np.exp(2j*np.pi*rg.random(len(F)))*(1+F)**(-egim*.2),n)
def don(n,kat,faz=0): return np.sin(2*np.pi*kat*np.arange(n)/n+faz)
n=R*12
r=bant(n,90,420)/1; r/=r.std(); u=bant(n,500,1100); u/=u.std()
yaz('ruzgar',r*(.55+.3*don(n,2)+.15*don(n,5,1))+.32*u*np.clip(.35+.5*don(n,3,2)+.3*don(n,7,.5),0,None)**2,.5)
n=R*5; a=bant(n,70,500); a/=a.std(); a*=.25*(1+.3*don(n,9))
for _ in range(85):
    k=rg.integers(0,n); L=int(R*rg.uniform(.004,.022)); a[(k+np.arange(L))%n]+=rg.normal(size=L)*np.exp(-np.arange(L)/(L/4))*rg.uniform(.6,3.2)
yaz('ates_dongu',np.tanh(a*.7),.5)
def zarf(x,a,h):
    x=x/max(1e-9,abs(x).max()); y=np.arange(len(x))/R; return x*np.minimum(1,y/a)*np.exp(-y*h)
for k in (1,2,3):  # karda adım: gıcırtılı, iki parçalı
    L=int(R*.2); x=zarf(bant(L,700+90*k,2600),.012,19); x/=abs(x).max(); y2=np.zeros(L); m=int(R*.05); z2=zarf(bant(L,1200,3600),.02,26); z2/=abs(z2).max(); y2[m:]=z2[:-m]
    yaz(f'adim_kar{k}',x+.55*y2,.4)
    L=int(R*.13); y=t(.13); yaz(f'adim_buz{k}',(np.sin(2*np.pi*(1500+170*k)*y)+.6*np.sin(2*np.pi*(2450+90*k)*y))*np.exp(-y*60)+.7*zarf(bant(len(y),1800,5200),.002,55)*6*.16,.32)
def cam(s,adet,f0,h):
    o=np.zeros(int(R*s))
    for _ in range(adet):
        k=int(rg.uniform(0,.45)**1.6*len(o)); y=np.arange(len(o)-k)/R; f=f0*rg.uniform(.6,2.4)
        o[k:]+=np.sin(2*np.pi*f*y)*np.exp(-y*rg.uniform(h,h*2.5))*rg.uniform(.3,1)
    return o
x=cam(.7,26,2100,14); x+=.9*zarf(bant(len(x),900,5200),.001,22)*8*.16; yaz('buz_kir',x,.5)
x=cam(.45,10,3200,16); yaz('buz_cin',x,.32)
def konus(f0,f1,s,form,titre=0,ht=0):
    y=t(s); f=np.geomspace(f0,f1,len(y))*(1+titre*np.sin(2*np.pi*ht*y)); ph=2*np.pi*np.cumsum(f)/R; o=np.zeros(len(y))
    for k in range(1,14): o+=np.sin(k*ph)/k**.8*np.exp(-((k*f-form)/(form*.45))**2)
    return o*np.sin(np.pi*np.minimum(1,y/s))**.6
yaz('v_buzcuk',np.concatenate([konus(330,520,.1,900),konus(520,300,.14,700)]),.38)
yaz('v_kiragi',np.concatenate([konus(620,560,.13,700,.02,30),np.zeros(int(R*.04)),konus(600,430,.24,650,.03,24)]),.34)
x=konus(180,120,.35,600,.12,38)+.25*zarf(bant(int(R*.35),500,2500),.05,4)*5*.16; yaz('v_sarkit',x,.4)
L=int(R*.55); x=bant(L,60,300); x/=x.std(); yaz('yuvarlan',x*np.sin(np.pi*t(.55)/.55)*(1+.8*np.sign(np.sin(2*np.pi*21*t(.55)))),.45)
yy=t(1.7); x=konus(95,52,1.7,330,.06,17)*1.6+.35*konus(190,100,1.7,900,.09,23); b=bant(len(yy),120,900); b/=b.std(); yaz('kukreme',np.tanh(2.2*x+.22*b*np.sin(np.pi*yy/1.7)),.85)
yaz('dev_adim',sup(95,34,.4)*z(.4,10)+.4*zarf(bant(int(R*.4),80,500),.002,14)*6*.16,.7)
y=t(.9); yaz('kalp_atis',(np.sin(2*np.pi*np.cumsum(np.geomspace(78,42,len(y)))/R)*np.exp(-y*16)+np.where(y>.24,.7*np.sin(2*np.pi*46*(y-.24))*np.exp(-np.clip(y-.24,0,None)*15),0)),.8)
# vuruşlar: gövdeli ve katmanlı
x=sup(170,48,.24)*z(.24,17)+.7*zarf(bant(int(R*.24),900,4200),.001,42)*6*.16+.18*cam(.24,6,2300,30); yaz('vur',x,.75)
x=sup(120,32,.4)*z(.4,10)+.8*zarf(bant(int(R*.4),500,3500),.001,24)*7*.16+.3*cam(.4,10,1700,18); yaz('vur_agir',x,.9)
yaz('kapi',np.concatenate([cam(.12,8,900,18)*.6,sup(90,38,.45)*z(.45,8)+.5*cam(.45,14,1500,12)]),.7)
yaz('uzerine',sup(900,1100,.035)*z(.035,60),.16)
yaz('tik',np.concatenate([sup(520,700,.03)*z(.03,40),sup(800,760,.09)*z(.09,34)]),.3)
def yanki(x,s=1.6,islak=.35):
    n2=len(x)+int(R*s); k=rg.normal(size=int(R*s))*np.exp(-np.arange(int(R*s))/R*4.2/s); k=np.convolve(k,np.ones(6)/6,'same')
    w=np.fft.irfft(np.fft.rfft(x,n2)*np.fft.rfft(k,n2),n2); w/=max(1e-9,abs(w).max()); o=np.zeros(n2); o[:len(x)]=x/abs(x).max(); return o+islak*w
def tel(f,s,sert=.5,sonum=.996):
    """Karplus-Strong: bağlama benzeri tel sesi."""
    N=max(2,int(R/f)); L=int(R*s); b=rg.uniform(-1,1,N); b=np.convolve(b,np.ones(3)/3,'same')*(1-sert)+b*sert; o=np.empty(L)
    for i in range(0,L,N):
        m=min(N,L-i); o[i:i+m]=b[:m]; b=sonum*.5*(b+np.roll(b,1))
    return o
def ekle(o,bas,x,kaz): i=(int(bas*R)+np.arange(len(x)))%len(o); np.add.at(o,i,x*kaz)
def hz(m): return 440*2**((m-69)/12)
def yastik(f,s): y=t(s); return (np.sin(2*np.pi*f*y)+.8*np.sin(2*np.pi*f*1.005*y)+.35*np.sin(4*np.pi*f*.997*y))*np.sin(np.pi*y/s)**.9
def davul(d=1.0): return sup(150*d,46,.5)*z(.5,9)+.25*gur(.5,5)*z(.5,40)
def tef(): return gur(.12,1)*z(.12,38)+.4*np.sin(2*np.pi*5200*t(.12))*z(.12,40)
def neyses(f,s):
    y=t(s); v=1+.011*np.sin(2*np.pi*5.2*y)*np.clip(y*2.2-.4,0,1); ph=2*np.pi*np.cumsum(f*v)/R; b=bant(len(y),f*.9,f*3); b/=b.std()
    return (np.sin(ph)+.42*np.sin(2*ph)+.14*np.sin(3*ph)+.09*b)*np.minimum(1,y*9)*np.minimum(1,(s-y)*7)
def dongu_yanki(o,s=2.2,islak=.4):
    k=np.zeros(len(o)); L=int(R*s); k[:L]=rg.normal(size=L)*np.exp(-np.arange(L)/R*4/s); w=np.fft.irfft(np.fft.rfft(o)*np.fft.rfft(k)*np.exp(-np.fft.rfftfreq(len(o),1/R)/2600),len(o)); return o/abs(o).max()+islak*w/abs(w).max()
def stereo(ad,sol,sag,tepe=.7):
    x=np.stack([sol,sag],1); x=np.tanh(x/abs(x).max()*1.25)/np.tanh(1.25)*tepe
    with wave.open(f'{K}/{ad}.wav','wb') as w: w.setnchannels(2);w.setsampwidth(2);w.setframerate(R);w.writeframes((x*32767).astype('<i2').tobytes())
def parca(ad,bpm,olcu,cal):
    v=60/bpm; n=int(R*v*4*olcu); a,b=np.zeros(n),np.zeros(n); cal(v,a,b); stereo(ad,dongu_yanki(a),dongu_yanki(b))
# harita: 72 vuruş, hicaz esintili sakin ezgi
def m_harita(v,a,b):
    kok=[50,50,55,50,53,51,57,50]*2; ez=[(0,69,2),(2,70,1),(3,69,1),(4,66,3),(7,67,1),(8,69,2),(10,72,2),(12,70,1),(13,69,1),(14,67,2),(16,66,2),(18,67,1),(19,69,1),(20,70,2),(22,69,1),(23,67,1),(24,66,1.5),(25.5,63,1.5),(27,62,5)]
    for i,k in enumerate(kok):
        for m,o in((k,a),(k+7,b),(k+12,a)): ekle(o,i*4*v,yastik(hz(m),4.7*v),.12)
        for j,m in enumerate([0,7,12,7,16 if k in(55,53) else 12,7,12,19]): ekle(a if j%2 else b,(i*4+j/2)*v,tel(hz(k+m),1.6,.25),.17)
    for tur in(0,1):
        for s_,m,l in ez:
            x=neyses(hz(m+(0 if tur==0 else 0)),l*v*1.02); ekle(a,(tur*32+s_)*v,x,.2 if tur else .13); ekle(b,(tur*32+s_)*v+.012,x,.14 if tur else .2)
parca('muzik_harita',72,16,m_harita)
# zindan: 118 vuruş, davul ve bağlama
def m_zindan(v,a,b):
    kok=[40,40,41,40,43,41,38,40]*2; riff=[0,12,0,13,12,0,7,8]
    for i,k in enumerate(kok):
        for d in(0,1.5,2,3.5): ekle(a,(i*4+d)*v,davul(),.5); ekle(b,(i*4+d)*v,davul(),.5)
        for j in range(8): ekle(b if j%2 else a,(i*4+j/2)*v,tef(),.05+.05*(j%4==2))
        for j,m in enumerate(riff): ekle(a if j%3 else b,(i*4+j/2)*v,tel(hz(k+m),.7,.6,.993),.3)
        ekle(a,i*4*v,yastik(hz(k+12),4.4*v),.1); ekle(b,i*4*v,yastik(hz(k+19),4.4*v),.09)
        if i>=8:
            for s_,m,l in [[(0,76,1),(1,77,.5),(1.5,76,.5),(2,72,1),(3,71,1)],[(0,72,1.5),(1.5,71,.5),(2,68,2)]][i%2]: ekle(a,(i*4+s_)*v,tel(hz(m-12),1.1,.5),.3); ekle(b,(i*4+s_)*v+.02,tel(hz(m),1.1,.5),.2)
parca('muzik_zindan',118,16,m_zindan)
# boss: 142 vuruş, ağır davullar
def m_boss(v,a,b):
    kok=[38,38,39,38,36,38,41,39]*2
    for i,k in enumerate(kok):
        for d in(0,.75,1.5,2.5,3,3.5): ekle(a,(i*4+d)*v,davul(.8),.62); ekle(b,(i*4+d)*v,davul(.8),.62)
        for j in range(16): ekle(b if j%2 else a,(i*4+j/4)*v,tef(),.045+.05*(j%4==0))
        for j in range(8): x=np.tanh(3*tel(hz(k+(12 if j in(3,6) else 0)),.45,.9,.99)); ekle(a,(i*4+j/2)*v,x,.2); ekle(b,(i*4+j/2)*v+.008,x,.2)
        for m,o in((k+12,a),(k+18 if i%4==2 else k+19,b),(k+24,a)):
            y=t(3.9*v); ekle(o,i*4*v,np.tanh(2*np.sin(2*np.pi*hz(m)*y+.6*np.sin(2*np.pi*4.6*y)))*np.sin(np.pi*y/(3.9*v))**.5,.085)
        if i>=4:
            for s_,m,l in [[(0,74,.5),(.5,75,.5),(1,74,1),(2,70,.5),(2.5,69,.5),(3,70,1)],[(0,69,1),(1,66,1),(2,67,.5),(2.5,66,.5),(3,62,1)]][i%2]: x=neyses(hz(m),l*v); ekle(a,(i*4+s_)*v,x,.16); ekle(b,(i*4+s_)*v+.015,x,.16)
parca('muzik_boss',142,16,m_boss)
def ezgi(l,s,ses): 
    o=np.zeros(int(R*s))
    for b,m,u in l: x=ses(hz(m),u); k=int(b*R); x=x[:len(o)-k]; o[k:k+len(x)]+=x
    return o
T=lambda f,s: tel(f,s,.35)
yaz('oda_temiz',yanki(ezgi([(0,62,.9),(.09,66,.9),(.18,69,.9),(.3,74,1.4)],1.6,T)),.5)
yaz('zafer',yanki(ezgi([(0,62,.5),(.18,66,.5),(.36,69,.5),(.54,74,.9),(.95,72,.4),(1.15,74,1.6),(1.15,69,1.6),(1.15,66,1.6)],2.9,lambda f,s:neyses(f,s)+tel(f,s,.4))),.6)
yaz('yenilgi',yanki(ezgi([(0,69,.6),(.45,67,.6),(.9,66,.7),(1.4,62,1.6)],3.1,neyses)),.5)
yaz('nimet',yanki(ezgi([(0,74,1),(.06,78,1),(.12,81,1),(.18,86,1.3)],1.5,T),1.2,.5),.45)
yaz('gorev',yanki(ezgi([(0,69,.6),(.12,74,1)],1.1,T)),.42)
yaz('seri_ses',ezgi([(0,81,.4),(.05,86,.5)],.55,T),.35)
yaz('kilit_ac',yanki(np.concatenate([cam(.18,8,1200,20)*.5,ezgi([(0,62,.8),(.1,69,.8),(.2,74,.8),(.3,81,1.5)],1.9,T)])),.55)

# ---------------- beşinci aşama: Eğrelti, Kızıltoprak, Demirkale ----------------
def yerlestir(o,bas,x,k): i=(int(bas*R)+np.arange(len(x)))%len(o); np.add.at(o,i,x*k)
n=R*14
a=bant(n,200,900); a/=a.std(); o=a*.12*(1+.4*don(n,2)); c=bant(n,3600,5200); c/=c.std(); o+=.09*c*np.clip(don(n,14*19),0,1)*(.6+.4*don(n,3))  # yaprak + böcek
for _ in range(17):  # kuş ve kurbağa
    if rg.random()<.6:
        f=rg.uniform(1300,2800); q=np.concatenate([konus(f,f*rg.uniform(1.1,1.5),.09,f*1.2) for _ in range(rg.integers(2,5))]); yerlestir(o,rg.uniform(0,14),q,rg.uniform(.15,.5))
    else: yerlestir(o,rg.uniform(0,14),np.concatenate([konus(190,150,.13,500,.3,60),np.zeros(1500),konus(180,140,.16,480,.3,60)]),.5)
yaz('ortam_orman',o,.5)
a=bant(n,120,700); a/=a.std(); b=bant(n,1500,5500); b/=b.std(); yaz('ortam_col',a*(.4+.3*don(n,2)+.12*don(n,7,1))+.42*b*np.clip(.3+.45*don(n,3,1)+.2*don(n,8),0,None)**1.6,.48)
a=bant(n,45,160); a/=a.std(); o=a*.5
for k in range(14):
    if k%2==0: yerlestir(o,k+rg.uniform(0,.3),cam(.6,5,520,9),.5)
    if k%4==1: yerlestir(o,k,sup(70,40,.7)*z(.7,5),.9)
for f in(55,82.5,110): o+=.18*np.sin(2*np.pi*round(f*14)*np.arange(n)/n)*(.7+.3*don(n,3,f))
yaz('ortam_kale',o,.45)
for k in(1,2,3):
    yaz(f'adim_ot{k}',zarf(bant(int(R*.17),1400+200*k,4200),.02,24)+.5*zarf(bant(int(R*.17),200,600),.004,30),.32)
    yaz(f'adim_kum{k}',zarf(bant(int(R*.22),500+90*k,2100),.03,17),.36)
    x=sup(190+20*k,90,.11)*z(.11,42)+.6*zarf(bant(int(R*.11),1500,5000),.001,60)+.12*cam(.11,3,2600,40); yaz(f'adim_tas{k}',x,.34)
    x=zarf(bant(int(R*.28),400,1700),.03,13); y=t(.28); x+=.5*np.sin(2*np.pi*np.cumsum(240+60*k+900*y)/R)*np.exp(-((y-.12)/.03)**2); yaz(f'adim_su{k}',x,.36)
yaz('v_cirpan',np.concatenate([konus(700,1150,.09,1500,.05,50),konus(1100,620,.16,1300,.08,45)]),.36)
yaz('v_tukuren',konus(260,190,.42,700,.18,28),.4)
yaz('v_taskafa',np.tanh(2*konus(170,120,.38,420,.15,22)),.42)
yaz('v_kazgan',np.concatenate([konus(420,620,.08,900),konus(560,380,.12,800),konus(420,600,.09,900)]),.32)
x=np.zeros(int(R*.36)); [yerlestir(x,i*.045,zarf(bant(int(R*.03),1800,4200),.001,120),1-.09*i) for i in range(7)]; yaz('v_akrep',x,.34)
yaz('v_cakil',np.tanh(1.6*konus(120,85,.45,300,.2,14))+.4*zarf(bant(int(R*.45),300,1200),.05,6),.44)
yaz('v_cakilcik',konus(360,280,.2,620,.1,25),.34)
yaz('v_muhafiz',np.concatenate([konus(170,210,.11,600),np.zeros(700),konus(210,150,.17,520)])+0,.4)
x=np.concatenate([zarf(bant(int(R*.05),2000,5000),.001,90),np.zeros(1400),zarf(bant(int(R*.07),1200,3600),.001,60)]); yaz('v_nisanci',x,.34)
yaz('v_topcu',np.concatenate([konus(150,140,.16,480),konus(130,175,.2,520)]),.4)
yaz('olum_dino',np.concatenate([konus(760,420,.2,1100,.06,30),konus(400,190,.2,700,.1,24)])+0,.42)
yaz('tas_kir',sup(110,45,.5)*z(.5,9)+.9*zarf(bant(int(R*.5),250,1600),.001,13)+.25*cam(.5,12,700,22),.6)
yaz('metal_kir',cam(.8,16,640,7)+.5*zarf(bant(int(R*.8),600,4000),.001,20)+.4*sup(140,60,.8)*z(.8,14),.5)
yy=t(1.9); x=konus(140,62,1.9,460,.09,19)*1.7+.6*konus(280,150,1.9,1100,.12,27); b=bant(len(yy),200,1300); b/=b.std(); yaz('kukre_dino',np.tanh(2.4*x+.25*b*np.sin(np.pi*yy/1.9)),.85)
yy=t(1.6); b=bant(len(yy),70,420); b/=b.std(); c=bant(len(yy),1800,5200); c/=c.std(); yaz('kukre_solucan',np.tanh(1.5*b*np.sin(np.pi*yy/1.6)**.6+1.2*konus(75,48,1.6,240,.2,31)+.35*c*np.sin(np.pi*yy/1.6)**3),.85)
def pirinc(f,s):
    y=t(s); ph=2*np.pi*np.cumsum(f*(1+.02*np.exp(-y*18)+.004*np.sin(2*np.pi*5*y)))/R; return sum(np.sin(k*ph)/k**(1.1+1.5*np.exp(-y*7)) for k in range(1,12))*np.minimum(1,y*14)*np.minimum(1,(s-y)*9)
x=np.zeros(int(R*1.7)); [yerlestir(x,b_,pirinc(f,s_),1) for b_,f,s_ in((0,196,.28),(.3,196,.28),(.6,261.6,1.0),(.6,130.8,1.0))]; yaz('boru',yanki(x,1.0,.3),.7)
yaz('tukur',np.concatenate([zarf(bant(int(R*.07),700,2600),.03,18),sup(520,160,.16)*z(.16,15)+.5*zarf(bant(int(R*.16),300,1200),.004,20)]),.45)
yaz('gulle',sup(190,48,.4)*z(.4,10)+.9*zarf(bant(int(R*.4),300,2400),.001,18),.7)
y=t(2.2); yaz('can',sum(k_*np.sin(2*np.pi*f*y)*np.exp(-y*h) for f,k_,h in((294,1,1.5),(589,.7,2.2),(705,.5,2.8),(881,.4,3.4),(1240,.25,5),(1770,.18,7)))*np.minimum(1,y*400),.55)
x=zarf(bant(int(R*.9),600,3800),.05,3.4); x+=.4*cam(.9,22,900,18); yaz('su_fiski',x+.8*np.pad(cam(.2,9,1500,25),(0,len(x)-int(R*.2))),.5)
yaz('cicek_ac',yanki(ezgi([(0,79,.7),(.07,83,.7),(.14,86,.7),(.21,91,1.0)],1.2,T),1.2,.6),.42)
marimba=lambda f,s:(np.sin(2*np.pi*f*t(s))*np.exp(-t(s)*7)+.35*np.sin(2*np.pi*f*3.93*t(s))*np.exp(-t(s)*22))*np.minimum(1,t(s)*300)
def tom(f): return sup(f*1.5,f,.35)*z(.35,11)
def m_egrelti(v,a,b):  # 104 vuruş: tahta vurmalılar, kaval
    kok=[45,45,50,45,43,45,52,45]*2; dz=[0,3,5,7,10,12,15,17]
    for i,k in enumerate(kok):
        for d,f in((0,75),(.75,110),(1.5,90),(2,75),(2.75,130),(3.25,110),(3.5,90)): yerlestir(a,(i*4+d)*v,tom(f),.5); yerlestir(b,(i*4+d)*v+.006,tom(f*1.02),.5)
        for j in range(16): yerlestir(b if j%2 else a,(i*4+j/4)*v,zarf(bant(int(R*.07),2500,6500),.004,60),.05+.05*(j%4==2))
        for j,m in enumerate([0,7,12,7,15,12,7,10]): yerlestir(a if j%3==0 else b,(i*4+j/2)*v,marimba(hz(k+m),.6),.32)
        yerlestir(a,i*4*v,yastik(hz(k),4.4*v),.12); yerlestir(b,i*4*v,yastik(hz(k+7),4.4*v),.1)
        if i>=6:
            for s_,m,l in [[(0,69,1),(1,72,.5),(1.5,74,1.5),(3,72,1)],[(0,69,.5),(.5,67,.5),(1,64,2.5)],[(0,76,1),(1,74,.5),(1.5,72,.5),(2,69,1.8)]][i%3]: x=neyses(hz(m),l*v); yerlestir(a,(i*4+s_)*v,x,.2); yerlestir(b,(i*4+s_)*v+.015,x,.15)
parca('muzik_egrelti',104,16,m_egrelti)
def m_kizil(v,a,b):  # 112 vuruş: hicaz bağlama, darbuka
    kok=[45,45,46,45,50,46,45,45]*2
    for i,k in enumerate(kok):
        for d,s_ in((0,1),(1.5,1),(2,1),(3.5,.6)): yerlestir(a,(i*4+d)*v,davul(.9),.5*s_); yerlestir(b,(i*4+d)*v,davul(.9),.5*s_)
        for d in(.5,1,1.25,2.5,3,3.25,3.75): yerlestir(b,(i*4+d)*v,zarf(bant(int(R*.09),900,3600),.001,48),.2); yerlestir(a,(i*4+d)*v+.008,zarf(bant(int(R*.09),1100,4200),.001,48),.16)
        for j,m in enumerate([0,12,13,12,16,13,12,7]): yerlestir(a if j%2 else b,(i*4+j/2)*v,tel(hz(k+m),.9,.55,.995),.3)
        yerlestir(a,i*4*v,yastik(hz(k+12),4.4*v),.09); yerlestir(b,i*4*v,yastik(hz(k+19),4.4*v),.08)
        if i>=4:
            for s_,m,l in [[(0,69,.5),(.5,70,.5),(1,73,1),(2,74,.5),(2.5,73,.5),(3,70,1)],[(0,69,1.5),(1.5,67,.5),(2,65,.5),(2.5,67,.5),(3,69,1)],[(0,76,1),(1,77,.5),(1.5,76,.5),(2,74,.5),(2.5,73,.5),(3,70,1)],[(0,69,3.5)]][i%4]: x=tel(hz(m),l*v+.5,.7,.997); yerlestir(a,(i*4+s_)*v,x,.36); yerlestir(b,(i*4+s_)*v+.012,x,.3)
parca('muzik_kizil',112,16,m_kizil)
def m_demir(v,a,b):  # 120 vuruş: marş, pirinç ve trampet
    kok=[43,43,39,41,43,46,41,43]*2
    for i,k in enumerate(kok):
        for d in(0,2): yerlestir(a,(i*4+d)*v,davul(.85),.7); yerlestir(b,(i*4+d)*v,davul(.85),.7)
        for d in(1,1.5,1.75,3,3.25,3.5,3.75): x=zarf(bant(int(R*.12),900,5200),.001,34); yerlestir(a,(i*4+d)*v,x,.24 if d in(1,3) else .11); yerlestir(b,(i*4+d)*v+.005,x,.24 if d in(1,3) else .11)
        for d in(0,1,2,3): yerlestir(a,(i*4+d)*v,np.tanh(2*tel(hz(k-(0 if d%2==0 else 5)),.5,.8,.992)),.26); yerlestir(b,(i*4+d)*v,np.tanh(2*tel(hz(k-(0 if d%2==0 else 5)),.5,.8,.992)),.26)
        if i%4==3: yerlestir(b,(i*4+3)*v,cam(.5,6,900,12),.3)
        for m,o_ in((k+12,a),(k+19,b)): yerlestir(o_,i*4*v,yastik(hz(m),4.3*v),.1)
        if i>=2:
            for s_,m,l in [[(0,67,1),(1,67,.5),(1.5,70,.5),(2,74,1.5),(3.5,72,.5)],[(0,70,1),(1,69,1),(2,67,1.8)],[(0,75,1),(1,74,.5),(1.5,72,.5),(2,70,1),(3,72,1)],[(0,74,1.5),(1.5,69,.5),(2,67,1.9)]][i%4]: x=pirinc(hz(m-12),l*v*.95); yerlestir(a,(i*4+s_)*v,x,.13); yerlestir(b,(i*4+s_)*v+.014,x,.11)
parca('muzik_demirkale',120,16,m_demir)
# başarım ve konuşma sahnesi
yaz('basarim',yanki(ezgi([(0,72,.6),(.1,76,.6),(.2,79,.7),(.34,84,1.0),(.34,76,.5)],1.5,T),1.5,.45),.5)
yaz('yazi',sup(430,360,.045)*z(.045,55)+.25*sup(860,700,.045)*z(.045,80),.26)

# ---------------- altıncı aşama: evreli boss'lar ve vuruş hissi ----------------
rg=np.random.default_rng(606)
def kat(s,*ps):
    """Parçaları (başlangıç sn, dizi, şiddet) tek sese toplar."""
    o=np.zeros(int(R*s))
    for b,x,k in ps: i=int(b*R); x=x[:len(o)-i]; o[i:i+len(x)]+=x/max(1e-9,abs(x).max())*k
    return o
def bg(s,f1,f2): x=bant(int(R*s),f1,f2); return x/abs(x).max()
yaz('kritik',kat(.34,(0,(np.sin(2*np.pi*1860*t(.34))+.6*np.sin(2*np.pi*2790*t(.34))+.35*np.sin(2*np.pi*4410*t(.34)))*z(.34,15),.6),(0,zarf(bg(.06,1500,6000),.001,60),.6)),.4)
yaz('agir_vurus',np.tanh(1.6*kat(.42,(0,sup(150,30,.42)*z(.42,9),1),(0,zarf(bg(.2,300,2200),.001,24),.7),(.03,zarf(bg(.2,80,300),.004,16),.5))),.9)
yaz('zirh_kir',kat(1.1,(0,cam(1.0,34,900,9),1),(0,sup(180,40,.5)*z(.5,8),.9),(0,zarf(bg(.5,700,5000),.001,14),.7),(.14,cam(.7,18,1700,12),.5)),.75)
y=t(1.0); yaz('evre',yanki(kat(1.1,(0,np.sin(2*np.pi*np.cumsum(np.geomspace(70,330,len(y)))/R)*y**2,.7),(0,bg(1.0,200,2400)*y**3,.6),(.62,sup(120,30,.45)*z(.45,7),1)),.9,.3),.7)
x=np.zeros(int(R*1.1)); [yerlestir(x,.08+i*.1+rg.uniform(0,.04),cam(.22,5,1100+i*160,26),.35+.07*i) for i in range(8)]; yaz('buz_yar',x+.5*kat(1.1,(0,bg(1.0,60,260)*np.sin(np.pi*t(1.0)),1)),.55)
yaz('cig',np.tanh(1.4*kat(1.3,(0,bg(1.3,50,420)*np.sin(np.pi*np.minimum(1,t(1.3)/1.3))**.5,1),(0,sup(100,30,.7)*z(.7,5),.9),(.1,zarf(bg(1.0,900,3800),.05,4),.35))),.85)
yaz('kok',kat(.5,(0,zarf(bg(.3,180,900),.003,14),.9),(0,sup(90,190,.12)*z(.12,14),.8),(.04,cam(.18,7,420,24),.4),(.1,zarf(bg(.3,1200,3800),.02,16),.25)),.6)
y=t(1.1); yaz('nefes',bg(1.1,260,1500)*np.sin(np.pi*y/1.1)**.7*(1+.35*np.sin(2*np.pi*23*y))+.35*konus(105,80,1.1,420,.1,21),.6)
y=t(2.6); yaz('girdap',bg(2.6,160,1100)*(.55+.45*np.sin(2*np.pi*(1.2*y+.55*y*y)))*np.sin(np.pi*y/2.6)**.5+.5*bg(2.6,40,150)*np.sin(np.pi*y/2.6),.6)
yaz('kapan',np.tanh(1.5*kat(.6,(0,sup(210,42,.5)*z(.5,9),1),(0,zarf(bg(.12,900,4500),.001,40),.9),(.02,cam(.3,8,600,22),.5))),.85)
y=t(1.2); yaz('buhar',bg(1.2,1800,6500)*np.minimum(1,y*9)*np.exp(-y*2.6)+.35*np.sin(2*np.pi*np.cumsum(np.geomspace(1500,900,len(y)))/R)*np.minimum(1,y*7)*np.exp(-y*5)+.4*bg(1.2,60,240)*np.exp(-y*4),.55)

# ---------------- altıncı aşama: özel odalar, ikinci canavarlar, ara boss'lar ----------------
rg=np.random.default_rng(606)
def art(*p): return np.concatenate([q if not np.isscalar(q) else np.zeros(int(R*q)) for q in p])
yaz('v_kandil',yanki(ezgi([(0,86,.5),(.09,90,.5),(.17,93,.6)],.75,lambda f,s:np.sin(2*np.pi*f*t(s))*np.exp(-t(s)*7)*(1+.3*np.sin(2*np.pi*9*t(s)))),.8,.4),.3)
yaz('v_koruk',art(zarf(bant(int(R*.34),350,1500),.2,3)*np.linspace(.3,1,int(R*.34)),konus(210,320,.12,620)*.5),.36)
x=bant(int(R*.95),300,2600); x/=x.std(); yaz('koruk_ufle',x*np.sin(np.pi*np.minimum(1,t(.95)/.95))**.7*(1+.25*np.sin(2*np.pi*13*t(.95))),.45)
yaz('v_ekici',art(konus(300,390,.09,820,.05,40),.03,konus(420,300,.13,700,.05,40)),.36)
yaz('v_asirgan',art(konus(820,1180,.06,1700),.02,konus(900,1300,.06,1800),.02,konus(1250,760,.12,1500,.08,38)),.34)
yaz('v_serap',yanki(ezgi([(0,81,.8),(.05,82,.8),(.12,85,.9)],.8,lambda f,s:np.sin(2*np.pi*f*t(s)+3*np.sin(2*np.pi*6*t(s)))*np.minimum(1,t(s)*14)*np.exp(-t(s)*5)),.9,.55),.32)
yaz('v_patlangac',art(konus(260,360,.1,520,.1,30),.02,konus(260,420,.13,560,.12,34)),.38)
yaz('v_sancaktar',art(pirinc(294,.12)*.5,.02,pirinc(392,.2)*.5),.36)
x=np.zeros(int(R*.42)); [yerlestir(x,i*.055,cam(.09,4,1500+160*i,40),.8) for i in range(6)]; yaz('v_kancaci',x+.7*np.pad(konus(150,190,.2,480),(0,len(x)-int(R*.2))),.38)
x=np.zeros(int(R*.5)); [yerlestir(x,i*.036,cam(.07,3,1900-60*i,46),.7) for i in range(11)]; yaz('kanca',x+sup(900,240,.5)*z(.5,9)*.35,.42)
yaz('v_buzdede',np.tanh(1.8*konus(118,74,.8,300,.14,11))+.35*cam(.8,16,1500,12),.6)
yy=t(.85); b=bant(len(yy),400,2200); b/=b.std(); yaz('v_dikenana',np.tanh(1.7*konus(190,104,.85,520,.2,17)+.18*b*np.sin(np.pi*yy/.85)),.55)
yaz('v_topac',np.tanh(1.5*sup(90,230,.8)*(1+.6*np.sin(2*np.pi*np.cumsum(np.linspace(9,34,int(R*.8)))/R)))*np.sin(np.pi*t(.8)/.8)**.5+.3*zarf(bant(int(R*.8),250,1100),.3,2),.55)
x=bant(int(R*.9),900,4200); x/=x.std(); yaz('v_kazan',.35*x*np.clip(t(.9)*2.4,0,1)*np.exp(-np.clip(t(.9)-.5,0,None)*9)+np.tanh(1.6*konus(105,88,.9,260,.1,24))+.4*cam(.9,8,420,7),.55)
x=np.zeros(int(R*.75)); [yerlestir(x,.05+i*.062+rg.uniform(0,.02),sup(230+rg.uniform(-40,130),520+rg.uniform(-60,260),.055)*np.sin(np.pi*t(.055)/.055),rg.uniform(.5,1)) for i in range(10)]; yaz('v_fokur',x+.12*zarf(bant(len(x),1500,4000),.2,4),.42)
yaz('kasa',art(cam(.05,4,2600,60),dizi([1319,1760,2349],.055,9,.45)),.4)
yaz('lanet',yanki(np.tanh(1.4*konus(92,61,1.1,250,.05,7))+.35*ezgi([(0,50,1.1),(0,56,1.1),(.1,61,1.0)],1.1,yastik),1.4,.6),.55)
yaz('muhur',yanki(sup(160,70,.35)*z(.35,11)+.6*ezgi([(0,69,.35),(.05,76,.3)],.35,T),1.0,.45),.5)
yaz('yikil',sup(95,30,1.1)*z(1.1,4.5)+.9*zarf(bant(int(R*1.1),140,1300),.004,4.5)*.9+.3*cam(1.1,26,520,10),.8)
yaz('koz_vur',sup(420,190,.22)*z(.22,15)+.5*cam(.22,7,1300,26),.42)
