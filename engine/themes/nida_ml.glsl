const float V=1.; // visual variant: 0 = English, 1 = Malayalam (mirrored, emerald night, niche set wider/lower)
// Theme "nida" (Qur'an 19:3-9, Zakariyya's private call: "When he called to his Lord a private call" ... "It is easy for
// Me, for I created you before, while you were nothing"). Setting from 3:38-39 (he was standing in prayer in the
// mihrab when the answer came). No people or creatures: a stone prayer niche at night with one small oil lamp.
// order in the reel: 10 hook: the niche in the dark, one low lamp, stillness
//                    11 19:3: NEW motion "the private call" - a hair-thin, wavering thread of light rises from the
//                       lamp, slow and faint (a quiet call), up through the arch
//                    12 19:4: NEW motion "white spreading" - pale flecks catch across the stone from the top of the
//                       niche downward like a flame taking hold (the head filled with white); the lamp burns low
//                    13 Ibn Kathir "You have always answered me": NEW motion "answered before" - small lamps light
//                       one by one along the arch, bottom-left up and round to bottom-right
//                    14 19:7: light pours down into the niche; NEW motion "the dry twig" - a bare twig beside the lamp
//                       puts out green-gold leaves on "Yahya" (the barren made fruitful)
//                    15 19:9: NEW motion "from nothing" - everything sinks to black, then scattered sparks gather from
//                       nowhere into one bright new flame on "I created you"
// (nida_ml: Malayalam variant - mirrored, emerald night, wider/lower niche; motions retimed to the narration)
//                    16 reflection + CTA + end card: the niche filled with warm first light, all lamps lit, motes
float band(vec2 uv){return smoothstep(.17,.22,uv.y)*(1.-smoothstep(.40,.46,uv.y));} // caption zone
vec2 P(vec2 uv){float asp=R.x/R.y;vec2 p=vec2((uv.x-.5)*asp,uv.y);p.x*=mix(1.,-1.,V);return p;}
float FY(){return mix(.105,.095,V);}   // floor line
float NW(){return mix(.150,.165,V);}   // niche half-width
float SY(){return mix(.600,.580,V);}   // spring line of the arch
// signed-ish inside test for a pointed arch: returns >0 inside
float niche(vec2 p,float w,float sy){
 if(p.y<FY())return -1.;
 if(p.y<sy)return w-abs(p.x);
 // pointed arch: two circles of radius r centred at +-(r-w) on the spring line
 float r=w*1.7;float cx=r-w;
 float d=r-length(vec2(abs(p.x)+cx,p.y-sy));
 return d*step(abs(p.x),w);}
vec2 LAMP(){return vec2(0.,FY()+.018);}
// point k (0..1) along the arch outline, from bottom-left, up and round to bottom-right
vec2 archPt(float k){float w=NW()+.012,sy=SY();float r=w*1.7,cx=r-w;
 float a0=acos(cx/r);                // angle where the arc meets the vertical side
 float L1=sy-FY()-.03, L2=r*(3.14159*.5-(3.14159*.5-a0))*0.+r*(asin(1.)-acos(cx/r)+0.);
 float side=L1, arc=r*(1.5708-(1.5708-a0))*0.+r*(a0- acos(1.))*0.;
 // parametrise simply: first third up the left side, middle third round the arch, last third down the right side
 if(k<.3){return vec2(-w,FY()+.03+(sy-FY()-.03)*(k/.3));}
 if(k>.7){return vec2(w,FY()+.03+(sy-FY()-.03)*((1.-k)/.3));}
 float u=(k-.3)/.4;                  // 0..1 over the arch
 float ang=mix(3.14159-0.,0.,u);
 // left arc: centre (cx, sy) radius r from angle pi (point -w) up to the apex; right arc mirrored
 float apexA=acos(cx/r);
 if(u<.5){float t=u/.5;float A=mix(3.14159,3.14159-apexA,t);return vec2(cx+r*cos(A),sy+r*sin(A));}
 float t=(u-.5)/.5;float A=mix(apexA,0.,t);return vec2(-cx+r*cos(A),sy+r*sin(A));}
