const float V=0.; // visual variant: 0 = English, 1 = Malayalam (mirrored, emerald night, lower horizon)
// Theme "wus" (Qur'an 2:286: "Allah does not charge a soul except [with that within] its capacity" + "Our Lord, and
// burden us not with that which we have no ability to bear. And pardon us; and forgive us; and have mercy upon us").
// No people or creatures: a night plain under a low, heavy sky; one small open bowl on the ground (a soul's capacity).
// order in the reel: 10 hook: heavy sky pressing down, dark streaks falling, the bowl empty and dim (more than you can carry)
//                    11 verse 1: NEW motion "measured fill" - a thin stream of light pours into the bowl, the level rises
//                       and stops exactly at the brim (never over); a shimmer runs round the rim when it is full
//                    12 Ibn Kathir (kindness, compassion, generosity): warmth spreads out from the full bowl over the ground
//                    13 the dua: the ceiling parts above the bowl and rays come down; NEW motion "three asks" - one soft
//                       ring of light leaves the bowl on each of "pardon / forgive / have mercy"
//                    14 promise to answer + CTA + end card: first light, open sky, motes rising from the bowl
float band(vec2 uv){return smoothstep(.17,.22,uv.y)*(1.-smoothstep(.40,.46,uv.y));} // caption zone
vec2 P(vec2 uv){float asp=R.x/R.y;vec2 p=vec2((uv.x-.5)*asp,uv.y);p.x*=mix(1.,-1.,V);return p;}
float HZ(){return mix(.185,.168,V);}
vec2 BP(){return vec2(0.,HZ()-.040);}           // centre of the bowl's rim
const float BW=.085, BD=.050;                    // rim half-width, depth
vec3 skyc(vec2 p,float y,float dawn){
 vec3 top=mix(vec3(.004,.014,.013),vec3(.002,.022,.012),V);
 vec3 low=mix(vec3(.026,.044,.038),vec3(.016,.056,.034),V);
 low=mix(low,vec3(.34,.26,.14)*mix(1.,.85,V)+vec3(0.,.04*V,.02*V),dawn);
 vec3 s=mix(low,top,smoothstep(HZ(),HZ()+mix(.5,.85,dawn),y));
 s+=stars(p,90.)*vec3(1.,.95,.85)*.6*(1.-.85*dawn)*smoothstep(HZ()+.05,.6,y);
 s+=GOLD*.50*dawn*exp(-abs(y-HZ())*10.);
 return s;}
// heavy ceiling; lift raises its base, gap opens a hole above the bowl
vec3 ceiling(vec3 c,vec2 p,float y,float dens,float lift,float gap,float dawn){
 float base=mix(.56,.98,lift);
 float f=fbm(vec2(p.x*3.5+T*.010,y*6.-T*.008)+3.)*.65+fbm(vec2(p.x*10.-T*.018,y*14.))*.35;
 float a=dens*smoothstep(base,base+.16,y+.06*f)*smoothstep(.34,.60,f);
 a*=1.-gap*(1.-smoothstep(.05,.05+.22*gap,abs(p.x)+.03*f));
 vec3 cc=mix(vec3(.010,.022,.020),vec3(.006,.028,.018),V)*(1.+1.3*f)+vec3(.30,.22,.12)*dawn*.4*f;
 return mix(c,cc,a);}
float hillH(float x){return HZ()+.016*smoothstep(.08,.32,abs(x))*(1.+.5*sin(x*8.+1.))+.004*fbm(vec2(x*9.,5.));}
vec3 ground(vec2 p,float y,float dawn,float warm){
 vec3 g=mix(vec3(.030,.040,.032),vec3(.020,.048,.030),V)*(1.+dawn*1.5)*(.55+.45*smoothstep(HZ()-.20,HZ(),y));
 g+=.010*(fbm(p*vec2(20.,70.))-.5);
 g+=GOLD*.06*dawn*exp(-(HZ()-y)*14.);
 vec2 q=(p-BP())*vec2(1.,3.2);float d=length(q);           // warmth spreading from the bowl over the ground
 g+=GOLD*.16*warm*exp(-d*mix(40.,6.,warm))*(.85+.15*sin(d*60.-T*1.5));
 return g;}
