const float V=0.; // visual variant: 0 = English, 1 = Malayalam (mirrored, emerald tint)
// Theme "ghar" (الغار - the cave) for Qur'an 9:40 and Sahih al-Bukhari 3653: the Prophet ﷺ and Abu Bakr in the cave
// of Thawr during the Hijrah. No people, no animals (and no spider/web/dove from weak reports): only the mountain, the
// cave, the pursuers' torches (lights only) and the night sky. The light is never a depiction of Allah: the calm glow
// is the sakinah (tranquility) the verse says was sent down.
// order in the reel: 10 hook: a dark mountain under the moon; torches climb the slope towards the cave mouth
//                    11 Hijrah: NEW motion "path drawing" - a gold path draws itself across the plain up to the
//                       mountain, and the cave mouth glints when it arrives
//                    12 "If any of them should look under his feet": inside the cave looking up at the opening;
//                       NEW motion "searching light" - torchlight sweeps along the rim and grows closer, flickering
//                    13 "What do you think of two...": NEW motion "steadying" - the torch flicker slows, the cave
//                       interior warms with a soft gold glow while the danger is still at the rim
//                    14 9:40 "Do not grieve": the warmth holds; the stars in the opening brighten
//                    15 9:40 sakinah: NEW motion "tranquility descending" - gold motes drift down through the opening
//                       into the cave, and NEW "turned away" - the torchlight slides off the rim and dies away
//                    16 reflection: outside again, the torches go back down the slope and fade
//                    17/18 CTA + end card: dawn breaks behind the mountain, the path onward lit
float band(vec2 uv){return smoothstep(.17,.22,uv.y)*(1.-smoothstep(.40,.46,uv.y));} // caption zone
vec2 P(vec2 uv){float asp=R.x/R.y;vec2 p=vec2((uv.x-.5)*asp,uv.y);p.x*=mix(1.,-1.,V);return p;}
vec3 tint(vec3 c){return mix(c,c*vec3(.82,1.08,.95),V);}
const vec3 FIRE=vec3(1.,.62,.26);
// timings (seconds into each scene), from the English narration
const float SW0=.3,SW1=4.0;    // s12: torchlight sweeps closer during Abu Bakr's sentence
const float CA0=1.0;           // s13: "O Abu Bakr!" - the steadying begins
const float TW0=4.2;           // s15: "soldiers you did not see" - torchlight turned away
vec3 fin(vec3 c,vec2 uv){float a=.72*max(0.,1.-uv.y/.45);return c*(1.-.45*band(uv))*min(2.1,.9/(1.-a));}
float win(float t,float a,float b){return clamp((t-a)/(b-a),0.,1.);}
// ---------- outside ----------
vec3 nsky(vec2 p,float dawn){
 vec3 c=tint(vec3(.012,.036,.044))*(1.+2.2*exp(-(p.y-.25)*4.));
 c=mix(c,mix(vec3(.62,.40,.17),vec3(.03,.08,.08),smoothstep(.25,.85,p.y)),dawn);
 c+=(stars(p,80.)*vec3(1.,.95,.85)+stars(p*1.6+3.,120.)*.55)*(1.-dawn);
 vec2 m=p-vec2(-.14,.86);float d1=length(m),d2=length(m-vec2(.022,.014));
 c+=GOLD*(1.-.7*dawn)*(1.2*smoothstep(.040,.037,d1)*smoothstep(.033,.036,d2)+.10*exp(-d1*10.));
 return c;}
float mth(float x){return .20+.48*exp(-pow(x*3.4,2.))+.05*exp(-pow((x+.2)*6.,2.))+.018*(fbm(vec2(x*7.,2.))-.5);}
const vec2 CM=vec2(.055,.585);                 // cave mouth on the mountain
// torch path up the slope: s in 0..1 from lower right to the cave mouth
vec2 tpath(float s){vec2 a=vec2(.30,.20),b=vec2(.20,.40),e=CM+vec2(.03,.01);
 return mix(mix(a,b,s),mix(b,e,s),s);}
vec3 torch(vec3 c,vec2 p,vec2 q,float k,float t,float i){
 float fl=.75+.25*sin(t*17.+i*3.)*sin(t*7.3+i);float d=length(p-q);
 return c+FIRE*k*fl*(1.4*exp(-d*260.)+.30*exp(-d*38.));}
