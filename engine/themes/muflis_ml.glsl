const float V=1.; // visual variant: 0 = English, 1 = Malayalam (mirrored, emerald tint, horizon lower)
// Theme "muflis" for the hadith of the bankrupt (Sahih Muslim 2581). No people, no creatures, no depiction of the
// Hereafter or of the Fire: a night plain and a small "treasury of light" (good deeds) resting on it. Symbols only.
// order in the reel: 10 hook "do you know who is the bankrupt?": scattered coin glints on the dark plain
//                    11 "no money and no property": the coins go out one by one, the plain left empty
//                    12 "prayer, fasting and charity": NEW motion "three pillars" - three beams of light come down
//                       one after another and the treasury of light grows with each
//                    13 "insulted, slandered, devoured wealth, shed blood, beat": NEW motion "draining streams" - with
//                       each wrong a stream of gold particles leaves the treasury and flows away to the edge
//                    14 "his good deeds are given ... if they run out, their sins are thrown onto him": every stream
//                       runs until the treasury is empty, then dull grey ash drifts down onto the empty place and the
//                       night darkens (the Fire itself is not shown)
//                    15 reflection "guard your tongue and hands": NEW motion "the seal" - the treasury grows back
//                       and a ring of light closes around it
//                    16/18 CTA + end card: dawn over the plain, rising motes
float band(vec2 uv){return smoothstep(.17,.22,uv.y)*(1.-smoothstep(.40,.46,uv.y));} // caption zone
vec2 P(vec2 uv){float asp=R.x/R.y;vec2 p=vec2((uv.x-.5)*asp,uv.y);p.x*=mix(1.,-1.,V);return p;}
float H(){return mix(.165,.15,V);}            // horizon (below the caption zone)
// timings (seconds into each scene), from the Malayalam narration
const float CO0=2.3,CO1=6.1;                 // s11: the coins go out
const float PB0=5.7,PB1=6.3,PB2=6.9;         // s12: "prayer", "fasting", "charity"
const float W0=2.4,W1=4.2,W2=6.5,W3=8.4,W4=10.1; // s13: the five wrongs
const float GV1=5.4,ASH0=5.9;                // s14: treasury empty by "run out"; ash from "their sins"
const float SL0=2.9,SL1=5.4;                 // s15: the seal closes
const vec2 C=vec2(0.,.125);                  // the treasury of light
vec3 tint(vec3 c){return mix(c,c*vec3(.82,1.08,.95),V);}
vec3 skyc(vec2 p,float dawn){
 float y=max(0.,p.y-H());
 vec3 c=tint(vec3(.008,.028,.030))*(1.+1.5*exp(-y*5.));
 c+=tint(vec3(.03,.055,.045))*exp(-y*9.);
 c=mix(c,mix(vec3(.46,.31,.13),vec3(.04,.08,.07),smoothstep(0.,.40,y)),dawn);
 return c;}
float starsAt(vec2 p){
 vec2 q=p*95.;vec2 g=floor(q),f=fract(q)-.5;float r=h1(g);
 float tw=.65+.35*sin(T*1.6+r*90.);
 float s=step(r,.03)*smoothstep(.13,0.,length(f))*tw*1.3;
 vec2 q2=p*170.+3.;vec2 g2=floor(q2),f2=fract(q2)-.5;float r2=h1(g2);
 s+=step(r2,.025)*smoothstep(.1,0.,length(f2))*.5;
 return s;}
float plain(vec2 p){return H()+.010*fbm(vec2(p.x*3.,2.))+.005*sin(p.x*8.+1.);}
vec3 world(vec2 p,float dawn,float dark){ // sky + ground; dark: 0..1 dims everything
 vec3 c=skyc(p,dawn);
 float h=plain(p);
 if(p.y>h)c+=vec3(1.,.95,.85)*starsAt(p)*(1.-dawn*.85)*(1.-.6*dark);
 else{float d=h-p.y;
  c=tint(vec3(.007,.017,.015))*(1.+.5*fbm(p*vec2(20.,60.)))*(1.-smoothstep(0.,.15,d)*.4);
  c+=GOLD*.045*exp(-d*40.);}
 return c*(1.-.55*dark);}
