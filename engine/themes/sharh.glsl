const float V=0.; // visual variant: 0 = English, 1 = Malayalam (mirrored, emerald night, lower horizon)
// Theme "sharh" (Musa's dua, Qur'an 20:24-36: "My Lord, expand for me my breast").
// No people anywhere: only the plain, the tyrant's stone palace, the lights of his army, the sky.
// order in the reel: 10 hook / "Go to Pharaoh": a vast night plain; a towering stone palace on the horizon,
//                       a heavy sky of low cloud PRESSING DOWN on everything
//                    11 "mightiest king, largest army": rows of torch-lights fill the plain to the horizon,
//                       flickering, while the clouds sink even lower
//                    12 20:25-26 "expand for me my breast": NEW motion "the opening" - a ring of gold light
//                       opens in the cloud ceiling and widens, pushing the clouds back to the edges, the stars
//                       and a calm gold glow pour into the widening space
//                    13 20:27-28 "untie the knot from my tongue": NEW motion "the untying" - a tangled gold
//                       thread knot slowly loosens and straightens into one clear flowing line
//                    14 20:36 answer + CTA + end card: dawn spreads over the open plain, the army lights fade
float band(vec2 uv){return smoothstep(.17,.22,uv.y)*(1.-smoothstep(.40,.46,uv.y));} // caption zone
vec2 P(vec2 uv){float asp=R.x/R.y;vec2 p=vec2((uv.x-.5)*asp,uv.y);p.x*=mix(1.,-1.,V);return p;}
float HZ(){return mix(.165,.140,V);}
const vec2 OC=vec2(0.,.64);          // centre of the opening
const vec2 KC=vec2(0.,.80);          // the knot sits above the card's Arabic line
vec3 skyc(vec2 p,float y,float dawn){
 vec3 top=mix(vec3(.004,.020,.017),vec3(.002,.028,.015),V);
 vec3 low=mix(vec3(.025,.060,.050),vec3(.018,.075,.045),V);
 low=mix(low,vec3(.36,.28,.15)*mix(1.,.85,V)+vec3(0.,.04*V,.02*V),dawn);
 vec3 s=mix(low,top,smoothstep(HZ(),HZ()+mix(.55,.85,dawn),y));
 s+=mix(vec3(.05,.10,.085),vec3(.035,.12,.07),V)*exp(-(y-HZ())*7.)*(1.-dawn);
 s+=stars(p,90.)*vec3(1.,.95,.85)*.75*(1.-dawn)*smoothstep(HZ()+.05,.7,y);
 s+=GOLD*(.06+.5*dawn)*exp(-abs(y-HZ())*11.)*dawn;
 return s;}
// the cloud ceiling: press 0..1 how low it hangs, open 0..1 the ring that parts it
vec3 clouds(vec3 c,vec2 p,float y,float press,float open,float dawn){
 float lo=mix(.80,.50,press);                          // lower edge of the ceiling
 float f=fbm(vec2(p.x*2.4+.05*T,y*3.2+.03*T));
 float g=fbm(vec2(p.x*5.+3.-.04*T,y*6.));
 float edge=lo+.10*(f-.5)+.04*(g-.5);
 float cov=smoothstep(edge-.04,edge+.10,y);
 // the opening: a widening ring pushes the clouds out
 float d=length((p-OC)*vec2(1.,.9));
 float r0=open*.95;
 float hole=1.-smoothstep(r0*.85,r0+.06,d+.05*(f-.5));
 cov*=1.-hole*step(.001,open);
 vec3 cl=mix(vec3(.022,.045,.038),vec3(.014,.055,.032),V)*(.7+1.8*f)+GOLD*.10*dawn;
 cl+=vec3(.02,.05,.04)*smoothstep(.55,.8,g);
 c=mix(c,cl,clamp(cov*.95,0.,.95));
 // gold rim where the clouds are being pushed back, and light pouring in
 if(open>0.){
  float rim=exp(-abs(d-r0)*mix(55.,40.,open))*smoothstep(.0,.15,open);
  c+=GOLD*rim*.55*(.7+.3*f)*(1.-dawn*.6);
  c+=GOLD*.20*open*exp(-d*2.4)*(1.-dawn*.5);
  float rays=pow(max(0.,sin(atan(p.y-OC.y,p.x-OC.x)*9.+T*.15)),6.);
  c+=GOLD*.06*open*rays*smoothstep(r0+.2,r0*.3,d)*(1.-dawn);
 }
 return c;}
// the palace: massive pylons and a tall gate on the horizon, faint gold-lit slits
vec3 palace(vec3 c,vec2 p,float y,float press,float dawn,float fade){
 float x=p.x-mix(-.20,-.22,V);
 float yy=y-HZ();
 float h=0.;
 // two pylons (trapezoids) with a gate between, and a taller tower behind
 float px=abs(x)-.085;
 float pyl=(.30-.18*abs(px)/.08)*step(abs(px),.075);
 float gate=.17*step(abs(x),.026);
 float tower=.40*step(abs(x+.02),.022)+.33*step(abs(x-.05),.018);
 float wall=.10*step(abs(x),.24);
 h=max(max(pyl,gate),max(tower,wall));
 if(yy>0.&&yy<h){
  vec3 st=mix(vec3(.004,.008,.007),vec3(.003,.010,.006),V)*(1.+.5*fbm(p*vec2(40.,60.)))+GOLD*.07*dawn;
  // lit slits
  vec2 q=vec2(x,yy)*vec2(70.,40.);vec2 gi=floor(q);
  float lit=step(.86,h1(gi))*step(.2,fract(q.x))*step(fract(q.x),.5)*step(.3,fract(q.y))*step(fract(q.y),.8)*step(yy,h-.02);
  st+=GOLD*lit*.45*(.7+.3*sin(T*2.+gi.x))*(1.-dawn)*fade;
  c=mix(c,st,fade);
 }
 return c;}
