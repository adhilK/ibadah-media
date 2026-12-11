const float V=1.; // visual variant: 0 = English, 1 = Malayalam (mirrored, emerald tint, horizon lower)
// Theme "istighfar" for Sayyid al-Istighfar (Sahih al-Bukhari 6306) with Qur'an 3:135. No people, no creatures:
// a still sea under the sky, from one day's end to the next morning (the hadith's "by day ... before evening",
// "at night ... before morning"). Symbols only.
// order in the reel: 10 hook "say it by day ... die before evening": NEW motion "a day passes" - the sun crosses
//                       the sky and sets; the sea goes from gold to dusk
//                    11 "You have created me, and I am Your servant": NEW motion "gathered into one" - drifting
//                       specks of light gather into one small light on the water, under the vast sky
//                    12 "faithful to Your covenant ... I seek refuge in You from the evil of what I have done":
//                       a ring of gold closes round the light; dark smoke creeping in from the edges is held back
//                    13 "I acknowledge Your blessings ... I admit my sins ... so forgive me": NEW motion "washed
//                       clean" - gold specks fall (blessings), dark stains spread on the water (sins), and on
//                       "forgive me" ripples of light run out from the light and wash every stain to gold
//                    14 3:135 "who can forgive sins except Allah?": a wide light opens above the horizon and lays a
//                       path across the whole sea
//                    15 "at night ... before morning": moonlit night, then the first line of dawn at the horizon
//                    16/18 CTA + end card: sunrise over the sea, a gold path on the water, rising motes
float band(vec2 uv){return smoothstep(.17,.22,uv.y)*(1.-smoothstep(.40,.46,uv.y));} // caption zone
vec2 P(vec2 uv){float asp=R.x/R.y;vec2 p=vec2((uv.x-.5)*asp,uv.y);p.x*=mix(1.,-1.,V);return p;}
float H(){return mix(.58,.55,V);}
// timings (seconds into each scene), from the Malayalam narration
const float SS0=0.,SS1=8.0;            // s10: the sun crosses and sets
const float GA0=.8,GA1=6.4;           // s11: specks gather into one light
const float RG0=1.4,RG1=3.8,SM0=5.6;  // s12: ring closes / smoke creeps in and is held back
const float BL0=2.2,SN0=4.2,FG0=6.1;   // s13: blessings fall / stains spread / "forgive me" wash
const float LW0=2.7;                  // s14: the light opens on "who can forgive sins"
const float DW0=3.0;                  // s15: first light of dawn on "before morning"
const vec2 LT=vec2(0.,.075);          // the small light on the water, near the viewer (below the captions)
vec3 skyc(vec2 p,float day,float dusk,float dawn){
 float y=max(0.,p.y-H());
 vec3 night=mix(vec3(.010,.034,.040),vec3(.006,.044,.030),V)*(1.+1.2*smoothstep(.5,0.,y));
 vec3 c=night;
 c=mix(c,mix(vec3(.30,.27,.16),vec3(.13,.17,.13),smoothstep(0.,.4,y)),day);
 c=mix(c,mix(vec3(.46,.26,.10),vec3(.06,.07,.07),smoothstep(0.,.32,y)),dusk);
 c=mix(c,mix(vec3(.50,.34,.15),vec3(.05,.09,.08),smoothstep(0.,.30,y)),dawn);
 float st=(1.-day)*(1.-dusk*.7)*(1.-dawn*.8);
 c+=stars(p*1.1+vec2(T*.001,0.),110.)*vec3(1.,.95,.85)*st*1.1;
 c+=stars(p*1.9+5.,160.)*.45*st;
 return c;}
vec3 sea(vec2 p,vec3 sk,float t){
 float d=max(.001,H()-p.y);
 float w=fbm(vec2(p.x*6./(d+.06),1./(d+.03)*.9+t*.25));
 vec3 c=sk*(.42+.25*w)*smoothstep(0.,.03,d)+sk*.5*(1.-smoothstep(0.,.03,d));
 c*=.65+.35*smoothstep(.45,0.,d);
 return c;}
// glow disk (sun / moon) in the sky with its reflection path on the sea
vec3 orb(vec3 c,vec2 p,vec2 o,float r,vec3 col,float a,float t){
 if(a<=0.)return c;
 float d=length(p-o);
 if(p.y>H()){c+=col*a*(smoothstep(r,r*.85,d)*1.2+.35*exp(-d*9.)+.15*exp(-d*3.));}
 else{float dd=H()-p.y;float rip=.5+.5*sin(dd*260./(dd+.05)+t*2.+n2(vec2(p.x*40.,dd*80.))*4.);
  float path=exp(-abs(p.x-o.x)*(18.+dd*30.))*smoothstep(.5,0.,dd)*rip;
  c+=col*a*path*.55*smoothstep(H()-.05,H()+.15,o.y+.02);}
 return c;}
