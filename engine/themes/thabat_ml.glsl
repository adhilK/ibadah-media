const float V=1.; // visual variant: 0 = English, 1 = Malayalam (mirrored, emerald tint, horizon lower)
// Theme "thabat" (ثبات - firmness) for the dua the Prophet ﷺ made most often: "Ya Muqallib al-qulub, thabbit qalbi
// 'ala dinik" (Jami` at-Tirmidhi 3522, Umm Salamah) with Qur'an 3:8. No people: a windswept night desert, a rock
// ridge on the horizon, a single small lamp on the sand, and the whole sky turning around one fixed pole star.
// The sky turning = "Changer of the hearts" (muqallib); the lamp's flame held still in the wind = "make my heart firm".
// order in the reel: 10 hook: stars wheel slowly round the pole star; sand streams in the wind; the flame flickers
//                    11 the dua: NEW motion "turning sky" - star trails lengthen while "O Changer of the hearts" is
//                       said; NEW motion "steadied flame" - on "make my heart firm" the wind drops, the sand settles
//                       and the flame stands tall and still
//                    12 "why so often?": NEW motion "repeated echoes" - three soft rings rise from the lamp in turn
//                    13 the hadith: NEW motion "fixed star / falling star" - on "He makes steadfast" the pole star
//                       flares while everything wheels round it; on "He lets deviate" one star breaks from its
//                       circle and falls away, fading
//                    14 "how much more do we need it?": a hard gust - the flame bends low but stays lit
//                    15 Qur'an 3:8: NEW motion "mercy descending" - a soft column of light and slow motes come down
//                       onto the lamp, and its halo widens over the sand
//                    16/18 CTA + end card: dawn behind the ridge, the sky slows, the flame steady
float band(vec2 uv){return smoothstep(.17,.22,uv.y)*(1.-smoothstep(.40,.46,uv.y));} // caption zone
vec2 P(vec2 uv){float asp=R.x/R.y;vec2 p=vec2((uv.x-.5)*asp,uv.y);p.x*=mix(1.,-1.,V);return p;}
float G(){return mix(.135,.128,V);}           // horizon (foot of the ridge)
// timings (seconds into each scene), from the Malayalam narration (no Arabic in the ML dua line)
const float TA1=3.98,TB1=5.4,TA2=5.4,TB2=5.6;  // s11: turning windows (Arabic, then English "O Changer of the hearts")
const float ST1=5.67,ST2=6.4;                  // s11: "thabbit qalbi" (half steady) / "make my heart firm" (full)
const float EC0=.15;                          // s12: first echo ring
const float FX0=7.6,DV0=9.2;                  // s13: "He makes steadfast" / "He lets deviate"
const float MC0=3.8;                         // s15: "Our Lord..." - mercy descends
vec3 tint(vec3 c){return mix(c,c*vec3(.82,1.08,.95),V);}
const vec2 PS=vec2(0.,.66);                   // the pole star
// sky turning around the pole star; rot = total rotation so far, tl = trail length (radians)
vec3 sky(vec2 p,float rot,float tl,float dawn){
 float y=max(0.,p.y-G());
 vec3 c=tint(vec3(.006,.020,.024))*(1.+1.4*exp(-y*6.));
 c=mix(c,mix(vec3(.55,.36,.16),vec3(.03,.08,.07),smoothstep(0.,.45,y)),dawn);
 vec2 q=p-PS;float r=length(q);float a=atan(q.y,q.x);
 float K=115.;float ri=floor(r*K);float fr=fract(r*K)-.5;
 float s=0.;
 for(int j=0;j<3;j++){float fj=float(j);float hh=h1(vec2(ri,fj+1.));
  if(hh>.50){float a0=h1(vec2(ri,fj+9.))*6.2832+rot;
   float d=mod(a0-a,6.2832);                   // angle behind the star
   float br=.4+.9*h1(vec2(ri,fj+4.));
   float head=exp(-pow(d*r*K*1.4,2.))+exp(-pow((6.2832-d)*r*K*1.4,2.));
   float trail=tl>0.?step(d,tl)*(1.-d/max(tl,1e-3))*.28:0.;
   s+=br*(head+trail)*smoothstep(.22,.0,abs(fr));}}
 s*=smoothstep(.01,.04,r)*(.75+.25*sin(T*1.3+ri));
 c+=mix(vec3(1.,.95,.85),GOLD,.35)*s*(1.-dawn*.85)*smoothstep(G(),G()+.06,p.y);
 return c;}
vec3 pole(vec3 c,vec2 p,float k){float d=length(p-PS);
 return c+vec3(1.,.93,.75)*(exp(-d*380.)*(1.3+1.5*k)+.10*(1.+2.*k)*exp(-d*28.))+GOLD*k*.25*exp(-abs(d-.03-.02*k)*200.);}
