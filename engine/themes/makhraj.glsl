const float V=0.; // visual variant: 0 = English, 1 = Malayalam (mirrored, emerald night, horizon set lower)
// Theme "makhraj" (Qur'an 65:2-3: "And whoever fears Allah - He will make for him a way out, and will provide for him
// from where he does not expect. And whoever relies upon Allah - then He is sufficient for him. Indeed, Allah will
// accomplish His purpose. Allah has already set for everything a [decreed] extent."). No people or creatures: a narrow
// rock gorge at night, walls close on both sides, only a sliver of sky above.
// order in the reel: 10 hook: the gorge in the dark, walls pressing in, a thin seam of sky
//                    11 "in the middle of the verses on divorce": the walls press a little closer, the seam dims
//                    12 65:2-3a: NEW motion "the opening" - the far walls part, a gold light rises in the gap and a
//                       path of light runs along the floor towards the viewer; on "from where he does not expect"
//                       NEW motion "unexpected provision" - specks of gold fall from the sky seam, not from the gap
//                    13 Ibn Kathir (a way out from every difficulty): light flows down the path in pulses
//                    14 al-Sa'di (the lesson is for everyone, in every hardship): many faint side paths light up
//                    15 65:3 "He is sufficient for him": NEW motion "enough" - a soft canopy of light settles over the path
//                    16 "why does it take long" + "a decreed extent": NEW motion "measured dawn" - the sky warms in
//                       slow, even steps, each step marked by a gentle pulse, until first light reaches the gorge
//                    17 CTA + end card: dawn through the open gap, motes rising
float band(vec2 uv){return smoothstep(.17,.22,uv.y)*(1.-smoothstep(.40,.46,uv.y));} // caption zone
vec2 P(vec2 uv){float asp=R.x/R.y;vec2 p=vec2((uv.x-.5)*asp,uv.y);p.x*=mix(1.,-1.,V);return p;}
float H(){return mix(.565,.545,V);}        // horizon (narrowest point of the gorge)
// half-width of the gap between the walls at height y; o = how far the gorge has opened (0..1)
float gap(float y,float side,float o){
 float up=max(0.,y-H()),dn=max(0.,H()-y);
 float g=mix(.010,.060,o)+up*mix(.07,.20,o)+dn*mix(1.05,1.25,o);
 g+=.020*(fbm(vec2(y*9.,side*7.+1.))-.5)+.006*(n2(vec2(y*60.,side*3.))-.5);
 return max(g,.002);}
vec3 sky(vec2 p,float dawn,float glow){
 vec3 c=mix(vec3(.022,.060,.062),vec3(.014,.070,.044),V)*(1.+.6*smoothstep(H(),1.,p.y));
 c+=stars(p*1.2+vec2(T*.0015,0.),110.)*vec3(1.,.95,.85)*(1.-dawn*.8)*1.2;
 vec3 warm=mix(vec3(.42,.30,.15),vec3(.36,.30,.14),V);
 c=mix(c,warm*1.5,dawn*exp(-max(0.,p.y-H())*1.4));
 c+=GOLD*glow*(1.1*exp(-length((p-vec2(0.,H()))*vec2(1.,1.6))*14.)+.35*exp(-length(p-vec2(0.,H()))*4.));
 return c;}
vec3 rock(vec2 p,float side,float edgeD,float glow,float dawn){
 float st=fbm(vec2(p.x*7.+side*3.,p.y*26.));                 // strata
 vec3 c=mix(vec3(.040,.066,.056),vec3(.026,.074,.050),V)*(.65+.7*st+.15*fbm(p*70.));
 c+=mix(vec3(.02,.05,.05),vec3(.30,.22,.11),dawn)*(.25+.5*dawn)*exp(-edgeD*14.)*smoothstep(H()-.1,.9,p.y);
 float nearGap=exp(-edgeD*28.);
 c+=GOLD*nearGap*(.12*glow+.10*dawn)*(.6+.6*st);             // rim light on the inner edge
 c+=mix(vec3(.45,.6,.6),GOLD,clamp(glow*2.+dawn,0.,1.))*.9*exp(-edgeD*500.)*(.25*glow+.15*dawn+.12);       // the bright lip of the edge
 c*=1.-.35*smoothstep(.55,.95,p.y)*(1.-dawn*.5);
 return c;}
