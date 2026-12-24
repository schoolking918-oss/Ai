package com.buildanai.game;
import android.content.*;
import android.graphics.*;
import android.view.*;
import java.util.*;

public class RobotView extends View {
 Canvas c; Paint p=new Paint(3); float W,H,S,ang=.55f,zoom=1,px=0,pz=3,downX,downY,lastX,lastY; int screen=0,credits,level,runs,sel; boolean moved,power; int walking=0; long lastFrame=0; long trainingEnd=0; int trainingTarget=0; boolean[] parts=new boolean[5]; String msg=""; long until; SharedPreferences pref;
 String[] names={"Motherboard","CPU","RAM","GPU","Storage"}; int[] prices={15,25,15,30,15}, colors={0xff398779,0xffc6d5e1,0xffa580ef,0xff3e9cdd,0xffe2b45a};
 int station=0, count=1, placing=-1; boolean[] built=new boolean[6], online=new boolean[6]; boolean[][] installed=new boolean[6][5];
 float[] sx={-1.2f,1.7f,-3.9f,1.7f,-1.2f,-3.9f}, sz={-1.8f,-1.8f,-1.8f,1.3f,1.3f,1.3f};
 ArrayList<Hit> hits=new ArrayList<>(); ArrayList<Face> faces=new ArrayList<>();
 static class Hit{RectF r;int id;Hit(float x,float y,float w,float h,int i){r=new RectF(x,y,x+w,y+h);id=i;}}
 static class Face{float[] xy;float depth;int color;Face(float[] a,float d,int k){xy=a;depth=d;color=k;}}
 public RobotView(Context ctx){super(ctx);pref=ctx.getSharedPreferences("buildai",0);credits=pref.getInt("credits",100);level=pref.getInt("level",1);runs=pref.getInt("runs",0);power=pref.getBoolean("power",false);trainingEnd=pref.getLong("trainingEnd",0);trainingTarget=pref.getInt("trainingTarget",0);for(int i=0;i<5;i++)parts[i]=pref.getBoolean("part"+i,false);
 station=pref.getInt("station",0);count=pref.getInt("count",1);
 for(int j=0;j<6;j++){built[j]=pref.getBoolean("built"+j,j==0);online[j]=pref.getBoolean("online"+j,false);for(int i=0;i<5;i++)installed[j][i]=pref.getBoolean("slot"+j+"part"+i,false);}
 }
 void save(){online[station]=power;for(int i=0;i<5;i++)installed[station][i]=parts[i];SharedPreferences.Editor e=pref.edit().putInt("credits",credits).putInt("level",level).putInt("runs",runs).putBoolean("power",power).putLong("trainingEnd",trainingEnd).putInt("trainingTarget",trainingTarget);for(int i=0;i<5;i++)e.putBoolean("part"+i,parts[i]);e.putInt("station",station).putInt("count",count);for(int j=0;j<6;j++){e.putBoolean("built"+j,built[j]).putBoolean("online"+j,online[j]);for(int i=0;i<5;i++)e.putBoolean("slot"+j+"part"+i,installed[j][i]);}e.apply();}
 void selectStation(int j){save();station=j;power=online[j];for(int i=0;i<5;i++)parts[i]=installed[j][i];save();}
 void drawStation(int j){boolean[] old=parts;boolean oldPower=power;parts=installed[j];power=online[j];if(j==station){parts=old;power=oldPower;}desk(sx[j],sz[j]);parts=old;power=oldPower;}
 
