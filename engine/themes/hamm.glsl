const float V=0.; // visual variant: 0 = English, 1 = Malayalam (mirrored, emerald night, lower horizon)
// Theme "hamm" (Sahih al-Bukhari 6369 / 6363: the dua the Prophet said often, seeking refuge from worry and grief,
// incapacity and laziness, cowardice and miserliness, heavy debt and being overpowered by men).
// No people or creatures: a night valley under a low, heavy cloud ceiling; one small lamp (the one who calls);
// eight dark weights hanging over it in four pairs (the eight things named).
// order in the reel: 10 hook: the lamp under the heavy sky; soft rings rise from it again and again (said often)
//                    11 "worry and grief": NEW motion "the refuge" - a gold dome of light rises over the lamp,
//                       then the first pair of weights breaks into gold motes as it is named
//                    12 "incapacity, laziness, cowardice, miserliness": the next four weights break, one by one
//                    13 "debt, being overpowered": the last pair breaks; the cloud ceiling starts to lift
//                    14 reflection + the dua + CTA + end card: first light, open sky, motes rising from the dome
float band(vec2 uv){return smoothstep(.17,.22,uv.y)*(1.-smoothstep(.40,.46,uv.y));} // caption zone
vec2 P(vec2 uv){float asp=R.x/R.y;vec2 p=vec2((uv.x-.5)*asp,uv.y);p.x*=mix(1.,-1.,V);return p;}
float HZ(){return mix(.185,.168,V);}
vec2 LP(){return vec2(0.,HZ()-.045);}
// weight k: four pairs of dark stones on the ground, from the dome outwards (k=0,1 nearest)
vec2 WP(int k){float i=float(k/2);float s=(k-2*(k/2))==0?-1.:1.;
 return vec2(s*(.118+.047*i),HZ()-.034+.005*i);}
float WR(int k){return .024*(1.-.10*float(k/2));}
vec3 skyc(vec2 p,float y,float dawn){
 vec3 top=mix(vec3(.004,.014,.013),vec3(.002,.022,.012),V);
 vec3 low=mix(vec3(.026,.044,.038),vec3(.016,.056,.034),V);
 low=mix(low,vec3(.34,.26,.14)*mix(1.,.85,V)+vec3(0.,.04*V,.02*V),dawn);
 vec3 s=mix(low,top,smoothstep(HZ(),HZ()+mix(.5,.85,dawn),y));
 s+=stars(p,90.)*vec3(1.,.95,.85)*.6*(1.-.85*dawn)*smoothstep(HZ()+.05,.6,y);
 s+=GOLD*.50*dawn*exp(-abs(y-HZ())*10.);
 return s;}
// heavy cloud ceiling; lift raises its base, dens = thickness
vec3 ceiling(vec3 c,vec2 p,float y,float dens,float lift,float dawn){
 float base=mix(.60,.98,lift);
 float f=fbm(vec2(p.x*3.5+T*.010,y*6.-T*.008)+7.)*.65+fbm(vec2(p.x*10.-T*.018,y*14.))*.35;
 float a=dens*smoothstep(base,base+.16,y+.06*f)*smoothstep(.34,.60,f);
 vec3 cc=mix(vec3(.010,.022,.020),vec3(.006,.028,.018),V)*(1.+1.3*f)+vec3(.30,.22,.12)*dawn*.4*f;
 return mix(c,cc,a);}
float hillH(float x){return HZ()+.018*smoothstep(.05,.30,abs(x))*(1.+.5*sin(x*9.))+.004*fbm(vec2(x*9.,3.));}
vec3 ground(vec2 p,float y,float dawn){
 vec3 g=mix(vec3(.030,.040,.032),vec3(.020,.048,.030),V)*(1.+dawn*1.5)*(.55+.45*smoothstep(HZ()-.20,HZ(),y));
 g+=.010*(fbm(p*vec2(20.,70.))-.5);
 g+=GOLD*.06*dawn*exp(-(HZ()-y)*14.);
 return g;}
