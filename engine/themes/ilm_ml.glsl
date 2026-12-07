const float V=1.; // visual variant: 0 = English, 1 = Malayalam (mirrored, emerald night, book set lower/wider)
// Theme "ilm" (Qur'an 20:114: "do not hasten with [recitation of] the Qur'an before its revelation is completed to you,
// and say, 'My Lord, increase me in knowledge.'"). No people or creatures: an open book on a wooden stand (rihal) by a
// small oil lamp, under a high window of night sky.
// order in the reel: 10 hook: the book in the dark, three lines written, lamp low
//                    11 Ibn Kathir (he would repeat each verse with Jibril, eager to memorise): NEW motion "racing
//                       light" - a fast rain of gold streaks falls from the window onto the pages, the lines flicker
//                    12 20:114: NEW motion "slow down" - the streaks ease to a calm, steady fall ("do not hasten"),
//                       then on "increase me in knowledge" a new line writes itself, right to left
//                    13 al-Sa'di (asked for more): NEW motion "line by line" - fresh lines of light write themselves
//                       onto both pages one after another, right to left like Arabic script, each with a gold shimmer
//                    14 Ibn 'Uyaynah (he never stopped increasing until Allah took him): NEW motion "rising lines" -
//                       lines lift off the full pages and climb in a soft column to the window, turning into stars
//                    15 the dua + CTA: first light in the window, the lamp at full glow, motes rising
//                    16 end card: the same, calmer
// (ilm_ml: Malayalam variant - mirrored, emerald night, book set lower/wider; motions retimed to the narration)
float band(vec2 uv){return smoothstep(.17,.22,uv.y)*(1.-smoothstep(.40,.46,uv.y));} // caption zone
vec2 P(vec2 uv){float asp=R.x/R.y;vec2 p=vec2((uv.x-.5)*asp,uv.y);p.x*=mix(1.,-1.,V);return p;}
float TY(){return mix(.505,.490,V);}   // table top
float BW(){return mix(.125,.135,V);}   // half-width of the open book
float BB(){return TY()+.075;}          // page bottom at the spine
float BH(){return .115;}               // page height
vec2 LMP(){return vec2(.185,TY()+.012);}
// the window: a tall pointed arch high on the wall
float win(vec2 p){vec2 q=p-vec2(0.,.80);float w=.085;
 if(q.y<-.10)return -1.;
 if(q.y<.0)return w-abs(q.x);
 float r=w*1.7,cx=r-w;return (r-length(vec2(abs(q.x)+cx,q.y)))*step(abs(q.x),w);}
vec3 wall(vec2 p,float dawn){
 vec3 c=mix(vec3(.022,.040,.034),vec3(.014,.046,.032),V);
 c*=.85+.30*fbm(p*vec2(6.,9.))+.10*fbm(p*60.);
 float w=win(p);
 if(w>0.){vec3 sky=mix(vec3(.012,.035,.040),vec3(.01,.05,.035),V);
  sky=mix(sky,vec3(.20,.17,.10),dawn*smoothstep(.95,.70,p.y));
  sky+=stars(p*1.3+vec2(T*.002,0.),90.)*vec3(1.,.95,.85)*(1.-dawn*.7);c=sky;}
 c+=GOLD*exp(-abs(w)*500.)*step(.70,p.y)*(.10+.25*dawn);
 if(p.y<TY()){ // table front
  c=vec3(.050,.034,.020)*(.75+.5*fbm(p*vec2(4.,60.)));
  c*=1.-.6*smoothstep(TY()-.01,TY()-.12,p.y);}
 c+=GOLD*.9*exp(-abs(p.y-TY())*700.)*smoothstep(.30,.0,abs(p.x));  // table edge catching light
 return c;}
// page geometry: returns (u across the page 0 spine..1 outer edge, v down from the top 0..1); outside -> negative
vec2 page(vec2 p){float ax=abs(p.x);float k=ax/BW();
 float bot=BB()+.018*k-.006*k*k, top=bot+BH()+.010*k;
 if(ax>BW()||p.y<bot||p.y>top)return vec2(-1.);
 return vec2(k,(top-p.y)/(top-bot));}
// rows of script: row r (0..8) on a side; written amount w (0..1, right to left in reading order)
float row(vec2 pg,float side,float r,float w){
 float y=.12+r*.095;float d=abs(pg.y-y);
 if(d>.03)return 0.;
 // reading direction right to left across the whole spread: right page first (outer->spine), then left (spine->outer)
 float x=side>0.?1.-pg.x:pg.x;               // 0 at the start of the line on that page
 float m=step(.10,pg.x)*step(pg.x,.90);       // margins
 float words=step(.28,n2(vec2(pg.x*22.+r*7.+side*3.,r)));
 float ink=smoothstep(.022,.008,d)*m*words;
 return ink*step(x,w*1.02);}
