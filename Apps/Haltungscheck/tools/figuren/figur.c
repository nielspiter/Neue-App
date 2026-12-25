// Mensch als Abstandsfeld, mit Licht von oben links gerendert. Aufruf: r params.txt out.raw
#include <stdio.h>
#include <stdlib.h>
#include <math.h>
#include <string.h>
typedef struct{double x,y,z;}V;
#define R static inline
R V v(double x,double y,double z){V r={x,y,z};return r;}
R V add(V a,V b){return v(a.x+b.x,a.y+b.y,a.z+b.z);} R V sub(V a,V b){return v(a.x-b.x,a.y-b.y,a.z-b.z);}
R V mul(V a,double s){return v(a.x*s,a.y*s,a.z*s);} R double dot(V a,V b){return a.x*b.x+a.y*b.y+a.z*b.z;}
R double len(V a){return sqrt(dot(a,a));} R V nrm(V a){double l=len(a);return mul(a,1/(l>1e-9?l:1e-9));}
R V crs(V a,V b){return v(a.y*b.z-a.z*b.y,a.z*b.x-a.x*b.z,a.x*b.y-a.y*b.x);} R V mixv(V a,V b,double t){return add(a,mul(sub(b,a),t));}
R double cl(double x,double a,double b){return x<a?a:x>b?b:x;} R double mn(double a,double b){return a<b?a:b;} R double mx(double a,double b){return a>b?a:b;}
R double ss(double a,double b,double x){double t=cl((x-a)/(b-a),0,1);return t*t*(3-2*t);}
R double mix(double a,double b,double t){return a+(b-a)*t;}
R double smin(double a,double b,double k){double h=mx(k-fabs(a-b),0)/k;return mn(a,b)-h*h*k*.25;}
R double smax(double a,double b,double k){return -smin(-a,-b,k);}
// Kegel mit runden Enden (IQ)
R double rc(V p,V a,V b,double r1,double r2){V ba=sub(b,a);double l2=dot(ba,ba),rr=r1-r2,a2=l2-rr*rr,il2=1/l2;V pa=sub(p,a);double y=dot(pa,ba),z=y-l2;V q=sub(mul(pa,l2),mul(ba,y));double x2=dot(q,q),y2=y*y*l2,z2=z*z*l2;double k=(rr>0?1:-1)*rr*rr*x2;
 if((z>0?1:-1)*a2*z2>k)return sqrt(x2+z2)*il2-r2;if((y>0?1:-1)*a2*y2<k)return sqrt(x2+y2)*il2-r1;return(sqrt(x2*a2*il2)+y*rr)*il2-r1;}
typedef struct{V o,a,b,c;}Fr; // Ursprung, drei Achsen
R V loc(Fr*f,V p){V d=sub(p,f->o);return v(dot(d,f->a),dot(d,f->b),dot(d,f->c));}
R V glo(Fr*f,V q){return add(f->o,add(mul(f->a,q.x),add(mul(f->b,q.y),mul(f->c,q.z))));}
R double ell(V p,V r){V q=v(p.x/r.x,p.y/r.y,p.z/r.z);V g=v(q.x/r.x,q.y/r.y,q.z/r.z);double k=len(q),m=len(g);return m<1e-9?-mn(r.x,mn(r.y,r.z)):k*(k-1)/m;}
R double box(V p,V b,double r){double x=fabs(p.x)-b.x+r,y=fabs(p.y)-b.y+r,z=fabs(p.z)-b.z+r;return sqrt(pow(mx(x,0),2)+pow(mx(y,0),2)+pow(mx(z,0),2))+mn(mx(x,mx(y,z)),0)-r;}
// Querschnitts-Tabelle: t, vorn, hinten, seitlich
typedef struct{double t,f,b,w;}Cut;
static void at(const Cut*c,int n,double t,double*f,double*b,double*w){if(t<=c[0].t){*f=c[0].f;*b=c[0].b;*w=c[0].w;return;}for(int i=1;i<n;i++)if(t<=c[i].t){double h=c[i].t-c[i-1].t,s=(t-c[i-1].t)/h;
  // Hermite
  #define H(M) ({double p0=c[i-1].M,p1=c[i].M,m0=i>1?(p1-c[i-2].M)/(c[i].t-c[i-2].t)*h:p1-p0,m1=i<n-1?(c[i+1].M-p0)/(c[i+1].t-c[i-1].t)*h:p1-p0;double s2=s*s,s3=s2*s;(2*s3-3*s2+1)*p0+(s3-2*s2+s)*m0+(-2*s3+3*s2)*p1+(s3-s2)*m1;})
  *f=H(f);*b=H(b);*w=H(w);return;}*f=c[n-1].f;*b=c[n-1].b;*w=c[n-1].w;}
// Loft: q lokal (x vorn, y entlang in Einheiten von L, z seitlich)
static double loft(V q,double L,const Cut*c,int n,double grow){double t=q.y/L,tc=cl(t,c[0].t,c[n-1].t),f,b,w;at(c,n,tc,&f,&b,&w);double cx=(f-b)/2,rx=(f+b)/2+grow,rz=w+grow;double X=(q.x-cx)/rx,Z=q.z/rz,k=sqrt(X*X+Z*Z);double gx=X/rx,gz=Z/rz,g=sqrt(gx*gx+gz*gz);double d=k<1e-6?-mn(rx,rz):k*(k-1)/mx(g,1e-6);if(d<-mn(rx,rz))d=-mn(rx,rz);
  double e=fabs(t-tc)*L;if(e>0){ // runde Kappe
    double m=mn(rx,rz);double r=sqrt(e*e*1.0+pow(mx(d+m,0),2));return r-m;}return d;}
