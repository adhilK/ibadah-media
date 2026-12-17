const float V=1.; // visual variant: 0 = English, 1 = Malayalam (mirrored, emerald tint, horizon lower)
// Theme "law" (Sahih Muslim 2664: "if" opens the gates of Shaytan; say qaddar-Allah; strive, seek help, don't lose heart).
// No people or creatures: a night road across a plain, the paths not taken, lanterns, the dawn. Symbols only.
// order in the reel: 10 hook "one small word": a night road to the horizon; faint side paths branch off it
//                    11 "If only I had left earlier...": NEW motion "replays" - the side paths not taken flare up
//                       one after another and die away, like a mind replaying them
//                    12 card "do not say: if I had...": NEW motion "creeping smoke" - cold dark wisps rise from
//                       the ground and the side paths flicker restlessly
//                    13 card "but say: qaddar-Allah": NEW motion "settling light" - a warm light descends from above,
//                       the smoke dissolves and the side paths fade; only the road ahead stays lit
//                    14 card "hold on to what benefits you...": NEW motion "lanterns lit in turn" - lanterns along the
//                       road light one after another, near to far
//                    15 "do your best before, after leave it with Allah": NEW motion "dawn up the road" - the sky
//                       warms at the end of the road while the lanterns burn
//                    16-18 CTA + end card: the sun rises at the end of the road, rays and rising motes
float band(vec2 uv){return smoothstep(.17,.22,uv.y)*(1.-smoothstep(.40,.46,uv.y));} // caption zone
vec2 P(vec2 uv){float asp=R.x/R.y;vec2 p=vec2((uv.x-.5)*asp,uv.y);p.x*=mix(1.,-1.,V);return p;}
float HZ(){return mix(.445,.425,V);}          // horizon line
// timings (seconds into each scene), from the Malayalam narration
const float BR0=0.60;                         // s11: first "If" - replays start
const float BRS=0.75;                         // s11: spacing between replays
const float SL0=1.6;                          // s13: "But say" - the light settles from here
const float LN0=4.6;                          // s14: "hold on to what benefits you" - lanterns from here
const float LNS=0.45;                         // s14: spacing between lanterns
const float DW1=5.5;                          // s15: length of the dawn
vec3 tint(vec3 c){return mix(c,c*vec3(.82,1.08,.95),V);}
float sg(vec2 p,vec2 a,vec2 b){vec2 pa=p-a,ba=b-a;float h=clamp(dot(pa,ba)/dot(ba,ba),0.,1.);return length(pa-ba*h);}
vec3 sky(vec2 p,float m,float st){float y=max(0.,p.y-HZ());
 vec3 night=tint(vec3(.012,.040,.044))*(1.+2.2*exp(-y*6.));
 vec3 dawn=mix(tint(vec3(.30,.29,.16)),tint(vec3(.03,.12,.10)),smoothstep(0.,.45,y));
 vec3 c=mix(night,dawn,m);
 c+=GOLD*.5*m*exp(-length((p-vec2(0.,HZ()))*vec2(.5,1.6))*4.);
 c+=stars(p,80.)*vec3(1.,.95,.85)*st*(1.-m)*smoothstep(HZ(),HZ()+.06,p.y);
 return c;}
// plain + the road (vanishing at x=0 on the horizon); m = daylight, rl = how lit the road is
vec3 ground(vec3 c,vec2 p,float m,float rl){if(p.y>=HZ())return c;float d=HZ()-p.y;
 vec3 g=mix(tint(vec3(.016,.040,.034)),tint(vec3(.07,.10,.06)),m);
 g*=(.75+.5*fbm(vec2(p.x*9./(d+.06),p.y*28.)))*(1.-d*1.1);
 float rd=smoothstep(.005,0.,abs(p.x)-.42*d);
 vec3 r=g*1.5+tint(vec3(.03,.04,.03))+GOLD*.10*rl*exp(-abs(p.x)/(.42*d+.001)*1.5);
 g=mix(g,r,rd);
 return g+GOLD*(.03+.08*m)*exp(-d*80.);}
