const float V=0.; // visual variant: 0 = English, 1 = Malayalam (mirrored, emerald night, lower horizon)
// Theme "qalb" (Sahih Muslim 2564: "Allah does not look to your faces and your wealth, but He looks to your heart
// and to your deeds"; "The piety is here" x3; Qur'an 26:88-89 "...except one who comes to Allah with a sound heart").
// No people or creatures: a night plain, drifting gold glitter (the shine of looks and wealth), one plain rough stone.
// order in the reel: 10 hook: gold glitter drifts over a night plain; one dull, rough stone sits on the ground
//                    11 2564c: NEW motion "past the surface" - the glitter thins and falls away, a crack of light
//                       appears in the stone, and it opens to show a glowing gold core
//                    12 "piety is here" (pointed to his chest thrice): NEW motion "three beats" - the core pulses
//                       three times, a ring of light leaving it with each beat
//                    13 26:88-89: the glitter rains down and is blown away like dust; the core stays, rays rise
//                    14 CTA + end card: dawn over the plain, the open stone glowing steadily
float band(vec2 uv){return smoothstep(.17,.22,uv.y)*(1.-smoothstep(.40,.46,uv.y));} // caption zone
vec2 P(vec2 uv){float asp=R.x/R.y;vec2 p=vec2((uv.x-.5)*asp,uv.y);p.x*=mix(1.,-1.,V);return p;}
float HZ(){return mix(.170,.150,V);}
vec2 SC(){return vec2(0.,mix(.100,.090,V));}
const float B0=3.7,BP=.85; // the three beats in scene 12 (start, spacing), timed to "pointed ... three times"
vec3 skyc(vec2 p,float y,float dawn){
 vec3 top=mix(vec3(.004,.018,.016),vec3(.002,.026,.014),V);
 vec3 low=mix(vec3(.024,.058,.048),vec3(.015,.068,.040),V);
 low=mix(low,vec3(.34,.27,.15)*mix(1.,.85,V)+vec3(0.,.04*V,.02*V),dawn);
 vec3 s=mix(low,top,smoothstep(HZ(),HZ()+mix(.5,.85,dawn),y));
 s+=stars(p,95.)*vec3(1.,.95,.85)*.8*(1.-.8*dawn)*smoothstep(HZ()+.04,.6,y);
 s+=GOLD*.5*dawn*exp(-abs(y-HZ())*10.);
 return s;}
float hillH(float x){return HZ()+.014*sin(x*3.1+.6)+.008*sin(x*7.3+2.)+.005*fbm(vec2(x*9.,1.));}
vec3 ground(vec2 p,float y,float dawn){
 vec3 g=mix(vec3(.014,.026,.020),vec3(.009,.032,.018),V)*(1.+dawn*2.2)+.008*(fbm(p*vec2(25.,80.))-.5);
 g+=GOLD*.05*dawn*exp(-(HZ()-y)*14.);
 return g;}
// glitter: twinkling gold specks with cross flares (the shine of looks and wealth)
vec3 glitter(vec2 p,float y,float amt,float fall,float wind){
 if(amt<=0.)return vec3(0.);
 vec3 c=vec3(0.);
 for(int k=0;k<3;k++){
  float fk=float(k),s=22.+fk*15.;
  vec2 q=(p+vec2(wind*(.20+.12*fk)*(.6+y),fall*(.30+.12*fk)+T*.012*(1.+fk*.5)))*s;
  vec2 g=floor(q),f=fract(q)-.5;float r=h1(g+fk*17.);
  if(r<.80)continue;
  vec2 o=(vec2(h1(g+3.),h1(g+7.))-.5)*.55;vec2 d=f-o;
  float tw=pow(.5+.5*sin(T*(2.5+5.*r)+r*60.),3.);
  float pt=exp(-length(d)*16.);
  float cr=(exp(-abs(d.x)*70.)*exp(-abs(d.y)*8.)+exp(-abs(d.y)*70.)*exp(-abs(d.x)*8.))*tw;
  c+=mix(GOLD,vec3(1.,.93,.75),r)*(pt*(.9+1.4*tw)+cr*1.2)*(1.-fk*.25);
 }
 return c*amt*smoothstep(HZ()+.03,HZ()+.14,y);}
float crackX(float y){return .0035*sin(y*80.)+.002*sin(y*210.+1.)+.001*sin(y*520.);}
float shapeD(vec2 q){float a=atan(q.y,q.x);vec2 u=vec2(cos(a),sin(a));
 float rad=.088*(1.+.16*(fbm(u*1.9+4.)-.5)+.035*sin(a*3.+1.));
 return length(q*vec2(1.,1.18))-rad;}