enum{SKIN,SHIRT,SHORTS,SHOE,SOLE,HAIR,PLATE,RIM,STEEL,PAD,FRAME,BROW,SOCK,NM};
typedef struct{double d;int m;}Hit;
// Parameter
static V hip,sho,neck0,hd;static double P[80];static int dark,load,support,muscle;static double tilt;
typedef struct{V s,e,w,g;Fr hand;int flat;}Arm;static Arm arm[2];
typedef struct{V h,k,a,t;int toe;Fr th,sh,ft;}Leg;static Leg leg[2];
static Fr tor,head;static V grip;static double handZ;static double floorA;
static V fwd2(V d){return v(d.y,-d.x,0);}
static const Cut TORSO[]={{-.10,.058,.066,.088},{0,.060,.070,.093},{.14,.058,.060,.090},{.32,.054,.047,.079},{.50,.056,.050,.079},{.66,.063,.060,.088},{.80,.065,.066,.095},{.92,.052,.064,.090},{1.02,.034,.055,.064},{1.08,.016,.044,.040}};
static const Cut THIGH[]={{-.02,.052,.058,.050},{.12,.060,.062,.054},{.30,.063,.057,.054},{.5,.058,.049,.048},{.72,.047,.041,.040},{.88,.040,.036,.036},{1,.037,.034,.036}};
static const Cut SHANK[]={{0,.036,.033,.035},{.10,.031,.037,.034},{.24,.027,.047,.037},{.36,.026,.047,.036},{.52,.024,.037,.030},{.70,.021,.026,.024},{.86,.019,.021,.020},{1,.021,.022,.020}};
static const Cut UPPER[]={{0,.036,.037,.034},{.2,.037,.038,.035},{.42,.034,.035,.031},{.60,.034,.031,.029},{.82,.026,.027,.026},{1,.024,.024,.026}};
static const Cut FORE[]={{0,.024,.024,.026},{.16,.028,.027,.029},{.34,.028,.025,.028},{.58,.022,.020,.022},{.82,.016,.015,.019},{1,.0145,.0135,.018}};
#define N(a) (int)(sizeof(a)/sizeof(a[0]))
R double bump(V p,V a,V b,double r,double flat){return rc(p,a,b,r,r*flat);}
static double armSkin(Arm*A,V p,int side){
  Fr u,f;V y=nrm(sub(A->e,A->s));V z=v(0,0,1);V x=nrm(crs(y,z));u.o=A->s;u.a=x;u.b=y;u.c=crs(x,y);double Lu=len(sub(A->e,A->s));
  V y2=nrm(sub(A->w,A->e));V x2=nrm(crs(y2,z));f.o=A->e;f.a=x2;f.b=y2;f.c=crs(x2,y2);double Lf=len(sub(A->w,A->e));
  double d=loft(loc(&u,p),Lu,UPPER,N(UPPER),0);
  d=smin(d,loft(loc(&f,p),Lf,FORE,N(FORE),0),.022);
  // Olekranon
  V back=nrm(sub(nrm(sub(A->e,A->s)),nrm(sub(A->w,A->e))));if(len(sub(nrm(sub(A->e,A->s)),nrm(sub(A->w,A->e))))>.1)d=smin(d,len(sub(p,add(A->e,mul(back,.009))))-.0145,.016);
  // Deltamuskel
  V c=add(A->s,add(mul(y,.020),v(0,0,side*.008)));d=smin(d,len(sub(p,c))-.040,.03);
  return d;}
R double arc(V q,double R0,double r,double a0,double a1){ // Bogen in (y,z) um x, Winkel a0..a1
  double a=atan2(q.z,q.y);while(a<a0)a+=2*M_PI;double ac=a;if(a>a1){double da=a-a1,db=a0+2*M_PI-a;ac=da<db?a1:a0;}
  V c=v(q.x,0,0);double cy=R0*cos(ac),cz=R0*sin(ac);return sqrt(q.x*q.x+pow(q.y-cy,2)+pow(q.z-cz,2))-r;}
// Faust: lokal x = Stange (zum Daumen +), y = vom Handgelenk weg, z = Handfläche
static double fist(Arm*A,V p){V q=loc(&A->hand,p);double S=1.12;q=mul(q,1/S);
  V wl=mul(loc(&A->hand,A->w),1/S);
  double d=rc(q,v(-.012,-.010,-.0165),v(.014,-.010,-.0165),.0125,.0125);
  d=smin(d,rc(q,wl,v(0,-.014,-.013),.0155,.0165),.016);
  d=smin(d,rc(q,v(-.016,-.018,-.004),v(-.012,-.002,-.010),.010,.0105),.012);
  double f=1e9;for(int i=0;i<4;i++){double x=-.0195+i*.0130,r=i==0?.0062:.0070;V s=q;s.x-=x;f=smin(f,arc(s,.0165-(i==0?.001:0),r,-M_PI*.62,M_PI*.80),.0035);
    f=smin(f,len(sub(q,v(x,.0085,-.0165)))-.0082,.006);}
  d=smin(d,f,.007);
  // Daumen legt sich von der anderen Seite darüber
  double t=rc(q,v(.021,-.020,-.010),v(.027,-.012,.012),.0100,.0085);t=smin(t,rc(q,v(.027,-.012,.012),v(.013,.007,.0235),.0085,.0070),.006);
  d=smin(d,t,.006);return d*S*.9;}
