const float V=1.; // visual variant: 0 = English, 1 = Malayalam (mirrored, emerald night, lower horizon)
// Theme "dhikr" (Qur'an 2:152 "So remember Me; I will remember you" + 14:7 "If you are grateful, I will surely increase you").
// No people or creatures: only a night plain, one small lamp, the sky.
// order in the reel: 10 hook: a vast dark plain under the stars, one tiny lamp burning alone
//                    11 2:152: NEW motion "the echo" - the lamp sends a small ring of light upward; each one is
//                       answered from the top of the sky by a far larger, softer wave of gold that comes down
//                    12 14:7 "I will surely increase you": NEW motion "multiplication" - lamps light up across the
//                       plain, doubling 1, 2, 4, 8 ... until the whole plain glows
//                    13 CTA + end card: first light of dawn over the plain of lamps, the echo slow and calm
float band(vec2 uv){return smoothstep(.17,.22,uv.y)*(1.-smoothstep(.40,.46,uv.y));} // caption zone
vec2 P(vec2 uv){float asp=R.x/R.y;vec2 p=vec2((uv.x-.5)*asp,uv.y);p.x*=mix(1.,-1.,V);return p;}
float HZ(){return mix(.165,.145,V);}
vec2 LAMP(){return vec2(.10,HZ()-.065);}
vec3 skyc(vec2 p,float y,float dawn){
 vec3 top=mix(vec3(.004,.018,.016),vec3(.002,.026,.014),V);
 vec3 low=mix(vec3(.022,.055,.046),vec3(.015,.068,.040),V);
 low=mix(low,vec3(.34,.27,.15)*mix(1.,.85,V)+vec3(0.,.04*V,.02*V),dawn);
 vec3 s=mix(low,top,smoothstep(HZ(),HZ()+mix(.5,.85,dawn),y));
 s+=stars(p,95.)*vec3(1.,.95,.85)*.85*(1.-.8*dawn)*smoothstep(HZ()+.04,.6,y);
 s+=stars(p+7.,45.)*vec3(1.,.9,.7)*.35*(1.-dawn)*smoothstep(HZ()+.1,.8,y);
 s+=GOLD*.5*dawn*exp(-abs(y-HZ())*10.);
 return s;}
vec3 ground(vec2 p,float y,float dawn){
 // two low rolling hill lines
 vec3 g=mix(vec3(.014,.026,.020),vec3(.009,.032,.018),V)*(1.+dawn*2.2)+.008*(fbm(p*vec2(25.,80.))-.5);
 g+=GOLD*.06*dawn*exp(-(HZ()-y)*14.);
 return g;}
float hillH(float x){return HZ()+.018*sin(x*3.1+.6)+.010*sin(x*7.3+2.)+.006*fbm(vec2(x*9.,1.));}
// a lamp: small flame + glow
vec3 lampAt(vec3 c,vec2 p,vec2 L,float sz,float on,float seed){
 if(on<=0.)return c;
 vec2 q=(p-L)/sz;
 float fl=.85+.15*sin(T*7.+seed*13.)*sin(T*3.3+seed*5.);
 float flame=smoothstep(.55,.0,length(q*vec2(1.6,.9)-vec2(0.,.25)));
 float base=smoothstep(.5,.2,length((q-vec2(0.,-.35))*vec2(.9,2.6)));
 c+=vec3(1.,.82,.50)*flame*1.6*fl*on;
 c=mix(c,vec3(.20,.14,.07),base*.8*on);
 c+=GOLD*on*fl*(.55*exp(-length(p-L)/(sz*1.4))+.18*exp(-length(p-L)/(sz*6.)));
 return c;}
// the echo: rings rising from the lamp, answered from above by a much larger wave
vec3 echo(vec3 c,vec2 p,float y,float amt,float ts,float per){
 if(amt<=0.)return c;
 vec2 L=LAMP();
 float k=floor(ts/per),a=ts-k*per;                      // age of the current pulse
 // the small ring from the lamp
 float r=a*.20;float d=length((p-L)*vec2(1.,.8));
 c+=GOLD*amt*exp(-abs(d-r)*70.)*smoothstep(1.6,0.,a)*1.2;
 // thin thread of light rising from the lamp
 float th=exp(-abs(p.x-L.x)*260.)*step(L.y,y)*smoothstep(a*.75+.02,a*.75-.15,y-L.y)*smoothstep(1.8,.3,a);
 c+=GOLD*amt*th*.55;
 // the answer: a great soft wave from the top of the sky, descending, much larger
 float b=a-.9;
 if(b>0.){
  vec2 A=vec2(L.x*.4,1.35);
  float ra=b*.42+.15;float da=length((p-A)*vec2(.75,1.));
  float w=exp(-abs(da-ra)*mix(18.,9.,smoothstep(0.,1.5,b)))*smoothstep(2.6,.6,b)*smoothstep(0.,.25,b);
  c+=GOLD*amt*w*.85;
  c+=GOLD*amt*.16*exp(-da*1.3)*smoothstep(2.4,.2,b)*smoothstep(0.,.4,b);
 }
 return c;}