// side path i (the paths not taken), brightness a
vec3 branch(vec3 c,vec2 p,int i,float a){if(p.y>=HZ()||a<=0.)return c;float fi=float(i);
 float yb=HZ()-.05-.065*fi;float sd=mod(fi,2.)<.5?-1.:1.;
 vec2 A=vec2(sd*.42*(HZ()-yb),yb);vec2 B=vec2(sd*(.17+.035*fi),HZ()-.003);
 float d=sg(p,A,B);float w=.004+.035*(HZ()-p.y);
 c+=GOLD*a*(smoothstep(w,0.,d)*.45+.25*exp(-d*60.));return c;}
vec3 branches(vec3 c,vec2 p,float a){for(int i=0;i<5;i++)c=branch(c,p,i,a);return c;}
// cold dark wisps rising from the ground
vec3 smoke(vec3 c,vec2 p,float t,float a){
 float w=smoothstep(.50,.80,fbm(vec2(p.x*5.+sin(p.y*3.+t*.3)*.6,p.y*3.5-t*.30)));
 float reach=1.-smoothstep(.20,.75,p.y);
 c=mix(c,tint(vec3(.0,.008,.010)),w*a*reach*.85);
 c+=tint(vec3(.03,.07,.075))*a*reach*smoothstep(.45,.55,fbm(vec2(p.x*7.,p.y*5.-t*.4)))*.5;return c;}
// lantern i along the road, alternate sides, near (0) to far (5); on 0..1
vec3 lantern(vec3 c,vec2 p,int i,float on){float fi=float(i);
 float d=.30*pow(.70,fi);float yb=HZ()-d;float sd=mod(fi,2.)<.5?-1.:1.;
 vec2 base=vec2(sd*.50*d,yb);vec2 top=base+vec2(0.,.85*d);
 float pole=sg(p,base,top);c=mix(c,tint(vec3(.004,.01,.009)),smoothstep(.0035*d/.3+.001,0.,pole)*.9);
 float q=length((p-top)*vec2(1.,.8));
 c+=GOLD*on*(exp(-q*500./(d/.3+.2))*2.6+.55*exp(-q*45./(d/.3+.2)));
 c+=GOLD*on*.35*exp(-length((p-vec2(base.x*.6,yb))*vec2(1.,3.))*30./(d/.3+.2));
 return c;}
vec3 lanterns(vec3 c,vec2 p,float ts,float t0,float all){
 for(int i=0;i<6;i++){float on=max(all,smoothstep(t0+float(i)*LNS,t0+float(i)*LNS+.35,ts));
  on*=.92+.08*sin(ts*7.+float(i)*2.);c=lantern(c,p,i,on);}return c;}
vec3 sun(vec3 c,vec2 p,vec2 sp,float a){float d=length(p-sp);
 c+=vec3(1.,.92,.72)*a*smoothstep(.034,.030,d)*1.1;c+=GOLD*a*(.55*exp(-d*22.)+.15*exp(-d*5.));return c;}
vec3 rays(vec3 c,vec2 p,vec2 o,float a,float t){vec2 q=p-o;float an=atan(q.x,q.y);
 float r=.5+.5*sin(an*14.+t*.25)*sin(an*9.-t*.17);c+=GOLD*a*.20*r*exp(-length(q)*1.8)*step(o.y,p.y);return c;}
vec3 motes(vec3 c,vec2 p,float t,float amt){
 for(int j=0;j<18;j++){float fj=float(j);float sp=.012+.02*h1(vec2(fj,7.));
  float yy=mod(t*sp+h1(vec2(fj,2.)),1.);
  vec2 mp=vec2((h1(vec2(fj,5.))-.5)*.52+.02*sin(t*.7+fj),.05+yy*.85);
  c+=GOLD*amt*.55*exp(-length(p-mp)*560.);}
 return c;}
