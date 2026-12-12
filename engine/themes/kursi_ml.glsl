const float V=1.; // visual variant: 0 = English, 1 = Malayalam (mirrored, emerald tint, horizon lower)
// Theme "kursi" for Ayat al-Kursi (Qur'an 2:255) with Sahih Muslim 810 (the greatest verse in the Book of Allah).
// No people, no creatures, no depiction of the Kursi itself: a wide plain under the night sky, the heavens and the
// earth. Symbols only.
// order in the reel: 10 hook "which verse is the greatest?": stars come out one by one; one gold star brightens
//                    11 Muslim 810 "May knowledge be pleasant for you": NEW motion "knowledge blooms" - rings of
//                       soft light open out from the gold star when the Prophet's words are said
//                    12 "Ever-Living, Self-Sustaining, neither drowsiness overtakes Him nor sleep": NEW motion
//                       "the sky that never sleeps" - star trails sweep steadily round the pole while the small lights
//                       of the homes on the plain go out one by one (creation sleeps)
//                    14 "His Kursi extends over the heavens and the earth ... their preservation tires Him not":
//                       NEW motion "pull back" - the camera rises until the plain curves into a small globe hung in
//                       the vast heavens, a band of the galaxy behind it, steady and unmoved
//                    15 Ibn Kathir "perfect watch over everything": a wave of light reaches every point on the earth
//                       and in the sky, none left out
//                    16/18 CTA + end card: dawn over the plain, rising motes
float band(vec2 uv){return smoothstep(.17,.22,uv.y)*(1.-smoothstep(.40,.46,uv.y));} // caption zone
vec2 P(vec2 uv){float asp=R.x/R.y;vec2 p=vec2((uv.x-.5)*asp,uv.y);p.x*=mix(1.,-1.,V);return p;}
float H(){return mix(.155,.14,V);}            // horizon (below the caption zone)
// timings (seconds into each scene), from the Malayalam narration
const float KB0=6.2;                 // s11: "May knowledge be pleasant for you"
const float LO0=2.0,LO1=8.5;         // s12: the homes' lights go out
const float ZO0=.6,ZO1=7.5;          // s14: pull back
const float WV0=1.0,WV1=6.0;         // s15: wave of light
const vec2 GS=vec2(.06,.80);         // the gold star
vec3 tint(vec3 c){return mix(c,c*vec3(.82,1.08,.95),V);}
vec3 skyc(vec2 p,float dawn){
 float y=max(0.,p.y-H());
 vec3 c=tint(vec3(.008,.030,.034))*(1.+1.6*exp(-y*5.));
 c+=tint(vec3(.03,.06,.05))*exp(-y*9.);
 c=mix(c,mix(vec3(.46,.31,.13),vec3(.04,.08,.07),smoothstep(0.,.40,y)),dawn);
 return c;}
float starsAt(vec2 p,float k){ // k: how many stars are out (0..1)
 vec2 q=p*95.;vec2 g=floor(q),f=fract(q)-.5;float r=h1(g);
 float on=step(r,.035*k);float tw=.65+.35*sin(T*1.6+r*90.);
 float s=on*smoothstep(.13,0.,length(f))*tw*1.4;
 vec2 q2=p*170.+3.;vec2 g2=floor(q2),f2=fract(q2)-.5;float r2=h1(g2);
 s+=step(r2,.03*k)*smoothstep(.1,0.,length(f2))*.55;
 return s;}
float plain(vec2 p){ // ground: low rolling hills
 return H()+.012*fbm(vec2(p.x*3.,1.))+.006*sin(p.x*9.);}
vec3 ground(vec3 c,vec2 p,float lights){
 float h=plain(p);
 if(p.y<h){float d=h-p.y;
  c=tint(vec3(.006,.016,.014))*(1.+.5*fbm(p*vec2(20.,60.)))*(1.-smoothstep(0.,.15,d)*.4);
  c+=GOLD*.05*exp(-d*40.);
  for(int j=0;j<11;j++){float fj=float(j);
   vec2 lp=vec2((h1(vec2(fj,3.))-.5)*.56,h-.012-.06*h1(vec2(fj,6.)));
   float off=smoothstep(LO0+fj*(LO1-LO0)/11.,LO0+fj*(LO1-LO0)/11.+.5,lights); // lights = scene time when going out
   float a=1.-off;
   c+=GOLD*a*(exp(-length((p-lp)*vec2(1.,1.4))*900.)*1.2+.12*exp(-length(p-lp)*120.));}}
 return c;}
