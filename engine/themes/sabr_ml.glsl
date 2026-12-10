const float V=1.; // visual variant: 0 = English, 1 = Malayalam (mirrored, emerald night, horizon lower)
// Theme "sabr" (beautiful patience) for Ya'qub in Surah Yusuf (Qur'an 12:18, 12:83-87, 12:96). No people, no
// creatures: a night desert with the caravan road to the horizon, one oil-lamp flame near the viewer (his patience)
// and small lights beside it (what he lost and hoped for). Symbols only.
// order in the reel: 10 hook "lost Yusuf, then a second son, then his eyesight": NEW motion "going out" - three
//                       small lights beside the lamp go out one by one on each loss; the lamp stays lit
//                    11 12:18 "patience is most fitting": NEW motion "steady flame" - a gust of sand blows across,
//                       the flame bends, then stands straight and calm again
//                    12 12:83 "perhaps Allah will bring them all together": two faint lights return beside the lamp
//                    13 12:84 eyes turned white: NEW motion "white veil" - a pale mist slowly covers and drains
//                       the scene of colour; only the flame stays warm inside it
//                    14 12:86 "I only complain ... to Allah": NEW motion "rising complaint" - a thin thread of
//                       light rises from the flame straight up into the sky, parting the mist
//                    15 12:87 "despair not of relief": a soft breeze of gold dust drifts in from the horizon
//                    16 12:96 sight returned: NEW motion "the veil lifts" - the mist opens outwards from the
//                       centre like an opening eye, colour and pre-dawn return, the lights shine together
//                    17/18 reflection, CTA + end card: dawn over the road, the lamp and its lights, rising motes
float band(vec2 uv){return smoothstep(.17,.22,uv.y)*(1.-smoothstep(.40,.46,uv.y));} // caption zone
vec2 P(vec2 uv){float asp=R.x/R.y;vec2 p=vec2((uv.x-.5)*asp,uv.y);p.x*=mix(1.,-1.,V);return p;}
float H(){return mix(.60,.57,V);}
float PW(float y){return .003+max(0.,H()-y)*.22;}
// timings (seconds into each scene), from the narration
const float K1=2.8,K2=4.1,K3=5.0;     // s10: the three losses
const float G0=1.6,G1=4.2;            // s11: gust starts / flame steady again
const float HL=5.1;                   // s12: "perhaps Allah will bring them to me all together"
const float MI0=.4,MI1=4.2;           // s13: the veil forms
const float C0=1.6;                   // s14: the thread of light starts rising
const float RV0=3.4,RV1=5.4;          // s16: the veil lifts
vec3 sky(vec2 p,float dawn){
 vec3 c=mix(vec3(.012,.040,.046),vec3(.008,.050,.032),V)*(1.+.9*smoothstep(H(),1.,p.y));
 c+=stars(p*1.1+vec2(T*.001,0.),100.)*vec3(1.,.95,.85)*(1.-dawn*.8)*1.1;
 c+=stars(p*1.8+5.,150.)*.45*(1.-dawn*.85);
 c=mix(c,mix(vec3(.42,.27,.13),vec3(.34,.30,.14),V)*1.35,dawn*exp(-max(0.,p.y-H())*4.5));
 c+=vec3(.20,.16,.08)*dawn*.4*smoothstep(1.,H(),p.y);
 return c;}
vec3 ground(vec2 p,float dawn){
 float dn=max(.001,H()-p.y);
 // dunes: soft ridges shaded by distance
 float r=fbm(vec2(p.x/(dn+.10)*1.4,1./(dn+.05)*.35));
 vec3 c=mix(vec3(.040,.046,.034),vec3(.026,.054,.036),V)*(.55+.8*r);
 c*=.55+.45*smoothstep(0.,.25,dn);
 c+=vec3(.30,.20,.09)*dawn*.45*exp(-dn*5.);
 float w=PW(p.y);float m=smoothstep(w,w*.35,abs(p.x-.08*(1.-dn/H())*mix(1.,-1.,V)*0.));
 c+=vec3(.07,.07,.05)*m*(.5+dawn);                                    // the caravan road
 return c;}