// falling streaks (weight pressing down), amt 0..1
vec3 streaks(vec3 c,vec2 p,float y,float ts,float amt){
 if(amt<=0.)return c;
 for(int k=0;k<18;k++){float fk=float(k);
  float x=(h1(vec2(fk,1.))-.5)*.62;float sp=.22+.18*h1(vec2(fk,2.));
  float yy=1.05-mod(ts*sp+h1(vec2(fk,3.)),1.)*.95;
  float d=abs(p.x-x);float len=.05+.04*h1(vec2(fk,4.));
  float on=step(yy,y)*(1.-smoothstep(0.,len,y-yy))*step(HZ(),y);
  c=mix(c,vec3(.004,.008,.008),amt*.55*on*exp(-d*900.));
  c+=vec3(.30,.26,.18)*amt*.22*on*exp(-d*1300.);}
 return c;}
// the bowl; L = fill level 0..1, rimS = rim shimmer 0..1, glow = brightness of the light inside
vec3 bowl(vec3 c,vec2 p,float L,float rimS,float glow){
 vec2 q=p-BP();
 float e=(q.x*q.x)/(BW*BW)+(q.y*q.y)/(BD*BD);
 float inside=(1.-smoothstep(.96,1.,e))*step(q.y,0.);
 // body: dark clay, gold edge lit from inside
 c=mix(c,vec3(.010,.016,.014)+GOLD*.03*glow,inside*.96);
 c+=GOLD*.45*exp(-abs(sqrt(e)-1.)*90.)*step(q.y,0.)*(.35+.65*glow);
 // light filling from the bottom up to the level
 float lev=-BD+L*BD;
 float fillM=inside*step(q.y,lev)*step(.001,L);
 float sh=.75+.25*sin(q.x*120.-T*2.);
 c=mix(c,GOLD*(.55+.45*smoothstep(-BD,lev,q.y))*sh*glow*1.15,fillM*.92);
 // surface line of the light
 float ws=sqrt(max(0.,1.-(lev*lev)/(BD*BD)))*BW;
 c+=GOLD*1.2*glow*exp(-abs(q.y-lev)*700.)*step(abs(q.x),ws)*step(.001,L);
 // rim: thin ellipse at the top
 float re=length(vec2(q.x/BW,q.y/(BW*.16)));
 float rimL=exp(-abs(re-1.)*45.);
 float ang=atan(q.y/(BW*.16),q.x/BW);
 float run=exp(-pow(mod(ang/6.2832+.5-rimS*1.5,1.)-.5,2.)*90.)*step(.001,rimS)*(1.-smoothstep(.75,1.,rimS));
 c+=GOLD*rimL*(.30+.55*glow+2.2*run);
 c+=GOLD*.20*glow*L*exp(-length(q*vec2(1.,2.))*22.); // halo
 return c;}
// stream of light pouring into the bowl from above; top = y where it starts, amt 0..1
vec3 stream(vec3 c,vec2 p,float y,float amt,float lev){
 if(amt<=0.)return c;
 float w=.0025+.002*sin(y*80.-T*14.);
 float on=step(BP().y-BD+lev*BD,y)*smoothstep(.98,.60,y)*(1.-.7*band(vec2(.5,y)));
 c+=GOLD*amt*on*(1.4*exp(-abs(p.x)/w*.9)+.20*exp(-abs(p.x)*60.));
 return c;}
// rays from the opened ceiling down to the bowl
vec3 rays(vec3 c,vec2 p,float y,float amt){
 if(amt<=0.)return c;
 vec2 src=vec2(0.,1.05);vec2 d=p-src;float a=atan(d.x,-d.y);
 float r=.5+.5*sin(a*38.+sin(a*11.+T*.25)*2.);
 c+=GOLD*amt*.16*r*exp(-abs(a)*5.)*smoothstep(HZ(),.95,y)*(1.-smoothstep(.5,1.05,y)*.4);
 return c;}
