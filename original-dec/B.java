import java.util.Vector;

public class B extends Thread {
   static Vector a;
   static boolean b = false;
   static boolean c = false;
   static int d = 0;

   public static void A(int var0) {
      if (a == null) {
         a = new Vector(1, 1);
      }

      if (c) {
      }

      a.addElement(new Integer(var0));
   }

   public static void B(int var0) {
      if (var0 >= 0) {
         HG.L(var0);
      }

   }

   public void run() {
      while(true) {
         try {
            ++d;
            c = false;
            b = true;
            int var4 = 0;
            if (a != null) {
               var4 = a.size();
            }

            if (HG.ba) {
               long var2 = System.currentTimeMillis();

               for(int var1 = 0; var1 < HG.z; ++var1) {
                  if (HG.w[var1] > 0L && var2 >= HG.w[var1] && HG.u[var1] != 1) {
                     HG.w[var1] = -1L;
                     int var6 = HG.t[var1][0];
                     if (HG.u[var1] == 0) {
                        HG.O(var6);
                        HG.u[var1] = 2;
                        HG.P(var1);
                     }
                  }
               }
            }

            if (var4 > 0 && !HG.ga) {
               for(int var9 = 0; var9 < var4; ++var9) {
                  Integer var7 = (Integer)a.elementAt(0);
                  int var8 = var7;
                  HG.Q(var8);
                  HG.R(var8);
                  a.removeElementAt(0);
               }
            }

            if (HG.ga) {
               HG.H();
            }

            c = true;
            Thread.sleep(100L);
         } catch (Exception var5) {
         }
      }
   }
}
