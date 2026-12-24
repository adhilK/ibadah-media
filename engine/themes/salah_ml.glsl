const float V=1.; // visual variant: 0 = English, 1 = Malayalam (mirrored, emerald tint)
// Theme "salah" for Qur'an 2:153 ("seek help through patience and prayer; Allah is with the patient") + Sunan Abi
// Dawud 1319 ("When anything distressed the Prophet ﷺ, he prayed"). No people and no animals: the worry is a storm
// over a dark plain; the prayer is an empty mihrab niche with a hanging lamp and a prayer mat. The lamp stands for
// no one and never for Allah.
// order in the reel: 10 hook: NEW "pressing clouds" - a storm's cloud base sinks lower over the plain, rain falls
//                    11 hadith card "he prayed": NEW "lamp kindling" - an empty niche, the hanging lamp catches and
//                       its light spills down onto the prayer mat
//                    12 "while it was still there": rain streaks keep running down the wall outside the niche while
//                       the light on the mat stays warm
//                    13 card 2:153: NEW "two columns of light" (patience and prayer) rise on either side of the niche
//                    14 Ibn Kathir "a blessing or a hardship": NEW "split sky" - one half calm gold with stars, the
//                       other half cloud and rain, a soft seam between them
//                    15 "the best tools to ease a hardship": NEW "rain into light" - the rain slows, shortens and
//                       turns into falling gold motes while the clouds thin
//                    16 "take it to your prayer": the niche again, calm, lamp full
//                    17/18 CTA + end card: NEW "dawn beam" - a soft beam of dawn light slants across the wall
float band(vec2 uv){return smoothstep(.17,.22,uv.y)*(1.-smoothstep(.40,.46,uv.y));} // caption zone
vec2 P(vec2 uv){float asp=R.x/R.y;vec2 p=vec2((uv.x-.5)*asp,uv.y);p.x*=mix(1.,-1.,V);return p;}
vec3 tint(vec3 c){return mix(c,c*vec3(.82,1.08,.95),V);}
const vec3 WARM=vec3(1.,.70,.34);
const float FL=.46;   // floor line inside
const float HZ=.50;   // horizon outside
vec3 fin(vec3 c,vec2 uv){float a=.72*max(0.,1.-uv.y/.45);return c*(1.-.45*band(uv))*min(2.1,.9/(1.-a));}

// ---------- outside: storm plain ----------
float rain(vec2 p,float t,float sp,float len,float dens){
 float cx=floor(p.x*170.);float o=h1(vec2(cx,1.7));
 float y=fract(p.y*2.2+t*sp*(.8+.4*o)+o*7.);
 float col=1.-smoothstep(.05,.32,abs(fract(p.x*170.)-.5));
 return col*step(1.-dens,h1(vec2(cx,3.1)))*smoothstep(0.,.02,y)*(1.-smoothstep(len*.5,len,y));}
vec3 sky(vec2 p,float calm){
 vec3 c=tint(vec3(.012,.030,.034))*(1.+1.8*exp(-(p.y-HZ)*5.));
 c+=(stars(p,80.)*vec3(1.,.95,.85)+stars(p*1.6+3.,120.)*.5)*calm;
 return c;}
vec3 clouds(vec3 c,vec2 p,float base,float k,float t){
 float y=p.y-base;
 float f=fbm(p*vec2(3.,7.)+vec2(t*.03,0.))*.7+fbm(p*vec2(7.,13.)-vec2(t*.05,0.))*.3;
 float m=smoothstep(.35,.62,f+y*1.6)*k;
 vec3 cc=tint(vec3(.030,.040,.042))*(.6+.6*f);
 return mix(c,cc,m*smoothstep(-.05,.06,y));}