// the treasury of light: a: amount 0..1
vec3 heap(vec3 c,vec2 p,float a,float t){
 if(a<=.002)return c;
 vec2 q=p-C;float r=.085*sqrt(a);
 float e=length(q*vec2(1.,1.9));
 float m=smoothstep(r,r-.006,e)*smoothstep(-.012,-.004,q.y+r*.15);
 float tex=.75+.45*fbm(q*90.+vec2(0.,t*.25));
 c=mix(c,vec3(1.,.78,.38)*tex*(1.1+.6*smoothstep(r,0.,e)),m);
 // glints inside
 vec2 g=floor(q*260.);vec2 f=fract(q*260.)-.5;float rr=h1(g+5.);
 c+=vec3(1.,.95,.8)*m*step(.93,rr)*smoothstep(.3,0.,length(f))*(.5+.5*sin(t*3.+rr*80.));
 c+=GOLD*a*(.55*exp(-length(q)*14.)+.18*exp(-length(q)*4.));
 return c;}
vec3 coins(vec3 c,vec2 p,float ts,float t0,float t1){ // t0..t1: the coins go out one by one
 for(int j=0;j<14;j++){float fj=float(j);
  vec2 cp=vec2((h1(vec2(fj,1.))-.5)*.50,.035+.105*h1(vec2(fj,4.)));
  float off=smoothstep(t0+fj*(t1-t0)/14.,t0+fj*(t1-t0)/14.+.35,ts);
  float on=smoothstep(.2+fj*.12,.6+fj*.12,ts);
  float fl=.75+.25*sin(T*2.6+fj*7.);
  float d=length((p-cp)*vec2(1.,1.8));
  c+=GOLD*(1.-off)*on*fl*(smoothstep(.009,.004,d)*1.5+.30*exp(-d*70.));}
 return c;}
vec2 bez(vec2 a,vec2 b,vec2 k,float u){return mix(mix(a,k,u),mix(k,b,u),u);}
vec2 dest(int i){ // where each stream flows: off to the edges of the plain and up into the night
 if(i==0)return vec2(-.34,.06);if(i==1)return vec2(.34,.13);if(i==2)return vec2(-.30,.62);
 if(i==3)return vec2(.30,.70);return vec2(.02,1.05);}
vec3 stream(vec3 c,vec2 p,int i,float t0,float t1,float ts){ // emits from t0 until t1
 if(ts<t0)return c;
 vec2 E=dest(i);vec2 k=mix(C,E,.5)+vec2(.0,.16+.05*float(i));
 float sp=.42;
 for(int j=0;j<14;j++){float fj=float(j);
  float ph=fract((ts-t0)*sp+fj/14.);
  float te=ts-ph/sp;
  if(te<t0||te>t1)continue;
  vec2 pp=bez(C,E,k,ph);vec2 pb=bez(C,E,k,max(0.,ph-.025));
  float d=length(p-pp),db=length(p-pb);
  c+=GOLD*(1.-ph*.5)*(exp(-d*260.)*1.6+.5*exp(-db*320.)+.10*exp(-d*55.));}
 return c;}
vec3 motes(vec3 c,vec2 p,float t,float amt){
 for(int j=0;j<16;j++){float fj=float(j);float sp=.012+.02*h1(vec2(fj,7.));
  float yy=mod(t*sp+h1(vec2(fj,2.)),1.);
  vec2 mp=vec2((h1(vec2(fj,5.))-.5)*.50+.02*sin(t*.7+fj),.06+yy*.85);
  c+=GOLD*amt*(1.-yy)*.55*exp(-length(p-mp)*560.);}
 return c;}
vec3 fin(vec3 c,vec2 uv){return c*(1.-.45*band(uv));}
// s10 coin glints on the dark plain
vec3 s10(vec2 uv,float ts){vec2 p=P(uv);vec3 c=world(p,0.,0.);c=coins(c,p,ts,99.,100.);return fin(c,uv);}
// s11 the coins go out one by one
vec3 s11(vec2 uv,float ts){vec2 p=P(uv);vec3 c=world(p,0.,0.);c=coins(c,p,ts+9.,CO0+9.,CO1+9.);return fin(c,uv);}
// s12 three pillars of light; the treasury grows with each
vec3 s12(vec2 uv,float ts){vec2 p=P(uv);vec3 c=world(p,0.,0.);
 float a=.04;
 for(int j=0;j<3;j++){float fj=float(j);float t0=j==0?PB0:(j==1?PB1:PB2);
  float x=C.x+(fj-1.)*.045;
  float land=t0+.55;
  float front=mix(1.05,C.y,smoothstep(t0,land,ts));         // the beam's lower end comes down
  float fade=1.-.75*smoothstep(land,land+1.2,ts);
  float on=step(t0,ts)*step(front,p.y)*smoothstep(C.y-.01,C.y+.02,p.y);
  c+=GOLD*on*fade*(exp(-abs(p.x-x)*420.)*.9+.12*exp(-abs(p.x-x)*60.));
  c+=GOLD*on*fade*.8*exp(-length(p-vec2(x,front))*220.);
  a+=.32*smoothstep(land-.1,land+.5,ts);}
 c=heap(c,p,a,ts);
 return fin(c,uv);}