static double palm(Arm*A,V p){V q=loc(&A->hand,p); // x = nach vorn, y = hoch, z = seitlich; Ursprung Handgelenk am Boden
  double d=rc(q,v(0,A->w.y,0),v(.022,.017,0),.0155,.0145);V r=q;r.x-=.032;r.y-=.0125;d=smin(d,box(r,v(.026,.0115,.0235),.010),.016);
  for(int i=0;i<4;i++){double z=-.0175+i*.0117,l=(i==0?.034:i==3?.030:.042);d=smin(d,smin(rc(q,v(.052,.0135,z),v(.052+l*.5,.0115,z*1.25),.0076,.0070),rc(q,v(.052+l*.5,.0115,z*1.25),v(.052+l,.0065,z*1.35),.0070,.0058),.003),.006);}
  double s=A->s.z>0?-1:1;d=smin(d,rc(q,v(.012,.012,s*.016),v(.044,.008,s*.040),.0095,.0068),.010);return mx(d,-p.y+.0005);}
static double legSkin(Leg*L,V p){double d=loft(loc(&L->th,p),len(sub(L->k,L->h)),THIGH,N(THIGH),0);d=smin(d,loft(loc(&L->sh,p),len(sub(L->a,L->k)),SHANK,N(SHANK),0),.022);
  // Kniescheibe
  V fk=nrm(add(L->th.a,L->sh.a));d=smin(d,len(sub(p,add(L->k,mul(fk,.013))))-.0225,.02);return d;}
static double headSkin(V p){V q=loc(&head,p);q.z=fabs(q.z);
  double d=ell(sub(q,v(-.004,.022,0)),v(.0565,.0505,.0445));
  d=smin(d,ell(sub(q,v(-.028,.012,0)),v(.032,.036,.038)),.02);
  // Gesicht und Kiefer
  d=smin(d,ell(sub(q,v(.020,-.012,0)),v(.030,.038,.0335)),.02);
  d=smin(d,rc(q,v(-.004,-.030,.027),v(.036,-.044,.006),.0125,.0115),.018);
  d=smin(d,len(sub(q,v(.0425,-.0440,0)))-.0100,.012);
  // Wangenknochen, Braue
  d=smin(d,ell(sub(q,v(.030,-.002,.021)),v(.017,.011,.013)),.014);
  d=smin(d,rc(q,v(.0475,.0165,.004),v(.036,.0165,.026),.0062,.0055),.010);
  // Augenhöhle
  d=smax(d,-(len(sub(q,v(.0615,.0050,.0185)))-.0115),.010);
  d=smin(d,len(sub(q,v(.0410,.0050,.0165)))-.0098,.003);
  // Nase
  double n=rc(q,v(.0480,.0120,0),v(.0610,-.0060,0),.0040,.0056);n=smin(n,len(sub(q,v(.0545,-.0085,.0058)))-.0045,.005);d=smin(d,n,.007);
  // Lippen
  d=smin(d,rc(q,v(.0500,-.0215,0),v(.0420,-.0225,.013),.0044,.0022),.005);
  d=smin(d,rc(q,v(.0490,-.0285,0),v(.0415,-.0270,.012),.0046,.0022),.004);
  // Ohr
  V e=sub(q,v(-.010,-.001,.0435));double ca=cos(.18),sa=sin(.18);V r=v(e.x*ca+e.y*sa,-e.x*sa+e.y*ca,e.z-e.x*-.25);double o=ell(r,v(.0110,.0175,.0058));o=smax(o,-ell(sub(r,v(.002,.001,.0060)),v(.0068,.0120,.0046)),.003);d=smin(d,o,.004);
  return d*.85;}
static double hairD(V p){V q=loc(&head,p);double az=fabs(q.z);double d=ell(sub(q,v(-.006,.027,0)),v(.0600,.0545,.0480));d=smin(d,ell(v(q.x+.030,q.y-.012,q.z),v(.0360,.0400,.0425)),.02);
  // Haaransatz: Stirn, Schläfe, Kotelette, um das Ohr, Nacken
  double front=.046-(q.x)*1; // Punkte vorn frei
  double line; // untere Grenze der Haare je nach x
  if(q.x>.012)line=.034+ss(.012,.040,q.x)*.016; else if(q.x>-.002)line=.006+ss(-.002,.012,q.x)*.028; else if(q.x>-.024)line=.020-ss(-.004,-.024,q.x)*.022+(q.x>-.004?0:0); else line=-.002-ss(-.024,-.052,q.x)*.022;
  if(q.x<=-.002&&q.x>-.008)line=mix(.006,.0190,ss(-.002,-.008,q.x));
  double cut=(line-q.y)*.45;(void)front;(void)az;
  d+=.0004*sin(q.x*300+q.y*140+2*sin(q.z*90));
  return smax(d,cut,.006)*.7;}