vec3 base(vec2 p,float t,float day,float dusk,float dawn){
 vec3 sk=skyc(p,day,dusk,dawn);
 if(p.y>H())return sk;
 vec2 m=vec2(p.x,2.*H()-p.y);
 return sea(p,skyc(m,day,dusk,dawn),t);}
vec3 light(vec3 c,vec2 p,float t,float a){
 vec2 q=p-LT;float d=length(q*vec2(1.,1.6));
 float fl=.85+.15*n2(vec2(t*3.,2.));
 c+=mix(GOLD,vec3(1.,.97,.88),.5)*a*fl*(exp(-d*120.)*1.3+.30*exp(-d*22.)+.10*exp(-d*6.));
 return c;}
vec3 motes(vec3 c,vec2 p,float t,float amt){
 if(amt<=0.)return c;
 for(int j=0;j<16;j++){float fj=float(j);float sp=.012+.02*h1(vec2(fj,7.));
  float yy=mod(t*sp+h1(vec2(fj,2.)),1.);
  vec2 mp=vec2((h1(vec2(fj,5.))-.5)*.50+.02*sin(t*.7+fj),.06+yy*.85);
  c+=GOLD*amt*(1.-yy)*.55*exp(-length(p-mp)*560.);}
 return c;}
vec3 fin(vec3 c,vec2 uv){return c*(1.-.45*band(uv));}
// s10 a day passes: the sun crosses the sky and sets
vec3 s10(vec2 uv,float ts){vec2 p=P(uv);
 float k=smoothstep(SS0,SS1,ts);
 float day=1.-smoothstep(.45,.95,k),dusk=smoothstep(.35,.85,k)*(1.-.3*smoothstep(.9,1.,k));
 vec3 c=base(p,ts,day,dusk,0.);
 float ang=mix(.25,2.95,k);vec2 o=vec2(-cos(ang)*.30,H()-.02+sin(ang)*.36);
 c=orb(c,p,o,.026,mix(vec3(1.,.93,.75),vec3(1.,.62,.30),k),1.-smoothstep(.95,1.,k)*.6,ts);
 return fin(c,uv);}
// s11 gathered into one
vec3 s11(vec2 uv,float ts){vec2 p=P(uv);vec3 c=base(p,ts,0.,.12*(1.-smoothstep(0.,3.,ts)),0.);
 float g=smoothstep(GA0,GA1,ts);
 for(int j=0;j<18;j++){float fj=float(j);
  vec2 s0=vec2((h1(vec2(fj,1.))-.5)*.55,H()+.04+.38*h1(vec2(fj,2.)));
  vec2 mp=mix(s0+.02*vec2(sin(ts*.6+fj),cos(ts*.5+fj)),LT,g*g);
  c+=GOLD*(1.-g*.8)*.8*exp(-length(p-mp)*520.);}
 c=light(c,p,ts,smoothstep(GA1-1.2,GA1+.4,ts));
 return fin(c,uv);}
// s12 a ring of gold closes round the light; smoke from the edges is held back
vec3 s12(vec2 uv,float ts){vec2 p=P(uv);vec3 c=base(p,ts,0.,0.,0.);
 float r=mix(.34,.06,smoothstep(RG0,RG1,ts));
 float d=length((p-LT)*vec2(1.,1.7));
 float sm=smoothstep(SM0,SM0+1.4,ts);
 float edge=max(.0,length(p-LT)-.10);
 float smoke=fbm(p*5.+vec2(ts*.15,-ts*.1))*smoothstep(.1,.45,edge)*(.45+.35*sm);
 float hold=smoothstep(r+.02,r+.12,d);
 c=mix(c,vec3(.004,.008,.008),smoke*hold*.9*smoothstep(0.,1.,ts));
 c+=GOLD*smoothstep(RG0,RG0+.6,ts)*(exp(-abs(d-r)*160.)*.55+.12*exp(-abs(d-r)*25.))*(1.+.4*sm*sin(ts*4.));
 c=light(c,p,ts,1.);
 return fin(c,uv);}
