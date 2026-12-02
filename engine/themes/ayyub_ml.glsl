const float V=1.; // visual variant: 0 = English, 1 = Malayalam (mirrored, emerald night, lower horizon)
// Theme "ayyub" (Qur'an 21:83-84, 38:41-44: Ayyub's dua "adversity has touched me, and You are the most merciful of
// the merciful"; Allah answered, "Strike [the ground] with your foot; this is a cool bath and drink", restored his
// family "and the like thereof with them"; "We found him patient, an excellent servant").
// No people or creatures: a cracked, dry night plain, small lights on it (what he had), one ember (his heart).
// order in the reel: 10 hook: three warm lights on a cracked plain go out one by one (health, wealth, children)
//                    11 tested: dark parched ground, dust drifting low, one small ember left in the middle
//                    12 21:83 + al-Sa'di: NEW motion "the call" - a thin gold thread rises from the ember into the heavy
//                       clouds, and a soft glow gathers where it touches them (His vast mercy)
//                    13 21:84 + Ibn Kathir: NEW motion "the spring" - water wells up at the ember, ripples spread
//                       and the cracks fill with cool light outwards; the cloud ceiling parts above
//                    14 38:44 + CTA + end card: dawn, a calm pool, green on the earth, the lights return doubled
float band(vec2 uv){return smoothstep(.17,.22,uv.y)*(1.-smoothstep(.40,.46,uv.y));} // caption zone
vec2 P(vec2 uv){float asp=R.x/R.y;vec2 p=vec2((uv.x-.5)*asp,uv.y);p.x*=mix(1.,-1.,V);return p;}
float HZ(){return mix(.190,.172,V);}
vec2 SC(){return vec2(0.,mix(.112,.100,V));} // the ember / spring, on the ground
// light positions on the plain (x, y); 0-2 = what he had, 3-5 = "the like thereof with them"
vec2 LP(int k){
 if(k==0)return vec2(-.175,HZ()-.030);if(k==1)return vec2(.165,HZ()-.045);if(k==2)return vec2(-.080,HZ()-.070);
 if(k==3)return vec2(.090,HZ()-.022);if(k==4)return vec2(-.215,HZ()-.058);return vec2(.215,HZ()-.016);}
vec3 skyc(vec2 p,float y,float dawn){
 vec3 top=mix(vec3(.004,.016,.014),vec3(.002,.024,.013),V);
 vec3 low=mix(vec3(.030,.050,.040),vec3(.018,.060,.036),V);
 low=mix(low,vec3(.36,.27,.14)*mix(1.,.85,V)+vec3(0.,.04*V,.02*V),dawn);
 vec3 s=mix(low,top,smoothstep(HZ(),HZ()+mix(.5,.85,dawn),y));
 s+=stars(p,90.)*vec3(1.,.95,.85)*.7*(1.-.85*dawn)*smoothstep(HZ()+.04,.6,y);
 s+=GOLD*.55*dawn*exp(-abs(y-HZ())*10.);
 return s;}
// heavy cloud ceiling; open = how far it has parted from the centre
vec3 clouds(vec3 c,vec2 p,float y,float dens,float open,float glow,float dawn){
 float f=fbm(vec2(p.x*4.+T*.012,y*7.-T*.006)+3.)*.65+fbm(vec2(p.x*11.-T*.02,y*15.))*.35;
 float base=smoothstep(.66,.84,y);
 float gap=smoothstep(open*.32,open*.32+.10,abs(p.x)+(y-.80)*.15);
 float a=dens*base*smoothstep(.36,.62,f)*mix(1.,gap,step(.001,open));
 vec3 cc=mix(vec3(.012,.026,.022),vec3(.008,.032,.020),V)*(1.+1.4*f)+vec3(.30,.22,.12)*dawn*.35*f;
 // glow where the thread touches: lights the underside of the clouds
 float gr=length((p-vec2(0.,.80))*vec2(1.,1.6));
 cc+=GOLD*glow*(.55*exp(-gr*9.)+.18*exp(-gr*3.))*(.6+.8*f);
 c=mix(c,cc,a);
 c+=GOLD*glow*.10*exp(-gr*5.);
 return c;}
float hillH(float x){return HZ()+.010*sin(x*3.1+.6)+.006*sin(x*7.3+2.)+.004*fbm(vec2(x*9.,1.));}
// cracked earth in perspective: returns distance to the nearest crack
float cracks(vec2 p,float y){
 float dz=max(HZ()-y,.002);vec2 g=vec2(p.x/dz,1./dz)*vec2(.55,.16);
 vec2 i=floor(g),f=fract(g);float d1=8.,d2=8.;
 for(int a=-1;a<=1;a++)for(int b=-1;b<=1;b++){vec2 o=vec2(float(a),float(b));
  vec2 r=o+vec2(h1(i+o),h1(i+o+9.))*.8+.1-f;float d=dot(r,r);
  if(d<d1){d2=d1;d1=d;}else if(d<d2)d2=d;}
 return (sqrt(d2)-sqrt(d1))*dz*6.;}
