const float V=1.; // visual variant: 0 = English, 1 = Malayalam (mirrored, emerald tint, horizon lower)
// Theme "tawbah" (Adam's repentance, Qur'an 7:12, 7:23, 2:37; Qatadah via Ibn Kathir on 7:23).
// No people or creatures: a garden at night with a single tree, fire embers, falling leaves, a rising light. Symbols only.
// order in the reel: 10 hook "both disobeyed, only one forgiven": a garden at night, one tree, two faint lights apart
//                    11 card 7:12 "You created me from fire": NEW motion "embers of pride" - hot sparks rise and
//                       swirl from the ground on the left, the garden goes dark around them
//                    12 "ate from the tree... blamed no one but themselves": NEW motion "falling leaves" - leaves
//                       drift down from the tree one by one
//                    13 card 7:23 the dua: NEW motion "rising dua" - a small light lifts from the ground under the
//                       tree and climbs slowly while the dua is spoken
//                    14 card 2:37 "He accepted his repentance": NEW motion "the answer descends" - a beam comes down
//                       from above to meet the rising light; rays open where they meet
//                    15 Qatadah "respite vs forgiveness": NEW motion "two fates" - the embers on the left cool to ash
//                       and stop, while the tree on the right fills with soft gold
//                    16-18 CTA + end card: dawn behind the tree, rays and rising motes
float band(vec2 uv){return smoothstep(.17,.22,uv.y)*(1.-smoothstep(.40,.46,uv.y));} // caption zone
vec2 P(vec2 uv){float asp=R.x/R.y;vec2 p=vec2((uv.x-.5)*asp,uv.y);p.x*=mix(1.,-1.,V);return p;}
float HZ(){return mix(.47,.45,V);}           // horizon line
const vec2 TR=vec2(.085,0.);                  // tree x (y from the horizon)
// timings (seconds into each scene), from the Malayalam narration
const float RS0=1.0;                          // s13: "Our Lord" - the light starts to rise
const float RS1=10.0;                         // s13: length of the climb (Malayalam dua is longer)
const float AN0=1.2;                          // s14: "He accepted his repentance" - the beam descends from here
const float QF0=1.5;                          // s15: "not forgiveness" - embers cool from here
vec3 tint(vec3 c){return mix(c,c*vec3(.82,1.08,.95),V);}
vec3 sky(vec2 p,float m,float st){float y=max(0.,p.y-HZ());
 vec3 night=tint(vec3(.010,.036,.034))*(1.+2.*exp(-y*6.));
 vec3 dawn=mix(tint(vec3(.32,.30,.17)),tint(vec3(.03,.12,.09)),smoothstep(0.,.45,y));
 vec3 c=mix(night,dawn,m);
 c+=GOLD*.5*m*exp(-length((p-vec2(TR.x,HZ()))*vec2(.6,1.5))*4.);
 c+=stars(p,80.)*vec3(1.,.95,.85)*st*(1.-m)*smoothstep(HZ(),HZ()+.08,p.y);
 return c;}
// garden ground with soft hills
float hill(float x){return HZ()+.018*sin(x*9.+1.)+.012*sin(x*23.+2.)+.02*fbm(vec2(x*6.,3.));}
vec3 ground(vec3 c,vec2 p,float m){float h=hill(p.x);if(p.y>=h)return c;float d=h-p.y;
 vec3 g=mix(tint(vec3(.012,.036,.026)),tint(vec3(.06,.10,.05)),m);
 g*=(.7+.6*fbm(vec2(p.x*14.,p.y*30.)))*(1.-d*1.2);
 return g+GOLD*(.025+.07*m)*exp(-d*70.);}
// the tree: trunk + canopy silhouette; gl = gold on the canopy edge (0..1)
float canopy(vec2 p){vec2 q=p-vec2(TR.x,HZ()+.24);q.y*=1.25;
 return length(q)-.115-.035*(fbm(vec2(atan(q.y,q.x)*2.2,length(q)*6.))-.5)*2.;}