static double fold(V q,double s){return .0011*s*(sin(q.y*95+q.z*40+3*sin(q.x*26))+.6*sin(q.y*60-q.x*55+1.3));}
static double thick=.0;
static Hit map(V p,int coarse){Hit h={1e9,SKIN};
  #define PUT(D,M) {double dd=(D);if(dd<h.d){h.d=dd;h.m=M;}}
  double Lt=len(sub(sho,hip));V qt=loc(&tor,p);
  // Haut
  double sk=1e9;for(int i=0;i<2;i++){double b=len(sub(p,mul(add(leg[i].h,leg[i].a),.5)))-.34;if(b<sk)sk=mn(sk,legSkin(&leg[i],p));}
  double nk=rc(p,neck0,glo(&head,v(-.020,-.020,0)),.0335,.0315);
  // Kopfwender
  double hs=headSkin(p);
  double body=smin(hs,nk,.018);
  double trap=1e9;for(int i=0;i<2;i++)trap=smin(trap,rc(p,mixv(neck0,glo(&head,v(-.022,-.026,0)),.45),add(arm[i].s,glo(&tor,v(0,0,0)).x*0?v(0,0,0):mul(tor.a,-.012)),.024,.026),.02);
  double torso=loft(qt,Lt,TORSO,N(TORSO),0);torso=smin(torso,trap,.035);
  // Brust und Schulterblatt nur angedeutet
  for(int s=-1;s<=1;s+=2){torso=smin(torso,ell(sub(qt,v(.036,Lt*.76,s*.040)),v(.030,.040,.040)),.025);torso=smin(torso,ell(sub(qt,v(-.040,Lt*.72,s*.048)),v(.026,.058,.036)),.03);}
  body=smin(body,torso+.004,.022);
  double arms[2];for(int i=0;i<2;i++){double a=armSkin(&arm[i],p,arm[i].s.z>0?1:-1);arms[i]=a;double hnd=arm[i].flat?palm(&arm[i],p):fist(&arm[i],p);a=smin(a,hnd,.010);sk=mn(sk,a);}
  sk=smin(sk,body,.006);
  PUT(sk,SKIN);
  // Hemd: Rumpf und kurze Ärmel, Falten nur an Taille und Achsel
  {double sl=1e9,o=torso;for(int i=0;i<2;i++){Arm*A=&arm[i];V y=nrm(sub(A->e,A->s));double L=len(sub(A->e,A->s));double t=dot(sub(p,A->s),y);double a=arms[i]-.0075-.0035*ss(0,.6*L,t);a=smax(a,t-L*.47,.004);sl=mn(sl,a);}
   double w=ss(.55,.20,qt.y/Lt);o=o-.0070+.0045*ss(.15,.08,qt.y/Lt)-.003*w+fold(qt,.35+1.7*w);
   double d=smin(o,sl,.020);
   // Halsausschnitt
   V nt=glo(&head,v(-.020,-.020,0)),nd=nrm(sub(nt,neck0));d=smax(d,-(rc(p,add(add(neck0,mul(nd,.008)),mul(tor.a,.013)),nt,.0425,.050)),.004);
   d=smax(d,-(qt.y-Lt*.02),.004);PUT(d*.8,SHIRT);}
  // Kurze Hose
  {double d=1e9;for(int i=0;i<2;i++){Leg*G=&leg[i];V q=loc(&G->th,p);double L=len(sub(G->k,G->h));double t=q.y/L;double a=loft(q,L,THIGH,N(THIGH),.0075+.006*ss(.1,.6,t));a+=fold(v(q.x,q.y,q.z*1.3),.9*ss(.1,.5,t));a=smax(a,q.y-L*.60,.004);d=mn(d,a);
     // Gesäß
     V gc=add(G->h,mul(nrm(add(nrm(sub(G->h,G->k)),add(nrm(sub(hip,sho)),mul(tor.a,-.9)))),.022));gc.z*=.72;d=smin(d,len(sub(p,gc))-.060,.03);}
   double o=loft(qt,Lt,TORSO,N(TORSO),.0135);d=smin(d,o,.022);double ex=1e9;for(int i=0;i<2;i++)ex=mn(ex,qt.y-Lt*.13-1.3*mx(0,loc(&leg[i].th,p).y-.035));d=smax(d,ex,.005);d-=.0012*ss(.004,.002,fabs(qt.y-Lt*.075+0))*0;PUT(d*.8,SHORTS);}
  // Schuhe und Socken
  for(int i=0;i<2;i++){Leg*G=&leg[i];V q=loc(&G->ft,p);q.z*=G->h.z>0?1:-1; // x vorn, y hoch, z außen; Knöchel im Ursprung
    double b=len(sub(q,v(.03,-.02,0)))-.12;if(b>h.d)continue;
    double y=q.y+.040;double wide=.024+.0085*ss(-.02,.065,q.x)-.004*ss(.07,.11,q.x);
    // Sohle
    V c=v(q.x-.034,y-.0075,0);double len2=.0735;double ox=mx(fabs(c.x)-(len2-wide),0);double pl=sqrt(ox*ox+q.z*q.z)-wide;double rock=.010*pow(cl((q.x-.055)/.055,0,1),2);c.y-=rock;
    double so=mx(pl,fabs(c.y)-.0075)+.0;so=smax(pl,fabs(c.y)-.0075,.004);PUT(so*.8,SOLE);
    double up=rc(q,v(-.016,-.012,0),v(.070,-.021-.0,0.001),.0245,.0165);up=smin(up,rc(q,v(-.004,-.006,0),v(.040,-.018,0),.0235,.0205),.02);up=smin(up,ell(sub(q,v(.074,-.022+rock,.001)),v(.030,.0165,.0275)),.02);
    up=smax(up,-(y-.011-rock),.003);up=smax(up,dot(sub(q,v(.004,.008,0)),nrm(v(-.35,1,0))),.004);
    // Schnürung
    double la=.0008*ss(.008,.02,q.x)*ss(.062,.05,q.x)*ss(.012,.004,fabs(q.z))*sin(q.x*560);PUT((up-la)*.75,SHOE);
    double sc=rc(q,v(0,-.004,0),v(0,.022,0),.0225,.0225);sc=smax(sc,q.y-.020,.003);PUT(sc,SOCK);}
  PUT(hairD(p),HAIR);
  // Gerät
  if(load==1){double x=p.x-grip.x,y=p.y-grip.y,r=sqrt(x*x+y*y);double zF=-.265;
    double z=p.z-zF;double t=.030;double pl=smax(r-.122,fabs(z+.0)-t*.5,.006);
    // Mulde zwischen Rand und Nabe
    pl=smax(pl,-smax(smax(r-.100,.040-r,.004),-(z-t*.5+.006),.003),.003);PUT(pl*.9,PLATE);
    PUT(mx(r-.0085,mx(-p.z-.262,p.z-(handZ+.075))),STEEL);
    PUT(smax(r-.0135,mx(-p.z-.30,p.z-zF-.060),.003),STEEL);
    PUT(smax(r-.0135,mx(handZ+.062-p.z,p.z-handZ-.098),.003),STEEL);}
  if(load==2)for(int i=0;i<2;i++){V g=arm[i].g;V q=sub(p,g);double r=sqrt(q.y*q.y+q.z*q.z);PUT(mx(r-.0085,fabs(q.x)-.065),STEEL);double x=fabs(q.x)-.059;double a=atan2(q.y,q.z);double hx=r*cos(fmod(a+4*M_PI+M_PI/6,M_PI/3)-M_PI/6);PUT(smax(hx-.0385,fabs(x)-.0195,.008)*.9,PLATE);}
  if(load==3){double x=p.x-grip.x,y=p.y-grip.y,r=sqrt(x*x+y*y);PUT(mx(r-.0085,fabs(p.z)-(handZ+.055)),STEEL);PUT(smax(r-.0125,fabs(fabs(p.z)-handZ-.055)-.006,.003),PLATE);PUT(mx(sqrt(x*x+p.z*p.z)-.0032,mx(grip.y-p.y,p.y-1.12)),FRAME);PUT(len(sub(p,v(grip.x,grip.y+.012,0)))-.014,STEEL);}
  if(support==1){double l=sho.x-.215,r=hip.x+.045,top=sho.y-.068;PUT(box(sub(p,v((l+r)/2,top-.018,0)),v((r-l)/2,.018,.085),.010),PAD);
    for(int i=0;i<2;i++){double x=i?r-.088:l+.102;PUT(box(sub(p,v(x,top/2-.015,0)),v(.012,top/2-.012,.014),.004),FRAME);PUT(box(sub(p,v(x,.010,0)),v(.013,.010,.11),.004),FRAME);}PUT(box(sub(p,v((l+r)/2,top-.047,0)),v((r-l)/2-.09,.010,.014),.004),FRAME);}
  if(support==2){PUT(box(sub(p,v(hip.x+.01,hip.y-.082,0)),v(.11,.018,.10),.012),PAD);PUT(box(sub(p,v(hip.x,(hip.y-.09)/2,0)),v(.013,(hip.y-.09)/2,.014),.004),FRAME);PUT(box(sub(p,v(hip.x,.010,0)),v(.10,.010,.03),.004),FRAME);}
  return h;}