vec3 book(vec3 c,vec2 p,float glow,float rowsR,float rowsL,float flick){
 // the rihal: two crossed slats under the book
 vec2 q=p-vec2(0.,TY());
 float s1=abs(q.y-(q.x+.10)*.62),s2=abs(q.y-(-q.x+.10)*.62);
 float leg=min(s1,s2);float on=step(0.,q.y)*step(q.y,.080)*step(abs(q.x),.115);
 c=mix(c,vec3(.10,.065,.035)*(.8+.6*glow),smoothstep(.007,.004,leg)*on);
 vec2 pg=page(p);
 if(pg.x>=0.){
  float side=sign(p.x+1e-5)*mix(1.,-1.,V);
  vec3 parch=vec3(.30,.25,.17)*(.85+.25*fbm(p*90.));
  parch*=.35+.75*glow;
  parch*=1.-.35*exp(-pg.x*14.);                       // shade at the spine
  float lit=exp(-length(p-LMP())*5.);parch+=GOLD*.18*lit*glow;
  c=parch;
  // written lines: full rows plus a partly written one
  float ink=0.;
  float nR=side>0.?rowsR:rowsL;
  for(int r=0;r<8;r++){float fr=float(r);float w=clamp(nR-fr,0.,1.);if(w<=0.)break;
   float i=row(pg,side,fr,w);
   // the pen tip: a bright gold point at the end of the line being written
   ink=max(ink,i);
   if(w<1.){float x=side>0.?1.-w:w;float y=.12+fr*.095;
    vec2 tip=vec2(x,y);float d=length((pg-tip)*vec2(BW()*1.,BH()));
    c+=GOLD*1.8*exp(-d*900.);}
  }
  vec3 inkC=mix(vec3(.10,.07,.04),GOLD*1.3,.55+.25*flick);
  c=mix(c,inkC,ink*.9);
  c+=GOLD*.25*ink*flick;
  // page edge
  c+=GOLD*.20*exp(-(1.-pg.x)*60.)*glow;
 }
 return c;}
float flk(){return .85+.10*sin(T*7.3)+.06*sin(T*13.1+1.)+.04*n2(vec2(T*5.,1.));}
vec3 lamp(vec3 c,vec2 p,float amt){
 vec2 q=p-LMP();
 float bowl=step(abs(q.x),.024-.7*max(0.,-q.y))*step(-.014,q.y)*step(q.y,0.);
 c=mix(c,vec3(.06,.045,.025)+GOLD*.10*amt,bowl);
 vec2 fq=(q-vec2(-.012*mix(1.,-1.,V)*0.,.017))*vec2(1.,.55);
 c+=GOLD*1.8*exp(-length(fq)*mix(260.,140.,amt))*amt*flk();
 c+=GOLD*amt*(.30*exp(-length(q)*16.)+.10*exp(-length(q)*4.));
 return c;}
// 11/12: streaks of light falling from the window to the book. speed: 1 fast .. 0 calm
vec3 fall(vec3 c,vec2 p,float ts,float amt,float speed){
 if(amt<=0.)return c;
 float top=.72,bot=BB()+BH()*.5;
 if(p.y<bot||p.y>top+.02)return c;
 for(int j=0;j<18;j++){float fj=float(j);
  float x=(h1(vec2(fj,3.))-.5)*.15;
  float v=mix(.05,.55,speed)*(.8+.4*h1(vec2(fj,4.)));
  float ph=fract(h1(vec2(fj,5.))+ts*v/(top-bot));
  float y=mix(top,bot,ph);
  float len=mix(.006,.050,speed);
  float dy=p.y-y;float inS=smoothstep(0.,.004,dy)*smoothstep(len,0.,dy);
  float dx=abs(p.x-x);
  c+=GOLD*amt*inS*exp(-dx*mix(900.,1500.,speed))*mix(.9,1.3,speed)*smoothstep(bot,bot+.04,y);}
 // soft shaft of light from the window
 float sh=smoothstep(.10,.0,abs(p.x))*smoothstep(bot,top,p.y);
 c+=GOLD*amt*.05*sh;
 return c;}
