const float V=0.; // visual variant: 0 = English, 1 = Malayalam (mirrored, emerald night, horizon set lower)
// Theme "qurb" (nearness) for the hadith qudsi in Sahih al-Bukhari 7405: "I am just as My slave thinks I am, and I am
// with him if he remembers Me... if he comes one span nearer to Me, I go one cubit nearer to him... and if he comes to
// Me walking, I go to him running." No people or creatures: a wide night plain, a straight path to the horizon,
// a distant gold light far away, and small glowing stones that mark the servant's steps (symbols only).
// order in the reel: 10 hook: dark plain, faint path, a tiny light far off; one small stone lights near the viewer
//                    11 "I am with him if he remembers Me": NEW motion "with him" - a warm halo forms round the stone
//                       while the far light breathes with it
//                    12 "remembers Me in himself / in a group": NEW motion "echo" - the stone pulses and a star above
//                       answers; then a ring of small ground lights pulses and a larger, brighter ring of stars answers
//                    13 span / cubit / two arms: NEW motion "measured nearness" - each small step of the stone is
//                       answered by a bigger leap of the far light down the path; on "two outstretched arms" a wide
//                       bar of light opens sideways
//                    14 "walking ... running": NEW motion "running light" - stones light slowly one by one while the far
//                       light streaks down the path, leaving it lit behind
//                    15 "your step is small, His answer is bigger": the tiny stone inside a vast soft glow
//                    16 "think well of Allah, take one step": calm, lit path, the stone gives one gentle pulse
//                    17/18 CTA + end card: pre-dawn horizon, lit path, rising motes
float band(vec2 uv){return smoothstep(.17,.22,uv.y)*(1.-smoothstep(.40,.46,uv.y));} // caption zone
vec2 P(vec2 uv){float asp=R.x/R.y;vec2 p=vec2((uv.x-.5)*asp,uv.y);p.x*=mix(1.,-1.,V);return p;}
float H(){return mix(.72,.70,V);}
// screen height of a point on the path at progress d (0 = horizon, 1 = near the viewer)
float PY(float d){return H()-(H()-.06)*pow(clamp(d,0.,1.),1.7);}
float PW(float y){return .004+max(0.,H()-y)*.30;}                  // half-width of the path at height y
vec3 skyC(vec2 p,float dawn){
 vec3 c=mix(vec3(.016,.050,.050),vec3(.010,.058,.036),V)*(1.+.8*smoothstep(H(),1.,p.y));
 c+=stars(p*1.1+vec2(T*.001,0.),100.)*vec3(1.,.95,.85)*(1.-dawn*.7)*1.1;
 c+=stars(p*1.9+7.,150.)*.5*(1.-dawn*.8);
 c=mix(c,mix(vec3(.40,.28,.14),vec3(.34,.29,.13),V)*1.4,dawn*exp(-max(0.,p.y-H())*5.));
 return c;}
vec3 groundC(vec2 p,float lit,float trail,float dawn){
 float dn=max(.001,H()-p.y);
 vec3 c=mix(vec3(.030,.046,.038),vec3(.020,.052,.036),V)*(.6+.7*fbm(vec2(p.x/(dn+.06)*2.5,1./(dn+.04)*.7)));
 c*=.55+.45*smoothstep(0.,.25,dn);
 c+=vec3(.25,.18,.09)*dawn*.35*exp(-dn*6.);
 float w=PW(p.y);float m=smoothstep(w,w*.4,abs(p.x));
 c+=vec3(.06,.07,.06)*m*.6;                                         // the path itself, faint
 c+=GOLD*m*lit*(.10+.45*exp(-dn*3.));                               // the path when lit
 c+=GOLD*m*trail*.55;                                               // freshly lit trail (s14)
 return c;}
// a glowing point; r = size
vec3 glow(vec3 c,vec2 p,vec2 q,float r,float a){float d=length(p-q);return c+GOLD*a*(exp(-d/r*1.2)*1.1+.30*exp(-d/(r*6.)));}
// small stone of light near the viewer (the servant's step) at path progress d
vec2 stoneP(float d){return vec2(0.,PY(d));}
// the far light (He comes nearer) at path progress d: size grows as it comes
vec3 farLight(vec3 c,vec2 p,float d,float a){float y=PY(d);float r=mix(.006,.050,pow(d,1.3));
 vec2 q=p-vec2(0.,y);float e=length(q*vec2(1.,1.3));
 c+=GOLD*a*(1.25*exp(-e/r)+.35*exp(-e/(r*5.))+.06*exp(-e*2.5));
 c+=GOLD*a*.25*exp(-abs(q.y)*90.)*exp(-abs(q.x)/(r*12.));        // horizontal flare
 return c;}