vec3 mountain(vec3 c,vec2 p,float dawn,float cave){
 float h=mth(p.x);
 if(p.y<h){float dd=h-p.y;
  float lit=.6+.8*smoothstep(.15,-.15,p.x-.6*(p.y-.4));
  vec3 r=tint(vec3(.040,.060,.052))*lit*(.6+.8*fbm(p*vec2(14.,22.)))+dawn*vec3(.05,.035,.015)*(1.-dd*3.);
  r+=GOLD*.22*exp(-dd*120.)*(.5+dawn);              // moon/dawn rim
  float e=length((p-CM)*vec2(1.,1.7));
  r=mix(r,vec3(.002,.004,.004),smoothstep(.034,.028,e));r+=GOLD*.05*exp(-abs(e-.032)*200.);
  r+=GOLD*cave*.6*exp(-abs(e-.028)*300.);
  c=r;}
 if(p.y<.14){c=tint(vec3(.060,.064,.048))*(1.+.35*fbm(p*vec2(16.,50.)))+dawn*vec3(.05,.03,.01);}
 return c;}
vec3 torches(vec3 c,vec2 p,float s0,float sp,float k,float t){
 for(int i=0;i<4;i++){float fi=float(i);float s=clamp(s0+sp-fi*.09,0.,1.);
  c=torch(c,p,tpath(s)+vec2(.008*sin(fi*2.3),0.),k*smoothstep(0.,.05,s),t,fi);}
 return c;}
// s10 hook: torches climb towards the cave
vec3 s10(vec2 uv,float ts){vec2 p=P(uv);vec3 c=nsky(p,0.);c=mountain(c,p,0.,0.);
 c=torches(c,p,.25,.10*ts,1.,ts);return fin(c,uv);}
// s11 Hijrah: the path draws itself across the plain to the mountain
vec3 s11(vec2 uv,float ts){vec2 p=P(uv);
 vec3 c=nsky(p,0.);
 float h=.36+.24*exp(-pow((p.x-.04)*4.2,2.))+.012*(fbm(vec2(p.x*8.,5.))-.5);
 if(p.y<h){float dd=h-p.y;float lit=.6+.8*smoothstep(.15,-.15,p.x-.04);
  c=tint(vec3(.036,.054,.048))*lit*(.6+.7*fbm(p*vec2(16.,26.)))+GOLD*.18*exp(-dd*140.);}
 const float GY=.36;
 if(p.y<GY){float y=p.y;c=tint(vec3(.060,.064,.048))*(1.+.4*fbm(p*vec2(20.,70.)))*(.6+.6*(1.-y/GY));
  // winding path: u=0 at the bottom of the frame, 1 at the foot of the mountain
  float u=y/GY;float px=(.13*sin(u*9.+.6)*(1.-u)-.02+.06*u)*(1.-.4*u);
  float rev=smoothstep(0.,3.2,ts);float on=smoothstep(rev+.02,rev,u);
  float wdt=mix(.016,.003,u);float d=abs(p.x-px);
  c+=GOLD*.75*on*smoothstep(wdt,wdt*.3,d)+GOLD*.10*on*exp(-d*60.);
  vec2 hd=vec2((.13*sin(rev*9.+.6)*(1.-rev)-.02+.06*rev)*(1.-.4*rev),rev*GY);
  c+=GOLD*1.2*(1.-smoothstep(3.2,4.,ts))*exp(-length(p-hd)*160.);}
 // climb up the slope to the cave, then the glint
 float up=smoothstep(3.0,4.3,ts);vec2 cm=vec2(.035,.52);
 float sl=0.;for(int j=0;j<16;j++){float fj=float(j)/15.;if(fj>up)break;vec2 q=mix(vec2(.02,GY),cm,fj)+vec2(.012*sin(fj*9.),0.);
  sl+=exp(-length(p-q)*380.);}
 c+=GOLD*.45*min(sl,1.);
 float g=smoothstep(4.2,4.8,ts);float e=length((p-cm)*vec2(1.,1.6));
 c=mix(c,vec3(.002,.004,.004),smoothstep(.020,.015,e)*step(p.y,h));
 c+=GOLD*g*(1.*exp(-abs(e-.019)*300.)+.18*exp(-e*25.));
 return fin(c,uv);}
// ---------- inside the cave, looking up at the opening ----------
const vec2 OC=vec2(0.,.70);
float opening(vec2 p){vec2 q=(p-OC)*vec2(1.,1.5);float a=atan(q.y,q.x);
 return length(q)-(.25+.018*sin(a*3.+1.)+.012*sin(a*7.)+.008*fbm(vec2(a*3.,1.)));}