vec3 base(vec2 p,float dawn){return p.y>H()?sky(p,dawn):ground(p,dawn);}
// the lamp: a small dark vessel with a flame; bend = sideways lean of the flame, a = brightness
const vec2 LP=vec2(0.,.085);
vec3 lamp(vec3 c,vec2 p,float ts,float bend,float a){
 vec2 q=(p-LP)/2.6;
 // vessel
 float v=smoothstep(.004,0.,length(q*vec2(.55,1.6)+vec2(0.,.03))-.018);
 c=mix(c,vec3(.10,.08,.05)+GOLD*.10*a,v*.9);
 // flame (teardrop), flickering, leaning with the wind
 float fl=.8+.2*n2(vec2(ts*6.,1.))+.08*sin(ts*17.);
 vec2 f=q-vec2(0.,.012);f.x-=bend*max(0.,f.y)*1.6;
 float sh=length(vec2(f.x*(1.+f.y*30.)*2.2,(f.y-.012)*1.0));
 float flame=smoothstep(.016,.004,sh)*step(-.006,f.y);
 c+=mix(GOLD,vec3(1.,.97,.86),.6)*flame*a*1.3*fl;
 // glow round it
 float d=length(q*vec2(1.,.9));
 c+=GOLD*a*fl*(.34*exp(-d*24.)+.14*exp(-d*5.));
 return c;}
// a small light beside the lamp
vec3 small(vec3 c,vec2 p,vec2 q,float a){float d=length(p-q);return c+GOLD*a*(exp(-d*90.)*1.2+.28*exp(-d*20.));}
vec2 SP(int i){float x=(i==0)?-.15:((i==1)?.15:.22);return vec2(x,.095+(i==2?.01:0.));}
// mist: a pale veil; amt 0..1; hole = radius of an opening around a point
vec3 veil(vec3 c,vec2 p,float ts,float amt){
 if(amt<=0.)return c;
 float n=fbm(p*3.+vec2(ts*.05,ts*.02));
 vec3 grey=vec3(dot(c,vec3(.3,.5,.2)));
 c=mix(c,grey,amt*.85);
 return mix(c,vec3(.62,.64,.60)*(.55+.45*n),amt*.42);}
vec3 dust(vec3 c,vec2 p,float ts,float amt,float dir){
 if(amt<=0.)return c;
 for(int j=0;j<22;j++){float fj=float(j);float sp=.06+.06*h1(vec2(fj,3.));
  float x=mod(h1(vec2(fj,9.))+ts*sp*dir,1.2)-.6;
  vec2 mp=vec2(x*dir,.04+.30*h1(vec2(fj,4.))+.01*sin(ts*2.+fj));
  c+=GOLD*amt*.5*exp(-length((p-mp)*vec2(.35,1.))*700.);}
 return c;}
vec3 motes(vec3 c,vec2 p,float ts,float amt){
 if(amt<=0.)return c;
 for(int j=0;j<16;j++){float fj=float(j);float sp=.012+.02*h1(vec2(fj,7.));
  float yy=mod(ts*sp+h1(vec2(fj,2.)),1.);
  vec2 mp=vec2((h1(vec2(fj,5.))-.5)*.50+.02*sin(ts*.7+fj),.06+yy*.85);
  c+=GOLD*amt*(1.-yy)*.55*exp(-length(p-mp)*560.);}
 return c;}
vec3 fin(vec3 c,vec2 uv){return c*(1.-.45*band(uv));}
// s10 going out
vec3 s10(vec2 uv,float ts){vec2 p=P(uv);vec3 c=base(p,0.);
 c=lamp(c,p,ts,0.,1.);
 c=small(c,p,SP(0),.9*(1.-smoothstep(K1,K1+.5,ts)));
 c=small(c,p,SP(1),.9*(1.-smoothstep(K2,K2+.5,ts)));
 c=small(c,p,SP(2),.9*(1.-smoothstep(K3,K3+.5,ts)));
 return fin(c,uv);}
// s11 steady flame: a gust of sand, the flame leans, then stands straight
vec3 s11(vec2 uv,float ts){vec2 p=P(uv);vec3 c=base(p,0.);
 float g=smoothstep(G0,G0+.4,ts)*(1.-smoothstep(G1-.6,G1,ts));
 float bend=g*(.55+.25*sin(ts*9.));
 c=dust(c,p,ts*2.2,g*1.3,1.);
 c=lamp(c,p,ts,bend,1.-.25*g+.25*smoothstep(G1,G1+1.,ts));
 return fin(c,uv);}
// s12 two faint lights return
vec3 s12(vec2 uv,float ts){vec2 p=P(uv);vec3 c=base(p,0.);
 c=lamp(c,p,ts,0.,1.05);
 float h=smoothstep(HL,HL+1.6,ts)*(.35+.10*sin(ts*2.));
 c=small(c,p,SP(0),h);c=small(c,p,SP(1),h);
 return fin(c,uv);}