vec3 stoneC(vec2 p){vec3 s=mix(vec3(.030,.042,.036),vec3(.020,.050,.034),V);
 // ashlar blocks
 vec2 b=vec2(p.x*9.+.5*step(.5,fract(p.y*14.*.5)),p.y*14.);
 vec2 f=fract(b);float seam=min(min(f.x,1.-f.x)*2.2,min(f.y,1.-f.y));
 s*=1.15+.40*h1(floor(b))+.15*fbm(p*50.);
 s*=1.-.45*exp(-seam*40.);
 return s;}
float flick(float ts){return .85+.10*sin(T*7.3)+.06*sin(T*13.1+1.)+.04*n2(vec2(T*5.,1.));}
vec3 lampC(vec3 c,vec2 p,float amt){
 vec2 L=LAMP();vec2 q=p-L;
 // vessel: a small dark bowl
 float bowl=step(abs(q.x),.022-.6*max(0.,-q.y))*step(-.014,q.y)*step(q.y,0.);
 c=mix(c,vec3(.05,.04,.025)+GOLD*.10*amt,bowl);
 // flame: a teardrop above the spout
 vec2 fq=(q-vec2(0.,.016))*vec2(1.,.55);
 float fl=exp(-length(fq)*mix(260.,140.,amt))*amt*flick(0.);
 c+=GOLD*(1.8*fl);
 c+=GOLD*amt*(.30*exp(-length(q)*16.)+.12*exp(-length(q)*4.));
 return c;}
vec3 room(vec2 p,float glow,float dawn){
 float n=niche(p,NW(),SY());
 vec3 c=stoneC(p);
 if(p.y<FY()){ // floor
  c=mix(vec3(.018,.024,.020),vec3(.012,.030,.020),V)*(.8+.4*fbm(p*vec2(20.,70.)));
  c+=GOLD*.20*glow*exp(-length((p-LAMP())*vec2(1.,3.))*9.);}
 else if(n>0.){ // recess: darker, warmed by the lamp from below
  c*=.55;
  c+=GOLD*.16*glow*exp(-length((p-LAMP())*vec2(1.4,.8))*5.);
  c+=GOLD*.30*dawn*smoothstep(FY(),SY()+.25,p.y);}
 else{
  c*=1.+1.5*dawn;
  c+=GOLD*.05*glow*exp(-length(p-LAMP())*4.);}
 // gold trim on the arch edge
 float edge=exp(-abs(n)*420.)*step(FY(),p.y);
 c+=GOLD*edge*(.10+.25*glow+.5*dawn);
 return c;}
// 11: the thread of the private call
vec3 thread(vec3 c,vec2 p,float ts,float t0,float amt){
 if(amt<=0.)return c;
 float head=FY()+.03+max(0.,ts-t0)*.07;
 float y=p.y;if(y<LAMP().y+.02)return c;
 float x=.006*sin(y*34.-T*1.6)+.004*sin(y*71.+T*.9);
 float d=abs(p.x-x);
 float on=smoothstep(head,head-.10,y)*smoothstep(LAMP().y+.02,LAMP().y+.06,y);
 float fadeUp=exp(-(y-FY())*1.6);
 c+=GOLD*amt*on*fadeUp*(.9*exp(-d*1400.)+.12*exp(-d*160.));
 // the head: a soft spark travelling up
 c+=GOLD*amt*.9*exp(-length(p-vec2(.006*sin(head*34.-T*1.6),head))*300.)*step(head,1.05);
 return c;}
// 12: pale flecks catching across the stone from the top down
vec3 white(vec3 c,vec2 p,float ts,float t0,float t1){
 float s=smoothstep(t0,t1,ts);if(s<=0.)return c;
 float front=mix(1.05,FY()+.05,s);
 float edge=smoothstep(front-.03,front+.06,p.y+.05*fbm(p*8.+T*.1));
 float f=fbm(p*vec2(70.,90.)+vec2(0.,T*.05));
 float fleck=smoothstep(.62,.72,f)*edge;
 vec3 pale=vec3(.80,.78,.70);
 c=mix(c,c+pale*.22,fleck);
 c+=vec3(.9,.85,.7)*.35*exp(-abs(p.y-front)*60.)*smoothstep(.55,.75,f)*(1.-s*.7);   // the burning edge
 return c;}
