const float V=1.; // visual variant: 0 = English, 1 = Malayalam (mirrored, emerald tint)
// Theme "gharib" (الغريب - the stranger) for Sahih al-Bukhari 6416: "Be in this world as if you were a stranger or a
// traveler", and Ibn 'Umar's words after it. No people and no animals: the traveler is only a small lantern glow on a
// desert road (never human-shaped, and it stands for no one in particular).
// order in the reel: 10 hook: a long road under the stars, a lantern far along it, moving away
//                    11 "took hold of my shoulder": NEW motion "stop and listen" - the lantern halts and one soft
//                       gold ring opens around it, as if someone has been asked to pay attention
//                    12 card (the Prophet's words): the road at night behind the card
//                    13 the stranger: NEW motion "windows that aren't yours" - a small town on the horizon lights its
//                       windows one by one while the lantern waits outside on the road
//                    14 the traveler: NEW motion "fading footprints" - the lantern moves on and leaves small marks of
//                       light that fade behind it; nothing is kept
//                    15 Ibn 'Umar, evening/morning: NEW motion "turning sky" - dusk, night and dawn turn over the road
//                       quickly, a gold disc arcing high above the caption zone
//                    16 card (health/sickness, life/death): the sky keeps turning, slower
//                    17 reflection "don't put off the good": NEW motion "hourglass" - gold sand runs through an
//                       hourglass above the road
//                    18/19 CTA + end card: dawn over the road, the lantern far ahead
float band(vec2 uv){return smoothstep(.17,.22,uv.y)*(1.-smoothstep(.40,.46,uv.y));} // caption zone
vec2 P(vec2 uv){float asp=R.x/R.y;vec2 p=vec2((uv.x-.5)*asp,uv.y);p.x*=mix(1.,-1.,V);return p;}
vec3 tint(vec3 c){return mix(c,c*vec3(.82,1.08,.95),V);}
const vec3 FIRE=vec3(1.,.66,.30);
const float HZ=.53;
vec3 fin(vec3 c,vec2 uv){float a=.72*max(0.,1.-uv.y/.45);return c*(1.-.45*band(uv))*min(2.1,.9/(1.-a));}
// ---------- sky ----------
vec3 nsky(vec2 p,float dawn,float moon){
 vec3 c=tint(vec3(.012,.036,.044))*(1.+2.2*exp(-(p.y-HZ)*4.));
 c=mix(c,mix(vec3(.66,.42,.18),vec3(.03,.08,.08),smoothstep(HZ,.95,p.y)),dawn);
 c+=(stars(p,80.)*vec3(1.,.95,.85)+stars(p*1.6+3.,120.)*.55)*(1.-dawn);
 vec2 m=p-vec2(.15,.88);float d1=length(m),d2=length(m-vec2(.022,.014));
 c+=GOLD*moon*(1.-.8*dawn)*(1.2*smoothstep(.038,.035,d1)*smoothstep(.031,.034,d2)+.10*exp(-d1*10.));
 return c;}
float dune(float x){return HZ+.022*(fbm(vec2(x*5.,1.))-.5)+.025*exp(-pow((x+.2)*7.,2.))+.015*exp(-pow((x-.22)*9.,2.));}
// road: half-width grows towards the viewer
float rw(float y){return .004+.34*max(0.,HZ-y);}
vec3 ground(vec3 c,vec2 p,float dawn){
 float h=dune(p.x);
 if(p.y<h){float z=max(.002,h-p.y);
  vec3 g=tint(vec3(.068,.074,.056))*(.55+.7*fbm(vec2(p.x/(z+.05)*.6,1./(z+.02)*.4)))*(.5+1.4*z);
  g+=GOLD*.20*exp(-z*150.)*(.4+dawn);                       // rim light on the dune line
  g+=dawn*vec3(.07,.045,.02)*(1.-z*2.);
  float w=rw(p.y),d=abs(p.x);
  if(d<w)g=mix(g,tint(vec3(.12,.115,.085))*(.7+.4*fbm(p*vec2(30.,60.)))*(.5+1.4*z)+dawn*vec3(.06,.04,.02),.85);
  g+=GOLD*.16*exp(-abs(d-w)*500.)*(.4+z*2.);                  // faint gold road edges
  c=g;}
 return c;}
