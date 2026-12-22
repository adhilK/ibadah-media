const float V=1.; // visual variant: 0 = English, 1 = Malayalam (mirrored, emerald tint)
// Theme "safinah" (السفينة - the ship) for Nuh and his son: Qur'an 29:14, 11:37-48, Tafsir Ibn Kathir.
// No people and no animals: the ark is a dark hull with one warm lamp; the son is never shown (only the mountain he
// chose); no figure stands for Nuh, and no light stands for Allah.
// order in the reel: 10 hook: storm at night, the ark far out on mountainous waves, a lone peak on the other side
//                    11 950 years: NEW motion "years turning" - a dry plain with one lit window while the moon crosses
//                       the sky again and again and the stars wheel
//                    12 building the ship: NEW motion "plank by plank" - gold lines lay the hull of the ark plank by
//                       plank on dry land
//                    13 the flood: NEW motion "rising water" - rain thickens and the water climbs over the plain until
//                       the ark floats and rocks on the swell
//                    14 card (11:42): the ark on waves like mountains
//                    15 the son and the mountain: NEW motion "the wave between" - a huge wave rises between the ark's
//                       lamp and the peak and hides the peak
//                    16 Nuh calls to his Lord: the storm eases; soft gold rings rise slowly from the ark's lamp
//                    17 the answer: rain stops, clouds thin
//                    18 card (11:47): calm sea, the clouds part to stars
//                    19 NEW motion "water recedes": dawn, the water level sinks and the ark settles on a mountain top
//                    20/21 reflection, CTA + end card: dawn over green land, the ark at rest
float band(vec2 uv){return smoothstep(.17,.22,uv.y)*(1.-smoothstep(.40,.46,uv.y));} // caption zone
vec2 P(vec2 uv){float asp=R.x/R.y;vec2 p=vec2((uv.x-.5)*asp,uv.y);p.x*=mix(1.,-1.,V);return p;}
vec3 tint(vec3 c){return mix(c,c*vec3(.82,1.08,.95),V);}
const vec3 FIRE=vec3(1.,.66,.30);
const float HZ=.55;
vec3 fin(vec3 c,vec2 uv){float a=.72*max(0.,1.-uv.y/.45);return c*(1.-.45*band(uv))*min(2.1,.9/(1.-a));}
// ---------- sky ----------
vec3 sky(vec2 p,float storm,float dawn,float ts){
 vec3 c=tint(vec3(.010,.032,.040))*(1.+2.*exp(-(p.y-HZ)*4.));
 c=mix(c,mix(vec3(.62,.42,.20),tint(vec3(.05,.12,.11)),smoothstep(HZ,.95,p.y)),dawn);
 c+=(stars(p,80.)*vec3(1.,.95,.85)+stars(p*1.6+3.,120.)*.5)*(1.-dawn)*(1.-storm);
 float cl=fbm(vec2(p.x*2.2+ts*.05,p.y*3.)+vec2(0.,ts*.02));
 float cov=smoothstep(.35,.75,cl+storm*.45-.2)*storm;
 c=mix(c,tint(vec3(.030,.045,.045))*(.6+.6*cl),cov*smoothstep(HZ-.02,HZ+.08,p.y));
 return c;}
float rain(vec2 p,float k,float ts){if(k<=0.)return 0.;vec2 q=vec2(p.x*160.+p.y*20.,p.y*5.+ts*7.);
 vec2 g=floor(q);float r=h1(g);float f=fract(q.y);float fx=abs(fract(q.x)-.5);return k*step(.86,r)*smoothstep(.0,.15,f)*smoothstep(.6,.15,f)*smoothstep(.12,.02,fx)*.07;}
// ---------- sea ----------
// water surface height at x (relative to level lv); rough = wave size
float wave(float x,float lv,float rough,float ts){
 return lv+rough*(.045*sin(x*7.+ts*1.3)+.03*sin(x*13.-ts*1.9)+.05*(fbm(vec2(x*3.+ts*.25,ts*.1))-.5));}
