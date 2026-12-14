const float V=1.; // visual variant: 0 = English, 1 = Malayalam (mirrored, emerald tint, valley lower)
// Theme "bayt" for Ibrahim and Isma'il raising the House (Qur'an 2:127, Sahih al-Bukhari 3364). No people: a night
// valley between dark mountains and the House itself rising stone by stone. Symbols only.
// order in the reel: 10 hook "Ibrahim built the House of Allah": NEW motion "foundation trace" - on a raised hillock
//                       in the dark valley the outline of the foundations draws itself in gold
//                    11 "Isma'il brought the stones, Ibrahim was building": NEW motion "handed stones" - glowing
//                       stones arc one by one from a pile to the wall and the courses rise
//                    12 "when the walls rose high ... a stone, he stood on it": the walls keep rising; one stone
//                       at the foot of the wall lights up brighter than the rest
//                    13 dua "Our Lord, accept from us": NEW motion "circling lights" - two lights go round the
//                       finished House on the ground, leaving trails; faint sparks rise to the brightening stars
//                    14 Wuhayb wept: slow drops of light fall towards the House, each leaving a ring on the ground
//                    15 "after every good deed, ask": a small stone of light in the foreground, pulsing, with
//                       its own sparks rising
//                    16/18 CTA + end card: dawn over the valley, the House at rest, rising motes
float band(vec2 uv){return smoothstep(.17,.22,uv.y)*(1.-smoothstep(.40,.46,uv.y));} // caption zone
vec2 P(vec2 uv){float asp=R.x/R.y;vec2 p=vec2((uv.x-.5)*asp,uv.y);p.x*=mix(1.,-1.,V);return p;}
float G(){return mix(.052,.046,V);}           // valley floor (the House stands on it)
// timings (seconds into each scene), from the Malayalam narration
const float ST0=2.4,ST1=5.0;                  // s11: stones handed from ST0, courses up to ~45% by ST1
const float MQ=2.6;                           // s12: the standing stone lights up
const float DU0=3.4;                          // s13: "Our Lord, accept" - the lights begin to circle
const float TR0=3.2;                          // s14: "wept" - drops of light begin
const float GD0=5.6,GD1=6.6;                  // s15: "after every good deed" - small stone, then its pulse
const float HW=.190,HD=.070,HH=.098;          // House: front width, side depth, full height
vec3 tint(vec3 c){return mix(c,c*vec3(.82,1.08,.95),V);}
float ridge(float x,float k){return G()+.05+.06*k+.05*fbm(vec2(x*(2.5+k),k*7.))-.02*k;}
vec3 world(vec2 p,float dawn,float starAmp){
 float y=max(0.,p.y-G());
 vec3 c=tint(vec3(.006,.024,.026))*(1.+1.2*exp(-y*4.));
 c=mix(c,mix(vec3(.50,.33,.14),vec3(.03,.08,.07),smoothstep(0.,.45,y)),dawn);
 // stars
 vec2 q=p*95.;vec2 g=floor(q),f=fract(q)-.5;float r=h1(g);
 float s=step(r,.03)*smoothstep(.13,0.,length(f))*(.65+.35*sin(T*1.6+r*90.))*1.3;
 vec2 q2=p*170.+3.;vec2 g2=floor(q2),f2=fract(q2)-.5;s+=step(h1(g2),.025)*smoothstep(.1,0.,length(f2))*.5;
 c+=vec3(1.,.95,.85)*s*starAmp*(1.-dawn*.85);
 // two ranges of mountains around the valley
 for(int k=1;k>=0;k--){float fk=float(k);float h=ridge(p.x+fk*.3,fk);
  if(p.y<h){c=tint(vec3(.010,.022,.020))*(1.+.25*fk)*(1.+.4*fbm(p*vec2(30.,40.)))+dawn*vec3(.05,.03,.01)*(1.-fk*.5);
   c+=GOLD*.05*exp(-(h-p.y)*120.)*(1.-fk*.4);}}
 // valley floor
 if(p.y<G()){float d=G()-p.y;c=tint(vec3(.024,.036,.030))*(1.+.4*fbm(p*vec2(25.,70.)))*(1.-d*2.);c+=GOLD*.05*exp(-d*60.)+dawn*vec3(.04,.025,.01);}
 return c;}
