const float V=0.; // visual variant: 0 = English, 1 = Malayalam (mirrored, emerald tint)
// Theme "hasbunallah" (حسبنا الله ونعم الوكيل) for Sahih al-Bukhari 4563 + Qur'an 3:173-174: the words Ibrahim said
// when he was thrown into the fire and the Prophet ﷺ said when told "the people have gathered against you".
// No people and no animals: the believer's trust is a single steady lamp on a night plain; the threat is only torch
// lights on the horizon; the fire is only flames. The lamp stands for no one in particular and never for Allah.
// order in the reel: 10 hook: a night plain, one small lamp burning low
//                    11 Ibrahim thrown into the fire: a great fire rises beyond the plain (flames only)
//                    12 "a great army is gathering": NEW motion "gathering torches" - torch lights appear one by one
//                       along the horizon and crowd closer together
//                    13 card (the words): NEW motion "the steady flame" - the torches flicker hard, the lamp does not
//                    14 card 3:173 "increased them in faith": NEW motion "light that grows" - the lamp brightens and
//                       its glow widens while the torches fade
//                    15 card 3:174 "no harm touched them": dawn, the horizon is empty, a path of light home
//                    16 Ibn Kathir "Allah took care of their worries": NEW motion "clouds lifting" - low dark clouds
//                       over the plain part and drift away, leaving stars
//                    17 reflection: faint torches return far off, the lamp stays steady
//                    18/19 CTA + end card: dawn over the plain
float band(vec2 uv){return smoothstep(.17,.22,uv.y)*(1.-smoothstep(.40,.46,uv.y));} // caption zone
vec2 P(vec2 uv){float asp=R.x/R.y;vec2 p=vec2((uv.x-.5)*asp,uv.y);p.x*=mix(1.,-1.,V);return p;}
vec3 tint(vec3 c){return mix(c,c*vec3(.82,1.08,.95),V);}
const vec3 FIRE=vec3(1.,.62,.26);
const float HZ=.52;
vec3 fin(vec3 c,vec2 uv){float a=.72*max(0.,1.-uv.y/.45);return c*(1.-.45*band(uv))*min(2.1,.9/(1.-a));}
vec3 nsky(vec2 p,float dawn){
 vec3 c=tint(vec3(.010,.034,.040))*(1.+2.4*exp(-(p.y-HZ)*4.));
 c=mix(c,mix(vec3(.66,.42,.18),vec3(.03,.08,.08),smoothstep(HZ,.95,p.y)),dawn);
 c+=(stars(p,80.)*vec3(1.,.95,.85)+stars(p*1.6+3.,120.)*.55)*(1.-dawn);
 return c;}
float hill(float x){return HZ+.018*(fbm(vec2(x*4.,3.))-.5)+.02*exp(-pow((x-.25)*6.,2.));}
vec3 ground(vec3 c,vec2 p,float dawn){float h=hill(p.x);
 if(p.y<h){float z=max(.002,h-p.y);
  vec3 g=tint(vec3(.060,.068,.052))*(.55+.7*fbm(vec2(p.x/(z+.05)*.6,1./(z+.02)*.4)))*(.5+1.4*z);
  g+=GOLD*.18*exp(-z*150.)*(.4+dawn);g+=dawn*vec3(.07,.045,.02)*(1.-z*2.);c=g;}
 return c;}
// the lamp: low on the plain, left of centre, below the horizon but above the caption zone
const vec2 LP=vec2(-.06,.485);
vec3 lamp(vec3 c,vec2 p,float k,float flick,float t){
 float fl=1.-flick*(.25+.25*sin(t*11.)*sin(t*4.3));
 vec2 q=p-LP;float d=length(q*vec2(1.,.8));
 // a small dark lamp body with a gold rim and a flame on top
 float body=length((q+vec2(0.,.010))*vec2(1.,1.6));
 if(body<.012)c=mix(tint(vec3(.05,.04,.025)),GOLD*.6,smoothstep(.009,.0121,body));
 vec2 f=q-vec2(0.,.006);float fd=length(f*vec2(1.6,.8));
 c+=FIRE*fl*(1.8*(1.-smoothstep(.003,.008,fd))+k*(.30*exp(-d*38.)+.07*exp(-d*8.)));
 return c;}
// torch lights along the horizon; n = how many are lit, crowd = how far they gather toward the lamp side
vec3 torches(vec3 c,vec2 p,float n,float crowd,float a,float t){
 for(int i=0;i<22;i++){float fi=float(i);if(fi>=n)break;
  float x=-.30+.62*h1(vec2(fi,1.3));x=mix(x,.10+.18*(x+.3)/.62,crowd);
  vec2 q=vec2(x,hill(x)+.006+.004*h1(vec2(fi,7.)));
  float on=smoothstep(fi,fi+.6,n);float fl=.7+.3*sin(t*(7.+3.*h1(vec2(fi,2.)))+fi);
  float d=length((p-q)*vec2(1.,.7));
  c+=FIRE*a*on*fl*(1.2*exp(-d*700.)+.10*exp(-d*60.));}
 return c;}