// the stone: closed and dull, then a crack of light, then open to a glowing core; beat = pulse strength
vec3 stone(vec3 c,vec2 p,float cr,float op,float core,float beat){
 vec2 q=p-SC();
 float cx=crackX(q.y),side=q.x<cx?-1.:1.,gap=op*.034;
 vec2 qs=q-vec2(side*gap,0.);
 // tilt each half a little away from the crack as it opens
 float an=-side*op*.10;qs=vec2(qs.x*cos(an)-qs.y*sin(an),qs.x*sin(an)+qs.y*cos(an));
 float d0=shapeD(q),d=shapeD(qs);
 // soft shadow on the ground under it
 c*=1.-.55*exp(-pow(length((q-vec2(0.,-.074))*vec2(.9,6.)),2.)*30.);
 // glow of the core around the stone
 float lr=length(q*vec2(1.,1.1));
 c+=GOLD*core*(1.+1.1*beat)*(.30*exp(-lr*16.)+.10*exp(-lr*4.5));
 // the exposed core in the gap
 float inGap=step(abs(q.x-cx),gap)*step(d0,-.004);
 if(inGap>0.){
  float f=fbm(q*140.+vec2(0.,T*.2)),fc=pow(fbm(q*260.+3.),3.)*4.;
  vec3 cc=mix(GOLD*.55,vec3(1.,.84,.52),f)*(.8+.6*fc)*(1.+.8*beat);
  c=mix(c,cc*(.3+.75*core),inGap);
 }
 float own=step(0.,side*(qs.x-crackX(qs.y)))+step(op,.001);
 if(d<0.&&own>0.){
  vec2 tq=qs*mix(1.,-1.,V);
  float tex=fbm(tq*55.+2.)*.7+fbm(tq*160.)*.3;
  vec3 sc=mix(vec3(.085,.088,.078),vec3(.060,.092,.070),V)*(.5+1.*tex);
  sc+=vec3(.10,.10,.085)*smoothstep(.0,.07,qs.y+.02)*smoothstep(-.03,0.,-qs.x*side+.03)*.5; // top light
  float rim=exp(d*160.);sc+=GOLD*(.10+.25*core)*rim;
  // inner faces of the halves near the crack: crystal glints lit by the core
  float e=abs(qs.x*side-(-.0));float edge=exp(-max(side*(cx-qs.x),0.)*200.);
  float edgeIn=exp(-abs(qs.x-crackX(qs.y))*220.)*op;
  float cry=pow(h1(floor(qs*420.)),6.);
  sc+=GOLD*core*edgeIn*(.6+1.6*cry)*(1.+beat);
  // the crack of light before it opens
  sc+=GOLD*cr*(1.-op)*exp(-abs(q.x-cx)*700.)*1.8*smoothstep(.0,-.01,d0);
  sc+=GOLD*cr*(1.-op)*.12*exp(-abs(q.x-cx)*120.);
  c=mix(c,sc,smoothstep(.002,-.002,d));
 }
 return c;}
// rings of light leaving the core with each beat
vec3 beats(vec3 c,vec2 p,float ts,float amt){
 vec2 q=(p-SC())*vec2(1.,1.1);float l=length(q);
 for(int k=0;k<3;k++){float a=ts-(B0+float(k)*BP);if(a<0.)continue;
  float r=.05+a*.22;c+=GOLD*amt*exp(-abs(l-r)*55.)*exp(-a*1.3)*.9*smoothstep(HZ()-.09,HZ()-.02,p.y+.06);}
 return c;}
float beatAt(float ts){float b=0.;for(int k=0;k<3;k++){float a=ts-(B0+float(k)*BP);b+=a>0.?exp(-a*5.)*smoothstep(0.,.06,a):0.;}return b;}
vec3 rays(vec3 c,vec2 p,float amt){
 if(amt<=0.)return c;
 vec2 q=p-SC();if(q.y<0.)return c;
 float a=atan(q.x,q.y);
 float r=pow(.5+.5*sin(a*13.+T*.25),5.)*.7+pow(.5+.5*sin(a*7.-T*.18+1.),6.)*.5;
 c+=GOLD*amt*r*smoothstep(.75,.05,abs(a))*exp(-length(q)*2.6)*.38;
 return c;}
vec3 world(vec2 uv,float gl,float fall,float wind,float cr,float op,float core,float beat,float ry,float dawn){
 vec2 p=P(uv);float y=uv.y;vec3 c;
 if(y>hillH(p.x))c=skyc(p,y,dawn);else c=ground(p,y,dawn);
 c=rays(c,p,ry);
 c+=glitter(p,y,gl,fall,wind);
 c=stone(c,p,cr,op,core,beat);
 return c;}
vec3 fin(vec3 c,vec2 uv){return c*(1.-.40*band(uv));}
// 10 glitter over the plain, a plain dull stone
vec3 s10(vec2 uv,float ts){return fin(world(uv,.9,0.,0.,0.,0.,0.,0.,0.,0.),uv);}
// 11 past the surface: glitter falls away, crack of light, the stone opens
vec3 s11(vec2 uv,float ts){float g=.9*(1.-smoothstep(1.2,4.2,ts));float fl=ts*ts*.012;
 float cr=smoothstep(2.6,5.,ts),op=smoothstep(5.2,8.4,ts),core=smoothstep(4.8,8.6,ts);
 return fin(world(uv,g,fl,0.,cr,op,core,0.,.25*smoothstep(8.,12.,ts),0.),uv);}
// 12 three beats
vec3 s12(vec2 uv,float ts){vec2 p=P(uv);float b=beatAt(ts);
 vec3 c=world(uv,0.,0.,0.,1.,1.,1.,b,.25,0.);c=beats(c,p,ts,1.);return fin(c,uv);}
// 13 wealth falls and blows away, the core stays, rays rise
vec3 s13(vec2 uv,float ts){float g=1.1*smoothstep(0.,1.,ts)*(1.-smoothstep(2.5,7.,ts));
 float fl=ts*ts*.035,wd=smoothstep(2.,8.,ts)*ts*.12;
 return fin(world(uv,g,fl,wd,1.,1.,1.,0.,.25+.6*smoothstep(3.,8.,ts),0.),uv);}
// 14 dawn, the open stone glowing steadily
vec3 s14(vec2 uv,float ts){float dawn=.12+.55*smoothstep(0.,10.,ts);
 return fin(world(uv,0.,0.,0.,1.,1.,1.,.15+.15*sin(ts*1.3),.85,dawn),uv);}
vec3 theme(int s,vec2 uv,float ts){if(s==10)return s10(uv,ts);if(s==11)return s11(uv,ts);if(s==12)return s12(uv,ts);if(s==13)return s13(uv,ts);return s14(uv,ts);}