// the House: h = built height 0..1 (fraction of HH); returns color, writes coverage into m
vec3 house(vec3 c,vec2 p,float h,float t,out float m){
 m=0.;if(h<=.001)return c;
 vec2 o=vec2(-HW*.5-HD*.25,G());              // front face lower-left corner
 float top=o.y+HH*h;
 // front face
 vec2 q=p-o;
 float front=step(0.,q.x)*step(q.x,HW)*step(0.,q.y)*step(p.y,top);
 // side face (parallelogram to the right, rising .022 over its depth)
 float sx=q.x-HW;float lift=.030*sx/HD;
 float side=step(0.,sx)*step(sx,HD)*step(lift,q.y)*step(p.y,top+lift);
 m=max(front,side);
 if(m<.5)return c;
 // stone courses and blocks
 float ch=HH/10.;float row=floor(q.y/ch);
 float u=(front>.5?q.x:HW+sx*1.4)/.034+.5*mod(row,2.);
 float vy=fract((front>.5?q.y:q.y-lift)/ch);
 float mort=max(smoothstep(.10,0.,vy),smoothstep(.10,0.,abs(fract(u)-.5)*2.-.9+.1));
 float id=h1(vec2(floor(u),row));
 vec3 st=tint(vec3(.115,.108,.090))*(.75+.5*id)*(front>.5?1.:.55);
 st*=1.-.45*mort;
 st+=GOLD*.10*mort*(front>.5?1.:.5);
 // the freshly placed top course glows
 float fresh=smoothstep(ch*1.2,0.,top+(side>.5?lift:0.)-p.y)*step(h,.999);
 st+=GOLD*.55*fresh*(.7+.3*sin(t*3.+id*20.));
 // finished: a soft band of gold near the top, rim light
 st+=GOLD*.28*step(.999,h)*smoothstep(.006,0.,abs((front>.5?q.y:q.y-lift)-HH*.78))*smoothstep(.0,.002,1.);
 st+=GOLD*.20*smoothstep(.004,0.,abs(top+(side>.5?lift:0.)-p.y));
 return st*2.4;} // x2.4: the page's bottom shade darkens this zone
vec3 halo(vec3 c,vec2 p,float a){vec2 q=p-vec2(0.,G()+HH*.5);c+=GOLD*a*(.40*exp(-length(q*vec2(1.,1.6))*12.)+.06*exp(-length(q)*3.));return c;}
// hillock + foundation outline traced from 0..1
vec3 trace(vec3 c,vec2 p,float k){
 vec2 o=vec2(-HW*.5-HD*.25,G());
 // hillock: a low mound under the House
 float mound=G()+.012*exp(-pow(p.x/.17,2.))-.004;
 if(p.y<mound&&p.y>G()-.03)c=mix(c,tint(vec3(.04,.055,.045))*(1.+.3*fbm(p*60.)),.8);
 // outline: front edge then side edge, in perspective along the ground
 float L=HW+HD*1.1;float s=k*L;
 float d=1e3;
 if(s>0.){float x1=min(s,HW);d=min(d,length(vec2(clamp(p.x-o.x,0.,x1)-(p.x-o.x),p.y-o.y)));}
 if(s>HW){float u=clamp((s-HW)/(HD*1.1),0.,1.);vec2 a=o+vec2(HW,0.),b=a+vec2(HD,.030)*u;
  vec2 pa=p-a,ba=b-a;float hh=clamp(dot(pa,ba)/max(dot(ba,ba),1e-6),0.,1.);d=min(d,length(pa-ba*hh));}
 c+=GOLD*(exp(-d*450.)*3.+.55*exp(-d*90.))*step(.001,k);
 // the moving tip
 vec2 tip=s<=HW?o+vec2(s,0.):o+vec2(HW,0.)+vec2(HD,.030)*clamp((s-HW)/(HD*1.1),0.,1.);
 c+=vec3(1.,.9,.7)*exp(-length(p-tip)*350.)*(1.-step(.999,k))*step(.001,k);
 return c;}
vec2 bez(vec2 a,vec2 b,vec2 k,float u){return mix(mix(a,k,u),mix(k,b,u),u);}
const vec2 PILE=vec2(-.225,.052);
vec3 pile(vec3 c,vec2 p,float amt){ // a small heap of stones by the wall
 for(int j=0;j<9;j++){float fj=float(j);vec2 sp=PILE+vec2((h1(vec2(fj,2.))-.5)*.05,.004+.010*floor(fj/4.));
  if(fj>=amt)break;
  vec2 d=abs(p-sp)-vec2(.009,.005);float b=length(max(d,0.));
  c=mix(c,tint(vec3(.30,.28,.23))*(.8+.4*h1(vec2(fj,5.))),smoothstep(.002,0.,b));
  c+=GOLD*.35*exp(-b*300.);}
 return c;}