// 13: small lamps along the arch, lit one by one
vec3 lamps(vec3 c,vec2 p,float ts,float t0,float dt,float all){
 for(int k=0;k<13;k++){float fk=float(k)/12.;
  vec2 q=archPt(fk);
  float on=max(all,smoothstep(t0+float(k)*dt,t0+float(k)*dt+.25,ts));
  if(on<=0.)continue;
  float d=length(p-q);
  c+=GOLD*on*(1.6*exp(-d*240.)+.30*exp(-d*45.))*(.9+.1*sin(T*3.+float(k)));}
 return c;}
// 14: the dry twig beside the lamp, leafing out on t0
vec3 twig(vec3 c,vec2 p,float ts,float t0,float base){
 vec2 o=vec2(.105,FY()-.004);
 vec2 q=p-o;
 float h=.075;
 // stem with a slight lean
 float sx=.010*sin(q.y*30.)+q.y*.12;
 float stem=exp(-abs(q.x-sx)*420.)*step(0.,q.y)*step(q.y,h);
 // two side branches
 float b1=exp(-abs((q.x-sx)-(q.y-.035)*.9)*520.)*step(.035,q.y)*step(q.y,.068);
 float b2=exp(-abs((q.x-sx)+(q.y-.050)*.8)*520.)*step(.050,q.y)*step(q.y,.080);
 float tw=clamp(stem+b1+b2,0.,1.);
 c=mix(c,vec3(.16,.12,.07)*(.7+.8*base)+GOLD*.16,tw*.95);
 // leaves at the tips and nodes
 vec2 L[6];L[0]=vec2(sx+.0,h);L[1]=vec2(.0335*0.+.0295+.003,.068);L[2]=vec2(-.024+.011,.080);
 L[3]=vec2(.010,.050);L[4]=vec2(-.002,.030);L[5]=vec2(.026,.058);
 for(int k=0;k<6;k++){float g=smoothstep(t0+float(k)*.18,t0+float(k)*.18+.7,ts);if(g<=0.)continue;
  vec2 lq=q-L[k];float ang=float(k)*1.1+.6;
  lq=mat2(cos(ang),-sin(ang),sin(ang),cos(ang))*lq;
  float r=.016*g;
  float leaf=smoothstep(r,r*.7,length(lq*vec2(1.,2.2)));
  vec3 lc=mix(vec3(.25,.55,.25),GOLD,.45)*(.7+.3*sin(T*2.+float(k)));
  c=mix(c,lc,leaf);
  c+=GOLD*.25*g*exp(-length(lq)*120.)*(1.-smoothstep(t0+1.5,t0+4.,ts)*.6);}
 return c;}
// 14: light pouring down from above into the niche
vec3 pour(vec3 c,vec2 p,float amt){
 if(amt<=0.)return c;
 float w=NW()*(.35+.65*(1.-p.y));
 float cone=smoothstep(w,w*.4,abs(p.x))*step(FY(),p.y);
 float rays=.6+.4*sin(atan(p.x,1.2-p.y)*60.+T*.6);
 c+=GOLD*amt*.20*cone*rays*smoothstep(.05,.9,p.y+.2);
 return c;}
// 15: sparks gathering from nothing into a new flame
vec3 gather(vec3 c,vec2 p,float ts,float g0,float g1){
 float a=smoothstep(g0,g1,ts);
 vec2 L=LAMP()+vec2(0.,.03);
 for(int j=0;j<26;j++){float fj=float(j);
  vec2 s=vec2((h1(vec2(fj,1.))-.5)*.55,.04+h1(vec2(fj,2.))*.95);
  float e=a*a*(3.-2.*a);
  vec2 sp=mix(s,L,e)+vec2(.01*sin(ts*2.+fj),0.)*(1.-e);
  float on=smoothstep(g0-1.2,g0-.2,ts)*(1.-smoothstep(g1-.1,g1+.3,ts));
  c+=GOLD*on*(1.2*exp(-length(p-sp)*700.));}
 float born=smoothstep(g1-.15,g1+.5,ts);
 float d=length(p-L);
 c+=GOLD*born*(1.6*exp(-d*180.)+.35*exp(-d*25.)+.08*exp(-d*5.))*(1.-.4*smoothstep(g1+1.5,g1+5.,ts));
 return c;}