float hill(float x){return HZ+.014*(fbm(vec2(x*4.,3.))-.5)+.015*exp(-pow((x+.18)*6.,2.));}
vec3 plain(vec3 c,vec2 p,float warm){float h=hill(p.x);
 if(p.y<h){float z=max(.002,h-p.y);
  vec3 g=tint(vec3(.050,.058,.046))*(.55+.7*fbm(vec2(p.x/(z+.05)*.6,1./(z+.02)*.4)))*(.5+1.3*z);
  g+=GOLD*.12*exp(-z*150.)*(.3+warm);c=g;}
 return c;}

// ---------- inside: the niche, the lamp, the mat ----------
const float W=.15;const float YS=.70;const float RA=.22;
float niche(vec2 p){ // <0 inside the arch
 float d=p.y<YS?abs(p.x)-W:max(length(p-vec2(W-RA,YS)),length(p-vec2(RA-W,YS)))-RA;
 return max(d,FL-p.y);}
const vec2 LP=vec2(0.,.75);
vec3 wall(vec2 p){
 vec3 c=tint(vec3(.020,.050,.042))*(.8+.3*fbm(p*9.));
 vec2 g=p*vec2(14.,14.);vec2 f=abs(fract(g)-.5);float lat=1.-smoothstep(.0,.035,abs(f.x+f.y-.5)); // faint diamond lattice
 c+=GOLD*.035*lat;return c;}
vec3 room(vec2 p,float k,float t){
 vec3 c=wall(p);
 float n=niche(p);
 if(n<0.){c=tint(vec3(.010,.030,.026))*(.7+.5*smoothstep(.95,FL,p.y));}
 c=mix(c,GOLD*.55,(1.-smoothstep(.0,.004,abs(n)))*step(FL-.001,p.y)); // gold rim of the arch
 // floor in perspective
 if(p.y<FL){float z=FL-p.y;
  c=tint(vec3(.030,.040,.034))*(.6+.6*z*2.);
  float hw=.075+z*.22;float mat=step(abs(p.x),hw)*step(.08,p.y);
  if(mat>0.){vec3 m=tint(vec3(.035,.120,.085))*(.7+.4*fbm(vec2(p.x/(z+.08)*4.,1./(z+.02))));
   float e=min(hw-abs(p.x),p.y-.08);m=mix(GOLD*.35,m,smoothstep(.004,.008,min(e,FL-.003-p.y+.01)));
   // the small arch woven at the head of the mat
   vec2 q=vec2(p.x/(hw/.10),(p.y-(FL-.07))/(.06+z*.0));float a=max(abs(q.x)-.05,-q.y);
   a=q.y>.02?length(q-vec2(0.,.02))-.05:a;m+=GOLD*.30*(1.-smoothstep(.0,.004,abs(a)))*step(-.03,q.y);
   c=m;}}
 // the hanging lamp: a chain from the apex, a small lantern body, its light
 float chain=step(LP.y+.02,p.y)*step(p.y,.91)*(1.-smoothstep(.0008,.0022,abs(p.x)));
 c+=GOLD*.35*chain*step(n,0.);
 vec2 q=p-LP;float body=max(abs(q.x)-.016+q.y*.35,abs(q.y)-.022);
 if(body<0.)c=mix(tint(vec3(.06,.05,.03)),WARM*(.5+1.5*k),k*.9);
 c=mix(c,GOLD*.7,(1.-smoothstep(.0,.0025,abs(body))));
 float d=length(q*vec2(1.,.8));
 c+=WARM*k*(.30*exp(-d*30.)+.10*exp(-d*7.));
 float fl=length(vec2(p.x*1.4,(p.y-FL+.02)*3.5)); // pool of light on the mat
 c+=WARM*k*.16*exp(-fl*7.)*step(p.y,FL);
 return c;}

vec3 storm(vec2 p,float base,float rk,float t){
 vec3 c=sky(p,0.);c=clouds(c,p,base,1.,t);c=plain(c,p,0.);
 c+=vec3(.55,.65,.68)*.22*rain(p,t,.9,.16,.45)*rk;return c;}