// stones handed: from t0, one every dt, flying from the pile to the top of the wall
vec3 handed(vec3 c,vec2 p,float ts,float t0,float t1,float dt,float h){
 for(int j=0;j<10;j++){float tk=t0+float(j)*dt;if(tk>t1)break;
  float u=clamp((ts-tk)/.75,0.,1.);if(u<=0.||u>=1.)continue;
  vec2 dst=vec2((h1(vec2(float(j),3.))-.5)*HW*.8,G()+HH*h+.006);
  vec2 sp=bez(PILE+vec2(0.,.012),dst,mix(PILE,dst,.5)+vec2(0.,.07),u*u*(3.-2.*u));
  vec2 d=abs(p-sp)-vec2(.009,.0055);float b=length(max(d,0.));
  c=mix(c,vec3(.80,.58,.28),smoothstep(.0015,0.,b));
  c+=GOLD*(.8*exp(-b*260.)+.35*exp(-b*60.));}
 return c;}
const float TOP=.20; // nothing bright above the House except faint sparks (caption zone starts ~.20)
// NEW motion "circling lights": two lights go round the House on the ground (Ibn Kathir: "building the House,
// part by part, going around it and saying ..."), leaving trails; faint sparks rise from them to the stars
vec3 circling(vec3 c,vec2 p,float ts,float t0,float m){
 if(ts<t0)return c;
 float k=smoothstep(t0,t0+1.,ts);vec2 ctr=vec2(HD*.25,G()+.006);vec2 ax=vec2(.215,.020);
 for(int i=0;i<2;i++){float fi=float(i);
  for(int j=0;j<18;j++){float fj=float(j);float a=-(ts-t0)*1.1-fi*3.1416+fj*.06; // counter-clockwise seen from above
   vec2 lp=ctr+vec2(cos(a),sin(a))*ax;float behind=step(0.,sin(a));
   if(behind>.5&&m>.5)continue;
   float d=length((p-lp)*vec2(1.,1.4));
   c+=GOLD*k*(1.-fj/18.)*(j==0?(exp(-d*380.)*3.2+.5*exp(-d*60.)):exp(-d*600.)*1.5)*(1.-.35*behind);}}
 return c;}
vec3 sparks(vec3 c,vec2 p,float ts,float t0,float x0){
 float k=smoothstep(t0,t0+1.,ts);if(k<=0.)return c;
 for(int j=0;j<14;j++){float fj=float(j);float sp=.04+.04*h1(vec2(fj,3.));
  float yy=fract((ts-t0)*sp+h1(vec2(fj,8.)));
  vec2 mp=vec2(x0+(h1(vec2(fj,4.))-.5)*.30*(1.+yy),G()+.13+yy*.80);
  c+=vec3(1.,.92,.75)*k*(1.-yy)*.55*exp(-length(p-mp)*650.);}
 return c;}
vec3 motes(vec3 c,vec2 p,float t,float amt){
 for(int j=0;j<16;j++){float fj=float(j);float sp=.012+.02*h1(vec2(fj,7.));
  float yy=mod(t*sp+h1(vec2(fj,2.)),1.);
  vec2 mp=vec2((h1(vec2(fj,5.))-.5)*.50+.02*sin(t*.7+fj),.06+yy*.85);
  c+=GOLD*amt*(1.-yy)*.55*exp(-length(p-mp)*560.);}
 return c;}
vec3 fin(vec3 c,vec2 uv){return c*(1.-.45*band(uv));}
// s10 the foundations traced on the hillock
vec3 s10(vec2 uv,float ts){vec2 p=P(uv);vec3 c=world(p,0.,1.);c=trace(c,p,smoothstep(.6,3.2,ts));return fin(c,uv);}
float hOf11(float ts){return .03+.42*smoothstep(ST0+.5,ST1+1.,ts);}
// s11 handed stones, courses rise
vec3 s11(vec2 uv,float ts){vec2 p=P(uv);vec3 c=world(p,0.,1.);c=trace(c,p,1.);
 float h=hOf11(ts);float m;c=house(c,p,h,ts,m);c=halo(c,p,.25+.4*h);
 c=pile(c,p,9.-floor(max(0.,ts-ST0)/1.2));c=handed(c,p,ts,ST0,ST1+2.,.55,h);return fin(c,uv);}