vec3 motes(vec3 c,vec2 p,float ts,float amt){
 if(amt<=0.)return c;
 for(int j=0;j<16;j++){float fj=float(j);float sp=.012+.02*h1(vec2(fj,7.));
  float yy=mod(ts*sp+h1(vec2(fj,2.)),1.);
  vec2 mp=vec2((h1(vec2(fj,5.))-.5)*.50+.02*sin(ts*.7+fj),.06+yy*.85);
  c+=GOLD*amt*(1.-yy)*.55*exp(-length(p-mp)*560.);}
 return c;}
vec3 base(vec2 p,float lit,float trail,float dawn){return p.y>H()?skyC(p,dawn):groundC(p,lit,trail,dawn);}
vec3 fin(vec3 c,vec2 uv){return c*(1.-.45*band(uv));}
const float SD=.95;      // where the servant's stone sits on the path (near the viewer, under the caption zone)
// timings (seconds into each scene), set from the narration
const float K0=2.9;                  // s10: the stone lights on "one small step"
const float E1=.5,E2=4.8;            // s12: echo in himself / echo in a group
const float M1=2.2,M2=5.6,M3=7.6;     // s13: span, cubit, two outstretched arms
const float W0=1.6,WR=3.0;           // s14: walking begins / running begins
// s10
vec3 s10(vec2 uv,float ts){vec2 p=P(uv);vec3 c=base(p,0.,0.,0.);
 c=farLight(c,p,0.,.55+.1*sin(ts*1.3));
 c=glow(c,p,stoneP(SD),.010,smoothstep(K0,K0+.8,ts)*.9);return fin(c,uv);}
// s11 "with him"
vec3 s11(vec2 uv,float ts){vec2 p=P(uv);vec3 c=base(p,0.,0.,0.);float b=.5+.5*sin(ts*1.6);
 c=farLight(c,p,0.,.6+.25*b);
 vec2 s=stoneP(SD);c=glow(c,p,s,.010,.9);
 float k=smoothstep(.5,3.5,ts);float r=length((p-s)*vec2(1.,1.5));
 c+=GOLD*k*(.20+.08*b)*exp(-r*7.)+GOLD*k*.35*exp(-abs(r-.10-.02*b)*90.);
 return fin(c,uv);}
// s12 "echo"
vec3 s12(vec2 uv,float ts){vec2 p=P(uv);vec3 c=base(p,0.,0.,0.);
 c=farLight(c,p,0.,.65);vec2 s=stoneP(SD);
 float t1=ts-E1;float pu=exp(-max(0.,t1)*1.5)*step(0.,t1);
 c=glow(c,p,s,.010,.9+.8*pu);
 // the answering star above (in Myself)
 vec2 st=vec2(.0,.86);float t1b=t1-1.6;float ans=smoothstep(0.,.6,t1b)*(1.-.5*smoothstep(3.,4.,t1b));
 c=glow(c,p,st,.006,ans*1.2*(1.+.6*exp(-max(0.,t1b)*1.2)));
 // the group: a ring of small lights on the ground, answered by a larger, brighter ring of stars
 float t2=ts-E2;
 if(t2>0.){float g=smoothstep(0.,.8,t2);float gp=exp(-t2*1.2);
  for(int j=0;j<7;j++){float a=6.2832*float(j)/7.;vec2 q=s+vec2(cos(a)*.10,sin(a)*.025);
   c=glow(c,p,q,.005,g*(.6+.6*gp));}
  float t3=t2-1.6;float g2=smoothstep(0.,1.,t3);
  for(int j=0;j<12;j++){float a=6.2832*float(j)/12.+ts*.05;vec2 q=vec2(0.,.84)+vec2(cos(a)*.22,sin(a)*.07);
   c=glow(c,p,q,.006,g2*(1.+.8*exp(-max(0.,t3)*1.)));}}
 return fin(c,uv);}