// army: rows of torch lights across the plain in perspective
vec3 army(vec3 c,vec2 p,float y,float amt,float t){
 if(amt<=0.||y>HZ())return c;
 float z=(HZ()-y)/HZ();                     // 0 at horizon .. 1 at bottom
 float rows=28.;
 float rz=z*z*rows;                          // perspective: rows bunch up near the horizon
 float ri=floor(rz+.5);
 float sp=mix(.010,.06,z);                   // spacing grows toward the viewer
 float cx=p.x/sp;float ci=floor(cx+.5);
 float hh=h1(vec2(ci,ri));
 vec2 o=vec2(cx-ci-(hh-.5)*.5,(rz-ri)*mix(3.,1.,z));
 float d=length(o);
 float on=step(.25,hh)*smoothstep(.0,.25,amt*1.3-h1(vec2(ri,ci*.7))*.8)*amt;
 float fl=.7+.3*sin(t*(6.+4.*hh)+hh*30.)*sin(t*3.1+ci);
 float sz=mix(.16,.26,z);
 c+=vec3(1.,.62,.24)*on*fl*(smoothstep(sz,sz*.3,d)*1.5+.55*exp(-d*4.))*smoothstep(.0,.06,z);
 return c;}
vec3 ground(vec2 p,float y,float dawn){
 vec3 g=mix(vec3(.016,.028,.022),vec3(.010,.034,.020),V)*(1.+dawn*2.4)+.010*(fbm(p*vec2(30.,90.))-.5);
 g+=GOLD*.08*dawn*exp(-(HZ()-y)*14.);
 return g;}
// the knot: a tangled gold thread that loosens into one straight flowing line
vec3 knot(vec3 c,vec2 p,float k,float vis){
 if(vis<=0.)return c;
 float md=1e3;vec2 prev=vec2(0.);
 const int N=96;
 for(int i=0;i<=N;i++){
  float s=float(i)/float(N);float a=s*6.2831853;
  vec2 tk=vec2(sin(a)+2.*sin(2.*a),cos(a)-2.*cos(2.*a))*.040;            // trefoil knot (projected)
  vec2 ln=vec2((s-.5)*.80,.022*sin(s*12.566+T*1.2));                   // the straight, flowing line
  float kk=smoothstep(0.,1.,clamp(k*1.25-abs(s-.5)*.5,0.,1.));        // untying works out from the middle
  vec2 q=KC+mix(tk,ln,kk);
  if(i>0){vec2 pa=p-prev,ba=q-prev;float hh=clamp(dot(pa,ba)/dot(ba,ba),0.,1.);md=min(md,length(pa-ba*hh));}
  prev=q;}
 float w=mix(.0045,.0035,k);
 float sh=.75+.25*sin(T*2.2+p.x*30.);
 c+=GOLD*vis*(smoothstep(w,w*.3,md)*1.2*sh+.30*exp(-md*55.));
 return c;}
vec3 world(vec2 uv,float press,float armyA,float open,float kn,float knv,float dawn,float pal){
 vec2 p=P(uv);float y=uv.y;vec3 c;
 if(y>HZ())c=skyc(p,y,dawn);else c=ground(p,y,dawn);
 c=clouds(c,p,y,press,open,dawn);
 c=palace(c,p,y,press,dawn,pal);
 c=army(c,p,y,armyA,T);
 c=knot(c,p,kn,knv);
 return c;}
vec3 fin(vec3 c,vec2 uv){return c*(1.-.38*band(uv));}
// 10 the tyrant's palace under a pressing sky
vec3 s10(vec2 uv,float ts){return fin(world(uv,.25+.25*smoothstep(0.,8.,ts),.15*smoothstep(1.,6.,ts),0.,0.,0.,0.,1.),uv);}
// 11 the army fills the plain, the sky sinks lower
vec3 s11(vec2 uv,float ts){return fin(world(uv,.5+.35*smoothstep(0.,4.,ts),.15+.85*smoothstep(0.,3.5,ts),0.,0.,0.,0.,1.),uv);}
// 12 "expand for me my breast": the opening
vec3 s12(vec2 uv,float ts){float o=smoothstep(.4,7.,ts);return fin(world(uv,.85,1.-.3*o,o,0.,0.,0.,1.),uv);}
// 13 "untie the knot": the untying (the opening stays wide)
vec3 s13(vec2 uv,float ts){float k=smoothstep(1.2,7.5,ts);float v=smoothstep(0.,1.2,ts);
 return fin(world(uv,.85,.7,1.,k,v,0.,1.),uv);}
// 14 the answer: dawn over the open plain
vec3 s14(vec2 uv,float ts){float dawn=.25+.6*smoothstep(0.,9.,ts);
 return fin(world(uv,.85*(1.-smoothstep(0.,5.,ts))+.1,.7*(1.-smoothstep(0.,4.,ts)),1.,1.,1.-smoothstep(0.,2.5,ts),dawn,1.-.55*smoothstep(1.,8.,ts)),uv);}
vec3 theme(int s,vec2 uv,float ts){if(s==10)return s10(uv,ts);if(s==11)return s11(uv,ts);if(s==12)return s12(uv,ts);
 if(s==13)return s13(uv,ts);return s14(uv,ts);}
