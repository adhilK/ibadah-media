const float V=1.; // visual variant: 0 = English, 1 = Malayalam (mirrored, emerald tint, horizon lower)
// Theme "duha" (Surah ad-Duha 93:1-5; Sahih Muslim 1797): the pause in revelation, the night, and the morning
// brightness that answers it. No people: a wide plain under the sky, low hills, the light. Symbols only.
// order in the reel: 10 hook "The revelation stopped": NEW motion "fading thread" - a thread of light from the top
//                       of the sky thins and goes out; the night is left still
//                    11 Muslim 1797 card "Jibril was delayed": NEW motion "the waiting nights" - the stars wheel
//                       round the pole leaving faint trails, as if nights are passing; clouds drift over
//                    12 93:1-2 the oath: NEW motion "two lights" - the morning brightness opens on one side of the
//                       sky, then on "the night" a soft darkness settles over the other side, both under one sky
//                    13 93:3 "has not taken leave of you": NEW motion "clouds part" - the cloud cover opens high in
//                       the sky and rays of morning break down onto the plain
//                    14 93:5 "going to give you... satisfied": NEW motion "the gift" - motes of gold drift down and
//                       the plain warms from grey-green to green-gold where they land
//                    15 Ibn Kathir "his Ummah... is us": NEW motion "countless lights" - small lights appear across
//                       the plain one after another, nearer and nearer, to the far horizon
//                    16 "First the night, then the morning": NEW motion "night into morning" - a time-lapse: stars
//                       fade, the sky turns, the sun climbs over the hills
//                    17/18 CTA + end card: forenoon, the sun high and calm, rays and rising motes
float band(vec2 uv){return smoothstep(.17,.22,uv.y)*(1.-smoothstep(.40,.46,uv.y));} // caption zone
vec2 P(vec2 uv){float asp=R.x/R.y;vec2 p=vec2((uv.x-.5)*asp,uv.y);p.x*=mix(1.,-1.,V);return p;}
float G(){return mix(.115,.10,V);}           // horizon line
// timings (seconds into each scene), from the Malayalam narration
const float FD0=0.4;                          // s10: "stopped" - the thread fades from here
const float NT0=5.5;                          // s12: "and by the night" - the dark settles from here
const float CP0=1.2;                          // s13: the clouds part from here
const float GF0=3.4;                          // s14: "give you" - motes from here
const float UM0=2.8;                          // s15: "his Ummah" - lights appear from here
const float TL1=6.5;                          // s16: length of the time-lapse
vec3 tint(vec3 c){return mix(c,c*vec3(.82,1.08,.95),V);}
float hills(float x){return G()+.022*sin(x*7.+1.)+.014*sin(x*17.+3.)+.008*sin(x*31.);}
// sky: m = morning amount 0..1 (0 night, 1 forenoon); sx = where the light comes from (x)
vec3 sky(vec2 p,float m,float sx,float t,float starAmt){
 float y=max(0.,p.y-G());
 vec3 night=tint(vec3(.006,.020,.024))*(1.+1.2*exp(-y*6.));
 vec3 morn=mix(tint(vec3(.34,.36,.22)),tint(vec3(.03,.13,.11)),smoothstep(0.,.6,y));
 morn+=GOLD*.45*exp(-length((p-vec2(sx,G()+.02))*vec2(.6,1.))*3.5);
 vec3 c=mix(night,morn,m);
 c+=stars(p+vec2(.0,.0),80.)*vec3(1.,.95,.85)*starAmt*(1.-m)*smoothstep(G(),G()+.08,p.y);
 return c;}
// the plain below the hills; w = warmth 0..1
vec3 land(vec3 c,vec2 p,float m,float w){
 float h=hills(p.x);
 if(p.y<h){float d=h-p.y;
  vec3 g=mix(tint(vec3(.010,.026,.022)),tint(vec3(.09,.13,.08)),m);
  g=mix(g,tint(vec3(.20,.20,.09)),w*.7);
  g*=(.75+.5*fbm(vec2(p.x*12.,p.y*40.)))*(1.-d*2.2);
  c=g+GOLD*(.04+.10*m)*exp(-d*90.);}
 return c;}
