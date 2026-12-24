package com.buildanai.game;
import android.app.Activity;
import android.os.Bundle;
import android.view.View;
public class MainActivity extends Activity {
 RobotView game;
 public void onCreate(Bundle b){super.onCreate(b); getWindow().getDecorView().setSystemUiVisibility(5894); game=new RobotView(this);setContentView(game);}
 @Override public void onBackPressed(){if(!game.back())super.onBackPressed();}
}