const float V=1.; // visual variant: 0 = English, 1 = Malayalam (mirrored, emerald tint, colonnade lower)
// Theme "ianah" (اللهم أعني - "O Allah, help me") for the dua the Prophet ﷺ taught Mu'adh after saying "By Allah,
// I love you" (Sunan Abi Dawud 1522, Sunan an-Nasa'i 1303). No people: a mosque courtyard at night, a colonnade of
// arches on the horizon and small lamps on the floor. Symbols only.
// order in the reel: 10 hook "took the hand ... By Allah, I love you": two lamps side by side; NEW motion "warm
//                       bloom" - on "I love you" one soft glow joins both lamps and a ring opens on the floor
//                    11 "And I love you, O Messenger of Allah": NEW motion "returned light" - a spark of light
//                       arcs back from the second lamp to the first and both brighten
//                    12 "never leave it after every prayer": NEW motion "five prayers" - five marks along a low arc
//                       over the colonnade light one after another, and the arches glow in turn
//                    13 the dua: NEW motion "three threads" - three gold threads rise from the lamp, one as each
//                       ask is spoken (remembering You, giving You thanks, worshipping You well)
//                    14 "Not wealth, not ease. Help.": NEW motion "help from above" - a drop of light comes down
//                       into the lamp, the flame swells and a ring spreads on the floor
//                    15 "say it after every prayer, and pass it on": NEW motion "passing the flame" - light hops
//                       from lamp to lamp along a row that runs to the colonnade
//                    16/18 CTA + end card: Fajr over the courtyard, every lamp lit, rising motes
float band(vec2 uv){return smoothstep(.17,.22,uv.y)*(1.-smoothstep(.40,.46,uv.y));} // caption zone
vec2 P(vec2 uv){float asp=R.x/R.y;vec2 p=vec2((uv.x-.5)*asp,uv.y);p.x*=mix(1.,-1.,V);return p;}
float G(){return mix(.075,.068,V);}          // foot of the colonnade (horizon line of the courtyard)
// timings (seconds into each scene), from the Malayalam narration
const float LV0=2.6;                          // s10: "By Allah, I love you" - the bloom
const float RT0=3.0;                          // s11: "And I love you" - the returned light
const float PR0=5.6;                          // s12: "after every prayer" - five marks from here
const float TH1=2.8,TH2=3.8,TH3=4.9;          // s13: remembering / thanks / worship well
const float DR0=2.1;                          // s14: "Help." - the drop arrives at DR0+1.3
const float PS0=3.85;                          // s15: "pass it on" - the flame hops from here
vec3 tint(vec3 c){return mix(c,c*vec3(.82,1.08,.95),V);}
// courtyard: sky, stars, colonnade of arches, stone floor
vec3 world(vec2 p,float dawn,float archGlow,float t){
 float y=max(0.,p.y-G());
 vec3 c=tint(vec3(.006,.022,.024))*(1.+1.3*exp(-y*5.));
 c=mix(c,mix(vec3(.52,.34,.15),vec3(.03,.08,.07),smoothstep(0.,.42,y)),dawn);
 vec2 q=p*95.;vec2 g=floor(q),f=fract(q)-.5;float r=h1(g);
 float s=step(r,.03)*smoothstep(.13,0.,length(f))*(.65+.35*sin(T*1.6+r*90.))*1.3;
 vec2 q2=p*170.+3.;vec2 g2=floor(q2),f2=fract(q2)-.5;s+=step(h1(g2),.025)*smoothstep(.1,0.,length(f2))*.5;
 c+=vec3(1.,.95,.85)*s*(1.-dawn*.85);
 // colonnade: a wall from G to G+.075 with pointed arch openings; a small dome behind the middle
 float wt=G()+.075;
 float dome=length((p-vec2(0.,wt))*vec2(1.,1.25))-.055;
 if(p.y>G()&&(p.y<wt||dome<0.)){
  vec3 w=tint(vec3(.012,.026,.024))*(1.+.3*fbm(p*vec2(40.,60.)))+dawn*vec3(.05,.03,.012);
  if(p.y<wt){float cw=.046;float xi=floor(p.x/cw+.5);float lx=p.x-xi*cw;
   // pointed arch: two circles' intersection over a rectangle
   float ay=p.y-G();float hw=.015,ht=.034;
   float rect=step(abs(lx),hw)*step(ay,ht);
   float rr=.024;float pa=step(length(vec2(abs(lx)+rr-hw-.0,ay-ht)),rr)*step(ht,ay)*step(ay,ht+.02);
   float open=max(rect,pa);
   float k=archGlow*(.6+.4*sin(t*.8+xi*1.7));
   vec3 inside=tint(vec3(.03,.05,.045))+GOLD*(.10+.55*k)*(1.-.5*smoothstep(0.,ht,ay));
   w=mix(w,inside,open);
   w+=GOLD*.06*exp(-abs(p.y-wt)*300.);}
  c=w;}
 // floor (stone tiles in perspective) below G
 if(p.y<G()){float d=G()-p.y;vec2 tq=vec2(p.x/(d+.03)*.07,1./(d+.03)*.02);
  float tile=max(smoothstep(.04,0.,abs(fract(tq.x)-.5)*2.-.96+.04),smoothstep(.06,0.,abs(fract(tq.y)-.5)*2.-.94+.06));
  c=tint(vec3(.020,.032,.028))*(1.+.35*fbm(p*vec2(30.,90.)))*(1.-d*3.)+GOLD*.03*tile*(1.-d*6.);
  c+=GOLD*.05*exp(-d*70.)*(.5+archGlow)+dawn*vec3(.05,.03,.012);}
 return c;}