vec3 sea(vec3 c,vec2 p,float lv,float rough,float dawn,float ts){
 float h=wave(p.x,lv,rough,ts);
 if(p.y<h){float z=h-p.y;
  vec3 w=tint(vec3(.012,.045,.050))*(.6+.6*fbm(vec2(p.x*8.,p.y*30.-ts*.4)));
  w+=GOLD*.22*exp(-z*120.)*(.35+dawn+.4*rough);                    // crest light
  w+=dawn*vec3(.10,.07,.03)*exp(-z*6.);
  c=w*(.55+.9*exp(-z*3.));}
 return c;}
// ---------- land ----------
float hill(float x){return .50+.03*(fbm(vec2(x*3.,2.))-.5)+.02*exp(-pow((x-.25)*5.,2.));}
vec3 land(vec3 c,vec2 p,float dawn,float green){float h=hill(p.x);
 if(p.y<h){float z=h-p.y;vec3 g=mix(tint(vec3(.06,.06,.045)),tint(vec3(.03,.09,.05)),green)*(.55+.7*fbm(p*vec2(20.,40.)));
  g+=GOLD*.18*exp(-z*150.)*(.4+dawn);c=g*(.6+1.2*z);}
 return c;}
// a peak (the mountain the son chose / al-Judi)
float peak(float x,float cx,float top,float w){float u=abs(x-cx)/w;return top-(top-.30)*u*u*(1.6-.6*u)+.015*(fbm(vec2(x*12.,5.))-.5);}
vec3 mountain(vec3 c,vec2 p,float cx,float top,float w,float dawn){float h=peak(p.x,cx,top,w);
 if(p.y<h){float z=h-p.y;c=tint(vec3(.035,.045,.042))*(.6+.6*fbm(p*25.));c+=GOLD*.20*exp(-z*200.)*(.3+dawn);}
 return c;}
// ---------- the ark ----------
// q = position of the keel centre, s = scale, a = tilt, k = lamp strength, build = 0..1 planks laid (1 = whole)
vec3 ark(vec3 c,vec2 p,vec2 q,float s,float a,float k,float build,float ts){
 vec2 d=(p-q)/s;float ca=cos(a),sa=sin(a);d=vec2(ca*d.x+sa*d.y,-sa*d.x+ca*d.y);
 // hull: wider at the top, rounded ends
 float hw=.15+.05*clamp(d.y/.065,0.,1.);
 bool hull=d.y>0.&&d.y<.065&&abs(d.x)<hw-.035*(1.-d.y/.065);
 bool house=d.y>=.065&&d.y<.11&&abs(d.x)<.10;
 bool roof=d.y>=.11&&d.y<.135&&abs(d.x)<.11-(d.y-.11)*3.;
 if(build<1.){ // gold planks being laid, bottom row first
  float row=floor(d.y/.0125);float nrows=11.;float done=build*nrows;
  if((hull||house||roof)){float r=clamp(done-row,0.,1.);float xr=(d.x+hw)/(2.*hw);
   float on=step(xr,r);c=mix(c,tint(vec3(.05,.04,.03)),on*.9);
   c+=GOLD*.9*on*exp(-abs(fract(d.y/.0125)-.0)*30.)*.5;
   c+=GOLD*.6*(1.-on)*exp(-abs(fract(d.y/.0125))*60.)*step(row,done+1.)*.3;}
  return c;}
 if(hull||house||roof){c=tint(vec3(.030,.026,.020))*(.8+.4*fbm(d*60.));
  c+=GOLD*.10*exp(-abs(fract(d.y/.0125)-.5)*40.)*float(hull);}
 c+=GOLD*.35*exp(-abs(d.y-.065)*400.)*step(abs(d.x),hw)*float(d.y>.055&&d.y<.075); // deck line
 vec2 lp=d-vec2(.035,.088);float l=length(lp);float fl=.86+.14*sin(ts*7.)*sin(ts*2.9);
 c+=FIRE*k*fl*(1.6*smoothstep(.010,.006,l)+.25*exp(-length(p-q-vec2(.035,.088)*s)*40.)+.05*exp(-length(p-q)*8.));
 return c;}
float bob(float ts,float r){return r*.012*sin(ts*1.3);}
// ---------- scenes ----------
// s10 hook: storm at night, ark far out, a peak opposite
vec3 s10(vec2 uv,float ts){vec2 p=P(uv);vec3 c=sky(p,1.,0.,ts);c=mountain(c,p,-.30,.66,.18,0.);
 float lv=HZ+.0;c=sea(c,p,lv,1.,0.,ts);float x=.12;vec2 q=vec2(x,wave(x,lv,1.,ts)-.012);
 c=ark(c,p,q,.32,.25*sin(ts*1.1),1.,1.,ts);c+=rain(p,1.,ts);return fin(c,uv);}