// s13 white veil
vec3 s13(vec2 uv,float ts){vec2 p=P(uv);vec3 c=base(p,0.);
 float h=.4;c=small(c,p,SP(0),h);c=small(c,p,SP(1),h);
 float m=smoothstep(MI0,MI1,ts);
 c=veil(c,p,ts,m);
 c=lamp(c,p,ts,0.,1.);
 return fin(c,uv);}
// s14 rising complaint: a thread of light from the flame up into the sky, parting the veil
vec3 s14(vec2 uv,float ts){vec2 p=P(uv);vec3 c=base(p,0.);
 float h=.4;c=small(c,p,SP(0),h);c=small(c,p,SP(1),h);
 float k=smoothstep(C0,C0+2.8,ts);float top=mix(LP.y+.03,1.05,k);
 float open=k*.06*smoothstep(LP.y,LP.y+.3,p.y)*step(p.y,top+.05);
 float m=1.-.75*smoothstep(open+.02,open*.3,abs(p.x));
 c=veil(c,p,ts+20.,m);
 float th=exp(-abs(p.x)*420.)*step(LP.y+.02,p.y)*smoothstep(top,top-.04,p.y);
 c+=mix(GOLD,vec3(1.),.4)*th*(1.1+.2*sin(ts*3.-p.y*20.));
 c+=GOLD*.12*exp(-abs(p.x)*40.)*step(LP.y,p.y)*smoothstep(top,top-.2,p.y);
 vec2 st=vec2(0.,.93);c+=GOLD*smoothstep(.9,1.,k)*(exp(-length(p-st)*160.)*1.4+.2*exp(-length(p-st)*25.));
 c=lamp(c,p,ts,0.,1.1);
 return fin(c,uv);}
// s15 breeze of relief
vec3 s15(vec2 uv,float ts){vec2 p=P(uv);vec3 c=base(p,.04*smoothstep(0.,4.,ts));
 float h=.45+.1*smoothstep(0.,4.,ts);c=small(c,p,SP(0),h);c=small(c,p,SP(1),h);
 c=veil(c,p,ts+30.,.8-.25*smoothstep(0.,4.,ts));
 c=dust(c,p,ts*.7,.9*smoothstep(.2,1.4,ts),-1.);
 c+=GOLD*.10*exp(-abs(p.x)*420.)*step(LP.y,p.y);
 c=lamp(c,p,ts,-.12*sin(ts*1.3)*smoothstep(0.,1.,ts),1.1);
 return fin(c,uv);}
// s16 the veil lifts outwards from the centre, like an eye opening; colour and pre-dawn return
vec3 s16(vec2 uv,float ts){vec2 p=P(uv);
 float o=smoothstep(RV0,RV1,ts);
 vec3 c=base(p,.25*o);
 float h=mix(.55,1.,o);c=small(c,p,SP(0),h);c=small(c,p,SP(1),h);c=small(c,p,SP(2),o*.9);
 float r=length((p-vec2(0.,.45))*vec2(1.,.55));
 float m=.55*smoothstep(o*.5-.08,o*.5+.02,r)*(1.-smoothstep(.9,1.,o));
 c=veil(c,p,ts+40.,m);
 c+=GOLD*.25*exp(-abs(r-o*.5)*60.)*o*(1.-o);                         // the opening edge glints
 c=lamp(c,p,ts,0.,1.1);
 return fin(c,uv);}
vec3 s17(vec2 uv,float ts){vec2 p=P(uv);vec3 c=base(p,.30+.25*smoothstep(0.,9.,ts));
 c=small(c,p,SP(0),1.);c=small(c,p,SP(1),1.);c=small(c,p,SP(2),.9);
 c=lamp(c,p,ts,0.,1.1);
 c=motes(c,p,ts,.3+.4*smoothstep(0.,5.,ts));return fin(c,uv);}
vec3 theme(int s,vec2 uv,float ts){if(s==10)return s10(uv,ts);if(s==11)return s11(uv,ts);if(s==12)return s12(uv,ts);
 if(s==13)return s13(uv,ts);if(s==14)return s14(uv,ts);if(s==15)return s15(uv,ts);if(s==16)return s16(uv,ts);
 if(s==18)return s17(uv,ts+20.);return s17(uv,ts);}