// a great fire beyond the plain (flames only): several tongues of flame that lick upward
vec3 fire(vec3 c,vec2 p,float k,float t){
 float base=hill(.07);float y=p.y-base;
 c+=FIRE*.22*k*exp(-length(vec2((p.x-.07)*.8,y-.05))*8.);                     // glow on the sky
 if(y>-.02&&y<.30){float a=0.;
  for(int i=0;i<6;i++){float fi=float(i);float xo=.07+(fi-2.5)*.022+.006*sin(t*1.3+fi);
   float H=k*(.07+.11*h1(vec2(fi,4.))*(1.-abs(fi-2.5)/4.))*(.85+.15*sin(t*(3.+fi)+fi*2.));
   float yy=clamp(y/H,0.,1.);
   float wob=.018*yy*(fbm(vec2(fi*3.,y*22.-t*3.5))-.5)*2.;
   float w=.030*pow(1.-yy,1.2)*smoothstep(0.,.15,yy+.1);
   float d=abs(p.x+wob-xo);
   a=max(a,(1.-smoothstep(w*.25,w+.0015,d))*step(0.,y)*step(y,H*.97));}
  vec3 fc=mix(vec3(1.,.82,.48),mix(FIRE,vec3(.85,.30,.08),.5),smoothstep(0.,.14*k+.001,y));
  c=mix(c,fc,a*.92);}
 return c;}
vec3 base(vec2 p,float dawn){return ground(nsky(p,dawn),p,dawn);}
vec3 s10(vec2 uv,float ts){vec2 p=P(uv);vec3 c=base(p,0.);return fin(lamp(c,p,.6,.3,ts),uv);}
vec3 s11(vec2 uv,float ts){vec2 p=P(uv);vec3 c=nsky(p,0.);c=fire(c,p,smoothstep(0.,2.5,ts),ts);c=ground(c,p,0.);
 c+=FIRE*.06*smoothstep(0.,2.5,ts)*exp(-abs(p.y-HZ)*20.);return fin(lamp(c,p,.6,.3,ts),uv);}
vec3 s12(vec2 uv,float ts){vec2 p=P(uv);vec3 c=base(p,0.);c=torches(c,p,ts*3.2,smoothstep(2.,8.,ts)*.5,1.,ts);
 return fin(lamp(c,p,.6,.35,ts),uv);}
vec3 s13(vec2 uv,float ts){vec2 p=P(uv);vec3 c=base(p,0.);c=torches(c,p,22.,.5,1.,ts*1.6);
 return fin(lamp(c,p,.8+.2*smoothstep(0.,4.,ts),0.,ts),uv);}
vec3 s14(vec2 uv,float ts){vec2 p=P(uv);vec3 c=base(p,0.);float g=smoothstep(0.,6.,ts);
 c=torches(c,p,22.,.5,1.-.8*g,ts);
 vec2 q=p-LP;float d=length(q*vec2(1.,.8));c+=GOLD*g*(.22*exp(-d*12.)+.08*exp(-d*4.));
 return fin(lamp(c,p,1.+g,0.,ts),uv);}
vec3 s15(vec2 uv,float ts){vec2 p=P(uv);float dw=.25+.35*smoothstep(0.,7.,ts);vec3 c=nsky(p,dw);
 c+=vec3(.9,.6,.25)*dw*.35*exp(-length((p-vec2(.1,HZ+.03))*vec2(1.,2.6))*5.)*step(hill(p.x),p.y);c=ground(c,p,dw);
 // a path of light from the lamp toward the horizon
 float s=clamp((p.y-.30)/(LP.y-.30),0.,1.);float px=mix(.05,LP.x,s);
 c+=GOLD*.20*smoothstep(.40,.48,p.y)*exp(-abs(p.x-px)*90.)*step(p.y,LP.y);
 return fin(lamp(c,p,1.,0.,ts),uv);}
vec3 s16(vec2 uv,float ts){vec2 p=P(uv);vec3 c=base(p,0.);
 float y0=.66;float part=smoothstep(.5,6.,ts);
 for(int i=0;i<3;i++){float fi=float(i);float dir=mod(fi,2.)<1.?-1.:1.;
  vec2 q=p-vec2(dir*part*(.45+.15*fi),0.);
  float cl=smoothstep(.55,.75,fbm(q*vec2(5.,9.)+vec2(fi*3.,ts*.05)))*exp(-pow((p.y-y0-.06*fi)*9.,2.));
  c=mix(c,tint(vec3(.02,.03,.035)),cl*.92*(1.-part*.85));}
 return fin(lamp(c,p,.9,0.,ts),uv);}
vec3 s17(vec2 uv,float ts){vec2 p=P(uv);vec3 c=base(p,0.);c=torches(c,p,12.,.2,.45,ts);
 return fin(lamp(c,p,1.,0.,ts),uv);}
vec3 s18(vec2 uv,float ts){vec2 p=P(uv);float k=smoothstep(0.,9.,ts);float dw=.2+.55*k;vec3 c=nsky(p,dw);
 c+=vec3(.9,.6,.25)*dw*.35*exp(-length((p-vec2(.1,HZ+.03))*vec2(1.,2.6))*5.)*step(hill(p.x),p.y);
 c=ground(c,p,dw);return fin(lamp(c,p,1.-.4*k,0.,ts),uv);}
vec3 theme(int s,vec2 uv,float ts){if(s==10)return s10(uv,ts);if(s==11)return s11(uv,ts);if(s==12)return s12(uv,ts);
 if(s==13)return s13(uv,ts);if(s==14)return s14(uv,ts);if(s==15)return s15(uv,ts);if(s==16)return s16(uv,ts);
 if(s==17)return s17(uv,ts);if(s==19)return s18(uv,ts+4.);return s18(uv,ts);}