// s13 washed clean: blessings fall, stains spread, then light ripples wash them to gold
vec3 s13(vec2 uv,float ts){vec2 p=P(uv);vec3 c=base(p,ts,0.,0.,0.);
 float b=smoothstep(BL0,BL0+.6,ts)*(1.-smoothstep(SN0+.5,SN0+1.5,ts));
 for(int j=0;j<20;j++){float fj=float(j);float sp=.09+.06*h1(vec2(fj,3.));
  float yy=1.05-mod(ts*sp+h1(vec2(fj,8.)),.55);
  vec2 mp=vec2((h1(vec2(fj,4.))-.5)*.5,yy);
  c+=GOLD*b*.7*exp(-length((p-mp)*vec2(1.,.4))*600.);}
 float wr=max(0.,ts-FG0)*.42;                          // wash radius
 float stn=0.;
 for(int j=0;j<9;j++){float fj=float(j);
  vec2 sp2=vec2((h1(vec2(fj,11.))-.5)*.54,.03+(H()-.08)*h1(vec2(fj,12.)));
  if(abs(sp2.x)<.08)sp2.x+=.14*sign(sp2.x+.001);
  float grow=smoothstep(SN0+fj*.18,SN0+fj*.18+.8,ts);
  float d=length((p-sp2)*vec2(1.,3.));
  float s=smoothstep(.06*grow,.01*grow,d)*grow;
  float washed=smoothstep(wr-.03,wr+.03,length((sp2-LT)*vec2(1.,1.4)));
  stn+=s*washed;
  c+=GOLD*s*(1.-washed)*.6*exp(-max(0.,ts-FG0-1.5)*.6);}
 c=mix(c,vec3(.003,.006,.006),clamp(stn,0.,1.)*.85);
 c+=vec3(.16,.17,.16)*clamp(stn,0.,1.)*(1.-clamp(stn,0.,1.))*1.6;     // a cold grey rim so the stains read on the dark sea
 if(ts>FG0&&p.y<H()){float d=length((p-LT)*vec2(1.,1.4));
  c+=GOLD*.40*exp(-abs(d-wr)*60.)*exp(-wr*.9);
  c+=GOLD*.22*exp(-abs(d-wr*.6)*60.)*exp(-wr*1.1)*step(.2,wr);}
 c=light(c,p,ts,1.+.3*smoothstep(FG0,FG0+1.,ts));
 return fin(c,uv);}
// s14 a wide light above the horizon lays a path over the whole sea
vec3 s14(vec2 uv,float ts){vec2 p=P(uv);float k=smoothstep(LW0,LW0+2.4,ts);
 vec3 c=base(p,ts,0.,0.,.25*k);
 vec2 o=vec2(0.,H()+.16);
 if(p.y>H()){float d=length((p-o)*vec2(.7,1.));c+=GOLD*k*(.55*exp(-d*7.)+.25*exp(-d*2.5));
  float ang=atan(p.y-o.y,p.x);c+=GOLD*k*.06*pow(.5+.5*sin(ang*14.+ts*.3),6.)*exp(-d*2.);}
 else{float dd=H()-p.y;float rip=.55+.45*sin(dd*250./(dd+.05)+ts*2.+n2(vec2(p.x*40.,dd*80.))*4.);
  c+=GOLD*k*.42*rip*exp(-abs(p.x)*(3.5+dd*4.))*smoothstep(.55,0.,dd);}
 c=light(c,p,ts,1.);
 return fin(c,uv);}
// s15 moonlit night, then the first light of dawn
vec3 s15(vec2 uv,float ts){vec2 p=P(uv);float dw=smoothstep(DW0,DW0+3.,ts);
 vec3 c=base(p,ts,0.,0.,.35*dw);
 c=orb(c,p,vec2(.17,H()+.33),.018,vec3(.85,.86,.80)*.8,1.-.5*dw,ts);
 c+=GOLD*dw*.5*exp(-abs(p.y-H())*60.)*smoothstep(.45,0.,abs(p.x));
 c=light(c,p,ts,1.);
 return fin(c,uv);}
// s16 / s18 sunrise over the sea
vec3 s16(vec2 uv,float ts){vec2 p=P(uv);float k=smoothstep(0.,12.,ts);
 vec3 c=base(p,ts,.25*k,0.,.75-.3*k);
 c=orb(c,p,vec2(-.02,H()-.03+.10*k),.03,vec3(1.,.82,.55),1.,ts);
 c=light(c,p,ts,.8);
 c=motes(c,p,ts,.3+.3*smoothstep(0.,5.,ts));
 return fin(c,uv);}
vec3 theme(int s,vec2 uv,float ts){if(s==10)return s10(uv,ts);if(s==11)return s11(uv,ts);if(s==12)return s12(uv,ts);
 if(s==13)return s13(uv,ts);if(s==14)return s14(uv,ts);if(s==15)return s15(uv,ts);
 if(s==18)return s16(uv,ts+6.);return s16(uv,ts);}