// ridge silhouette and sand; wind w moves streaks
vec3 land(vec3 c,vec2 p,float w,float t,float dawn){
 float rh=G()+.05*exp(-pow((p.x+.04)*4.5,2.))+.025*exp(-pow((p.x-.16)*7.,2.))+.012*(fbm(vec2(p.x*9.,1.))-.5);
 if(p.y<rh&&p.y>G()-.002){c=tint(vec3(.010,.022,.020))+GOLD*.08*exp(-(rh-p.y)*220.)*(.4+dawn)+dawn*vec3(.03,.02,.01);}
 if(p.y<G()){float d=G()-p.y;
  vec3 s=tint(vec3(.032,.040,.030))*(1.+.4*fbm(p*vec2(18.,60.)))*(1.-d*2.5)+dawn*vec3(.05,.03,.012);
  float st=fbm(vec2(p.x*6.-t*w*1.6,p.y*90.))*fbm(vec2(p.x*2.-t*w*.9,p.y*40.+3.));
  s+=GOLD*.09*w*smoothstep(.25,.55,st)*(1.-d*6.);
  c=s;}
 // blowing sand in the air above the ground
 if(p.y>G()-.01&&p.y<G()+.05){float st=fbm(vec2(p.x*5.-t*w*2.2,p.y*70.));c+=GOLD*.045*w*smoothstep(.5,.75,st)*(1.-(p.y-G()+.01)/.06);}
 return c;}
// the lamp on the sand at b; f = flame strength, w = wind (sway/flicker), calm halo
vec3 lamp(vec3 c,vec2 p,vec2 b,float sc,float f,float w,float t){
 sc*=1.7;vec2 q=(p-b)/sc;
 float bw=.010-.002*smoothstep(0.,.028,q.y);
 float body=step(abs(q.x),bw)*step(0.,q.y)*step(q.y,.028);
 float cap=step(abs(q.x),.012*(1.-(q.y-.028)/.010))*step(.028,q.y)*step(q.y,.038);
 float ring=smoothstep(.0025,0.,length(q-vec2(0.,.041))-.003);
 vec3 metal=tint(vec3(.16,.12,.07));
 c=mix(c,metal,max(cap,ring));
 float fk=f*(1.-w*.35*(.5+.5*sin(t*23.+sin(t*7.)*3.)));     // flicker in the wind
 if(body>.5){float frame=step(bw-.0018,abs(q.x))+step(q.y,.002)+step(.026,q.y);
  vec3 glass=mix(tint(vec3(.05,.06,.05)),vec3(1.,.78,.42),clamp(fk,0.,1.2)*.38*(1.-.4*abs(q.x)/bw));
  c=mix(glass,metal,clamp(frame,0.,1.));}
 float lean=w*(.0025+.0015*sin(t*5.3));
 vec2 fq=q-vec2(lean,.012);fq.x-=lean*(fq.y*60.);float fl=length(fq*vec2(1.6,1.-.25*(1.-w)));
 c+=vec3(1.,.86,.55)*fk*exp(-fl*420.)*1.4;
 float d=length((p-b-vec2(0.,.014*sc))*vec2(1.,1.15));
 c+=GOLD*fk*(.30*exp(-d*55./sc)+.08*exp(-d*14./sc));
 float fd=length((p-b)*vec2(1.,4.));c+=GOLD*fk*.14*exp(-fd*24./sc)*step(p.y,b.y+.002);
 return c;}
vec3 motes(vec3 c,vec2 p,float t,float amt,float down){
 for(int j=0;j<18;j++){float fj=float(j);float sp=.010+.018*h1(vec2(fj,7.));
  float yy=mod(t*sp+h1(vec2(fj,2.)),1.);yy=mix(yy,1.-yy,down);
  vec2 mp=vec2((h1(vec2(fj,5.))-.5)*mix(.5,.16,down)+.015*sin(t*.7+fj),.06+yy*.80);
  c+=GOLD*amt*mix(1.-yy,yy,down)*.6*exp(-length(p-mp)*560.);}
 return c;}
vec3 fin(vec3 c,vec2 uv){float a=.72*max(0.,1.-uv.y/.45);return c*(1.-.45*band(uv))*min(2.1,.9/(1.-a));}
const vec2 LP=vec2(0.,.072);                  // the lamp
const float W0=.0035;                         // base sky speed (rad/s)
float win(float t,float a,float b){return clamp((t-a)/(b-a),0.,1.);}
// s10 hook: slow wheel of stars, wind, flicker
vec3 s10(vec2 uv,float ts){vec2 p=P(uv);vec3 c=sky(p,W0*ts,.05,0.);c=pole(c,p,0.);
 c=land(c,p,.9,ts,0.);c=lamp(c,p,LP,1.3,.9,.9,ts);return fin(c,uv);}