vec3 sky(vec2 p,float k,float dawn){vec3 c=skyc(p,dawn);
 if(p.y>H())c+=vec3(1.,.95,.85)*starsAt(p,k)*(1.-dawn*.85);
 return c;}
vec3 gstar(vec3 c,vec2 p,float a,float t){
 float d=length(p-GS);float fl=.9+.1*sin(t*2.3);
 c+=mix(GOLD,vec3(1.,.97,.9),.5)*a*fl*(exp(-d*260.)*1.6+.22*exp(-d*28.)+.07*exp(-d*7.));
 // four-point glint
 c+=GOLD*a*.35*(exp(-abs(p.x-GS.x)*600.)*exp(-abs(p.y-GS.y)*22.)+exp(-abs(p.y-GS.y)*600.)*exp(-abs(p.x-GS.x)*22.));
 return c;}
vec3 motes(vec3 c,vec2 p,float t,float amt){
 if(amt<=0.)return c;
 for(int j=0;j<16;j++){float fj=float(j);float sp=.012+.02*h1(vec2(fj,7.));
  float yy=mod(t*sp+h1(vec2(fj,2.)),1.);
  vec2 mp=vec2((h1(vec2(fj,5.))-.5)*.50+.02*sin(t*.7+fj),.06+yy*.85);
  c+=GOLD*amt*(1.-yy)*.55*exp(-length(p-mp)*560.);}
 return c;}
vec3 fin(vec3 c,vec2 uv){return c*(1.-.45*band(uv));}
// s10 stars come out; one gold star brightens
vec3 s10(vec2 uv,float ts){vec2 p=P(uv);
 vec3 c=sky(p,.15+.85*smoothstep(0.,5.,ts),0.);
 c=ground(c,p,0.);
 c=gstar(c,p,smoothstep(1.,4.5,ts),ts);
 return fin(c,uv);}
// s11 knowledge blooms: rings of light open from the gold star
vec3 s11(vec2 uv,float ts){vec2 p=P(uv);
 vec3 c=sky(p,1.,0.);c=ground(c,p,0.);
 float a=1.+.6*smoothstep(KB0,KB0+.8,ts);
 c=gstar(c,p,a,ts);
 float d=length(p-GS);
 for(int j=0;j<4;j++){float fj=float(j);float t0=KB0+fj*.55;
  float r=max(0.,ts-t0)*.16;float on=step(t0,ts);
  c+=GOLD*on*.28*exp(-abs(d-r)*90.)*exp(-r*2.2);}
 c+=GOLD*.10*smoothstep(KB0,KB0+2.,ts)*exp(-d*3.);
 return fin(c,uv);}
// s12 the sky that never sleeps: star trails round the pole; the homes' lights go out
vec3 s12(vec2 uv,float ts){vec2 p=P(uv);
 vec3 c=skyc(p,0.);
 if(p.y>H()){
  vec2 pole=vec2(-.02,.93);vec2 q=p-pole;float r=length(q);float th=atan(q.y,q.x);
  float N=150.;float ri=floor(r*N);float rf=fract(r*N)-.5;
  float tr=0.;
  for(int k=0;k<2;k++){float fk=float(k);
   float hs=h1(vec2(ri,fk*7.+1.));
   if(hs<.55){float a0=6.2832*h1(vec2(ri,fk*7.+2.));
    float len=.05+min(ts*.11,1.2);                     // the trail grows: the heavens keep turning
    float a1=a0+ts*.11;                                 // the star's current angle
    float da=mod(a1-th,6.2832);                         // how far behind the star this point is
    float on=step(da,len);
    float br=.35+.65*h1(vec2(ri,fk*7.+3.));
    tr+=on*br*(1.-da/len*.8)*smoothstep(.32,0.,abs(rf));}}
  c+=mix(vec3(.85,.88,.80),GOLD,.35)*tr*.55*smoothstep(.0,.05,p.y-H());
  c+=vec3(1.,.97,.9)*exp(-r*260.)*.8;}
 c=ground(c,p,ts);
 return fin(c,uv);}