 void toast(String s){msg=s;until=System.currentTimeMillis()+2200;}
 void rect(float x,float y,float w,float h,int col,float r){p.setColor(col);c.drawRoundRect(x,y,x+w,y+h,r,r,p);}
 void txt(String s,float x,float y,float size,int col,boolean bold){p.setColor(col);p.setTypeface(bold?Typeface.DEFAULT_BOLD:Typeface.DEFAULT);p.setTextSize(size);c.drawText(s,x,y,p);}
 void btn(String s,float x,float y,float w,float h,int id,int col){rect(x,y,w,h,col,12);txt(s,x+12,y+h*.64f,17,0xfff4f8ff,true);hits.add(new Hit(x,y,w,h,id));}
 float cx,cy,scale,camX,camZ,rot;
 float[] project(float x,float y,float z){float a=(float)Math.cos(rot),b=(float)Math.sin(rot);float dx=x-camX,dz=z-camZ;float u=dx*a-dz*b,v=dx*b+dz*a;return new float[]{cx+u*scale,cy+(v*.48f-y)*scale,v};}
 int shade(int col,float f){return Color.rgb(Math.min(255,(int)(Color.red(col)*f)),Math.min(255,(int)(Color.green(col)*f)),Math.min(255,(int)(Color.blue(col)*f)));}
 void face(int color,float[]... pts){float[] xy=new float[pts.length*2];float d=0;for(int i=0;i<pts.length;i++){float[] q=project(pts[i][0],pts[i][1],pts[i][2]);xy[2*i]=q[0];xy[2*i+1]=q[1];d+=q[2];}faces.add(new Face(xy,d/pts.length,color));}
 float[] v(float x,float y,float z){return new float[]{x,y,z};}
 void cube(float x,float y,float z,float w,float h,float d,int col){
 float X=x+w,Y=y+h,Z=z+d;
 face(shade(col,.66f),v(x,y,z),v(X,y,z),v(X,Y,z),v(x,Y,z));
 face(shade(col,.78f),v(x,y,Z),v(X,y,Z),v(X,Y,Z),v(x,Y,Z));
 face(shade(col,.72f),v(x,y,z),v(x,y,Z),v(x,Y,Z),v(x,Y,z));
 face(shade(col,.88f),v(X,y,z),v(X,y,Z),v(X,Y,Z),v(X,Y,z));
 face(col,v(x,Y,z),v(X,Y,z),v(X,Y,Z),v(x,Y,Z));}
 void flush(){Collections.sort(faces,(a,b)->Float.compare(a.depth,b.depth));Path path=new Path();for(Face f:faces){path.reset();path.moveTo(f.xy[0],f.xy[1]);for(int i=2;i<f.xy.length;i+=2)path.lineTo(f.xy[i],f.xy[i+1]);path.close();p.setColor(f.color);c.drawPath(path,p);}faces.clear();}
 void setup(float x,float y,float k,float ax,float az,float a){cx=x;cy=y;scale=k;camX=ax;camZ=az;rot=a;faces.clear();}
 void pc(float x,float z,float y){int caseCol=0xff34475d;cube(x,y,z,1.5f,.12f,1.1f,caseCol);cube(x,y+.12f,z,.08f,.85f,1.1f,caseCol);cube(x,y+.12f,z,1.5f,.85f,.08f,caseCol);
 if(parts[0])cube(x+.12f,y+.13f,z+.12f,1.25f,.04f,.85f,colors[0]);
 if(parts[1])cube(x+.25f,y+.18f,z+.2f,.3f,.12f,.3f,colors[1]);
 if(parts[2])for(int i=0;i<2;i++)cube(x+.65f+i*.13f,y+.18f,z+.15f,.08f,.18f,.4f,colors[2]);
 if(parts[3])cube(x+.2f,y+.22f,z+.65f,.95f,.22f,.18f,colors[3]);
 if(parts[4])cube(x+1.05f,y+.18f,z+.2f,.25f,.09f,.3f,colors[4]);
 if(parts[1])cube(x+.29f,y+.31f,z+.24f,.22f,.035f,.22f,0xff8195a5);
 if(parts[3])for(int j=0;j<3;j++)cube(x+.3f+j*.29f,y+.44f,z+.67f,.15f,.025f,.12f,0xff213349);
 if(parts[0])for(int j=0;j<4;j++)cube(x+.15f+j*.25f,y+.18f,z+.94f,.15f,.035f,.035f,0xffb2c5b4);
 if(power)cube(x+.1f,y+.95f,z,1.35f,.04f,.08f,0xff46edda);}
 void desk(float x,float z){cube(x,0,z,2.5f,.12f,1.7f,0xff667f94);cube(x+.1f,-.85f,z+.1f,.14f,.85f,.14f,0xff34465a);cube(x+2.15f,-.85f,z+1.35f,.14f,.85f,.14f,0xff34465a);pc(x+.45f,z+.25f,.12f);}
 void world(float w){setup(w*.42f,345,70*zoom,px,pz,ang);
 for(int i=-5;i<5;i++)for(int j=-5;j<5;j++)cube(i, -.95f,j,1,.04f,1,((i+j)&1)==0?0xff35485c:0xff304256);
 cube(-5,-.9f,-5,10,2.5f,.12f,0xff43566d);cube(-5,-.9f,-5,.12f,2.5f,10,0xff394c61);
 for(int i=0;i<4;i++){cube(-4.5f+i*2.4f,.2f,-4.85f,1.7f,1.1f,.04f,0xff182c40);cube(-4.4f+i*2.4f,.3f,-4.78f,1.5f,.08f,.02f,0xff37cce5);}
 for(int j=0;j<6;j++)if(built[j])drawStation(j);
 cube(-3.8f,-.9f,1.1f,1.2f,.5f,1.1f,0xff4d6278);
 cube(-3.7f,-.4f,1.2f,1,.08f,.9f,0xff69839a);
 cube(2.4f,-.9f,1.2f,1.5f,.7f,1.1f,0xff465d73);
 cube(2.5f,-.2f,1.3f,1.3f,.07f,.9f,0xff6b8197);cube(-4.5f,-.9f,-3.8f,1.1f,.8f,1.1f,0xff53697c);cube(-4.35f,-.08f,-3.65f,.8f,.05f,.8f,0xff55d4eb);cube(2,-.9f,-2,1.2f,1.4f,1.2f,0xff27384c);for(int i=0;i<4;i++)cube(2.1f,-.6f+i*.3f,-.78f,1,.07f,.03f,0xff48bcd8);
 flush();}
 protected void onDraw(Canvas canvas){c=canvas;long now=System.currentTimeMillis();if(walking!=0&&screen==0){float step=Math.min(.1f,(now-lastFrame)/1000f)*2;move(walking,step);}lastFrame=now;if(trainingEnd>0&&System.currentTimeMillis()>=trainingEnd){runs++;credits+=trainingTarget;trainingEnd=0;trainingTarget=0;save();toast("Training complete! Reward collected");}W=getWidth();H=getHeight();if(H==0)return;S=H/600f;float w=W/S;c.drawColor(0xff101a28);c.save();c.scale(S,S);hits.clear();
 rect(0,0,w,60,0xff1c2b3d,0);txt("BUILD AN AI",18,39,25,0xff71e5ff,true);txt("$ "+credits+"    LVL "+level,w-205,39,19,0xffffcf76,true);
 if(screen==0){world(w);btn("BUILD PC",w-220,90,200,55,1,0xff176d89);btn("TRAIN AI",w-220,155,200,55,2,0xff5942a0);btn("UPGRADES",w-220,220,200,55,3,0xff36536c);btn("STATIONS",w-220,285,200,55,5,0xff36536c);
 btn("◀",20,465,55,52,31,0xff344e66);btn("▲",80,410,55,52,32,0xff344e66);btn("▼",80,465,55,52,33,0xff344e66);btn("▶",140,465,55,52,34,0xff344e66);
 txt("Move around the lab  •  Drag to rotate",20,570,16,0xffb6cce0,false);}
 if(screen==1){setup(w*.32f,345,155*zoom,.75f,.8f,ang);cube(-.35f,-.2f,-.3f,2.2f,.15f,1.7f,0xff566d83);pc(0,0,0);flush();txt("PC WORKBENCH #"+(station+1),20,92,21,0xffa9d9ed,true);
 for(int i=0;i<5;i++)btn(names[i]+(parts[i]?"  ON":"  $"+prices[i]),w-245,74+i*72,225,58,10+i,sel==i?0xff287a98:0xff293e54);
 btn(power?"POWER OFF":"POWER ON",w-245,440,225,48,20,0xff28795d);btn("BACK",16,540,100,43,4,0xff34485c);txt("Tap to install or remove  •  Drag to rotate",125,570,15,0xffb5ccdf,false);}
 if(screen==2){setup(w*.3f,330,115,0,0,ang);pc(0,0,0);flush();txt("AI TRAINING LAB",w*.52f,115,27,0xff8be8ff,true);txt("Training runs: "+runs,w*.52f,158,19,0xffc8dcec,false);txt(power?"Computer online":"Computer offline",w*.52f,195,18,0xffe8c27b,false);btn(trainingEnd>0?"TRAINING...":"TRAIN AI",w*.52f,225,210,55,21,0xff5942a0);if(trainingEnd>0)txt("Time left: "+Math.max(0,(trainingEnd-System.currentTimeMillis()+999)/1000)+"s",w*.52f,315,18,0xffe8c27b,false);else txt("Reward: $"+(40+5*(level-1)),w*.52f,315,18,0xffc8dcec,false);btn("BACK",16,540,100,43,4,0xff34485c);}
 if(screen==4){txt("COMPUTER STATIONS",25,105,27,0xff8be8ff,true);txt("Select a station or place a new one.",25,139,17,0xffc8dcec,false);
 for(int j=0;j<6;j++){int x=25+(j%3)*((int)(w-50)/3),y=165+(j/3)*125;float bw=(w-70)/3;btn(built[j]?("PC "+(j+1)+(j==station?" ACTIVE":"")):("EMPTY "+(j+1)),x,y,bw,65,40+j,built[j]?0xff287a98:0xff34485c);}
 txt("New stations cost $75. Choose an empty slot.",25,450,18,0xffc8dcec,false);btn("BACK",16,540,100,43,4,0xff34485c);}
 if(screen==3){txt("LAB UPGRADES",30,120,29,0xff8be8ff,true);txt("Level "+level+"  •  Upgrade the lab for 50 credits",30,170,19,0xffc8dcec,false);btn("UPGRADE $50",30,220,220,55,22,0xff28795d);btn("BACK",16,540,100,43,4,0xff34485c);}
 if(System.currentTimeMillis()<until){rect(20,370,Math.min(w-40,470),43,0xff203a50,10);txt(msg,30,398,16,0xffffffff,true);}c.restore();postInvalidateDelayed(40);}
 void move(int id,float step){float nx=px,nz=pz;if(id==31)nx-=step;if(id==34)nx+=step;if(id==32)nz-=step;if(id==33)nz+=step;nx=Math.max(-4.3f,Math.min(4.3f,nx));nz=Math.max(-4.3f,Math.min(4.3f,nz));if(!(nx>-1.4f&&nx<1.5f&&nz>-2&&nz<.2f)&&!(nx>1.8f&&nx<3.4f&&nz>-2.2f&&nz<-.6f)){px=nx;pz=nz;}} public boolean back(){if(screen!=0){screen=0;invalidate();return true;}return false;}
 void action(int id){if(id>=10&&id<15){int i=id-10;sel=i;if(power){toast("Turn off power first");return;}if(parts[i]){parts[i]=false;credits+=prices[i];toast("Part removed; refunded");}else if(credits>=prices[i]){parts[i]=true;credits-=prices[i];toast(names[i]+" installed");}else toast("Not enough credits");}
 else if(id==20){if(power&&trainingEnd>0){toast("Wait for training to finish");return;}if(power)power=false;else{for(boolean b:parts)if(!b){toast("Install all parts first");return;}power=true;toast("PC online");}}
 else if(id==21){if(trainingEnd>0)toast("Training already running");else if(power){trainingTarget=40+5*(level-1);trainingEnd=System.currentTimeMillis()+15000;toast("Training started");}else toast("Power on your PC first");}
 else if(id==22){if(credits>=50){credits-=50;level++;toast("Lab upgraded");}else toast("Not enough credits");}
 else if(id>=40&&id<46){int j=id-40;if(built[j]){if(trainingEnd>0)toast("Finish training before switching");else{selectStation(j);screen=1;}}else if(credits>=75){credits-=75;built[j]=true;count++;selectStation(j);screen=1;toast("New station placed");}else toast("Need $75 for a station");}
 else if(id==4)screen=0;else if(id==5)screen=4;else if(id>=1&&id<=3)screen=id;
 else if(id>=31&&id<=34){move(id,.25f);}save();}
 public boolean onTouchEvent(MotionEvent e){if(S==0)return true;float x=e.getX()/S,y=e.getY()/S;switch(e.getActionMasked()){case MotionEvent.ACTION_DOWN:downX=lastX=x;downY=lastY=y;moved=false;walking=0;if(screen==0)for(Hit h:hits)if(h.id>=31&&h.id<=34&&h.r.contains(x,y)){walking=h.id;break;}return true;case MotionEvent.ACTION_CANCEL:walking=0;return true;case MotionEvent.ACTION_MOVE:if(walking!=0)return true;if(Math.abs(x-downX)+Math.abs(y-downY)>10)moved=true;if(moved&&(screen==0||screen==1||screen==2)){ang+=(x-lastX)*.012f;zoom=Math.max(.65f,Math.min(1.4f,zoom+(y-lastY)*.002f));}lastX=x;lastY=y;return true;case MotionEvent.ACTION_UP:if(walking!=0){walking=0;invalidate();return true;}if(!moved)for(int i=hits.size()-1;i>=0;i--){Hit h=hits.get(i);if(h.r.contains(x,y)){action(h.id);break;}}invalidate();return true;}return true;}
}