vec3 sun(vec3 c,vec2 p,vec2 sp,float a){float d=length(p-sp);
 c+=vec3(1.,.92,.72)*a*smoothstep(.034,.030,d)*1.1;
 c+=GOLD*a*(.55*exp(-d*22.)+.15*exp(-d*5.));return c;}
vec3 rays(vec3 c,vec2 p,vec2 o,float a,float t){vec2 q=p-o;float an=atan(q.x,-q.y);
 float r=.5+.5*sin(an*14.+t*.25)*sin(an*9.-t*.17);
 float fall=exp(-length(q)*1.6);c+=GOLD*a*.22*r*fall*step(p.y,o.y);return c;}
vec3 motes(vec3 c,vec2 p,float t,float amt,float dir){
 for(int j=0;j<18;j++){float fj=float(j);float sp=.012+.02*h1(vec2(fj,7.));
  float yy=mod(t*sp+h1(vec2(fj,2.)),1.);if(dir<0.)yy=1.-yy;
  vec2 mp=vec2((h1(vec2(fj,5.))-.5)*.52+.02*sin(t*.7+fj),.05+yy*.85);
  c+=GOLD*amt*.55*exp(-length(p-mp)*560.);}
 return c;}
vec3 fin(vec3 c,vec2 uv){float a=.72*max(0.,1.-uv.y/.45);return c*(1.-.45*band(uv))*min(2.1,.9/(1.-a));}
// s10 fading thread
vec3 s10(vec2 uv,float ts){vec2 p=P(uv);vec3 c=sky(p,0.,0.,ts,1.);c=land(c,p,0.,0.);
 float k=1.-smoothstep(FD0,FD0+2.6,ts);float top=mix(.98,.60,k);
 float lo=mix(.60,.98,1.-k);
 if(p.y>lo){float d=abs(p.x-.004*sin(p.y*40.+ts));c+=GOLD*k*(exp(-d*900.)*1.2+.15*exp(-d*90.))*smoothstep(lo,lo+.05,p.y);}
 c+=GOLD*.25*k*exp(-length(p-vec2(0.,.98))*12.);
 return fin(c,uv);}
// s11 the waiting nights: stars wheel round a pole, faint trails; clouds drift
vec3 s11(vec2 uv,float ts){vec2 p=P(uv);vec3 c=sky(p,0.,0.,ts,.3);
 vec2 pole=vec2(.0,1.08);vec2 q=p-pole;float r=length(q);float an=atan(q.y,q.x);
 float tr=0.;for(int k=0;k<6;k++){float fk=float(k);
  float a2=an+ts*.10+fk*.010;vec2 g=vec2(floor(r*60.),floor(mod(a2,6.2832)*r*18.));
  float s=step(h1(g),.05)*smoothstep(.45,.0,abs(fract(r*60.)-.5));tr+=s*(1.-fk/6.)*.22;}
 c+=vec3(1.,.95,.85)*tr*smoothstep(G()+.05,G()+.2,p.y);
 float cl=fbm(vec2(p.x*3.+ts*.05,p.y*6.));c=mix(c,tint(vec3(.02,.04,.045)),smoothstep(.55,.8,cl)*.7*smoothstep(.45,.6,p.y));
 c=land(c,p,0.,0.);return fin(c,uv);}
// s12 two lights: morning opens on one side, then the night settles on the other
vec3 s12(vec2 uv,float ts){vec2 p=P(uv);
 float m=smoothstep(.3,3.,ts);float n=smoothstep(NT0,NT0+2.2,ts);
 float side=smoothstep(-.12,.12,p.x);                    // 0 left (morning), 1 right (night)
 float mm=m*(1.-side*n);
 vec3 c=sky(p,mm*.85,-.14,ts,1.);
 c=sun(c,p,vec2(-.16,G()-.01+.02*m),m*(1.-.0*n)*(1.-band(uv)));
 c=land(c,p,mm*.8,0.);return fin(c,uv);}