vec3 motes(vec3 c,vec2 p,float ts,float amt){
 if(amt<=0.)return c;
 for(int j=0;j<14;j++){float fj=float(j);float sp=.02+.025*h1(vec2(fj,7.));
  float yy=mod(ts*sp+h1(vec2(fj,2.)),1.);
  vec2 mp=vec2((h1(vec2(fj,5.))-.5)*.45+.02*sin(ts*.7+fj),FY()+yy*.85);
  c+=GOLD*amt*(1.-yy)*.7*exp(-length(p-mp)*520.);}
 return c;}
vec3 fin(vec3 c,vec2 uv){return c*(1.-.42*band(uv));}
// timings (seconds into each scene), set from the narration
const float C0=2.2;                 // s11: thread starts with "he called"
const float W0=3.5,W1=5.8;          // s12: white spreads over "my head has filled with white"
const float K0=1.9,KD=0.15;          // s13: lamps on "You have always answered me"
const float Y0=2.0;                 // s14: twig leafs on "Yahya"
const float G0=4.6,G1=6.3;          // s15: sparks gather on "I created you"
vec3 s10(vec2 uv,float ts){vec2 p=P(uv);vec3 c=room(p,.55,0.);c=lampC(c,p,.6);return fin(c,uv);}
vec3 s11(vec2 uv,float ts){vec2 p=P(uv);vec3 c=room(p,.6,0.);c=lampC(c,p,.65);
 c=thread(c,p,ts,C0,smoothstep(C0-.3,C0+.5,ts));return fin(c,uv);}
vec3 s12(vec2 uv,float ts){vec2 p=P(uv);float low=1.-.35*smoothstep(W0,W1,ts);
 vec3 c=room(p,.55*low,0.);c=white(c,p,ts,W0,W1);c=lampC(c,p,.6*low);
 c=thread(c,p,ts+20.,0.,.35);return fin(c,uv);}
vec3 s13(vec2 uv,float ts){vec2 p=P(uv);float up=smoothstep(K0,K0+3.,ts);
 vec3 c=room(p,.45+.3*up,0.);c=white(c,p,99.,0.,1.);c=lamps(c,p,ts,K0,KD,0.);c=lampC(c,p,.45+.3*up);return fin(c,uv);}
vec3 s14(vec2 uv,float ts){vec2 p=P(uv);float pa=smoothstep(.5,3.,ts);
 vec3 c=room(p,.8,0.);c=pour(c,p,pa);c=lamps(c,p,ts,0.,0.,1.);c=twig(c,p,ts,Y0,pa);c=lampC(c,p,.85);return fin(c,uv);}
vec3 s15(vec2 uv,float ts){vec2 p=P(uv);float dk=smoothstep(.4,2.,ts)*(1.-smoothstep(G1,G1+2.5,ts)*.8);
 vec3 c=room(p,.8,0.);c=lamps(c,p,ts,0.,0.,1.);c=twig(c,p,99.,0.,1.);c=lampC(c,p,.85*(1.-smoothstep(G0-1.,G0,ts)*(1.-smoothstep(G1,G1+.5,ts))));
 c*=1.-.88*dk;c=gather(c,p,ts,G0,G1);return fin(c,uv);}
vec3 s16(vec2 uv,float ts){vec2 p=P(uv);float dawn=.08+.35*smoothstep(0.,16.,ts);
 vec3 c=room(p,1.,dawn);c=lamps(c,p,ts,0.,0.,1.);c=twig(c,p,99.,0.,1.);c=thread(c,p,ts+20.,0.,.4);
 c=lampC(c,p,1.);c=motes(c,p,ts,.35+.35*smoothstep(0.,6.,ts));return fin(c,uv);}
vec3 theme(int s,vec2 uv,float ts){if(s==17)return s16(uv,ts+20.);if(s==10)return s10(uv,ts);if(s==11)return s11(uv,ts);if(s==12)return s12(uv,ts);if(s==13)return s13(uv,ts);if(s==14)return s14(uv,ts);if(s==15)return s15(uv,ts);return s16(uv,ts);}