// a lantern at road distance s (0 near the bottom, 1 at the horizon)
vec2 lpos(float s){s=clamp(s,0.,.98);return vec2(0.,HZ-.30*pow(1.-s,1.6));}
vec3 lantern(vec3 c,vec2 p,float s,float k,float t){s=clamp(s,0.,.98);
 vec2 q=lpos(s)+vec2(0.,.010*(1.-s)+.003);float sc=mix(1.,.35,s);float d=length(p-q)/sc;
 float fl=.86+.14*sin(t*9.)*sin(t*3.7);
 return c+FIRE*k*fl*(1.5*exp(-d*330.)+.30*exp(-d*40.)+.06*exp(-d*9.));}
// ---------- scenes ----------
// s10 hook: the lantern walks away along the road
vec3 s10(vec2 uv,float ts){vec2 p=P(uv);vec3 c=nsky(p,0.,1.);c=ground(c,p,0.);
 return fin(lantern(c,p,.30+.035*ts,1.,ts),uv);}
// s11 stop and listen: the lantern halts, one ring opens
vec3 s11(vec2 uv,float ts){vec2 p=P(uv);vec3 c=nsky(p,0.,1.);c=ground(c,p,0.);
 float s=.48+.06*(1.-exp(-ts*1.2));c=lantern(c,p,s,1.,ts);
 vec2 q=lpos(s);float d=length((p-q)*vec2(1.,1.25));float a=max(0.,ts-.8);float r=a*.07;
 c+=GOLD*.55*exp(-abs(d-r)*140.)*smoothstep(0.,.3,a)*(1.-smoothstep(1.,3.5,a));
 return fin(c,uv);}
// s12 card: quiet road at night
vec3 s12(vec2 uv,float ts){vec2 p=P(uv);vec3 c=nsky(p,0.,1.);c=ground(c,p,0.);
 return fin(lantern(c,p,.54,1.,ts),uv);}
// s13 the stranger: a town lights its windows; the lantern waits outside
vec3 s13(vec2 uv,float ts){vec2 p=P(uv);vec3 c=nsky(p,0.,1.);c=ground(c,p,0.);
 for(int i=0;i<7;i++){float fi=float(i);float x0=-.25+fi*.032;float hw=.013+.004*h1(vec2(fi,2.));
  float hb=dune(x0)-.004;float ht=.026+.030*h1(vec2(fi,5.));
  if(abs(p.x-x0)<hw&&p.y>hb-.01&&p.y<hb+ht){c=tint(vec3(.010,.018,.018));
   float on=smoothstep(.4+fi*.45,.7+fi*.45,ts);
   vec2 wq=vec2(p.x-x0,p.y-hb-ht*.55);
   if(abs(wq.x)<.0045&&abs(wq.y)<.006)c=mix(c,FIRE*1.1,on);}
  c+=FIRE*.10*smoothstep(.4+fi*.45,.7+fi*.45,ts)*exp(-length(p-vec2(x0,hb+ht*.5))*60.);}
 return fin(lantern(c,p,.56,1.,ts),uv);}
// s14 the traveler: moving on, footprints of light fade behind
vec3 s14(vec2 uv,float ts){vec2 p=P(uv);vec3 c=nsky(p,0.,1.);c=ground(c,p,0.);
 float s=min(.40+.055*ts,.80);
 for(int j=1;j<16;j++){float fj=float(j);float sj=s-fj*.028;if(sj<.25)break;
  vec2 q=lpos(sj)+vec2((mod(fj,2.)<1.?1.:-1.)*.004*(1.-sj),0.);float sc=mix(1.,.35,sj);
  c+=GOLD*.7*exp(-fj*.28)*exp(-length((p-q)*vec2(1.,2.))/sc*520.);}
 return fin(lantern(c,p,s,1.,ts),uv);}