vec3 lamp(vec3 c,vec2 p,float on){
 vec2 q=p-LP();float r=length(q*vec2(1.,.8));float fl=.88+.12*sin(T*6.3);
 c+=GOLD*on*fl*(2.4*exp(-r*190.)+.55*exp(-r*36.)+.14*exp(-r*8.));
 c+=GOLD*on*.14*exp(-abs(q.y+.004)*380.)*exp(-abs(q.x)*30.);
 return c;}
// "said again and again": soft rings rising from the lamp
vec3 rings(vec3 c,vec2 p,float ts,float amt){
 if(amt<=0.)return c;
 for(int k=0;k<3;k++){float a=mod(ts*.42+float(k)/3.,1.);
  float r=length((p-LP())*vec2(1.,1.15));float rr=.02+a*.30;
  c+=GOLD*amt*(1.-a)*exp(-abs(r-rr)*170.)*.45*step(LP().y-.01,p.y);}
 return c;}
// "the refuge": a dome of light over the lamp; rD = radius, sh = shimmer travelling along the arc
vec3 dome(vec3 c,vec2 p,float rD,float amt){
 if(amt<=0.||rD<=.001)return c;
 vec2 q=p-LP();float fd=smoothstep(-.035,-.002,q.y);amt*=fd;
 float r=length(q);float ang=atan(q.y,q.x); // 0..pi
 float sh=.55+.45*sin(ang*5.-T*1.6);
 float e=exp(-abs(r-rD)*260.);
 c+=GOLD*amt*e*(.55+.6*sh);
 c+=GOLD*amt*.11*(1.-smoothstep(rD*.2,rD,r))*(.7+.3*sin(T*1.3)); // warm inside
 c+=GOLD*amt*.05*exp(-abs(r-rD)*30.);
 return c;}
// weight k at dissolve progress a (0 = whole, 1 = gone): a dark half-buried stone, gold-rimmed on the lamp side;
// when named it cracks with a flash and breaks into gold motes that rise
vec3 weight(vec3 c,vec2 p,int k,float a,float ap){
 if(ap<=0.)return c;
 vec2 w=WP(k);vec2 q=p-w;
 float rad=WR(k)*(1.-.85*smoothstep(0.,.6,a));
 vec2 qs=q*vec2(1.,1.35);float r=length(qs);
 float edge=(fbm(q*90.+float(k)*3.)-.5)*.010;
 float m=(1.-smoothstep(rad-.003+edge,rad+.002+edge,r))*smoothstep(-.012,-.002,q.y+rad*.35)*(1.-smoothstep(.3,.8,a));
 c=c*(1.-.35*exp(-length(q*vec2(1.,4.))*40.)*(1.-a)*ap);      // shadow on the ground
 c=mix(c,vec3(.006,.010,.010),m*.95*ap);
 vec2 tl=normalize(LP()-w+vec2(0.,.02));
 float lit=max(0.,dot(normalize(qs+1e-5),tl));
 c+=GOLD*.55*exp(-abs(r-rad-edge)*420.)*lit*lit*(1.-smoothstep(0.,.5,a))*ap*step(-rad*.35,q.y);
 if(a>0.&&a<1.){
  for(int j=0;j<12;j++){float fj=float(j);
   float an=3.1416*h1(vec2(fj,float(k)))+.1;float sp=.6+.8*h1(vec2(fj+3.,float(k)));
   vec2 mp=w+vec2(cos(an)*.6,sin(an)+.6)*a*.16*sp;
   c+=GOLD*(1.-a)*1.4*exp(-length(p-mp)*450.);}
  c+=GOLD*exp(-length(q)*70.)*(1.-smoothstep(0.,.35,a))*smoothstep(0.,.06,a)*1.6;} // flash as it breaks
 return c;}