// wet = radius of the spreading water front (0 = dry), green = how much life has come back
vec3 ground(vec2 p,float y,float dawn,float wet,float green){
 vec3 g=mix(vec3(.058,.048,.032),vec3(.036,.054,.036),V)*(1.+dawn*1.6)*(.55+.45*smoothstep(HZ()-.20,HZ(),y))+.010*(fbm(p*vec2(25.,90.))-.5);
 float cd=cracks(p,y);
 float cr=(1.-smoothstep(.0,.006,cd))*smoothstep(HZ()-.004,HZ()-.035,y);
 float rr=length((p-SC())*vec2(1.,5.5));
 float front=wet>0.?1.-smoothstep(wet-.03,wet,rr):0.;
 g*=1.-.80*cr*(1.-front);                       // dark dry cracks
 g+=mix(vec3(.55,.80,.75),GOLD,.45)*cr*front*.55*(.6+.4*sin(rr*90.-T*3.)); // cracks fill with cool light
 g=mix(g,g*vec3(.7,1.25,.8)+vec3(.0,.035,.012),green*smoothstep(.0,.25,rr+.05));
 g+=GOLD*.05*dawn*exp(-(HZ()-y)*14.);
 return g;}
// a small warm light standing on the plain
vec3 lamp(vec3 c,vec2 p,vec2 at,float on,float flick){
 if(on<=0.)return c;
 float sc=.55+.45*(1.-(HZ()-at.y)/.08);
 vec2 q=(p-at)/sc;float r=length(q*vec2(1.,.8));
 float fl=.85+.15*sin(T*7.+at.x*40.)*flick;
 c+=GOLD*on*fl*(2.2*exp(-r*200.)+.55*exp(-r*38.)+.14*exp(-r*9.));
 float fx=exp(-abs(q.x)*500.)*smoothstep(.0,.004,q.y)*(1.-smoothstep(.004,.016,q.y));c+=vec3(1.,.9,.7)*on*fl*fx*1.2;
 c+=GOLD*on*.12*exp(-abs(q.y+.004)*400.)*exp(-abs(q.x)*40.); // light on the ground
 return c;}
vec3 ember(vec3 c,vec2 p,float a,float pulse){
 vec2 q=p-SC();float r=length(q*vec2(1.,.8));
 c+=GOLD*a*(1.+.5*pulse)*(1.8*exp(-r*260.)+.40*exp(-r*42.)+.10*exp(-r*9.));
 return c;}
// "the call": a thread of light rising from the ember to the clouds; h = top of the thread
vec3 thread(vec3 c,vec2 p,float y,float h,float amt){
 if(amt<=0.||y<SC().y)return c;
 float x=p.x+.0025*sin(y*40.-T*1.5)*smoothstep(SC().y,h,y);
 float on=1.-smoothstep(h-.01,h+.01,y);
 float core=exp(-abs(x)*900.)*.9+exp(-abs(x)*120.)*.18;
 float pul=0.;for(int k=0;k<3;k++){float py=SC().y+mod(T*.16+float(k)*.33,1.)*(h-SC().y);pul+=exp(-abs(y-py)*60.);}
 c+=GOLD*amt*on*core*(.8+.9*pul);
 c+=GOLD*amt*exp(-length(vec2(x,y-h)*vec2(1.,1.))*70.)*1.2*step(.02,h-SC().y); // bright tip
 return c;}
// "the spring": water wells up at the ember and rings spread over the ground
vec3 spring(vec3 c,vec2 p,float y,float ts0,float amt){
 if(amt<=0.)return c;
 vec2 q=(p-SC())*vec2(1.,5.5);float rr=length(q);
 float pool=1.-smoothstep(.030*amt-.004,.030*amt+.004,rr);
 vec3 wc=mix(vec3(.10,.20,.20),vec3(.06,.22,.14),V)+GOLD*.25*fbm(q*60.+T*.4);
 c=mix(c,wc+GOLD*.4*exp(-rr*60.),pool*.9);
 for(int k=0;k<4;k++){float a=ts0-float(k)*1.1;if(a<0.)continue;
  float r=.02+mod(a,4.4)*.06;c+=mix(vec3(.7,.95,.9),GOLD,.5)*amt*exp(-abs(rr-r)*160.)*exp(-mod(a,4.4)*.55)*.5*step(y,HZ());}
 // a low bright welling at the source
 c+=vec3(.85,.95,.9)*amt*exp(-length((p-SC())*vec2(1.,.7))*140.)*(.5+.3*sin(T*4.));
 return c;}