// s11 years turning: dry plain, one lit window; moon crosses again and again
vec3 s11(vec2 uv,float ts){vec2 p=P(uv);
 float ph=fract(ts*.28);vec2 mp=vec2(mix(-.45,.45,ph),HZ+.06+.30*sin(ph*3.14159));
 vec3 c=sky(p,0.,0.,ts);
 vec2 sp=p-vec2(0.,.5);float ang=ts*.25;sp=mat2(cos(ang),-sin(ang),sin(ang),cos(ang))*sp;
 c+=stars(sp+.5,95.)*.5*vec3(1.,.95,.85);
 float d=length(p-mp);c+=GOLD*(1.2*smoothstep(.030,.026,d)+.10*exp(-d*10.));
 for(int i=0;i<6;i++){float fi=float(i);float x0=fract(ph-fi*.06);vec2 tp=vec2(mix(-.45,.45,x0),HZ+.06+.30*sin(x0*3.14159));
  c+=GOLD*.18*exp(-fi*.5)*smoothstep(.012,.008,length(p-tp))*step(fi,5.);}
 c=land(c,p,0.,0.);
 vec2 hq=vec2(.12,hill(.12)-.003);vec2 hd=p-hq;
 if(abs(hd.x)<.035&&hd.y>-.01&&hd.y<.035){c=tint(vec3(.012,.016,.014));if(abs(hd.x-.008)<.006&&abs(hd.y-.016)<.007)c=FIRE*1.05;}
 c+=FIRE*.10*exp(-length(p-hq-vec2(.008,.016))*40.);
 return fin(c,uv);}
// s12 plank by plank: the ark rises on dry land
vec3 s12(vec2 uv,float ts){vec2 p=P(uv);vec3 c=sky(p,.3,0.,ts);c=land(c,p,0.,0.);
 float b=clamp(ts/6.5,0.,1.);vec2 q=vec2(-.02,hill(-.02)-.01);c=ark(c,p,q,.42,0.,b,b<1.?b:1.,ts);
 return fin(c,uv);}
// s13 rising water: rain thickens, water climbs over the plain, the ark lifts
vec3 s13(vec2 uv,float ts){vec2 p=P(uv);float k=smoothstep(0.,7.,ts);vec3 c=sky(p,.5+.5*k,0.,ts);c=land(c,p,0.,0.);
 float lv=mix(.40,HZ+.01,k);float rough=.2+.8*k;c=sea(c,p,lv,rough,0.,ts);
 float x=-.02;float wl=wave(x,lv,rough,ts);vec2 q=vec2(x,max(hill(x)-.01,wl-.012));
 c=ark(c,p,q,.42-.10*k,.2*k*sin(ts*1.1),1.,1.,ts);c+=rain(p,.3+.7*k,ts);return fin(c,uv);}
// s14 card: waves like mountains
vec3 s14(vec2 uv,float ts){vec2 p=P(uv);vec3 c=sky(p,1.,0.,ts);c=sea(c,p,HZ+.01,1.3,0.,ts);
 float x=.05;vec2 q=vec2(x,wave(x,HZ+.01,1.3,ts)-.012);c=ark(c,p,q,.30,.3*sin(ts*1.1),1.,1.,ts);c+=rain(p,.8,ts);return fin(c,uv);}
// s15 the wave between: a great wave rises between the ark's lamp and the peak and hides the peak
vec3 s15(vec2 uv,float ts){vec2 p=P(uv);vec3 c=sky(p,1.,0.,ts);c=mountain(c,p,-.28,.70,.16,0.);
 c=sea(c,p,HZ,1.,0.,ts);
 float g=smoothstep(4.,10.,ts);float wx=-.15+.03*g;float u=(p.x-wx)/.17;
 float wh=HZ+g*(.17*exp(-u*u)*(1.+.25*clamp(u*2.,-1.,1.))+.012*(fbm(vec2(p.x*18.,ts*.6))-.5));
 if(p.y<wh&&p.y>HZ-.06){float z=wh-p.y;c=tint(vec3(.014,.05,.055))*(.6+.6*fbm(vec2(p.x*9.,p.y*25.-ts)));
  c+=GOLD*.30*exp(-z*110.)*g;c+=vec3(.7,.75,.7)*.10*smoothstep(.55,.8,fbm(vec2(p.x*40.,p.y*40.-ts*2.)))*exp(-z*40.)*g;}
 float x=.17;vec2 q=vec2(x,wave(x,HZ,1.,ts)-.012);c=ark(c,p,q,.26,.22*sin(ts*1.1),1.,1.,ts);
 c+=rain(p,.9,ts);return fin(c,uv);}