// a small lantern standing on the floor at b (its foot); f = flame strength 0..2
vec3 lamp(vec3 c,vec2 p,vec2 b,float sc,float f,float t){
 sc*=1.7;vec2 q=(p-b)/sc;
 // body: a tapered lantern, glass panel lit from inside
 float bw=.010-.002*smoothstep(0.,.028,q.y);
 float body=step(abs(q.x),bw)*step(0.,q.y)*step(q.y,.028);
 float cap=step(abs(q.x),.012*(1.-(q.y-.028)/.010))*step(.028,q.y)*step(q.y,.038);
 float ring=smoothstep(.0025,0.,length(q-vec2(0.,.041))-.003);
 vec3 metal=tint(vec3(.16,.12,.07));
 c=mix(c,metal,max(cap,ring));
 if(body>.5){float frame=step(bw-.0018,abs(q.x))+step(q.y,.002)+step(.026,q.y);
  vec3 glass=mix(tint(vec3(.05,.06,.05)),vec3(1.,.78,.42),clamp(f,0.,1.2)*.38*(1.-.4*abs(q.x)/bw));
  c=mix(glass,metal,clamp(frame,0.,1.));}
 // flame + halo
 vec2 fq=q-vec2(.0005*sin(t*7.),.012);float fl=length(fq*vec2(1.6,1.));
 c+=vec3(1.,.86,.55)*f*exp(-fl*420.)*1.4;
 float d=length((p-b-vec2(0.,.014*sc))*vec2(1.,1.15));
 c+=GOLD*f*(.30*exp(-d*55./sc)+.08*exp(-d*14./sc));
 // pool of light on the floor
 float fd=length((p-b)*vec2(1.,4.));c+=GOLD*f*.12*exp(-fd*30./sc)*step(p.y,b.y+.002);
 return c;}
vec3 ringOnFloor(vec3 c,vec2 p,vec2 o,float rt,float spd,float a){
 if(rt<0.)return c;float rr=length((p-o)*vec2(1.,4.));
 return c+GOLD*a*exp(-abs(rr-rt*spd)*260.)*exp(-rt*.9);}
vec3 motes(vec3 c,vec2 p,float t,float amt){
 for(int j=0;j<16;j++){float fj=float(j);float sp=.012+.02*h1(vec2(fj,7.));
  float yy=mod(t*sp+h1(vec2(fj,2.)),1.);
  vec2 mp=vec2((h1(vec2(fj,5.))-.5)*.50+.02*sin(t*.7+fj),.05+yy*.85);
  c+=GOLD*amt*(1.-yy)*.55*exp(-length(p-mp)*560.);}
 return c;}