vec3 tree(vec3 c,vec2 p,float gl,float t){
 float tw=.008+.012*smoothstep(HZ()+.16,HZ(),p.y);
 float trunk=step(abs(p.x-TR.x-.006*sin(p.y*30.)),tw)*step(hill(p.x)-.01,p.y)*step(p.y,HZ()+.20);
 float cd=canopy(p);
 float leafy=smoothstep(.004,-.004,cd);
 vec3 sil=tint(vec3(.004,.012,.008))*(.8+.5*fbm(p*35.));
 c=mix(c,sil,max(trunk,leafy));
 c+=GOLD*gl*(.55*exp(-abs(cd)*120.)+.10*smoothstep(0.,-.08,cd)*smoothstep(.45,.75,fbm(p*22.+t*.08)));
 return c;}
// small glow
vec3 glow(vec3 c,vec2 p,vec2 o,float a,float s){float d=length(p-o);
 c+=GOLD*a*(exp(-d*s*9.)*1.6+.35*exp(-d*s*1.6));return c;}
// rising embers on the left; a = amount, cool = 0 hot .. 1 cold ash
vec3 embers(vec3 c,vec2 p,float t,float a,float cool){
 for(int j=0;j<26;j++){float fj=float(j);float sp=(.05+.07*h1(vec2(fj,3.)))*(1.-.85*cool);
  float yy=mod(t*sp+h1(vec2(fj,1.)),1.);
  vec2 ep=vec2(-.15+.12*(h1(vec2(fj,4.))-.5)+.03*sin(t*1.5+fj*2.)*yy,hill(-.15)-.02+yy*.42);
  float fl=.6+.4*sin(t*9.+fj*3.);
  vec3 hot=mix(GOLD,vec3(1.,.55,.22),.55);vec3 col=mix(hot*fl,tint(vec3(.10,.12,.11)),cool);
  c+=col*a*(1.-yy)*exp(-length(p-ep)*(420.-200.*cool));}
 c+=vec3(1.,.55,.22)*a*(1.-cool)*.18*exp(-length((p-vec2(-.15,hill(-.15)))*vec2(1.,2.))*9.);
 return c;}
// leaves falling from the canopy one by one (started at t0, spacing sp)
vec3 leaves(vec3 c,vec2 p,float ts,float t0,float spc){
 for(int j=0;j<9;j++){float fj=float(j);float k=ts-t0-fj*spc;if(k<0.)continue;
  float x0=TR.x+(h1(vec2(fj,9.))-.5)*.2;float y=HZ()+.25-k*.045;
  if(y<hill(x0)-.005)continue;
  vec2 lp=vec2(x0+.025*sin(k*2.2+fj),y);vec2 q=p-lp;float an=k*2.+fj;q=mat2(cos(an),-sin(an),sin(an),cos(an))*q;
  float l=length(q*vec2(1.,2.4));
  c=mix(c,tint(vec3(.10,.16,.07)),smoothstep(.011,.007,l));
  c+=GOLD*(.45+.35*sin(k*3.+fj))*smoothstep(.012,.007,l)+GOLD*.06*exp(-l*60.);}
 return c;}
vec3 rays(vec3 c,vec2 p,vec2 o,float a,float t){vec2 q=p-o;float an=atan(q.x,q.y);
 float r=.5+.5*sin(an*14.+t*.25)*sin(an*9.-t*.17);c+=GOLD*a*.20*r*exp(-length(q)*1.8);return c;}
vec3 motes(vec3 c,vec2 p,float t,float amt){
 for(int j=0;j<18;j++){float fj=float(j);float sp=.012+.02*h1(vec2(fj,7.));
  float yy=mod(t*sp+h1(vec2(fj,2.)),1.);
  vec2 mp=vec2((h1(vec2(fj,5.))-.5)*.52+.02*sin(t*.7+fj),.05+yy*.85);
  c+=GOLD*amt*.55*exp(-length(p-mp)*560.);}
 return c;}
vec3 fin(vec3 c,vec2 uv){float a=.72*max(0.,1.-uv.y/.45);return c*(1.-.45*band(uv))*min(2.1,.9/(1.-a));}
vec3 base(vec2 p,float m,float st,float gl,float t){vec3 c=sky(p,m,st);c=ground(c,p,m);return tree(c,p,gl,t);}
// s10 the garden at night: one tree, a faint ember on the left, a faint light under the tree
vec3 s10(vec2 uv,float ts){vec2 p=P(uv);vec3 c=base(p,0.,1.,.08,ts);
 c=embers(c,p,ts,.35,0.);c=glow(c,p,vec2(TR.x,hill(TR.x)+.012),.10+.03*sin(ts*2.),4.);return fin(c,uv);}