// s16 the call: storm eases, soft gold rings rise from the ark's lamp
vec3 s16(vec2 uv,float ts){vec2 p=P(uv);float k=smoothstep(0.,8.,ts);vec3 c=sky(p,1.-.4*k,0.,ts);
 float r=1.-.6*k;c=sea(c,p,HZ,r,0.,ts);float x=0.;vec2 q=vec2(x,wave(x,HZ,r,ts)-.012);c=ark(c,p,q,.34,.12*r*sin(ts*1.1),1.,1.,ts);
 vec2 lq=q+vec2(.035,.088)*.34;
 for(int i=0;i<4;i++){float fi=float(i);float a=fract(ts*.16+fi*.25);float rr=.02+a*.20;
  float d=length((p-lq-vec2(0.,a*.22))*vec2(1.,1.6));c+=GOLD*.18*exp(-abs(d-rr)*160.)*sin(a*3.14159)*step(lq.y+.02,p.y);}
 c+=rain(p,.5*(1.-k),ts);return fin(c,uv);}
// s17 the answer: rain stops, clouds thin
vec3 s17(vec2 uv,float ts){vec2 p=P(uv);float k=smoothstep(0.,8.,ts);vec3 c=sky(p,.6-.4*k,0.,ts);
 c=sea(c,p,HZ,.4-.2*k,0.,ts);float x=-.05;vec2 q=vec2(x,wave(x,HZ,.4-.2*k,ts)-.012);c=ark(c,p,q,.34,0.,1.,1.,ts);return fin(c,uv);}
// s18 card: calm sea under stars
vec3 s18(vec2 uv,float ts){vec2 p=P(uv);vec3 c=sky(p,.15,0.,ts);c=sea(c,p,HZ,.2,0.,ts);
 float x=-.05;vec2 q=vec2(x,wave(x,HZ,.2,ts)-.012);c=ark(c,p,q,.34,0.,1.,1.,ts);return fin(c,uv);}
// s19 water recedes: dawn, the level sinks, the ark settles on a mountain top
vec3 dawnland(vec2 uv,float ts,float k,float dw){vec2 p=P(uv);vec3 c=sky(p,0.,dw,ts);
 c+=vec3(.9,.6,.25)*dw*.35*exp(-length((p-vec2(-.15,HZ+.05))*vec2(1.,2.4))*5.);
 float cx=.02;float top=.60;c=mountain(c,p,cx,top,.55,dw);
 if(p.y<peak(p.x,cx,top,.55)&&p.y>.30)c=mix(c,c+tint(vec3(.0,.05,.02))*k,.6);
 float lv=mix(.585,.40,k);c=sea(c,p,lv,.12,dw,ts);
 vec2 q=vec2(cx,max(top-.004,wave(cx,lv,.12,ts)-.012));c=ark(c,p,q,.30,0.,1.-.4*dw,1.,ts);return fin(c,uv);}
vec3 s19(vec2 uv,float ts){float k=smoothstep(0.,9.,ts);return dawnland(uv,ts,k,.25+.35*k);}
vec3 s20(vec2 uv,float ts){return dawnland(uv,ts,1.,.6+.1*smoothstep(0.,9.,ts));}
vec3 theme(int s,vec2 uv,float ts){if(s==10)return s10(uv,ts);if(s==11)return s11(uv,ts);if(s==12)return s12(uv,ts);
 if(s==13)return s13(uv,ts);if(s==14)return s14(uv,ts);if(s==15)return s15(uv,ts);if(s==16)return s16(uv,ts);
 if(s==17)return s17(uv,ts);if(s==18)return s18(uv,ts);if(s==19)return s19(uv,ts);return s20(uv,ts+(s==21?6.:0.));}