vec3 fin(vec3 c,vec2 uv){float a=.72*max(0.,1.-uv.y/.45);return c*(1.-.45*band(uv))*min(2.1,.9/(1.-a));}
// s10 the night road and the faint side paths
vec3 s10(vec2 uv,float ts){vec2 p=P(uv);vec3 c=sky(p,0.,1.);c=ground(c,p,0.,.3);
 c=branches(c,p,.22+.06*sin(ts*1.3));return fin(c,uv);}
// s11 replays: each side path flares and dies away in turn
vec3 s11(vec2 uv,float ts){vec2 p=P(uv);vec3 c=sky(p,0.,1.);c=ground(c,p,0.,.25);
 for(int i=0;i<5;i++){float t0=BR0+float(i)*BRS;float k=ts-t0;
  float a=.18+(k>0.?1.6*exp(-k*1.1)*smoothstep(0.,.15,k):0.);c=branch(c,p,i,a);}
 return fin(c,uv);}
// s12 creeping smoke, restless paths
vec3 s12(vec2 uv,float ts){vec2 p=P(uv);vec3 c=sky(p,0.,.7);c=ground(c,p,0.,.2);
 for(int i=0;i<5;i++)c=branch(c,p,i,.18+.25*max(0.,sin(ts*2.1+float(i)*1.9)));
 c=smoke(c,p,ts,smoothstep(.0,2.5,ts));return fin(c,uv);}
// s13 settling light: warmth from above, the smoke and the side paths fade, the road stays lit
vec3 s13(vec2 uv,float ts){vec2 p=P(uv);float k=smoothstep(SL0,SL0+3.,ts);
 vec3 c=sky(p,.12*k,.8);c+=GOLD*.30*k*exp(-length((p-vec2(0.,1.05))*vec2(.8,1.))*2.6);
 float sh=smoothstep(.7,.0,length(p-vec2(0.,1.))-k*.9);c+=GOLD*.05*k*sh;
 c=ground(c,p,.05*k,.25+.75*k);c=branches(c,p,.25*(1.-k));c=smoke(c,p,ts+3.,1.-k);return fin(c,uv);}
// s14 lanterns lit in turn along the road
vec3 s14(vec2 uv,float ts){vec2 p=P(uv);vec3 c=sky(p,.10,.8);c=ground(c,p,.06,1.);
 c=lanterns(c,p,ts,LN0,0.);return fin(c,uv);}
// s15 dawn up the road, lanterns still burning
vec3 s15(vec2 uv,float ts){vec2 p=P(uv);float k=smoothstep(.2,DW1,ts);
 vec3 c=sky(p,.1+.65*k,.8);c=ground(c,p,.06+.5*k,1.);c=lanterns(c,p,ts,0.,1.-.4*k);return fin(c,uv);}
// s16-18 the sun rises at the end of the road
vec3 s16(vec2 uv,float ts){vec2 p=P(uv);float k=smoothstep(0.,4.,ts);
 vec3 c=sky(p,.75+.25*k,.0);vec2 sp=vec2(0.,HZ()+.015+.06*k);c=sun(c,p,sp,.6+.4*k);c=rays(c,p,sp,.4+.6*k,ts);
 c=ground(c,p,.6+.3*k,1.);c=lanterns(c,p,ts,0.,.6*(1.-k));c=motes(c,p,ts,.35);return fin(c,uv);}
vec3 theme(int s,vec2 uv,float ts){if(s==10)return s10(uv,ts);if(s==11)return s11(uv,ts);if(s==12)return s12(uv,ts);
 if(s==13)return s13(uv,ts);if(s==14)return s14(uv,ts);if(s==15)return s15(uv,ts);if(s==16)return s16(uv,ts);
 return s16(uv,ts+6.);}
