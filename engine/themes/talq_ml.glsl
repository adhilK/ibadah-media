const float V=1.; // visual variant: 0 = English, 1 = Malayalam (mirrored, emerald night, wall set lower)
// Theme "talq" (Sahih Muslim 2626: "Don't consider anything insignificant out of good things even if it is that you
// meet your brother with a cheerful countenance" + Qur'an 99:7 "So whoever does an atom's weight of good will see it").
// No people or creatures: a quiet old-town street at night, a row of closed houses with arched doors and dark windows.
// (talq_ml: Malayalam variant - mirrored, emerald night, wall set lower; door, windows and speck retimed to the narration)
// order in the reel: 10 hook: the street asleep, every door shut, every window dark; one tiny mote drifts (a small deed)
//                    11 hadith: NEW motion "the open door" - the centre door opens, a warm slit widens, light spills
//                       onto the street, then NEW motion "passed on" - the windows light one after another outward
//                    12 "not money... just a face glad to see someone": the spill breathes, warmth on the walls
//                    13 Qur'an 99:7: NEW motion "atom's weight" - a single speck of light sinks slowly onto the step,
//                       and on "will see it" it flares into a star with fine rays (the smallest good, seen)
//                    14 reflection + CTA + end card: every window lit, first light over the roofs, motes rising
float band(vec2 uv){return smoothstep(.17,.22,uv.y)*(1.-smoothstep(.40,.46,uv.y));} // caption zone
vec2 P(vec2 uv){float asp=R.x/R.y;vec2 p=vec2((uv.x-.5)*asp,uv.y);p.x*=mix(1.,-1.,V);return p;}
float GY(){return mix(.115,.100,V);}      // street line (base of the wall)
float RY(){return mix(.640,.610,V);}      // roof line
const float DW=.052, DH=.150;             // door half-width, height
float hseed(float x){return floor((x+1.)/.19);}
float roof(float x){float k=hseed(x);return RY()+.035*h1(vec2(k,3.))+.018*step(.5,h1(vec2(k,9.)))*step(abs(fract((x+1.)/.19)-.5),.18);}
vec3 skyc(vec2 p,float y,float dawn){
 vec3 top=mix(vec3(.004,.014,.013),vec3(.002,.022,.012),V);
 vec3 low=mix(vec3(.024,.040,.036),vec3(.014,.052,.032),V);
 low=mix(low,vec3(.36,.27,.14)*mix(1.,.85,V)+vec3(0.,.04*V,.02*V),dawn);
 vec3 s=mix(low,top,smoothstep(RY(),RY()+mix(.45,.8,dawn),y));
 s+=stars(p,90.)*vec3(1.,.95,.85)*.65*(1.-.85*dawn)*smoothstep(RY()+.04,.7,y);
 s+=GOLD*.45*dawn*exp(-abs(y-RY())*9.);
 return s;}
// window k (index) lit amount, from the centre outwards
float winOn(float k,float lit){float d=abs(k);return smoothstep(d*.16,d*.16+.12,lit);}
vec3 wall(vec2 p,float y,float lit,float warm,float dawn,float door){
 float k=hseed(p.x);float fx=fract((p.x+1.)/.19);
 vec3 stone=mix(vec3(.040,.048,.040),vec3(.028,.054,.036),V)*(.8+.4*h1(vec2(k,1.)));
 stone*=.85+.15*fbm(p*vec2(30.,60.));
 // block seams between houses
 stone*=1.-.35*exp(-min(fx,1.-fx)*120.);
 vec3 c=stone*(1.+1.6*dawn);
 // warmth from the open door washing over the facade
 vec2 dq=(p-vec2(0.,GY()+DH*.4))*vec2(1.,1.6);
 c+=GOLD*.20*warm*exp(-length(dq)*mix(18.,4.,warm));
 // windows: two per house, upper storey
 float wy=RY()-.11;
 for(int j=0;j<2;j++){float cx=(float(j)-.5)*.42;
  vec2 q=vec2((fx-.5-cx*.5)*.19,y-wy);
  float w=.016,h=.030;
  float arch=step(abs(q.x),w)*step(-h,q.y)*step(q.y,h-.0)*step(length(vec2(q.x,max(q.y-h+w,0.))),w);
  float kk=k*2.+float(j)-hseed(0.)*2.-.5;
  float on=winOn(kk,lit);
  vec3 wc=mix(vec3(.006,.010,.009),GOLD*(.85+.15*sin(T*1.3+kk*2.)),on);
  c=mix(c,wc,arch);
  c+=GOLD*.10*on*exp(-length(q*vec2(1.,.7))*45.);}
 // doors: one per house at street level; the centre one (k == hseed(0)) can open
 vec2 dq2=vec2((fx-.5)*.19,y-GY());
 float da=step(abs(dq2.x),DW)*step(0.,dq2.y)*step(length(vec2(dq2.x,max(dq2.y-DH+DW,0.))),DW);
 float centre=step(abs(k-hseed(0.)),.1);
 float open=door*centre;
 vec3 dc=mix(vec3(.012,.010,.008),vec3(.020,.016,.010),h1(vec2(k,4.)));
 dc+=vec3(.010)*step(.5,fract(dq2.x*60.));                 // planks
 float slit=step(abs(dq2.x),DW*open);                       // opening from the middle
 vec3 inner=GOLD*(1.05+.15*sin(T*2.))*(.75+.25*smoothstep(0.,DH,dq2.y));
 c=mix(c,mix(dc,inner,slit),da);
 c+=GOLD*.9*exp(-abs(abs(dq2.x)-DW*open)*500.)*da*step(.01,open);   // bright edges of the opening
 c+=GOLD*.30*open*exp(-length(dq2-vec2(0.,DH*.5))*14.);
 return c;}