// s13 clouds part, rays break down
vec3 s13(vec2 uv,float ts){vec2 p=P(uv);float k=smoothstep(CP0,CP0+3.5,ts);
 vec3 c=sky(p,.55+.3*k,.1,ts,.3);vec2 sp=vec2(.17,.72);
 c=sun(c,p,sp,k);c=rays(c,p,sp,k,ts);
 float cl=fbm(vec2(p.x*2.6+ts*.04,p.y*5.));float hole=smoothstep(.10+.25*k,.02+.25*k,length((p-sp)*vec2(1.,1.6)))*k;
 float cover=smoothstep(.45,.7,cl)*smoothstep(.45,.62,p.y)*(1.-hole);
 c=mix(c,tint(vec3(.05,.09,.085))+GOLD*.12*k*exp(-length(p-sp)*6.),cover*.85);
 c=land(c,p,.55+.3*k,.15*k);return fin(c,uv);}
// s14 the gift: motes drift down and warm the plain
vec3 s14(vec2 uv,float ts){vec2 p=P(uv);float k=smoothstep(GF0,GF0+4.,ts);
 vec3 c=sky(p,.9,.1,ts,0.);vec2 sp=vec2(.17,.72);c=sun(c,p,sp,1.);c=rays(c,p,sp,1.,ts);
 c=land(c,p,.9,k);
 if(ts>GF0)c=motes(c,p,ts-GF0,.9*smoothstep(GF0,GF0+1.,ts)*(1.-.7*band(uv)),-1.);
 return fin(c,uv);}
// s15 countless lights across the plain, appearing one after another to the far horizon
vec3 s15(vec2 uv,float ts){vec2 p=P(uv);vec3 c=sky(p,.40,.17,ts,.3);
 c=sun(c,p,vec2(.17,.72),.55);c=land(c,p,.40,.35);
 float h=hills(p.x);
 if(p.y<h+.01){vec2 q=vec2(p.x*48.,p.y*110.);
  for(int dx=-1;dx<=1;dx++)for(int dy=-1;dy<=1;dy++){vec2 g=floor(q)+vec2(float(dx),float(dy));
   float r=h1(g);if(r>.30)continue;vec2 lp=(g+.5+.35*vec2(h1(g+7.)-.5,h1(g+3.)-.5))/vec2(48.,110.);
   if(lp.y>hills(lp.x)-.004)continue;
   float on=smoothstep(UM0+r*18.,UM0+r*18.+.4,ts);float d=length((p-lp)*vec2(1.,1.3));
   float sz=mix(.5,1.2,clamp((hills(lp.x)-lp.y)*9.,0.,1.));
   c+=GOLD*on*(exp(-d*1100./sz)*2.2+.12*exp(-d*220./sz));}}
 return fin(c,uv);}
// s16 night into morning
vec3 s16(vec2 uv,float ts){vec2 p=P(uv);float k=smoothstep(.3,TL1,ts);
 vec3 c=sky(p,k,.08,ts,1.);vec2 sp=vec2(mix(.02,.17,k),mix(G()-.04,.72,smoothstep(.0,1.,k)));
 float inb=band(vec2(.5,sp.y));c=sun(c,p,sp,smoothstep(.15,.5,k)*(1.-.85*inb));
 if(k>.9)c=rays(c,p,sp,(k-.9)*10.,ts);
 c=land(c,p,k,.3*k);return fin(c,uv);}
// s17 / s18 forenoon, calm
vec3 s17(vec2 uv,float ts){vec2 p=P(uv);vec3 c=sky(p,1.,.08,ts,0.);vec2 sp=vec2(.17,.72);
 c=sun(c,p,sp,1.);c=rays(c,p,sp,1.,ts);c=land(c,p,1.,.5);c=motes(c,p,ts,.4,1.);return fin(c,uv);}
vec3 theme(int s,vec2 uv,float ts){if(s==10)return s10(uv,ts);if(s==11)return s11(uv,ts);if(s==12)return s12(uv,ts);
 if(s==13)return s13(uv,ts);if(s==14)return s14(uv,ts);if(s==15)return s15(uv,ts);if(s==16)return s16(uv,ts);
 if(s==18)return s17(uv,ts+6.);return s17(uv,ts);}