R V hex(int c){return v(pow((c>>16)/255.,2.2),pow(((c>>8)&255)/255.,2.2),pow((c&255)/255.,2.2));}
static V nor(V p){double e=.0006;V a=v(1,-1,-1),b=v(-1,-1,1),c=v(-1,1,-1),d=v(1,1,1);return nrm(add(add(mul(a,map(add(p,mul(a,e)),0).d),mul(b,map(add(p,mul(b,e)),0).d)),add(mul(c,map(add(p,mul(c,e)),0).d),mul(d,map(add(p,mul(d,e)),0).d))));}
static double muscleAt(V p,int m){double Lt=len(sub(sho,hip));V q=loc(&tor,p);double t=q.y/Lt;
  if(muscle==1&&(m==SKIN||m==SHORTS)){double r=0;for(int i=0;i<2;i++){V a=loc(&leg[i].th,p);double u=a.y/len(sub(leg[i].k,leg[i].h));double k=ss(0,.5,1-pow((u-.52)/.44,2)-pow(mx(.030-a.x,0)/.052,2));if(len(sub(p,mixv(leg[i].h,leg[i].k,cl(u,0,1))))<.085)r=mx(r,k);}return r;}
  if(muscle==2&&m==SHIRT)return ss(0,.45,1-pow((t-.75)/.22,2)-pow((fabs(q.z)-.045)/.062,4))*ss(-.004,.022,q.x);
  if(muscle==3&&(m==SHIRT)){double hw=.060+.050*ss(.25,.80,t);return ss(0,.45,1-pow((t-.66)/.38,4)-pow(fabs(q.z)/hw,4))*ss(.010,-.020,q.x);}
  if(muscle==4&&(m==SHIRT||m==SKIN)){double r=0;for(int i=0;i<2;i++){V y=nrm(sub(arm[i].e,arm[i].s));V d=sub(p,arm[i].s);double u=dot(d,y);r=mx(r,ss(.075,.050,u)*ss(.075,.058,len(d))*ss(-.05,-.02,u)*ss(-.022,.002,d.z*(arm[i].s.z>0?1:-1)));}return r;}
  if(muscle==5&&m==SHIRT)return ss(0,.45,1-pow((t-.36)/.30,4))*ss(-.004,.028,q.x);
  // Muskeltafel (Übungs-Liste): 6 hinten am Oberschenkel, 7 Gesäß, 8 Wade, 9 Bizeps, 10 Trizeps, 11 Unterarm, 12 Nacken, 13 unterer Rücken, 14 alles
  if(muscle==14)return m==SKIN||m==SHIRT||m==SHORTS?(head.o.y-p.y>.045?1:0):0;
  if(muscle==6&&(m==SKIN||m==SHORTS)){double r=0;for(int i=0;i<2;i++){V a=loc(&leg[i].th,p);double u=a.y/len(sub(leg[i].k,leg[i].h));if(len(sub(p,mixv(leg[i].h,leg[i].k,cl(u,0,1))))<.085)r=mx(r,ss(0,.5,1-pow((u-.62)/.30,2))*ss(.006,-.018,a.x));}return r;}
  if(muscle==7&&m==SHORTS)return ss(0,.5,1-pow((t+.15)/.19,2))*ss(.004,-.022,q.x);
  if(muscle==8&&m==SKIN){double r=0;for(int i=0;i<2;i++){V a=loc(&leg[i].sh,p);double u=a.y/len(sub(leg[i].a,leg[i].k));if(len(sub(p,mixv(leg[i].k,leg[i].a,cl(u,0,1))))<.07)r=mx(r,ss(0,.5,1-pow((u-.32)/.26,2))*ss(.010,-.012,a.x));}return r;}
  if((muscle==9||muscle==10)&&(m==SKIN||m==SHIRT)){double r=0;for(int i=0;i<2;i++){double S0=arm[i].s.z>0?1:-1;if(armSkin(&arm[i],p,S0)>.016)continue;V y=nrm(sub(arm[i].e,arm[i].s));V d=sub(p,arm[i].s);double u=dot(d,y)/len(sub(arm[i].e,arm[i].s));V x=v(y.y,-y.x,0);if(x.x<0)x=mul(x,-1);double k=dot(d,x);if(muscle==10)k=-k;r=mx(r,ss(0,.5,1-pow((u-(muscle==9?.62:.52))/(muscle==9?.34:.42),2))*ss(-.004,.014,k));}return r;}
  if(muscle==11&&m==SKIN){double r=0;for(int i=0;i<2;i++){V y=nrm(sub(arm[i].w,arm[i].e));V d=sub(p,arm[i].e);double u=dot(d,y)/len(sub(arm[i].w,arm[i].e));if(len(sub(p,mixv(arm[i].e,arm[i].w,cl(u,0,1))))<.045)r=mx(r,ss(-.02,.14,u)*ss(.94,.72,u));}return r;}
  if(muscle==12&&(m==SKIN||m==SHIRT))return ss(.76,.92,t)*ss(1.36,1.24,t)*ss(.012,-.012,fabs(q.z)-.028-.050*ss(1.0,.86,t)-.02*ss(.80,1.0,t))*ss(.016,-.004,q.x);
  if(muscle==13&&m==SHIRT)return ss(0,.45,1-pow((t-.27)/.20,2)-pow(fabs(q.z)/.075,4))*ss(.010,-.020,q.x);
  return 0;}