// heat = torchlight strength at the rim, ang = where along the rim it is, fl = flicker amount,
// warm = gold glow inside, mo = descending motes, st = star brightness
vec3 cave(vec2 p,float t,float heat,float ang,float fl,float warm,float mo,float st){
 float o=opening(p);vec3 c;float sh=fbm(p*vec2(9.,7.))*.6+fbm(p*24.)*.4;
 if(o<0.){c=tint(vec3(.026,.070,.080))*(1.+.6*smoothstep(-.1,0.,o))+(stars(p,70.)*vec3(1.,.95,.85)*1.6+stars(p*1.5+7.,110.))*st;
  vec2 m=p-OC-vec2(-.09,.10);float d1=length(m),d2=length(m-vec2(.018,.011));c+=GOLD*(1.1*smoothstep(.030,.027,d1)*smoothstep(.024,.027,d2)+.08*exp(-d1*12.));
  c+=FIRE*heat*.10*exp(o*-0.)*smoothstep(-.06,0.,o);}
 else{
  float rid=pow(abs(sin(fbm(p*vec2(5.,8.))*14.)),6.);
  c=tint(vec3(.060,.068,.052))*(.45+1.*sh+.5*rid)*exp(-o*1.4);
  c+=GOLD*.16*exp(-o*45.)*st;}                       // starlight on the rim
 // torchlight from beyond the rim: a hot spot at angle ang that flickers, licking over the rock edge
 vec2 rp=OC+vec2(cos(ang)*.27,sin(ang)*.18);float d=length(p-rp);
 float f=1.-fl*.45*(.5+.5*sin(t*19.+sin(t*6.)*2.))*(.5+.5*sin(t*11.3));
 c+=FIRE*heat*f*(.75*exp(-d*9.)*smoothstep(-.02,.03,o)*(.6+.6*sh)+1.3*exp(-abs(o)*110.)*exp(-d*6.));
 // calm gold warmth from the cave floor (sakinah)
 float w=length((p-vec2(0.,.05))*vec2(1.,1.4));
 c+=GOLD*warm*(.45*exp(-w*3.5)+.14*exp(-w*1.2))*(o>0.?1.:.3);
 // tranquility descending: motes drift down through the opening
 for(int j=0;j<22;j++){float fj=float(j);float sp=.025+.03*h1(vec2(fj,3.));
  float y=1.-mod(t*sp+h1(vec2(fj,9.)),1.);
  vec2 mp=vec2((h1(vec2(fj,4.))-.5)*mix(.18,.42,1.-y)+.012*sin(t*.8+fj),.05+y*.82);
  c+=GOLD*mo*.75*smoothstep(0.,.3,y)*exp(-length(p-mp)*520.);}
 return c;}
// s12 searching light: torchlight sweeps along the rim and comes closer
vec3 s12(vec2 uv,float ts){vec2 p=P(uv);float k=win(ts,SW0,SW1);
 return fin(cave(p,ts,.25+.95*k,2.6-1.1*k+.15*sin(ts*.9),1.,0.,0.,.8),uv);}
// s13 steadying: flicker slows, warmth rises inside while the light is still at the rim
vec3 s13(vec2 uv,float ts){vec2 p=P(uv);float k=smoothstep(CA0,CA0+3.,ts);
 return fin(cave(p,ts,1.2-.35*k,1.5+.05*sin(ts*.7),1.-.8*k,k,0.,.8+.3*k),uv);}
// s14 "Do not grieve": the warmth holds, the stars brighten
vec3 s14(vec2 uv,float ts){vec2 p=P(uv);float k=smoothstep(0.,4.,ts);
 return fin(cave(p,ts,.85-.15*k,1.5+.08*k,.2,1.+.2*k,0.,1.1+.4*k),uv);}
// s15 tranquility descending; torchlight turned away
vec3 s15(vec2 uv,float ts){vec2 p=P(uv);float k=smoothstep(0.,2.,ts);float tw=smoothstep(TW0,TW0+2.,ts);
 return fin(cave(p,ts,.7*(1.-tw),1.55+1.2*tw,.2,1.2+.2*k,k,1.5),uv);}
// s16 outside: the torches go back down the slope and fade
vec3 s16(vec2 uv,float ts){vec2 p=P(uv);vec3 c=nsky(p,0.);c=mountain(c,p,0.,.2);
 float k=smoothstep(0.,4.5,ts);c=torches(c,p,.62-.55*k,0.,1.-k,ts);return fin(c,uv);}
// s17/18 dawn behind the mountain
vec3 s17(vec2 uv,float ts){vec2 p=P(uv);float k=smoothstep(0.,9.,ts);float dw=.15+.55*k;
 vec3 c=nsky(p,dw);c+=vec3(.9,.6,.25)*dw*.35*exp(-length((p-vec2(0.,.62))*vec2(1.,2.))*5.)*step(mth(p.x),p.y);
 c=mountain(c,p,dw,.25*k);
 return fin(c,uv);}
vec3 theme(int s,vec2 uv,float ts){if(s==10)return s10(uv,ts);if(s==11)return s11(uv,ts);if(s==12)return s12(uv,ts);
 if(s==13)return s13(uv,ts);if(s==14)return s14(uv,ts);if(s==15)return s15(uv,ts);if(s==16)return s16(uv,ts);
 if(s==18)return s17(uv,ts+4.);return s17(uv,ts);}