// s14 pull back: the plain curves into a small globe in the vast heavens
vec3 s14(vec2 uv,float ts){vec2 p=P(uv);
 float z=smoothstep(ZO0,ZO1,ts);z=z*z*(3.-2.*z);
 float sc=mix(1.,9.,z);                         // view scale
 vec2 ctr=vec2(0.,mix(-6.,.12,z));                // globe centre (far below at first)
 float rad=mix(6.16,.10,z);                       // apparent radius
 vec2 q=p-ctr;float d=length(q);
 vec3 c=tint(vec3(.006,.022,.026));
 vec2 sp=(p-vec2(0.,.5))*sc+vec2(0.,.5);
 c+=vec3(1.,.95,.85)*starsAt(sp*.6+vec2(.3,.1),1.)*.9;
 c+=vec3(1.,.95,.85)*starsAt(p*1.3+vec2(ts*.002,0.),1.)*.5*z;
 // galaxy band (appears as we pull back)
 vec2 gb=vec2(p.x*.8-p.y*.6,p.x*.6+p.y*.8);
 float g=exp(-pow((gb.y-.28)*5.,2.))*fbm(gb*vec2(5.,14.)+3.);
 c+=mix(vec3(.30,.28,.20),GOLD,.4)*g*.22*z;
 c+=starsAt(gb*2.3+7.,1.)*exp(-pow((gb.y-.28)*5.,2.))*.6*z;
 // the earth
 if(d<rad){float u=d/rad;
  vec3 e=tint(vec3(.010,.030,.026))*(1.+.6*fbm(q/rad*3.+vec2(ts*.02,0.)));
  e*=.55+.45*smoothstep(1.,.3,u);
  e+=GOLD*.22*pow(u,4.)+tint(vec3(.02,.06,.05));
  if(z<.15){e=ground(skyc(p,0.),p,99.);}  // at first it is still the plain
  c=mix(e,c,smoothstep(rad*.998,rad,d));}
 c+=mix(GOLD,vec3(.6,.8,.75),.4)*.8*exp(-abs(d-rad)*mix(300.,900.,z))*smoothstep(.05,.3,z);
 // steady orbits of light round it: held, unmoving in their order
 float ka=smoothstep(.6,1.,z);
 for(int j=0;j<3;j++){float fj=float(j);float orr=rad*(2.+fj*1.3);
  vec2 e2=q*vec2(1.,2.6);float dd=length(e2);
  c+=GOLD*ka*.10*exp(-abs(dd-orr)*400.);
  float an=ts*(.35-fj*.08)+fj*2.;vec2 mp=vec2(cos(an),sin(an)/2.6)*orr;
  c+=GOLD*ka*.9*exp(-length(q-mp)*520.);}
 return fin(c,uv);}
// s15 a wave of light reaches every point, none left out
vec3 s15(vec2 uv,float ts){vec2 p=P(uv);
 vec3 c=sky(p,1.,0.);c=ground(c,p,99.);
 float w=mix(0.,1.4,smoothstep(WV0,WV1,ts));
 vec2 o=vec2(0.,.55);float dw=length(p-o);
 // every point: a dense field of tiny lights in the sky and on the plain
 vec2 q=p*230.;vec2 g=floor(q),f=fract(q)-.5;float r=h1(g+11.);
 float pt=step(r,.10)*smoothstep(.22,0.,length(f));
 float reached=smoothstep(w,w-.08,dw);
 c+=GOLD*pt*reached*(.45+.35*sin(T*2.+r*60.));
 c+=GOLD*.16*exp(-abs(dw-w)*45.)*step(.01,w)*(1.-smoothstep(1.,1.4,w));
 return fin(c,uv);}
// s16 / s18 dawn over the plain
vec3 s16(vec2 uv,float ts){vec2 p=P(uv);float k=smoothstep(0.,12.,ts);
 vec3 c=sky(p,1.,.35+.45*k);
 vec2 so=vec2(-.03,H()-.02+.05*k);float d=length(p-so);
 if(p.y>H())c+=vec3(1.,.82,.55)*(smoothstep(.03,.025,d)*1.1+.30*exp(-d*9.)+.12*exp(-d*3.));
 c=ground(c,p,99.);
 c=motes(c,p,ts,.3+.3*smoothstep(0.,5.,ts));
 return fin(c,uv);}
vec3 theme(int s,vec2 uv,float ts){if(s==10)return s10(uv,ts);if(s==11)return s11(uv,ts);if(s==12)return s12(uv,ts);
 if(s==14)return s14(uv,ts);if(s==15)return s15(uv,ts);
 if(s==18)return s16(uv,ts+6.);return s16(uv,ts);}