// path of light on the floor: from the gap at the horizon towards the viewer
float pathM(vec2 p){float dn=H()-p.y;if(dn<0.)return 0.;float w=.006+dn*.32;return smoothstep(w,w*.35,abs(p.x));}
vec3 floorC(vec2 p,float glow,float path,float ts,float flow,float side){
 float dn=max(0.,H()-p.y);
 vec3 c=mix(vec3(.030,.044,.036),vec3(.020,.050,.034),V)*(.7+.6*fbm(vec2(p.x/(dn+.05)*3.,1./(dn+.03))));
 c+=GOLD*glow*.25*exp(-dn*9.)*exp(-abs(p.x)*6.);
 float m=pathM(p);
 float z=1./(dn+.02);                                          // depth along the path
 float pulse=.55+.45*smoothstep(.2,1.,sin(z*.9-ts*3.2*flow));
 c+=GOLD*path*m*(.55*exp(-dn*2.2)+.15)*mix(1.,pulse,step(.01,flow));
 // side paths (s14): faint branches joining the main one
 if(side>0.){
  for(int j=0;j<5;j++){float fj=float(j);float y0=H()-.03-fj*.055;float dir=mod(fj,2.)*2.-1.;
   float d=abs((p.y-y0)-(p.x*dir)*.35);float on=step(0.,p.x*dir)*step(p.y,H())*smoothstep(.30,.0,abs(p.x));
   float rev=smoothstep(fj*.6,fj*.6+1.2,side*6.);
   c+=GOLD*.6*rev*on*exp(-d*260.)*(.4+.6*exp(-abs(p.x)*4.));}}
 return c;}
vec3 provision(vec3 c,vec2 p,float ts,float amt){
 if(amt<=0.)return c;
 for(int j=0;j<22;j++){float fj=float(j);
  float sp=.06+.05*h1(vec2(fj,2.));float ph=fract(h1(vec2(fj,4.))+ts*sp);
  float y=mix(1.02,H()-.05,ph);float x=(h1(vec2(fj,6.))-.5)*.10*(1.+ (y-H())*2.)+.006*sin(ts*1.7+fj);
  float d=length((p-vec2(x,y))*vec2(1.,.45));
  c+=GOLD*amt*(1.-ph*.6)*(1.2*exp(-d*700.)+.25*exp(-d*160.));}
 return c;}
vec3 canopy(vec3 c,vec2 p,float ts,float amt){
 if(amt<=0.)return c;
 vec2 q=(p-vec2(0.,H()-.02))*vec2(1.,1.25);float r=length(q);
 float R0=mix(.05,.24,smoothstep(0.,2.5,ts*amt));
 float ring=exp(-abs(r-R0)*120.)*step(H()-.02,p.y+.04);
 c+=GOLD*amt*(.45*ring+.12*smoothstep(R0,0.,r));
 return c;}
vec3 motes(vec3 c,vec2 p,float ts,float amt){
 if(amt<=0.)return c;
 for(int j=0;j<16;j++){float fj=float(j);float sp=.012+.02*h1(vec2(fj,7.));
  float yy=mod(ts*sp+h1(vec2(fj,2.)),1.);
  vec2 mp=vec2((h1(vec2(fj,5.))-.5)*.40+.02*sin(ts*.7+fj),.08+yy*.8);
  c+=GOLD*amt*(1.-yy)*.6*exp(-length(p-mp)*560.);}
 return c;}
