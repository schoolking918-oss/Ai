package com.buildanai.game;
import android.content.*;
import android.graphics.*;
import android.view.*;
import java.util.*;
public class RobotView extends View {
 Canvas c; Paint p=new Paint(3); float W,H,S,angle=.55f,zoom=1,downX,downY,lastX,lastY; boolean moved; int screen=0,selected=0,credits=100,level=1,runs=0; boolean[] parts=new boolean[5]; boolean powered=false; String msg=""; long until=0; ArrayList<Hit> hits=new ArrayList<>(); SharedPreferences prefs;
 String[] names={"Motherboard","CPU","RAM","GPU","Storage"}; int[] prices={15,25,15,30,15}; int[] colors={0xff397b72,0xffb6c8d6,0xff7d66d9,0xff3c91cb,0xffd7a54c};
 static class Hit {RectF r; int id; Hit(RectF r,int id){this.r=r;this.id=id;}}
 public RobotView(Context a){super(a);prefs=a.getSharedPreferences("buildai",0);credits=prefs.getInt("credits",100);level=prefs.getInt("level",1);runs=prefs.getInt("runs",0);for(int i=0;i<5;i++)parts[i]=prefs.getBoolean("part"+i,false);powered=prefs.getBoolean("power",false);}
 void save(){SharedPreferences.Editor e=prefs.edit().putInt("credits",credits).putInt("level",level).putInt("runs",runs).putBoolean("power",powered);for(int i=0;i<5;i++)e.putBoolean("part"+i,parts[i]);e.apply();}
 void toast(String s){msg=s;until=System.currentTimeMillis()+2200;}
 void rect(float x,float y,float w,float h,int color,float rad){p.setColor(color);c.drawRoundRect(x,y,x+w,y+h,rad,rad,p);}
 void txt(String s,float x,float y,float size,int color,boolean bold){p.setColor(color);p.setTypeface(bold?Typeface.DEFAULT_BOLD:Typeface.DEFAULT);p.setTextSize(size);c.drawText(s,x,y,p);}
 void btn(String s,float x,float y,float w,float h,int id,int color){rect(x,y,w,h,color,12);txt(s,x+14,y+h*.64f,18,0xffffffff,true);hits.add(new Hit(new RectF(x,y,x+w,y+h),id));}
 protected void onDraw(Canvas canvas){c=canvas;W=getWidth();H=getHeight();S=H/600f;c.drawColor(0xff101925);c.save();c.scale(S,S);float w=W/S;hits.clear();
 rect(0,0,w,62,0xff182636,0);txt("BUILD AN AI",18,39,25,0xff72e5ff,true);txt("CREDITS  "+credits+"     LVL "+level,w-235,38,19,0xfff9cf72,true);
 if(screen==0){scene(w*.42f,337,1);btn("BUILD PC",w-225,110,205,58,1,0xff176a88);btn("TRAIN AI",w-225,180,205,58,2,0xff5942a0);btn("UPGRADES",w-225,250,205,58,3,0xff30516a);txt("Build a computer. Train your AI.",w-225,350,15,0xffb5c8d9,false);}
 if(screen==1){scene(w*.34f,330,1);txt("WORKBENCH",18,92,20,0xffb9d4e8,true);for(int i=0;i<5;i++){float y=80+i*77;btn(names[i]+(parts[i]?"  ON":"  $"+prices[i]),w-245,y,225,62,10+i,selected==i?0xff286e8b:0xff263b50);}btn(powered?"POWER OFF":"POWER ON",w-245,468,225,48,20,0xff27795d);btn("BACK",16,540,100,43,4,0xff33465a);txt("Drag to rotate  |  Tap a part to install",125,570,15,0xffa8c3d9,false);}
 if(screen==2){txt("AI TRAINING LAB",35,120,30,0xff8ae5ff,true);txt("Completed training runs: "+runs,35,168,21,0xffd0e0ef,false);txt("A powered PC is required. Each run earns 40 credits.",35,210,18,0xffc0d1e2,false);btn("START TRAINING",35,255,230,60,21,0xff5942a0);btn("BACK",16,540,100,43,4,0xff33465a);}
 if(screen==3){txt("UPGRADES",35,120,30,0xff8ae5ff,true);txt("Upgrade your lab level for 50 credits.",35,170,20,0xffd0e0ef,false);btn("UPGRADE  $50",35,220,230,60,22,0xff27795d);btn("BACK",16,540,100,43,4,0xff33465a);}
 if(System.currentTimeMillis()<until){rect(20,478,Math.min(w-40,510),48,0xff223c50,12);txt(msg,32,508,17,0xffffffff,true);}
 c.restore();postInvalidateDelayed(33);}
 float[] proj(float x,float y,float z){float a=(float)Math.cos(angle),b=(float)Math.sin(angle);float u=x*a-z*b,v=x*b+z*a;float k=105*zoom;return new float[]{cx+u*k,cy+(v*.48f-y)*k};}
 float cx,cy;
 void poly(int color,float[]... pts){Path path=new Path();path.moveTo(pts[0][0],pts[0][1]);for(int i=1;i<pts.length;i++)path.lineTo(pts[i][0],pts[i][1]);path.close();p.setColor(color);c.drawPath(path,p);p.setColor(0x55000000);p.setStyle(Paint.Style.STROKE);p.setStrokeWidth(1);c.drawPath(path,p);p.setStyle(Paint.Style.FILL);}
 int shade(int col,float f){return Color.rgb((int)(Color.red(col)*f),(int)(Color.green(col)*f),(int)(Color.blue(col)*f));}
 void cube(float x,float y,float z,float w,float h,float d,int col){float[] a=proj(x,y,z),b=proj(x+w,y,z),e=proj(x+w,y,z+d),f=proj(x,y,z+d),A=proj(x,y+h,z),B=proj(x+w,y+h,z),E=proj(x+w,y+h,z+d),F=proj(x,y+h,z+d);
 float co=(float)Math.cos(angle),si=(float)Math.sin(angle);
 if(co>=0)poly(shade(col,.65f),f,e,E,F);else poly(shade(col,.65f),a,b,B,A);
 if(si>=0)poly(shade(col,.8f),b,e,E,B);else poly(shade(col,.8f),a,f,F,A);
 poly(col,A,B,E,F);}
 void scene(float x,float y,float scale){cx=x;cy=y; // workbench and open computer chassis
 cube(-1.8f,-.55f,-1.25f,3.6f,.18f,2.5f,0xff50657a);
 cube(-1.35f,-.36f,-.85f,.13f,.7f,.13f,0xff344556);cube(1.2f,-.36f,.65f,.13f,.7f,.13f,0xff344556);
 cube(-1.25f,-.35f,-.8f,2.5f,.14f,1.6f,0xff283849);
 cube(-1.25f,-.2f,-.8f,.12f,1.25f,1.6f,0xff40556a);
 cube(-1.25f,-.2f,-.8f,2.5f,1.25f,.1f,0xff394b60);
 if(parts[0])cube(-1.08f,-.18f,-.63f,2.15f,.08f,1.25f,colors[0]);
 if(parts[1])cube(-.7f,-.08f,-.4f,.48f,.14f,.48f,colors[1]);
 if(parts[2]){for(int j=0;j<2;j++)cube(.02f+j*.19f,-.06f,-.45f,.11f,.16f,.75f,colors[2]);}
 if(parts[3])cube(-.85f,.03f,.18f,1.35f,.25f,.3f,colors[3]);
 if(parts[4])cube(.48f,-.08f,-.4f,.45f,.12f,.45f,colors[4]);
 if(powered){cube(-1.22f,1.05f,-.8f,2.45f,.035f,.08f,0xff42e6fa);}}
 public boolean back(){if(screen!=0){screen=0;invalidate();return true;}return false;}
 void action(int id){if(id>=10&&id<15){int i=id-10;selected=i;if(powered){toast("Turn off power first");return;}if(parts[i]){parts[i]=false;credits+=prices[i];toast("Part removed; cost refunded");}else if(credits>=prices[i]){credits-=prices[i];parts[i]=true;toast(names[i]+" installed");}else toast("Not enough credits");}
 else if(id==20){if(powered)powered=false;else{for(boolean b:parts)if(!b){toast("Install all five parts first");return;}powered=true;toast("Computer online");}}
 else if(id==21){if(!powered)toast("Power on your PC first");else{runs++;credits+=40;toast("Training complete! +40 credits");}}
 else if(id==22){if(credits>=50){credits-=50;level++;toast("Lab upgraded");}else toast("Not enough credits");}
 else if(id==4)screen=0;else if(id>=1&&id<=3)screen=id;save();}
 public boolean onTouchEvent(MotionEvent e){float x=e.getX()/S,y=e.getY()/S;switch(e.getActionMasked()){case MotionEvent.ACTION_DOWN:downX=lastX=x;downY=lastY=y;moved=false;return true;case MotionEvent.ACTION_MOVE:if(Math.abs(x-downX)+Math.abs(y-downY)>10)moved=true;if(moved&&(screen==0||screen==1)&&downX<W/S-250){angle+=(x-lastX)*.012f;invalidate();}lastX=x;lastY=y;return true;case MotionEvent.ACTION_UP:if(!moved)for(int i=hits.size()-1;i>=0;i--){Hit h=hits.get(i);if(h.r.contains(x,y)){action(h.id);break;}}invalidate();return true;}return true;}
}