vec3 dust(vec3 c,vec2 p,float y,float amt){
 if(amt<=0.)return c;
 float f=fbm(vec2(p.x*6.-T*.05,y*20.))*smoothstep(HZ()+.12,HZ()-.01,y)*smoothstep(HZ()-.12,HZ()-.02,y);
 return c+vec3(.20,.16,.10)*f*amt*.25;}
// lights: l0..l5 on-levels
vec3 world(vec2 uv,float dawn,float wet,float green,float dens,float open,float glow,
           float l0,float l1,float l2,float l3,float l4,float l5,float em,float th,float tha,float spT,float spA,float du){
 vec2 p=P(uv);float y=uv.y;vec3 c;
 if(y>hillH(p.x))c=skyc(p,y,dawn);else c=ground(p,y,dawn,wet,green);
 c=clouds(c,p,y,dens,open,glow,dawn);
 c=dust(c,p,y,du);
 c=lamp(c,p,LP(0),l0,1.);c=lamp(c,p,LP(1),l1,1.);c=lamp(c,p,LP(2),l2,1.);
 c=lamp(c,p,LP(3),l3,1.);c=lamp(c,p,LP(4),l4,1.);c=lamp(c,p,LP(5),l5,1.);
 c=spring(c,p,y,spT,spA);
 c=ember(c,p,em,.5+.5*sin(T*2.));
 c=thread(c,p,y,th,tha);
 return c;}
vec3 fin(vec3 c,vec2 uv){return c*(1.-.40*band(uv));}
// 10 hook: the three lights go out one by one (timed to "health ... wealth ... children")
const float K0=1.0,K1=1.5,K2=1.95;
float off(float ts,float k){return 1.-smoothstep(k,k+.45,ts);}
vec3 s10(vec2 uv,float ts){
 return fin(world(uv,0.,0.,0.,.75,0.,0.,off(ts,K0),off(ts,K1),off(ts,K2),0.,0.,0.,smoothstep(2.6,3.8,ts)*.7,0.,0.,0.,0.,.4),uv);}
// 11 parched: only the ember, dust drifting
vec3 s11(vec2 uv,float ts){return fin(world(uv,0.,0.,0.,.85,0.,0.,0.,0.,0.,0.,0.,0.,.7,0.,0.,0.,0.,.9),uv);}
// 12 the call: thread rises, glow gathers in the clouds
vec3 s12(vec2 uv,float ts){float h=mix(SC().y,.80,smoothstep(.8,5.5,ts));
 float gl=smoothstep(4.5,8.,ts)*(1.+.15*sin(ts*1.7));
 return fin(world(uv,0.,0.,0.,.9,0.,gl,0.,0.,0.,0.,0.,0.,.85+.2*smoothstep(0.,1.,ts),h,smoothstep(.3,1.,ts),0.,0.,.5),uv);}
// 13 the spring: water wells up, the cracks fill outwards, the clouds part
vec3 s13(vec2 uv,float ts){float a=smoothstep(1.,2.2,ts);
 return fin(world(uv,.10*smoothstep(4.,12.,ts),.03+ts*.055,.35*smoothstep(4.,12.,ts),.9,smoothstep(1.5,9.,ts),1.-smoothstep(0.,4.,ts)*.6,
  0.,0.,0.,0.,0.,0.,.9*(1.-a*.6),.80,1.-smoothstep(.5,2.5,ts),ts,a,.3*(1.-a)),uv);}
// 14 dawn: calm pool, green earth, six lights come back one after another
float on(float ts,float k){return smoothstep(k,k+.6,ts);}
vec3 s14(vec2 uv,float ts){float dawn=.18+.55*smoothstep(0.,10.,ts);
 return fin(world(uv,dawn,1.,.5+.5*smoothstep(0.,6.,ts),.9,1.,.4,on(ts,.6),on(ts,1.1),on(ts,1.6),on(ts,2.4),on(ts,2.9),on(ts,3.4),.5,0.,0.,ts+8.,1.,0.),uv);}
vec3 theme(int s,vec2 uv,float ts){if(s==15)return s14(uv,ts+14.);if(s==10)return s10(uv,ts);if(s==11)return s11(uv,ts);if(s==12)return s12(uv,ts);if(s==13)return s13(uv,ts);return s14(uv,ts);}