// the page's #shade darkens the bottom (alpha .72 at the bottom edge, 0 above 45%): compensate so the scene reads
vec3 fin(vec3 c,vec2 uv){float a=.72*(1.-smoothstep(0.,.45,uv.y)*0.)*max(0.,1.-uv.y/.45);return c*(1.-.45*band(uv))*min(2.1,.9/(1.-a));}
const vec2 LA=vec2(-.075,.022),LB=vec2(.075,.022);   // the two lamps
// s10 two lamps; on "I love you" one glow joins them and a ring opens
vec3 s10(vec2 uv,float ts){vec2 p=P(uv);vec3 c=world(p,0.,.15,ts);
 float k=smoothstep(LV0,LV0+1.4,ts);
 c=lamp(c,p,LA,1.,.75+.35*k,ts);c=lamp(c,p,LB,1.,.75+.35*k,ts+1.);
 vec2 m=(LA+LB)*.5+vec2(0.,.028);
 c+=GOLD*k*(.55*exp(-length((p-m)*vec2(.55,1.5))*18.)+.08*exp(-length(p-m)*5.));
 c=ringOnFloor(c,p,vec2(0.,.022),ts-LV0,.09,.9);
 return fin(c,uv);}
vec2 bez(vec2 a,vec2 b,vec2 k,float u){return mix(mix(a,k,u),mix(k,b,u),u);}
// s11 the returned light: a spark arcs from lamp B back to lamp A
vec3 s11(vec2 uv,float ts){vec2 p=P(uv);vec3 c=world(p,0.,.2,ts);
 float u=clamp((ts-RT0)/1.3,0.,1.);float arr=smoothstep(.9,1.,u);float k2=smoothstep(RT0+1.,RT0+2.5,ts);
 c=lamp(c,p,LA,1.,1.05+.35*arr,ts);c=lamp(c,p,LB,1.,1.05+.15*k2,ts+1.);
 vec2 m=(LA+LB)*.5+vec2(0.,.028);
 c+=GOLD*(.26+.12*k2)*(exp(-length((p-m)*vec2(.55,1.5))*22.)+.2*exp(-length(p-m)*5.));
 if(u>0.&&u<1.){for(int j=0;j<14;j++){float uu=clamp(u-float(j)*.018,0.,1.);
   vec2 sp=bez(LB+vec2(0.,.03),LA+vec2(0.,.03),vec2(0.,.11),uu*uu*(3.-2.*uu));
   float d=length(p-sp);c+=vec3(1.,.9,.65)*(1.-float(j)/14.)*(j==0?(exp(-d*420.)*2.4+.4*exp(-d*70.)):exp(-d*700.)*1.1);}}
 c=ringOnFloor(c,p,LA,ts-RT0-1.3,.08,.8);
 return fin(c,uv);}
// s12 five marks along a low arc over the colonnade light one after another; the arches answer
vec3 s12(vec2 uv,float ts){vec2 p=P(uv);
 float lit=clamp((ts-PR0)/.32,0.,5.);
 vec3 c=world(p,0.,.2+.6*smoothstep(PR0,PR0+3.,ts),ts);
 // the arc (a faint path from east to west)
 for(int i=0;i<5;i++){float fi=float(i);float a=mix(-1.,1.,fi/4.);
  vec2 mp=vec2(a*.20,G()+.105+.050*(1.-a*a));
  float on=clamp(lit-fi,0.,1.);float d=length(p-mp);
  c+=GOLD*(.15+1.2*on)*(exp(-d*420.)*2.+.35*exp(-d*70.)*on);
  c+=GOLD*.6*on*exp(-abs(d-.012*(lit-fi))*500.)*exp(-(lit-fi)*1.2)*step(fi,lit);}
 float ad=1e3;for(int i=0;i<40;i++){float a=mix(-1.,1.,float(i)/39.);ad=min(ad,length(p-vec2(a*.20,G()+.105+.050*(1.-a*a))));}
 c+=GOLD*.10*exp(-ad*700.);
 c=lamp(c,p,LA,1.,1.,ts);c=lamp(c,p,LB,1.,1.,ts+1.);
 return fin(c,uv);}
// s13 the dua: three gold threads rise from one lamp as each ask is spoken
const vec2 LC=vec2(0.,.020);
vec3 s13(vec2 uv,float ts){vec2 p=P(uv);vec3 c=world(p,0.,.45,ts);
 float kt=smoothstep(TH1,TH1+.5,ts)+smoothstep(TH2,TH2+.5,ts)+smoothstep(TH3,TH3+.5,ts);
 c=lamp(c,p,LC,1.25,1.+.25*kt,ts);
 c=lamp(c,p,vec2(-.17,.040),.7,.6,ts+2.);c=lamp(c,p,vec2(.17,.040),.7,.6,ts+3.);
 for(int i=0;i<3;i++){float fi=float(i);float t0=i==0?TH1:(i==1?TH2:TH3);
  float g=clamp((ts-t0)/1.6,0.,1.);if(g<=0.)continue;
  float x0=(fi-1.)*.050;float y0=.105;float top=y0+.14*g;
  if(p.y>y0-.02&&p.y<top){float yy=(p.y-y0)/.14;
   float x=mix(0.,x0,smoothstep(0.,.35,yy))+.004*sin(p.y*90.-ts*2.+fi*2.);
   float d=abs(p.x-x);float fade=1.-.65*smoothstep(.55,1.,yy);
   c+=GOLD*fade*(exp(-d*900.)*1.5+.18*exp(-d*120.));}
  vec2 tip=vec2(x0+.004*sin(top*90.-ts*2.+fi*2.),top);
  c+=vec3(1.,.9,.7)*exp(-length(p-tip)*500.)*(1.-.6*step(1.,g));}
 return fin(c,uv);}