// s13 draining streams: one for each wrong
vec3 s13(vec2 uv,float ts){vec2 p=P(uv);vec3 c=world(p,0.,0.);
 float a=1.;
 for(int i=0;i<5;i++){float t0=i==0?W0:(i==1?W1:(i==2?W2:(i==3?W3:W4)));
  c=stream(c,p,i,t0,999.,ts);a-=.115*smoothstep(t0,t0+2.,ts);}
 c=heap(c,p,a,ts);
 return fin(c,uv);}
// s14 every stream runs until the treasury is empty; ash drifts down onto the empty place
vec3 s14(vec2 uv,float ts){vec2 p=P(uv);
 float dark=smoothstep(ASH0-.3,ASH0+3.,ts);
 vec3 c=world(p,0.,dark);
 float a=.42*(1.-smoothstep(0.,GV1,ts));
 for(int i=0;i<5;i++)c=stream(c,p,i,-6.+float(i)*.7,GV1-.3,ts);
 c=heap(c,p,a,ts);
 // ash: dull grey flakes drifting down and gathering on the empty place
 float k=smoothstep(ASH0,ASH0+1.,ts);
 for(int j=0;j<26;j++){float fj=float(j);float sp=.10+.06*h1(vec2(fj,3.));
  float u=fract((ts-ASH0)*sp*.6+h1(vec2(fj,9.)));
  vec2 st=vec2((h1(vec2(fj,8.))-.5)*.55,1.02);
  vec2 fp=mix(st,C+vec2((h1(vec2(fj,6.))-.5)*.08,.0),u)+vec2(.012*sin(ts*1.3+fj),0.);
  float d=length((p-fp)*vec2(1.,1.5));
  c=mix(c,vec3(.20,.19,.17),k*smoothstep(.0055,.0025,d)*.85);}
 // grey heap of ash on the empty place
 vec2 q=p-C;float e=length(q*vec2(1.,2.));float ra=.05*smoothstep(ASH0+.5,ASH0+5.,ts);
 c=mix(c,vec3(.10,.10,.09)*(.7+.5*fbm(q*80.)),smoothstep(ra,ra-.006,e)*step(-.01,q.y)*k);
 return fin(c,uv);}
// s15 the seal: the treasury grows back and a ring of light closes around it
vec3 s15(vec2 uv,float ts){vec2 p=P(uv);vec3 c=world(p,0.,.25*(1.-smoothstep(0.,2.,ts)));
 float a=.15+.70*smoothstep(0.,3.5,ts);
 c=heap(c,p,a,ts);
 vec2 q=(p-C)*vec2(1.,3.2);float r=length(q);float th=atan(q.y,q.x);
 float sweep=6.2832*smoothstep(SL0,SL1,ts);
 float ang=mod(th+1.5708,6.2832);
 float ring=exp(-abs(r-.105)*420.)*step(ang,sweep);
 c+=GOLD*ring*1.1;
 c+=GOLD*.10*smoothstep(SL1-.4,SL1+.8,ts)*exp(-abs(r-.105)*60.);
 return fin(c,uv);}
// s16 / s18 dawn over the plain; the guarded treasury glows
vec3 s16(vec2 uv,float ts){vec2 p=P(uv);float k=smoothstep(0.,12.,ts);
 vec3 c=world(p,.35+.45*k,0.);
 vec2 so=vec2(-.10,H()-.02+.05*k);float d=length(p-so);
 if(p.y>plain(p))c+=vec3(1.,.82,.55)*(smoothstep(.03,.025,d)*1.1+.30*exp(-d*9.)+.12*exp(-d*3.));
 c=heap(c,p,.85,ts);
 vec2 q=(p-C)*vec2(1.,3.2);c+=GOLD*.9*exp(-abs(length(q)-.105)*420.);
 c=motes(c,p,ts,.3+.3*smoothstep(0.,5.,ts));
 return fin(c,uv);}
vec3 theme(int s,vec2 uv,float ts){if(s==10)return s10(uv,ts);if(s==11)return s11(uv,ts);if(s==12)return s12(uv,ts);
 if(s==13)return s13(uv,ts);if(s==14)return s14(uv,ts);if(s==15)return s15(uv,ts);
 if(s==18)return s16(uv,ts+6.);return s16(uv,ts);}