static double shadow(V p,V l){double r=1,t=.006;for(int i=0;i<60&&t<.7;i++){double d=map(add(p,mul(l,t)),1).d;if(d<.0003)return 0;r=mn(r,11*d/t);t+=cl(d,.004,.05);}return cl(r,0,1);}
static double ao(V p,V n){double o=0,s=1;for(int i=1;i<=5;i++){double h=.006*i*i*.55;o+=s*mx(h-map(add(p,mul(n,h)),1).d,0);s*=.62;}return cl(1-o*13,0,1);}
int main(int c,char**a){FILE*f=fopen(a[1],"r");double q[60];int n=0;while(fscanf(f,"%lf",&q[n])==1)n++;fclose(f);int k=0;
  int W=q[k++],Hh=q[k++];double x0=q[k++],y1=q[k++],sc=q[k++];double yaw=q[k++],pitch=q[k++];dark=q[k++];load=q[k++];support=q[k++];muscle=q[k++];tilt=q[k++];int AA=q[k++];
  #define P2 (k+=2,v(q[k-2],q[k-1],0))
  V an=P2,kn=P2,hi=P2,sh=P2,el=P2,wr=P2,ha=P2,he=P2;int hasT=q[k++];V toe=P2;int hasB=q[k++];V bk=P2,ba=P2,bt=P2;
  double shZ=q[k++],elZ=q[k++],wrZ=q[k++],hipZ=q[k++],knZ=q[k++],anZ=q[k++];int palmDir=q[k++];
  hip=hi;sho=sh;grip=ha;handZ=wrZ;
  tor.o=hip;tor.b=nrm(sub(sho,hip));tor.a=fwd2(tor.b);tor.c=v(0,0,1);
  double g=tilt*M_PI/180;head.o=he;head.a=v(cos(g),sin(g),0);head.b=v(-sin(g),cos(g),0);head.c=v(0,0,1);
  neck0=add(sho,add(mul(tor.b,.022),mul(tor.a,-.014)));
  for(int i=0;i<2;i++){double s=i?-1:1;Arm*A=&arm[i];A->s=v(sh.x,sh.y,s*shZ);A->e=v(el.x,el.y,s*elZ);A->w=v(wr.x,wr.y,s*wrZ);A->g=v(ha.x,ha.y,s*wrZ);A->flat=load==0;
    if(A->flat){A->hand.o=v(wr.x,0,s*wrZ);A->hand.a=v(1,0,0);A->hand.b=v(0,1,0);A->hand.c=v(0,0,1);}
    else if(load==2||load==5){A->hand.o=A->g;A->hand.a=v(1,0,0);A->hand.b=v(0,-1,0);A->hand.c=v(0,0,-s);}
    else{V y=nrm(sub(A->g,A->w));y.z=0;y=nrm(y);A->hand.o=A->g;A->hand.a=v(0,0,-s);A->hand.b=y;V z=v(y.y,-y.x,0);if(z.x*palmDir<0)z=mul(z,-1);A->hand.c=z;}
    Leg*L=&leg[i];int B=i&&hasB;L->h=v(hi.x,hi.y,s*hipZ);V K=B?bk:kn,Q=B?ba:an;L->k=v(K.x,K.y,s*knZ);L->a=v(Q.x,Q.y,s*anZ);L->toe=B||hasT;V T=B?bt:toe;
    L->th.o=L->h;L->th.b=nrm(sub(L->k,L->h));L->th.a=nrm(v(-L->th.b.y,L->th.b.x,0));L->th.c=crs(L->th.a,L->th.b);
    L->sh.o=L->k;L->sh.b=nrm(sub(L->a,L->k));L->sh.a=nrm(v(-L->sh.b.y,L->sh.b.x,0));L->sh.c=crs(L->sh.a,L->sh.b);
    double w=0;if(L->toe){double ta=atan2(T.y-Q.y,T.x-Q.x),la=atan2(-.034,.072);w=ta-la;}L->ft.o=L->a;L->ft.a=v(cos(w),sin(w),0);L->ft.b=v(-sin(w),cos(w),0);L->ft.c=v(0,0,1);}
  double Y=yaw*M_PI/180,T=pitch*M_PI/180;V right=v(cos(Y),0,-sin(Y)),fw0=v(-sin(Y),0,-cos(Y));V dir=nrm(add(mul(fw0,cos(T)),v(0,-sin(T),0)));V up=crs(right,dir);
  V key=nrm(add(mul(right,-.52),add(v(0,.78,0),mul(dir,-.62))));V fil=nrm(add(mul(right,.75),add(v(0,.15,0),mul(dir,-.55))));V rim=nrm(add(mul(right,.75),add(v(0,.45,0),mul(dir,.55))));
  V COL[NM];COL[SKIN]=dark?hex(0xB88B74):hex(0xC39A84);COL[SHIRT]=dark?hex(0xC9D2DE):hex(0xD5DCE5);COL[SHORTS]=dark?hex(0x5C6B80):hex(0x35425A);COL[SHOE]=dark?hex(0xE4E9F0):hex(0x4A586E);COL[SOLE]=dark?hex(0xAAB5C4):hex(0xEEF1F5);COL[HAIR]=dark?hex(0x5A4438):hex(0x3A2C27);COL[PLATE]=dark?hex(0xB8C2CF):hex(0x2B3544);COL[RIM]=COL[PLATE];COL[STEEL]=hex(0xC5CDD7);COL[PAD]=dark?hex(0x76839A):hex(0x55637A);COL[FRAME]=dark?hex(0x7E8A9A):hex(0xB4BDC9);COL[BROW]=COL[HAIR];COL[SOCK]=hex(0xF0F3F7);
  V BLUE=dark?hex(0x7AA5FF):hex(0x2F63D6);
  double*out=calloc(W*Hh*4,sizeof(double));
  #pragma omp parallel for schedule(dynamic,4)
  for(int j=0;j<Hh;j++)for(int i=0;i<W;i++){double ac[4]={0};for(int s=0;s<AA*AA;s++){double px=x0+(i+(s%AA+.5)/AA)/sc,py=y1-(j+(s/AA+.5)/AA)/sc;
    V o=add(add(mul(right,px),mul(up,py)),mul(dir,-1.5));double t=0;Hit h;int hit=0;for(int m=0;m<220&&t<3;m++){h=map(add(o,mul(dir,t)),0);if(h.d<.00025){hit=1;break;}t+=h.d*.85;}
    double tf=dir.y<-1e-6?-o.y/dir.y:1e9;
    if(hit&&(t<tf+.004)){V p=add(o,mul(dir,t)),nn=nor(p);int m=h.m;if(m==SKIN){for(int u=0;u<2;u++){V e=loc(&leg[u].th,p);if(e.y<.35*len(sub(leg[u].k,leg[u].h))&&fabs(e.z)<.07&&fabs(e.x)<.075&&e.y>-.075&&len(sub(p,arm[0].w))>.05&&len(sub(p,arm[1].w))>.05&&len(sub(p,arm[0].g))>.06&&len(sub(p,arm[1].g))>.06&&rc(p,arm[0].e,arm[0].w,.032,.026)>0&&rc(p,arm[1].e,arm[1].w,.032,.026)>0)m=SHORTS;}V e=loc(&tor,p);if(e.y>.75*len(sub(sho,hip))&&e.y<1.05*len(sub(sho,hip))&&e.x<-.012&&fabs(e.z)<.045)m=SHIRT;}V al=COL[m];
      if(m==SKIN){V b=loc(&head,p);double az=fabs(b.z); // Braue, geschlossene Lider, Lippen
        double bl=b.y-(.0175-.10*pow(fabs(az-.018),1.3));double br=ss(.0042,.0022,fabs(bl))*ss(.004,.008,az)*ss(.034,.028,az)*ss(.030,.036,b.x);al=mixv(al,COL[HAIR],.8*br);
        double lid=ss(.0014,.0006,fabs(b.y-(.0030-.0)))*ss(.008,.011,az)*ss(.026,.022,az)*ss(.036,.040,b.x);al=mixv(al,COL[HAIR],.75*lid);
        double lp=ss(.0085,.0050,fabs(b.y+.0250))*ss(.016,.010,az)*ss(.040,.044,b.x);al=mixv(al,dark?hex(0xA8604F):hex(0xB0685A),.55*lp);}
      double mu=muscleAt(p,m);al=mixv(al,BLUE,(m==SHIRT||load==5?.82:dark?.62:.66)*mu);
      double nl=dot(nn,key);double sha=nl>-.2?shadow(add(p,mul(nn,.0025)),key):0;double occ=ao(p,nn);
      double wrap=m==SKIN?.28:.12;double di=cl((nl+wrap)/(1+wrap),0,1);di*=m==SKIN?(.26+.74*sha):(.16+.84*sha);
      if(!(di==di))di=0;
      double sky=.5+.5*nn.y,fi=mx(dot(nn,fil),0),ri=pow(mx(1+dot(nn,dir),0),3)*mx(dot(nn,rim)+.35,0);
      V L=add(mul(v(1.0,.97,.93),1.42*di),add(mul(v(.80,.90,1.05),.42*sky*occ),mul(v(.86,.93,1.0),.24*fi*occ)));L=add(L,mul(v(.09,.10,.12),occ));
      if(m==SKIN){double tb=ss(0,.35,di)*ss(.75,.35,di);L=add(L,mul(v(.10,.025,.005),tb));}
      V cc=v(al.x*L.x,al.y*L.y,al.z*L.z);
      V hv=nrm(sub(key,dir));double nh=mx(dot(nn,hv),0);double sp=0;if(m==SKIN)sp=.10*pow(nh,22);if(m==HAIR)sp=.10*pow(nh,14);if(m==PLATE)sp=(dark?.16:.22)*pow(nh,16);if(m==STEEL)sp=.9*pow(nh,40)+.18*pow(mx(nn.y,0),6);if(m==PAD)sp=.10*pow(nh,18);if(m==SOLE||m==SHOE)sp=.05*pow(nh,20);if(m==FRAME)sp=.25*pow(nh,30);
      cc=add(cc,mul(v(1,1,1),sp*(.15+.85*sha)));cc=add(cc,mul(v(.75,.86,1),(dark?.42:.16)*ri*occ));
      ac[0]+=cc.x;ac[1]+=cc.y;ac[2]+=cc.z;ac[3]+=1;}
    else if(tf<1e8){V p=add(o,mul(dir,tf));double A=0,w=0;static const double hh[]={.006,.014,.028,.050,.085};for(int m=0;m<5;m++){double d=map(add(p,v(0,hh[m],0)),1).d;double ww=1.0/(1+m*.35);A+=ww*ss(hh[m]*1.15,-hh[m]*.35,d);w+=ww;}A=A/w*(dark?.75:.42);ac[3]+=A;V k0=dark?hex(0x04060A):hex(0x19212D);ac[0]+=k0.x*A;ac[1]+=k0.y*A;ac[2]+=k0.z*A;}}
    double nA=AA*AA;double*r=out+4*(j*W+i);double A=ac[3]/nA;r[3]=A;for(int e=0;e<3;e++)r[e]=A>1e-5?ac[e]/ac[3]:0;}
  unsigned char*b=malloc(W*Hh*4);for(int i=0;i<W*Hh;i++){for(int e=0;e<3;e++){double x=out[4*i+e];x=x<.72?x:.72+.28*(1-exp(-(x-.72)/.28));b[4*i+e]=255*pow(cl(x,0,1),1/2.2)+.5;}b[4*i+3]=255*cl(out[4*i+3],0,1)+.5;}
  f=fopen(a[2],"wb");fwrite(b,1,W*Hh*4,f);fclose(f);return 0;}