// s11 embers of pride: sparks rise and swirl, the garden darkens
vec3 s11(vec2 uv,float ts){vec2 p=P(uv);float k=smoothstep(0.,2.,ts);vec3 c=base(p,0.,1.-.5*k,.04,ts);
 c=embers(c,p,ts+2.,.5+.9*k,0.);return fin(c,uv);}
// s12 falling leaves
vec3 s12(vec2 uv,float ts){vec2 p=P(uv);vec3 c=base(p,0.,.9,.10,ts);
 c=embers(c,p,ts+5.,.25,0.);c=leaves(c,p,ts,.2,.55);return fin(c,uv);}
// s13 rising dua: a small light lifts from the ground under the tree and climbs
vec3 s13(vec2 uv,float ts){vec2 p=P(uv);vec3 c=base(p,0.,1.,.12,ts);
 float k=smoothstep(RS0,RS0+RS1,ts);vec2 o=vec2(TR.x*(1.-k),hill(TR.x)+.015+k*.40);
 c=glow(c,p,o,.25+.35*smoothstep(RS0-.5,RS0+.5,ts),3.2);
 for(int j=0;j<6;j++){float fj=float(j);vec2 tp=o-vec2(.004*sin(ts*3.+fj),.018*(fj+1.));c+=GOLD*.18*(1.-fj/6.)*exp(-length(p-tp)*500.)*smoothstep(RS0,RS0+.6,ts);}
 return fin(c,uv);}
// s14 the answer descends: a beam from above meets the light; rays open
vec3 s14(vec2 uv,float ts){vec2 p=P(uv);vec2 o=vec2(0.,hill(0.)+.415);
 float k=smoothstep(AN0,AN0+2.,ts);float mt=smoothstep(AN0+1.6,AN0+3.2,ts);
 vec3 c=base(p,.08*mt,1.-.4*mt,.12+.25*mt,ts);
 float top=mix(1.1,o.y,k);
 float beam=smoothstep(.03,0.,abs(p.x-o.x))*smoothstep(top-.02,top+.02,p.y);
 c+=GOLD*.30*beam*k*(1.-.5*mt);
 c=glow(c,p,o,.55+.6*mt,3.);
 c=rays(c,p,o,mt*1.4,ts);return fin(c,uv);}
// s15 two fates: embers cool to ash and stop; the tree fills with gold
vec3 s15(vec2 uv,float ts){vec2 p=P(uv);float k=smoothstep(QF0,QF0+3.,ts);
 vec3 c=base(p,.12*k,.8,.15+.55*k,ts);
 c=embers(c,p,ts+8.,.9,k);c=glow(c,p,vec2(TR.x,HZ()+.24),.12*k,2.);return fin(c,uv);}
// s16-18 dawn behind the tree, rays, motes
vec3 s16(vec2 uv,float ts){vec2 p=P(uv);float k=smoothstep(0.,4.,ts);
 vec2 sp=vec2(TR.x,HZ()+.20+.06*k);vec3 c=sky(p,.75+.25*k,0.);
 float d=length(p-sp);c+=vec3(1.,.92,.72)*(.6+.4*k)*smoothstep(.036,.032,d);c+=GOLD*(.5*exp(-d*20.)+.15*exp(-d*5.));
 c=rays(c,p,sp,.4+.6*k,ts);c=ground(c,p,.6+.3*k);c=tree(c,p,.8,ts);c=motes(c,p,ts,.35);return fin(c,uv);}
vec3 theme(int s,vec2 uv,float ts){if(s==10)return s10(uv,ts);if(s==11)return s11(uv,ts);if(s==12)return s12(uv,ts);
 if(s==13)return s13(uv,ts);if(s==14)return s14(uv,ts);if(s==15)return s15(uv,ts);if(s==16)return s16(uv,ts);
 return s16(uv,ts+6.);}