// "three asks": a ring leaving the bowl at times t0,t1,t2 (scene seconds)
vec3 pulses(vec3 c,vec2 p,float ts,float t0,float t1,float t2){
 for(int k=0;k<3;k++){float tk=k==0?t0:(k==1?t1:t2);float a=(ts-tk)/2.4;
  if(a>0.&&a<1.){float r=length((p-BP())*vec2(1.,1.25));float rr=.03+a*.34;
   c+=GOLD*(1.-a)*exp(-abs(r-rr)*150.)*.65*step(BP().y-.01,p.y);}}
 return c;}
vec3 motes(vec3 c,vec2 p,float ts,float amt){
 if(amt<=0.)return c;
 for(int j=0;j<14;j++){float fj=float(j);float sp=.025+.03*h1(vec2(fj,7.));
  float yy=mod(ts*sp+h1(vec2(fj,2.)),1.);
  vec2 mp=BP()+vec2((h1(vec2(fj,5.))-.5)*.15+.015*sin(ts*.8+fj),.02+yy*.75);
  c+=GOLD*amt*(1.-yy)*.9*exp(-length(p-mp)*500.);}
 return c;}
vec3 world(vec2 uv,float ts,float dawn,float dens,float lift,float gap,float stA,float L,float rimS,float glow,
           float sA,float warm,float rA,float mA){
 vec2 p=P(uv);float y=uv.y;vec3 c;
 if(y>hillH(p.x))c=skyc(p,y,dawn);else c=ground(p,y,dawn,warm);
 c=rays(c,p,y,rA);
 c=ceiling(c,p,y,dens,lift,gap,dawn);
 c=streaks(c,p,y,ts,stA);
 c=stream(c,p,y,sA,L);
 c=bowl(c,p,L,rimS,glow);
 c=motes(c,p,ts,mA);
 return c;}
vec3 fin(vec3 c,vec2 uv){return c*(1.-.40*band(uv));}
// timings (seconds into each scene), set from the narration
const float F0=1.3,F1=4.6;                 // s11: pour starts, bowl full (on "capacity")
const float Q0=5.9,Q1=6.8,Q2=7.9;          // s13: pardon / forgive / have mercy
vec3 s10(vec2 uv,float ts){return fin(world(uv,ts,0.,.98,0.,0.,smoothstep(.5,2.5,ts),0.,0.,.15,0.,0.,0.,0.),uv);}
vec3 s11(vec2 uv,float ts){
 float L=smoothstep(F0+.4,F1,ts);
 float sA=smoothstep(F0,F0+.6,ts)*(1.-smoothstep(F1,F1+.9,ts));
 float rimS=clamp((ts-F1)/1.8,0.,1.);
 return fin(world(uv,ts,0.,.96,0.,0.,1.-smoothstep(F0,F1,ts),L,rimS,.15+.85*smoothstep(F0,F1,ts),sA,0.,0.,0.),uv);}
vec3 s12(vec2 uv,float ts){
 return fin(world(uv,ts,0.,.93,.08*smoothstep(0.,10.,ts),0.,0.,1.,0.,1.,0.,smoothstep(.3,8.,ts),0.,0.),uv);}
vec3 s13(vec2 uv,float ts){
 float g=smoothstep(.5,5.,ts);
 vec3 c=world(uv,ts,.05*smoothstep(3.,9.,ts),.92,.08+.20*smoothstep(1.,9.,ts),g,0.,1.,0.,1.,0.,1.,g,0.);
 c=pulses(c,P(uv),ts,Q0,Q1,Q2);
 return fin(c,uv);}
vec3 s14(vec2 uv,float ts){float dawn=.10+.55*smoothstep(0.,16.,ts);
 return fin(world(uv,ts,dawn,.9-.3*smoothstep(0.,10.,ts),.3+.7*smoothstep(0.,12.,ts),1.,0.,1.,0.,1.,0.,1.,1.-.5*smoothstep(4.,14.,ts),.35+.4*smoothstep(0.,6.,ts)),uv);}
vec3 theme(int s,vec2 uv,float ts){if(s==15)return s14(uv,ts+20.);if(s==10)return s10(uv,ts);if(s==11)return s11(uv,ts);if(s==12)return s12(uv,ts);if(s==13)return s13(uv,ts);return s14(uv,ts);}