// s13 "measured nearness": each small step of the stone is answered by a bigger opening of light (the card covers the
// upper half, so the answer is drawn on the ground just above the stone, under the caption): a cubit, then two arms
float stepTo(float t,float t0,float len){return smoothstep(t0,t0+len,t);}
vec3 bar(vec3 c,vec2 p,float y,float hw,float a){return c+GOLD*a*1.5*(.9*exp(-abs(p.y-y)*260.)+.25*exp(-abs(p.y-y)*40.))*smoothstep(hw+.001,hw*.6,abs(p.x));}
vec3 s13(vec2 uv,float ts){vec2 p=P(uv);
 float a1=stepTo(ts,M1,.5),a2=stepTo(ts,M2,.5);
 float sd=SD-.03*a1-.03*a2;                                         // the stone moves forward: a span, then a cubit
 float b1=stepTo(ts,M1+.7,1.0),b2=stepTo(ts,M2+.7,1.0),o=stepTo(ts,M3,1.4);
 vec3 c=base(p,.15*(b1+b2),0.,0.);
 c=farLight(c,p,.16*b1+.24*b2,.75+.15*(b1+b2));
 float y=PY(sd)+.035;
 c=bar(c,p,y,.05*b1,.8*b1*(1.-o*.3));                               // a cubit of light
 c=bar(c,p,y+.012,mix(.05,.20,b2)*b2,.7*b2);                        // wider
 c=bar(c,p,y+.024,.42*o,.9*o);                                      // two outstretched arms, opening sideways
 c=glow(c,p,stoneP(sd),.010,.95);
 return fin(c,uv);}
// s14 "running light": stones light slowly one by one (walking) while a streak of light rushes down the path to them
vec3 s14(vec2 uv,float ts){vec2 p=P(uv);
 float run=smoothstep(WR,WR+.9,ts);
 float yh=mix(.30,PY(SD-.09)+.01,run);                              // head of the running light
 float w=PW(p.y);float onPath=smoothstep(w,w*.4,abs(p.x));
 float trail=step(.0001,run)*step(yh,p.y)*smoothstep(.36,.24,p.y)*onPath;
 vec3 c=base(p,.40+.4*run,trail*(.5+.8*exp(-(p.y-yh)*14.)),0.);
 c=farLight(c,p,.40+.12*run,.9+.2*run);
 if(run>0.&&run<1.)c=glow(c,p,vec2(0.,yh),.016,1.7);
 c=glow(c,p,vec2(0.,yh),.010,1.1*step(1.,run)*exp(-(ts-WR-.9)*.8)+0.);
 for(int j=0;j<4;j++){float fj=float(j);float on=smoothstep(W0+fj*.5,W0+fj*.5+.35,ts);
  c=glow(c,p,stoneP(SD-.03*fj),.008,on*.8);}
 return fin(c,uv);}
// s15 the small step and the vast answer
vec3 s15(vec2 uv,float ts){vec2 p=P(uv);vec3 c=base(p,.8,0.,.05);
 c=farLight(c,p,.52,1.);vec2 s=stoneP(SD);c=glow(c,p,s,.008,.9);
 float k=smoothstep(.3,3.,ts);float r=length((p-vec2(0.,PY(.52)))*vec2(1.,1.4));
 c+=GOLD*k*.22*exp(-r*2.2);return fin(c,uv);}
vec3 s16(vec2 uv,float ts){vec2 p=P(uv);vec3 c=base(p,.8,0.,.10+.10*smoothstep(0.,6.,ts));
 c=farLight(c,p,.52,1.);float pu=exp(-max(0.,ts-1.5)*1.3)*step(1.5,ts);
 c=glow(c,p,stoneP(SD),.009,.9+.9*pu);return fin(c,uv);}
vec3 s17(vec2 uv,float ts){vec2 p=P(uv);vec3 c=base(p,.85,0.,.30+.20*smoothstep(0.,8.,ts));
 c=farLight(c,p,.52,1.);c=glow(c,p,stoneP(SD),.009,.9);
 c=motes(c,p,ts,.3+.4*smoothstep(0.,5.,ts));return fin(c,uv);}
vec3 theme(int s,vec2 uv,float ts){if(s==10)return s10(uv,ts);if(s==11)return s11(uv,ts);if(s==12)return s12(uv,ts);
 if(s==13)return s13(uv,ts);if(s==14)return s14(uv,ts);if(s==15)return s15(uv,ts);if(s==16)return s16(uv,ts);
 if(s==18)return s17(uv,ts+20.);return s17(uv,ts);}