vec3 s10(vec2 uv,float ts){vec2 p=P(uv);float base=mix(.80,.62,smoothstep(0.,7.,ts));
 return fin(storm(p,base,1.,ts),uv);}
vec3 s11(vec2 uv,float ts){vec2 p=P(uv);float k=smoothstep(.4,3.5,ts);k*=.9+.1*sin(ts*9.)*sin(ts*3.7)*(1.-k*.5);
 return fin(room(p,k,ts),uv);}
vec3 s12(vec2 uv,float ts){vec2 p=P(uv);vec3 c=room(p,1.,ts);
 float ow=step(0.,niche(p))*step(FL,p.y);                 // rain streaks run down the wall outside the niche
 c+=vec3(.50,.60,.62)*.10*rain(p*vec2(.8,.6),ts,.5,.20,.35)*ow;
 return fin(c,uv);}
vec3 s13(vec2 uv,float ts){vec2 p=P(uv);vec3 c=room(p,1.,ts);
 float h=FL+.46*smoothstep(0.,5.,ts);
 for(int i=0;i<2;i++){float x=i==0?-.215:.215;float d=abs(p.x-x);
  float on=step(FL-.02,p.y)*smoothstep(h,h-.08,p.y);
  c+=GOLD*on*(.55*exp(-d*260.)+.10*exp(-d*40.));
  c+=GOLD*.5*exp(-length((p-vec2(x,h))*vec2(1.,.6))*90.)*step(.05,ts);} // bright tip of each rising column
 return fin(c,uv);}
vec3 s14(vec2 uv,float ts){vec2 p=P(uv);float s=smoothstep(-.03,.03,p.x+.01*sin(p.y*20.+ts));
 vec3 calm=sky(p,1.);calm+=vec3(.80,.55,.25)*(.55*exp(-length((p-vec2(-.14,HZ+.02))*vec2(1.,2.4))*4.)+.10*smoothstep(.9,HZ,p.y));
 calm=plain(calm,p,1.);
 vec3 rough=storm(p,.66,1.,ts);
 vec3 c=mix(calm,rough,s);c+=GOLD*.25*exp(-abs(p.x+.01*sin(p.y*20.+ts))*120.)*step(HZ,p.y)*smoothstep(0.,2.,ts);
 return fin(c,uv);}
vec3 s15(vec2 uv,float ts){vec2 p=P(uv);float k=smoothstep(0.,7.,ts);
 vec3 c=sky(p,k);c=clouds(c,p,mix(.64,.92,k),1.-.7*k,ts);c=plain(c,p,k);
 float sp=mix(.9,.12,k);float len=mix(.16,.02,k);
 float r=rain(p,ts,sp,len,.45);
 c+=mix(vec3(.55,.65,.68)*.22,GOLD*.9,k)*r;
 return fin(c,uv);}
vec3 s16(vec2 uv,float ts){vec2 p=P(uv);return fin(room(p,1.1,ts),uv);}
vec3 s17(vec2 uv,float ts){vec2 p=P(uv);float k=smoothstep(0.,8.,ts);vec3 c=room(p,1.-.3*k,ts);
 // a soft slanted beam of dawn light across the wall
 vec2 dir=normalize(vec2(.55,-1.));float across=dot(p-vec2(-.30,1.),vec2(-dir.y,dir.x));
 float beam=exp(-pow(across/.07,2.))*smoothstep(.3,.9,p.y);
 c+=vec3(.95,.70,.40)*.22*k*beam;c*=1.+.25*k;
 return fin(c,uv);}
vec3 theme(int s,vec2 uv,float ts){if(s==10)return s10(uv,ts);if(s==11)return s11(uv,ts);if(s==12)return s12(uv,ts);
 if(s==13)return s13(uv,ts);if(s==14)return s14(uv,ts);if(s==15)return s15(uv,ts);if(s==16)return s16(uv,ts);
 if(s==18)return s17(uv,ts+5.);return s17(uv,ts);}