// the whole scene. o: opening, glow: light in the gap, path: path brightness, flow: pulse speed, dawn, side: side paths
vec3 gorge(vec2 uv,float ts,float o,float glow,float path,float flow,float dawn,float side){
 vec2 p=P(uv);float s=sign(p.x+1e-5);
 float g=gap(p.y,s,o);float e=abs(p.x)-g;                       // >0 inside the rock
 vec3 c;
 if(e>0.)c=rock(p,s,e,glow,dawn);
 else if(p.y>H())c=sky(p,dawn,glow);
 else c=floorC(p,glow,path,ts,flow,side);
 if(e<=0.&&p.y<=H()+.004&&p.y>H()-.004)c+=GOLD*glow*.8*exp(-abs(p.x)*30.);
 return c;}
vec3 fin(vec3 c,vec2 uv){return c*(1.-.45*band(uv));}
// timings (seconds into each scene), set from the narration
const float O0=3.0,OD=2.2;   // s12: walls part on "He will make for him a way out"
const float U0=6.3;          // s12: provision falls from "from where he does not expect"
const float D0=1.5,DS=2.0;   // s16: dawn steps start / step length
float steps(float x){float k=floor(x);float f=fract(x);return k+smoothstep(.0,.35,f);}
vec3 s10(vec2 uv,float ts){return fin(gorge(uv,ts,0.,.12,0.,0.,0.,0.),uv);}
vec3 s11(vec2 uv,float ts){float o=-.25*smoothstep(0.,4.,ts);return fin(gorge(uv,ts,o,.02,0.,0.,0.,0.),uv);}
vec3 s12(vec2 uv,float ts){float k=smoothstep(O0,O0+OD,ts);
 vec3 c=gorge(uv,ts,-.25+1.05*k,.04+.70*k,k,0.,0.,0.);
 c=provision(c,P(uv),ts-U0,smoothstep(U0,U0+1.,ts));return fin(c,uv);}
vec3 s13(vec2 uv,float ts){vec3 c=gorge(uv,ts,.80+.05*smoothstep(0.,6.,ts),.80,1.,1.,0.,0.);
 c=provision(c,P(uv),ts+8.,.5);return fin(c,uv);}
vec3 s14(vec2 uv,float ts){vec3 c=gorge(uv,ts,.85,.80,1.,.7,.03,smoothstep(.3,5.,ts));
 c=provision(c,P(uv),ts+20.,.3);return fin(c,uv);}
vec3 s15(vec2 uv,float ts){vec3 c=gorge(uv,ts,.88,.85,1.,.5,.05,1.);c=canopy(c,P(uv),ts,smoothstep(.2,1.4,ts));return fin(c,uv);}
vec3 s16(vec2 uv,float ts){float k=clamp(steps(max(0.,ts-D0)/DS),0.,4.)/4.;
 float pulse=exp(-fract(max(0.,ts-D0)/DS)*6.)*step(D0,ts)*step(ts,D0+DS*4.);
 vec3 c=gorge(uv,ts,.88+.07*k,.80+.25*pulse,1.,.4,.05+.55*k,1.);c=canopy(c,P(uv),ts+5.,.5);
 return fin(c,uv);}
vec3 s17(vec2 uv,float ts){vec3 c=gorge(uv,ts,.96,1.,1.,.3,.62+.08*smoothstep(0.,8.,ts),1.);c=canopy(c,P(uv),ts+9.,.4);
 c=motes(c,P(uv),ts,.3+.4*smoothstep(0.,5.,ts));return fin(c,uv);}
vec3 theme(int s,vec2 uv,float ts){if(s==10)return s10(uv,ts);if(s==11)return s11(uv,ts);if(s==12)return s12(uv,ts);
 if(s==13)return s13(uv,ts);if(s==14)return s14(uv,ts);if(s==15)return s15(uv,ts);if(s==16)return s16(uv,ts);
 if(s==18)return s17(uv,ts+20.);return s17(uv,ts);}