// s14 "Help.": a drop of light comes down into the lamp; the flame swells; a ring spreads on the floor
vec3 s14(vec2 uv,float ts){vec2 p=P(uv);vec3 c=world(p,0.,.3,ts);
 float u=clamp((ts-DR0)/1.3,0.,1.);float arr=smoothstep(.95,1.,u);
 float sw=arr*(1.-.4*smoothstep(DR0+1.3,DR0+5.,ts));
 c=lamp(c,p,LC,1.25,.55+.95*sw+.25*smoothstep(DR0+1.3,DR0+3.,ts),ts);
 if(u>0.&&u<1.){float y=mix(.62,LC.y+.055,u*u);
  for(int j=0;j<10;j++){float yy=y+float(j)*.010;float d=length((p-vec2(0.,yy))*vec2(1.,.8));
   float a=(1.-float(j)/10.)*(1.-.75*band(vec2(.5,yy)));
   c+=vec3(1.,.92,.75)*a*(j==0?(exp(-d*520.)*2.+.3*exp(-d*80.)):exp(-d*900.)*.8);}}
 c=ringOnFloor(c,p,LC,ts-DR0-1.3,.10,1.1);
 c=ringOnFloor(c,p,LC,ts-DR0-1.9,.10,.6);
 return fin(c,uv);}
// s15 passing the flame: light hops from lamp to lamp along a row that runs to the colonnade
vec3 s15(vec2 uv,float ts){vec2 p=P(uv);vec3 c=world(p,0.,.3+.4*smoothstep(PS0,PS0+4.,ts),ts);
 for(int i=6;i>=0;i--){float fi=float(i);float z=fi/6.;
  vec2 b=vec2(mix(-.12,.10,z),mix(.026,G()-.004,pow(z,.8)));float sc=mix(1.15,.42,z);
  float on=i==0?1.:smoothstep(PS0+fi*.32-.12,PS0+fi*.32,ts);
  c=lamp(c,p,b,sc,.08+.95*on,ts+fi);
  if(i>0){float tk=PS0+(fi-1.)*.32;float u=clamp((ts-tk)/.32,0.,1.);
   if(u>0.&&u<1.){float zp=(fi-1.)/6.;vec2 a=vec2(mix(-.12,.10,zp),mix(.026,G()-.004,pow(zp,.8)))+vec2(0.,.027*mix(1.15,.42,zp));
    vec2 sp=bez(a,b+vec2(0.,.027*sc),(a+b)*.5+vec2(0.,.05*sc),u);float d=length(p-sp);
    c+=vec3(1.,.9,.65)*(exp(-d*520.)*2.+.3*exp(-d*80.));}}}
 return fin(c,uv);}
// s16 / s18 Fajr over the courtyard, every lamp lit
vec3 s16(vec2 uv,float ts){vec2 p=P(uv);float k=smoothstep(0.,12.,ts);
 vec3 c=world(p,.30+.40*k,.5,ts);
 c=lamp(c,p,LA,1.,.85,ts);c=lamp(c,p,LB,1.,.85,ts+1.);
 c=lamp(c,p,vec2(-.19,.040),.7,.6,ts+2.);c=lamp(c,p,vec2(.19,.040),.7,.6,ts+3.);
 c=motes(c,p,ts,.3+.3*smoothstep(0.,5.,ts));
 return fin(c,uv);}
vec3 theme(int s,vec2 uv,float ts){if(s==10)return s10(uv,ts);if(s==11)return s11(uv,ts);if(s==12)return s12(uv,ts);
 if(s==13)return s13(uv,ts);if(s==14)return s14(uv,ts);if(s==15)return s15(uv,ts);
 if(s==18)return s16(uv,ts+6.);return s16(uv,ts);}