// 14: lines lifting off the pages and climbing to the window, becoming stars
vec3 rise(vec3 c,vec2 p,float ts,float amt){
 if(amt<=0.)return c;
 for(int j=0;j<16;j++){float fj=float(j);
  float st=h1(vec2(fj,9.))*6.;float age=ts-st*.6;if(age<0.)continue;
  float ph=fract(age*.11+h1(vec2(fj,8.)));
  float y=mix(BB()+BH()*.7,.86,ph);
  float x=(h1(vec2(fj,7.))-.5)*.20*(1.-ph)+.01*sin(ts*1.3+fj);
  float w=mix(.030,.004,ph);
  vec2 d=p-vec2(x,y);
  float ln=smoothstep(w,w*.4,abs(d.x))*exp(-abs(d.y)*mix(900.,500.,ph));
  float star=exp(-length(d)*mix(400.,900.,ph))*ph;
  c+=GOLD*amt*(1.-ph*.5)*(.8*ln+.9*star);}
 float col=smoothstep(.12,.0,abs(p.x))*smoothstep(BB()+BH(),.80,p.y)*(1.-smoothstep(.80,.86,p.y));
 c+=GOLD*amt*.04*col;
 return c;}
vec3 motes(vec3 c,vec2 p,float ts,float amt){
 if(amt<=0.)return c;
 for(int j=0;j<14;j++){float fj=float(j);float sp=.015+.02*h1(vec2(fj,7.));
  float yy=mod(ts*sp+h1(vec2(fj,2.)),1.);
  vec2 mp=vec2((h1(vec2(fj,5.))-.5)*.45+.02*sin(ts*.7+fj),TY()+yy*.45);
  c+=GOLD*amt*(1.-yy)*.7*exp(-length(p-mp)*520.);}
 return c;}
vec3 fin(vec3 c,vec2 uv){return c*(1.-.45*band(uv));}
// timings (seconds into each scene), set from the narration
const float I0=3.5;            // s12: streaks slow by "before its revelation is completed"
const float N0=5.2,ND=1.6;     // s12: one new line on "increase me in knowledge"
const float L0=3.5,LD=.55;     // s13: lines write one after another from "ask for more"
vec3 s10(vec2 uv,float ts){vec2 p=P(uv);vec3 c=wall(p,0.);c=book(c,p,.45,2.,1.,0.);c=lamp(c,p,.55);return fin(c,uv);}
vec3 s11(vec2 uv,float ts){vec2 p=P(uv);vec3 c=wall(p,0.);float f=.5+.5*sin(ts*11.)*sin(ts*7.3);
 c=book(c,p,.55,2.,1.,f*smoothstep(.5,1.5,ts));c=fall(c,p,ts,smoothstep(.2,1.,ts),1.);c=lamp(c,p,.65);return fin(c,uv);}
vec3 s12(vec2 uv,float ts){vec2 p=P(uv);vec3 c=wall(p,0.);float sp=1.-smoothstep(1.,I0,ts);
 float n=2.+smoothstep(N0,N0+ND,ts);
 c=book(c,p,.6,n,1.,.2);c=fall(c,p,ts+20.,1.,sp);c=lamp(c,p,.7);return fin(c,uv);}
vec3 s13(vec2 uv,float ts){vec2 p=P(uv);vec3 c=wall(p,0.);
 float k=max(0.,(ts-L0)/LD);           // lines written so far (spread over both pages)
 float nR=3.+min(k,5.),nL=1.+clamp(k-5.,0.,7.);
 float g=.6+.25*smoothstep(L0,L0+4.,ts);
 c=book(c,p,g,nR,nL,.3);c=fall(c,p,ts+40.,.7,0.);c=lamp(c,p,.7+.2*smoothstep(L0,L0+4.,ts));return fin(c,uv);}
vec3 s14(vec2 uv,float ts){vec2 p=P(uv);vec3 c=wall(p,.08*smoothstep(0.,8.,ts));
 c=book(c,p,.85,8.,8.,.4);c=rise(c,p,ts,smoothstep(.3,2.,ts));c=lamp(c,p,.9);return fin(c,uv);}
vec3 s15(vec2 uv,float ts){vec2 p=P(uv);float dawn=.10+.40*smoothstep(0.,14.,ts);vec3 c=wall(p,dawn);
 c=book(c,p,1.,8.,8.,.5);c=rise(c,p,ts+30.,.4);c=lamp(c,p,1.);c=motes(c,p,ts,.3+.4*smoothstep(0.,6.,ts));return fin(c,uv);}
vec3 theme(int s,vec2 uv,float ts){if(s==16)return s15(uv,ts+20.);if(s==10)return s10(uv,ts);if(s==11)return s11(uv,ts);if(s==12)return s12(uv,ts);if(s==13)return s13(uv,ts);if(s==14)return s14(uv,ts);return s15(uv,ts);}
