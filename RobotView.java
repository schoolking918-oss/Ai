package com.buildanai.game;
import android.opengl.*;
import android.content.Context;
import android.view.MotionEvent;
import java.nio.*;
import javax.microedition.khronos.opengles.GL10;
import javax.microedition.khronos.egl.EGLConfig;

public class RobotView extends GLSurfaceView implements GLSurfaceView.Renderer {
 volatile int scene=0, selected=0, installed=31; volatile float zoom=1; volatile float angle=25; volatile int[] parts={0,0,0,0,0}; volatile int tier=1; float last;
 final FloatBuffer verts; final byte[] indices={0,1,2,3, 4,5,6,7, 0,4,1,5, 2,3,6,7, 0,2,4,6, 1,5,3,7};
 final float[] white={.77f,.86f,.91f}, dark={.12f,.20f,.29f}, metal={.36f,.49f,.58f}, teal={.08f,.91f,.81f}, orange={1f,.48f,.12f};
 public RobotView(Context c){super(c);float[] v={-1,-1,-1, 1,-1,-1, -1,1,-1, 1,1,-1, -1,-1,1, 1,-1,1, -1,1,1, 1,1,1};verts=ByteBuffer.allocateDirect(v.length*4).order(ByteOrder.nativeOrder()).asFloatBuffer();verts.put(v).position(0);setRenderer(this);setRenderMode(RENDERMODE_CONTINUOUSLY);}
 public void update(int[] p,int t){parts=p.clone();tier=t;} public void setScene(int s,int slot){scene=s;selected=slot;zoom=1;angle=25;} public void setInstalled(int mask){installed=mask;} public void setZoom(float z){zoom=Math.max(.65f,Math.min(1.6f,z));}
 public boolean onTouchEvent(MotionEvent e){if(e.getAction()==MotionEvent.ACTION_DOWN){last=e.getX();return true;}if(e.getAction()==MotionEvent.ACTION_MOVE){angle+=(e.getX()-last)*.6f;last=e.getX();return true;}return true;}
 public void onSurfaceCreated(GL10 g,EGLConfig c){g.glClearColor(.035f,.075f,.12f,1);g.glEnable(GL10.GL_DEPTH_TEST);g.glEnableClientState(GL10.GL_VERTEX_ARRAY);}
 public void onSurfaceChanged(GL10 g,int w,int h){g.glViewport(0,0,w,h);g.glMatrixMode(GL10.GL_PROJECTION);g.glLoadIdentity();float a=(float)w/h;float span=Math.max(2.5f,2.5f/a);g.glOrthof(-span*a,span*a,-span,span,1,40);g.glMatrixMode(GL10.GL_MODELVIEW);}
 void cube(GL10 g,float x,float y,float z,float w,float h,float d,float[] c){g.glPushMatrix();g.glTranslatef(x,y,z);g.glScalef(w/2,h/2,d/2);g.glVertexPointer(3,GL10.GL_FLOAT,0,verts);for(int f=0;f<6;f++){float s=new float[]{.65f,1f,.72f,1.12f,.8f,.9f}[f];g.glColor4f(Math.min(1,c[0]*s),Math.min(1,c[1]*s),Math.min(1,c[2]*s),1);g.glDrawArrays(GL10.GL_TRIANGLE_STRIP,0,0);java.nio.ByteBuffer b=ByteBuffer.allocateDirect(4);b.put(indices,f*4,4).position(0);g.glDrawElements(GL10.GL_TRIANGLE_STRIP,4,GL10.GL_UNSIGNED_BYTE,b);}g.glPopMatrix();}
 public void onDrawFrame(GL10 g){g.glClear(GL10.GL_COLOR_BUFFER_BIT|GL10.GL_DEPTH_BUFFER_BIT);g.glLoadIdentity();g.glTranslatef(0,-.3f,-10);g.glRotatef(13,1,0,0);g.glRotatef(angle,0,1,0);g.glScalef(zoom,zoom,zoom);int[] p=parts;if(scene!=0){workshop(g,p);return;}
 cube(g,0,-1.78f,0,5.4f,.18f,4.2f,dark); for(int i=-2;i<=2;i++){cube(g,i*.9f,-1.675f,0,.018f,.015f,3.8f,metal);} cube(g,0,-1.55f,0,3.5f,.24f,2.4f,dark);cube(g,0,-1.4f,0,3.2f,.08f,2.1f,metal); cube(g,0,-1.5f,1.21f,2.9f,.05f,.04f,teal); for(int side=-1;side<=1;side+=2){cube(g,side*1.45f,-1.29f,-.55f,.23f,.17f,.48f,dark);cube(g,side*1.45f,-1.19f,-.55f,.16f,.04f,.33f,teal);}
 for(int i=-1;i<=1;i+=2){float x=i*.42f;cube(g,x,-1.18f,.1f,.52f,.32f,.8f,dark);cube(g,x,-.77f,0,.36f,.64f,.42f,p[3]==0?white:metal);if(p[3]>0)cube(g,x,-.9f,.24f,.26f,.23f,.13f,teal);cube(g,i*.88f,.15f,0,.35f,.72f,.42f,white);cube(g,i*.88f,-.24f,.08f,.4f,.22f,.46f,p[2]>0?orange:dark);cube(g,i*.88f,-.43f,.13f,.26f,.19f,.31f,metal);}
 cube(g,0,.05f,0,1.3f,.9f,.68f,p[1]>0?metal:white);cube(g,0,.12f,.38f,.56f,.56f,.13f,dark);cube(g,0,.12f,.47f,.32f,.32f,.08f,p[4]>0?orange:teal);cube(g,0,.57f,0,.34f,.2f,.35f,metal);cube(g,0,.9f,0,.98f,.57f,.68f,white);cube(g,0,.94f,.36f,.8f,.25f,.1f,dark);cube(g,0,.95f,.42f,.64f,.1f,.04f,teal);if(p[0]>0)cube(g,.39f,1.25f,0,.12f,.25f,.14f,orange);if(tier>1){cube(g,-1.5f,-.9f,-.8f,.14f,.9f,.15f,teal);cube(g,1.5f,-.9f,-.8f,.14f,.9f,.15f,teal);}}