// s12 walls rise high; the standing stone lights up
vec3 s12(vec2 uv,float ts){vec2 p=P(uv);vec3 c=world(p,0.,1.);
 float h=hOf11(99.)+(1.-hOf11(99.))*smoothstep(.0,6.5,ts);float m;c=house(c,p,h,ts,m);c=halo(c,p,.4+.3*h);
 c=pile(c,p,3.);c=handed(c,p,ts,-.3,5.,.55,h);
 vec2 mq=vec2(-.030,G()+.007);vec2 d=abs(p-mq)-vec2(.013,.007);float b=length(max(d,0.));
 float k=smoothstep(MQ,MQ+.8,ts);
 c=mix(c,vec3(.95,.68,.30)*(.9+.2*sin(ts*2.)),k*smoothstep(.0015,0.,b));
 c+=GOLD*k*(.9*exp(-b*220.)+.45*exp(-b*40.));
 return fin(c,uv);}
// s13 the finished House; two lights circle it while the dua is said
vec3 s13(vec2 uv,float ts){vec2 p=P(uv);float k=smoothstep(DU0,DU0+4.,ts);vec3 c=world(p,0.,1.+.8*k);
 float m;c=house(c,p,1.,ts,m);c=halo(c,p,.7+.4*k);
 c=circling(c,p,ts,DU0,m);c=sparks(c,p,ts,DU0+1.,0.);
 return fin(c,uv);}
// s14 slow drops of light fall towards the House, rings on the ground
vec3 s14(vec2 uv,float ts){vec2 p=P(uv);vec3 c=world(p,0.,1.);
 float m;c=house(c,p,1.,ts,m);c=halo(c,p,.6);
 c=circling(c,p,ts+20.,0.,m)*1.;
 for(int j=0;j<7;j++){float fj=float(j);float t0=TR0+fj*.9;if(ts<t0)continue;
  float x=(h1(vec2(fj,4.))-.5)*.40;if(abs(x)<HW*.8)x+=sign(x+.001)*HW*.8;
  float u=clamp((ts-t0)/2.2,0.,1.);float y=mix(.30,G()-.004,u*u);
  vec2 dp=p-vec2(x,y);float d=length(dp*vec2(1.,.7));
  c+=vec3(1.,.92,.75)*(1.-step(1.,u))*smoothstep(0.,.15,u)*(exp(-d*420.)*1.3+.15*exp(-d*80.));
  float rt=ts-t0-2.2;if(rt>0.){vec2 rq=(p-vec2(x,G()-.004))*vec2(1.,4.);float rr=length(rq);
   c+=GOLD*exp(-abs(rr-rt*.06)*500.)*exp(-rt*1.2)*.9;}}
 return fin(c,uv);}
// s15 a small stone of light in the foreground; its own thread rises
vec3 s15(vec2 uv,float ts){vec2 p=P(uv);vec3 c=world(p,0.,1.);
 float m;c=house(c,p,1.,ts,m);c=halo(c,p,.55);
 vec2 gs=vec2(.205,.040);float k=smoothstep(GD0,GD0+.8,ts);
 vec2 d=abs(p-gs)-vec2(.012,.007);float b=length(max(d,0.));
 c=mix(c,vec3(.95,.68,.30),k*smoothstep(.0015,0.,b));c+=GOLD*k*(.9*exp(-b*240.)+.45*exp(-b*50.));
 c+=GOLD*smoothstep(GD1,GD1+.6,ts)*(.35+.25*sin((ts-GD1)*3.))*exp(-length((p-gs)*vec2(1.,1.5))*30.);
 c=sparks(c,p,ts,GD1,gs.x-.05);
 return fin(c,uv);}
// s16 / s18 dawn over the valley; the House at rest
vec3 s16(vec2 uv,float ts){vec2 p=P(uv);float k=smoothstep(0.,12.,ts);
 vec3 c=world(p,.35+.45*k,1.);
 vec2 so=vec2(-.12,G()+.06+.05*k);float d=length(p-so);
 if(p.y>ridge(p.x+.3,1.))c+=vec3(1.,.82,.55)*(smoothstep(.03,.025,d)*1.1+.30*exp(-d*9.)+.12*exp(-d*3.));
 float m;c=house(c,p,1.,ts,m);c=halo(c,p,.5);
 c=motes(c,p,ts,.3+.3*smoothstep(0.,5.,ts));
 return fin(c,uv);}
vec3 theme(int s,vec2 uv,float ts){if(s==10)return s10(uv,ts);if(s==11)return s11(uv,ts);if(s==12)return s12(uv,ts);
 if(s==13)return s13(uv,ts);if(s==14)return s14(uv,ts);if(s==15)return s15(uv,ts);
 if(s==18)return s16(uv,ts+6.);return s16(uv,ts);}
