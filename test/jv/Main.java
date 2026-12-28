import android.os.Build;
public class Main { static native int run(String so,String dir,String proc,int uid,boolean child); static native String props(boolean real);
 static final String REAL="POCO|Xiaomi|2412DPC0AG|rodin|rodin_global";
 static String cur(){return Build.BRAND+"|"+Build.MANUFACTURER+"|"+Build.MODEL+"|"+Build.DEVICE+"|"+Build.PRODUCT;}
 static void t(String[] a,String p,int uid,boolean child,String want){int r=run(a[1],a[2],p,uid,child);String c=cur(),n=props(false);boolean ok=r==1&&c.equals(want)&&n.equals(want)&&props(true).equals(REAL);
  System.out.println((ok?"OK   ":"FALLA ")+p+" uid="+uid+" child="+child+" rc="+r+" java="+c+" nativo="+n); if(!ok)System.exit(1);}
 public static void main(String[] a){System.load(a[0]);
  t(a,"com.android.chrome",10150,false,REAL);t(a,"com.android.chrome_zygote",10150,true,REAL);t(a,"com.android.chrome:sandboxed_process0",99012,false,REAL);
  t(a,"com.tencent.igx",10200,false,REAL);t(a,null,10200,false,REAL);t(a,"com.tencent.ig",99001,false,REAL);t(a,"com.tencent.ig",10201,true,REAL);
  t(a,"com.tencent.ig",10201,false,"POCO|Nubia|NX809J|rodin|rodin_global");
  t(a,"com.activision.callofduty.shooter:remote",1010202,false,"POCO|vivo|V2417A|rodin|rodin_global");}}