 void workshop(GL10 g,int[] p){
 cube(g,0,-1.65f,0,5.5f,.2f,4.3f,dark);
 cube(g,0,-.65f,0,4.6f,.24f,2.8f,metal);
 for(int x=-1;x<=1;x+=2)for(int z=-1;z<=1;z+=2)cube(g,x*1.95f,-1.15f,z*1.1f,.2f,.9f,.2f,dark);
 cube(g,0,-.43f,0,3.1f,.2f,2.2f,dark);
 cube(g,0,-.29f,0,2.85f,.08f,1.95f,new float[]{.06f,.36f,.29f});
 cube(g,-.65f,-.19f,-.35f,.85f,.12f,.85f,metal);
 if((installed&1)!=0)cube(g,-.65f,-.08f,-.35f,.62f,.13f,.62f,selected==0?teal:white);
 if((installed&2)!=0)for(int i=0;i<3;i++){float x=.15f+i*.29f;cube(g,x,-.05f,-.43f,.16f,.42f,.85f,selected==1?orange:dark);cube(g,x,.18f,-.43f,.13f,.05f,.75f,teal);}
 if((installed&4)!=0){cube(g,-.1f,.03f,.48f,2.15f,.48f,.36f,selected==2?orange:metal);
 for(int i=0;i<3;i++){cube(g,-.8f+i*.65f,.05f,.68f,.44f,.34f,.08f,dark);cube(g,-.8f+i*.65f,.05f,.73f,.19f,.15f,.05f,teal);}
 } if((installed&8)!=0)cube(g,1.02f,-.02f,.55f,.62f,.45f,.65f,selected==3?orange:dark);
 if((installed&16)!=0)cube(g,-1.15f,-.15f,.45f,.35f,.12f,.65f,selected==4?orange:metal);
 cube(g,0,-.32f,-1.22f,.35f,.55f,.2f,dark);
 cube(g,0,.38f,-1.25f,1.9f,1.05f,.16f,dark);
 cube(g,0,.4f,-1.15f,1.65f,.78f,.04f,teal);
 }
}