// s11 the dua: turning sky, then the steadied flame
vec3 s11(vec2 uv,float ts){vec2 p=P(uv);
 float tr=win(ts,TA1,TB1)+win(ts,TA2,TB2);              // 0..2 turning progress
 float rot=W0*ts+.35*tr;float tl=.05+.55*smoothstep(0.,1.,tr);
 float st=.45*smoothstep(ST1,ST1+1.2,ts)+.55*smoothstep(ST2,ST2+1.4,ts);
 float w=.9*(1.-st);
 vec3 c=sky(p,rot,tl,0.);c=pole(c,p,.3*st);c=land(c,p,w,ts,0.);
 c=lamp(c,p,LP,1.3,.9+.45*st,w,ts);
 c+=GOLD*.10*st*exp(-length((p-LP-vec2(0.,.03))*vec2(.8,1.))*9.);
 return fin(c,uv);}
// s12 repeated echoes: three rings rise from the lamp
vec3 s12(vec2 uv,float ts){vec2 p=P(uv);vec3 c=sky(p,W0*ts+.7,.6,0.);c=pole(c,p,.3);c=land(c,p,.15,ts,0.);
 c=lamp(c,p,LP,1.3,1.3,.15,ts);
 for(int i=0;i<3;i++){float rt=ts-EC0-float(i)*.55;if(rt<0.)continue;
  float rr=length((p-LP-vec2(0.,.035))*vec2(1.,1.3));
  c+=GOLD*.9*exp(-abs(rr-rt*.10)*240.)*exp(-rt*1.4);}
 return fin(c,uv);}
// s13 fixed star / falling star
vec3 s13(vec2 uv,float ts){vec2 p=P(uv);
 float rot=.7+W0*ts+.04*ts;vec3 c=sky(p,rot,.6+.25*smoothstep(0.,4.,ts),0.);
 float k=smoothstep(FX0,FX0+.6,ts)*(1.-.5*smoothstep(FX0+2.,FX0+4.,ts));
 c=pole(c,p,.3+1.1*k);
 // a star leaves its circle and falls away
 float u=clamp((ts-DV0)/1.6,0.,1.);
 if(u>0.&&u<1.){vec2 s0=PS+vec2(.16,-.05);vec2 dir=normalize(vec2(.9,-1.2));
  for(int j=0;j<16;j++){float uu=max(0.,u-float(j)*.012);vec2 sp=s0+dir*(.38*uu*uu)+vec2(.06*uu,0.);
   float d=length(p-sp);float fade=(1.-u)*(1.-float(j)/16.);
   c+=vec3(1.,.9,.7)*fade*(j==0?(exp(-d*500.)*2.+.2*exp(-d*80.)):exp(-d*900.)*.9);}}
 c=land(c,p,.2,ts,0.);c=lamp(c,p,LP,1.3,1.25,.2,ts);
 return fin(c,uv);}
// s14 hard gust: flame bends low but stays lit
vec3 s14(vec2 uv,float ts){vec2 p=P(uv);float g=smoothstep(0.,.6,ts)*(1.-.4*smoothstep(1.8,2.8,ts));
 vec3 c=sky(p,.9+W0*ts,.6,0.);c=pole(c,p,.4);c=land(c,p,.6+1.4*g,ts,0.);
 c=lamp(c,p,LP,1.3,1.05,1.+.9*g,ts);return fin(c,uv);}
// s15 mercy descending onto the lamp
vec3 s15(vec2 uv,float ts){vec2 p=P(uv);float k=smoothstep(MC0,MC0+2.,ts);
 vec3 c=sky(p,1.+W0*ts,.5,0.);c=pole(c,p,.4);
 float col=exp(-abs(p.x)*mix(60.,22.,k))*smoothstep(LP.y,LP.y+.1,p.y);
 float h=clamp((ts-MC0)/2.2,0.,1.);float top=mix(1.1,LP.y+.03,1.-h);  // column grows downward
 c+=GOLD*.22*k*col*smoothstep(top-.0,top+.15,p.y+.15*h)*(1.-.6*band(uv));
 c=motes(c,p,ts,.5*k,1.);
 c=land(c,p,.4*(1.-k),ts,0.);
 c=lamp(c,p,LP,1.3,1.1+.5*k,.4*(1.-k),ts);
 c+=GOLD*.16*k*exp(-length((p-LP)*vec2(.6,2.5))*7.);
 return fin(c,uv);}
// s16 / s18 dawn behind the ridge, the flame steady
vec3 s16(vec2 uv,float ts){vec2 p=P(uv);float k=smoothstep(0.,10.,ts);
 vec3 c=sky(p,1.2+W0*.5*ts,.3,.3+.4*k);c=pole(c,p,.2*(1.-k));
 c=land(c,p,.05,ts,.3+.4*k);c=lamp(c,p,LP,1.3,1.2,0.,ts);
 c=motes(c,p,ts,.25+.25*smoothstep(0.,5.,ts),0.);
 return fin(c,uv);}
vec3 theme(int s,vec2 uv,float ts){if(s==10)return s10(uv,ts);if(s==11)return s11(uv,ts);if(s==12)return s12(uv,ts);
 if(s==13)return s13(uv,ts);if(s==14)return s14(uv,ts);if(s==15)return s15(uv,ts);
 if(s==18)return s16(uv,ts+5.);return s16(uv,ts);}