float answered(float ts,float per){float a=mod(ts,per)-.9;return a>0.?exp(-abs(a*.42+.15-length((LAMP()-vec2(LAMP().x*.4,1.35))*vec2(.75,1.)))*6.):0.;}
// multiplication: lamps across the plain, doubling
vec3 field(vec3 c,vec2 p,float y,float cnt,float dawn){
 if(cnt<=1.||y>HZ()+.03)return c;
 float z=clamp((HZ()-y)/HZ(),0.,1.);
 float rows=10.;float ri=floor(sqrt(z)*rows);
 float lim=cnt/64.;
 for(int dr=-1;dr<2;dr++){
  float rr=ri+float(dr);if(rr<0.)continue;
  float zz=(rr+.5)/rows;zz*=zz;
  float yy=HZ()-zz*HZ();
  float sp=mix(.05,.20,zz);
  float cx=floor(p.x/sp+.5);
  for(int dc=-1;dc<2;dc++){
   float ci=cx+float(dc);
   float hh=h1(vec2(ci,rr+3.));
   if(hh<.15)continue;
   float rank=h1(vec2(rr*7.1,ci*3.3));
   float on=smoothstep(rank,rank+.015,lim);
   if(on<=0.)continue;
   vec2 Lp=vec2((ci+(hh-.5)*.6)*sp,yy+(h1(vec2(ci,rr))-.5)*.008);
   if(length(Lp-LAMP())<.03)continue;
   float sz=mix(.004,.014,zz);
   float d=length((p-Lp)*vec2(1.,.8));
   float fl=.85+.15*sin(T*7.+hh*60.);
   float flare=smoothstep(rank,rank+.01,lim)*(1.-smoothstep(rank+.02,rank+.10,lim));
   c+=vec3(1.,.82,.50)*on*fl*smoothstep(sz,sz*.25,d)*1.4;
   c+=GOLD*on*fl*(.45*exp(-d/(sz*1.3)))+GOLD*flare*.7*exp(-d/(sz*2.5));
  }
 }
 c+=GOLD*.05*smoothstep(4.,64.,cnt)*exp(-(HZ()-y)*12.)*(1.-dawn*.5);
 return c;}
vec3 world(vec2 uv,float ec,float ets,float per,float cnt,float dawn,float lampB){
 vec2 p=P(uv);float y=uv.y;vec3 c;
 float hz=hillH(p.x);
 if(y>hz)c=skyc(p,y,dawn);else c=ground(p,y,dawn);
 c=echo(c,p,y,ec,ets,per);
 c=field(c,p,y,cnt,dawn);
 c=lampAt(c,p,LAMP(),.028,1.,0.);
 c+=GOLD*lampB*.35*exp(-length(p-LAMP())*14.);
 return c;}
vec3 fin(vec3 c,vec2 uv){return c*(1.-.40*band(uv));}
// 10 one lamp alone on the plain
vec3 s10(vec2 uv,float ts){return fin(world(uv,0.,0.,3.,1.,0.,.15*smoothstep(0.,4.,ts)),uv);}
// 11 the echo
vec3 s11(vec2 uv,float ts){float e=smoothstep(.2,1.5,ts);return fin(world(uv,e,ts,3.2,1.,0.,.25+.35*answered(ts,3.2)),uv);}
// 12 multiplication: lamps doubling across the plain
vec3 s12(vec2 uv,float ts){float n=exp2(clamp((ts-.6)*.95,0.,6.));
 return fin(world(uv,.35*(1.-smoothstep(0.,2.,ts)),ts+2.,3.2,n,0.,.4),uv);}
// 13 dawn over the plain of lamps, slow calm echo
vec3 s13(vec2 uv,float ts){float dawn=.15+.55*smoothstep(0.,10.,ts);
 return fin(world(uv,.6,ts,4.5,64.,dawn,.45),uv);}
vec3 theme(int s,vec2 uv,float ts){if(s==10)return s10(uv,ts);if(s==11)return s11(uv,ts);if(s==12)return s12(uv,ts);return s13(uv,ts);}