// turning sky: ph in radians; dawn amount from the disc height
vec3 turning(vec2 p,float ph,float ts){
 float a=ph;vec2 dp=vec2(-.21*cos(a),.60+.135*sin(a));float up=clamp(sin(a)*1.3+.15,0.,1.);
 vec3 c=nsky(p,.75*up,0.);
 float d=length(p-dp);c+=mix(GOLD,vec3(1.,.8,.5),up)*(1.3*smoothstep(.034,.030,d)+.20*exp(-d*14.)*up)*step(dune(p.x),p.y);
 c=ground(c,p,.6*up);return lantern(c,p,.62+.01*ts,1.-.5*up,ts);}
vec3 s15(vec2 uv,float ts){vec2 p=P(uv);return fin(turning(p,-.3+ts*.75,ts),uv);}
vec3 s16(vec2 uv,float ts){vec2 p=P(uv);return fin(turning(p,6.35+ts*.25,ts),uv);}
// s17 hourglass above the road
vec3 s17(vec2 uv,float ts){vec2 p=P(uv);vec3 c=nsky(p,0.,0.);c=ground(c,p,0.);c=lantern(c,p,.66,.7,ts);
 const vec2 HC=vec2(0.,.60);const float HH=.11;vec2 q=p-HC;float ay=abs(q.y);
 float w=.010+.085*pow(clamp(ay/HH,0.,1.),.75);
 float k=clamp(.25+ts/11.,0.,1.);
 if(ay<HH){
  c=mix(c,c*.6+tint(vec3(.02,.05,.05)),smoothstep(w,w-.004,abs(q.x))*.6);   // glass body
  float ft=HH*.85*(1.-k);                                                  // top sand: settled above the neck
  if(q.y>0.&&q.y<ft&&abs(q.x)<w-.004)c=GOLD*(.55+.35*fbm(q*90.+vec2(0.,ts*.3)));
  float fb=HH*.70*k;                                                       // bottom pile
  float pile=fb*(1.-pow(abs(q.x)/(w+.001),1.4));
  if(q.y<0.&&q.y+HH<pile&&abs(q.x)<w-.004)c=GOLD*(.5+.3*fbm(q*90.));
  if(abs(q.x)<.0022&&q.y<0.&&q.y+HH>pile)c=GOLD*(.8+.2*sin(q.y*400.+ts*30.));  // the stream
  c+=GOLD*.9*exp(-abs(abs(q.x)-w)*900.);}                                 // glass outline
 if(abs(ay-HH-.006)<.006&&abs(q.x)<.11)c=GOLD*.75*(.7+.3*fbm(q*40.));      // caps
 c+=GOLD*.05*exp(-length(q*vec2(1.,.6))*6.);
 return fin(c,uv);}
// s18/19 dawn over the road, the lantern far ahead
vec3 s18(vec2 uv,float ts){vec2 p=P(uv);float k=smoothstep(0.,9.,ts);float dw=.2+.55*k;
 vec3 c=nsky(p,dw,.4*(1.-k));c+=vec3(.9,.6,.25)*dw*.35*exp(-length((p-vec2(0.,HZ+.04))*vec2(1.,2.6))*5.)*step(dune(p.x),p.y);
 c=ground(c,p,dw);return fin(lantern(c,p,.80+.012*ts,1.-.5*k,ts),uv);}
vec3 theme(int s,vec2 uv,float ts){if(s==10)return s10(uv,ts);if(s==11)return s11(uv,ts);if(s==12)return s12(uv,ts);
 if(s==13)return s13(uv,ts);if(s==14)return s14(uv,ts);if(s==15)return s15(uv,ts);if(s==16)return s16(uv,ts);
 if(s==17)return s17(uv,ts);if(s==19)return s18(uv,ts+4.);return s18(uv,ts);}