vec3 street(vec2 p,float y,float door,float warm,float dawn){
 vec3 g=mix(vec3(.022,.026,.022),vec3(.014,.032,.022),V)*(1.+dawn*1.4);
 g*=.75+.25*fbm(p*vec2(16.,90.));
 g*=1.-.25*exp(-abs(fract(p.x*14.+y*3.)-.5)*30.)*smoothstep(GY()-.10,GY(),y); // cobbles
 // spill of door light on the street: a trapezoid widening towards the viewer
 float t=clamp((GY()-y)/.11,0.,1.);
 float hw=DW*door*(1.+t*2.4);
 float sp=(1.-smoothstep(hw*.85,hw*1.05,abs(p.x)))*step(y,GY())*(1.-t*.55);
 g+=GOLD*.55*door*sp*(.9+.1*sin(T*1.7));
 g+=GOLD*.10*warm*exp(-abs(p.x)*6.)*step(y,GY());
 return g;}
// one tiny speck of light; sinks from high to the step, then flares (amt 0..1)
vec3 speck(vec3 c,vec2 p,float ts,float t0,float t1,float fl){
 float a=smoothstep(t0,t1,ts);
 vec2 sp=vec2(.010*sin(ts*.9),mix(.86,GY()+.012,a*a*(3.-2.*a)));
 float d=length(p-sp);
 float on=step(t0-.4,ts);
 c+=GOLD*on*(1.6*exp(-d*900.)+.18*exp(-d*120.));
 if(fl>0.){
  float ang=atan(p.y-sp.y,p.x-sp.x);
  float r=pow(abs(cos(ang*4.)),40.)+.5*pow(abs(cos(ang*4.+.785)),60.);
  c+=GOLD*fl*(r*exp(-d*14.)*.9+.9*exp(-d*60.)+.25*exp(-d*10.));}
 return c;}
vec3 motes(vec3 c,vec2 p,float ts,float amt){
 if(amt<=0.)return c;
 for(int j=0;j<14;j++){float fj=float(j);float sp=.02+.025*h1(vec2(fj,7.));
  float yy=mod(ts*sp+h1(vec2(fj,2.)),1.);
  vec2 mp=vec2((h1(vec2(fj,5.))-.5)*.5+.02*sin(ts*.7+fj),GY()+yy*.8);
  c+=GOLD*amt*(1.-yy)*.8*exp(-length(p-mp)*520.);}
 return c;}
vec3 world(vec2 uv,float ts,float dawn,float door,float lit,float warm,float mA){
 vec2 p=P(uv);float y=uv.y;vec3 c;
 if(y>roof(p.x))c=skyc(p,y,dawn);
 else if(y>GY())c=wall(p,y,lit,warm,dawn,door);
 else c=street(p,y,door,warm,dawn);
 c=motes(c,p,ts,mA);
 return c;}
vec3 fin(vec3 c,vec2 uv){return c*(1.-.42*band(uv));}
// timings (seconds into each scene), set from the narration
const float D0=8.2,D1=10.2;     // s11: door opens (around "even if it is that you meet your brother")
const float W0=10.4;            // s11: windows start lighting outward ("cheerful countenance")
const float A0=3.6,A1=5.9,A2=6.25; // s13: speck sinks A0..A1, flares on "will see it" (A2)
vec3 s10(vec2 uv,float ts){vec3 c=world(uv,ts,0.,0.,0.,0.,0.);
 c=speck(c,P(uv),ts,-1.,100.,0.);return fin(c,uv);}
vec3 s11(vec2 uv,float ts){float d=smoothstep(D0,D1,ts);
 return fin(world(uv,ts,0.,d,max(0.,ts-W0)*.6,d*.6,0.),uv);}
vec3 s12(vec2 uv,float ts){
 return fin(world(uv,ts,0.,1.,1.,.6+.4*smoothstep(0.,4.,ts),.2*smoothstep(1.,5.,ts)),uv);}
vec3 s13(vec2 uv,float ts){vec3 c=world(uv,ts,.04*smoothstep(3.,8.,ts),1.,1.,.5,0.);
 c*=1.-.35*smoothstep(0.,1.2,ts)*(1.-smoothstep(A2,A2+3.,ts)*.6);   // hush the street while the speck falls
 c=speck(c,P(uv),ts,A0,A1,smoothstep(A2-.2,A2+.6,ts)*(1.-.35*smoothstep(A2+2.,A2+6.,ts)));
 return fin(c,uv);}
vec3 s14(vec2 uv,float ts){float dawn=.10+.55*smoothstep(0.,16.,ts);
 return fin(world(uv,ts,dawn,1.,3.,1.,.35+.4*smoothstep(0.,6.,ts)),uv);}
vec3 theme(int s,vec2 uv,float ts){if(s==15)return s14(uv,ts+20.);if(s==10)return s10(uv,ts);if(s==11)return s11(uv,ts);if(s==12)return s12(uv,ts);if(s==13)return s13(uv,ts);return s14(uv,ts);}