// motes rising from the dome at dawn
vec3 motes(vec3 c,vec2 p,float ts,float amt){
 if(amt<=0.)return c;
 for(int j=0;j<14;j++){float fj=float(j);float sp=.025+.03*h1(vec2(fj,7.));
  float yy=mod(ts*sp+h1(vec2(fj,2.)),1.);
  vec2 mp=LP()+vec2((h1(vec2(fj,5.))-.5)*.14+.015*sin(ts*.8+fj),.03+yy*.75);
  c+=GOLD*amt*(1.-yy)*.9*exp(-length(p-mp)*500.);}
 return c;}
// d0..d7 = dissolve progress per weight
vec3 world(vec2 uv,float ts,float dawn,float dens,float lift,float rgA,float rD,float dA,float wA,
           float d0,float d1,float d2,float d3,float d4,float d5,float d6,float d7,float mA){
 vec2 p=P(uv);float y=uv.y;vec3 c;
 if(y>hillH(p.x))c=skyc(p,y,dawn);else c=ground(p,y,dawn);
 c=ceiling(c,p,y,dens,lift,dawn);
 c=weight(c,p,0,d0,wA);c=weight(c,p,1,d1,wA);c=weight(c,p,2,d2,wA);c=weight(c,p,3,d3,wA);
 c=weight(c,p,4,d4,wA);c=weight(c,p,5,d5,wA);c=weight(c,p,6,d6,wA);c=weight(c,p,7,d7,wA);
 c=rings(c,p,ts,rgA);
 c=dome(c,p,rD,dA);
 c=lamp(c,p,1.);
 c=motes(c,p,ts,mA);
 return c;}
vec3 fin(vec3 c,vec2 uv){return c*(1.-.40*band(uv));}
float dz(float ts,float k){return clamp((ts-k)/1.3,0.,1.);}
// timings (seconds into each scene), set from the narration
const float A0=7.5,A1=8.2;                 // s11: worry, grief
const float B0=1.6,B1=2.9,B2=4.2,B3=5.4;   // s12: incapacity, laziness, cowardice, miserliness
const float C0=2.6,C1=4.0;                 // s13: debt, overpowered
vec3 s10(vec2 uv,float ts){return fin(world(uv,ts,0.,.95,0.,1.,0.,0.,smoothstep(1.,3.5,ts)*.9,0.,0.,0.,0.,0.,0.,0.,0.,0.),uv);}
vec3 s11(vec2 uv,float ts){float rD=.092*smoothstep(.3,3.,ts);
 return fin(world(uv,ts,0.,.95,0.,.5*(1.-smoothstep(0.,2.,ts)),rD,1.,1.,dz(ts,A0),dz(ts,A1),0.,0.,0.,0.,0.,0.,0.),uv);}
vec3 s12(vec2 uv,float ts){
 return fin(world(uv,ts,0.,.92,.05*smoothstep(0.,6.,ts),0.,.092,1.,1.,1.,1.,dz(ts,B0),dz(ts,B1),dz(ts,B2),dz(ts,B3),0.,0.,0.),uv);}
vec3 s13(vec2 uv,float ts){
 return fin(world(uv,ts,.06*smoothstep(3.,7.,ts),.9,.05+.35*smoothstep(2.5,8.,ts),0.,.092,1.,1.,1.,1.,1.,1.,1.,1.,dz(ts,C0),dz(ts,C1),.3*smoothstep(3.,6.,ts)),uv);}
vec3 s14(vec2 uv,float ts){float dawn=.10+.55*smoothstep(0.,16.,ts);
 return fin(world(uv,ts,dawn,.9-.3*smoothstep(0.,10.,ts),.4+.6*smoothstep(0.,12.,ts),0.,.092+.004*sin(ts*.9),1.,0.,1.,1.,1.,1.,1.,1.,1.,1.,.35+.4*smoothstep(0.,6.,ts)),uv);}
vec3 theme(int s,vec2 uv,float ts){if(s==15)return s14(uv,ts+20.);if(s==10)return s10(uv,ts);if(s==11)return s11(uv,ts);if(s==12)return s12(uv,ts);if(s==13)return s13(uv,ts);return s14(uv,ts);}
