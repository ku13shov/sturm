import java.io.InputStream;
import java.util.Vector;
import javax.microedition.lcdui.Canvas;
import javax.microedition.lcdui.Font;
import javax.microedition.lcdui.Graphics;
import javax.microedition.lcdui.Image;

public class C extends Canvas implements Runnable {
   static HG a;
   static boolean b = true;
   static boolean c = false;
   static boolean d = false;
   static boolean e = false;
   static long f;
   static long g;
   static Thread h = null;
   static int i = 0;
   static int j = 0;
   static int[] k;
   static Font[] l;
   static long m = 0L;
   static long n = -1L;
   static Image o = null;
   static int p = 0;
   static long q = 0L;
   static A r;
   static final byte[][] s = new byte[][]{{15, 15, 0, 7}, {16, 15, 6}, {17, 15, 8}, {20, 15, 3, 13}, {21, 15, 12}, {22, 15, 14}, {25, 15, 1, 9}, {30, 15, 2, 11}, {35, 0, 4, 10, 18}, {50, 0, 17}, {45, 0, 18}, {40, 0, 17}, {52, 0, 15}, {55, 15, 0, 7}, {60, 15, 3, 13}, {61, 0, 0, 7}, {63, 0, 1, 9}, {62, 0, 3, 13}, {64, 0, 2, 11}, {65, 0, 4, 10}, {85, 0, 17}, {80, 0, 18}, {90, 0, 5}, {95, 0, 16}};
   static int t;
   static byte[] u;
   static byte[] v;
   static byte[] w;
   static short[] x;
   static short[] y;
   static short[] z;
   static String[] aa;
   static int ba;
   static int ca;
   static int da;
   static int ea;
   static int fa;
   static int ga;
   static int ha;
   static boolean ia;
   static int ja;
   static int ka;
   static int la;
   static int ma;
   static int na;
   static boolean oa;
   static boolean pa;
   static Vector qa;
   static boolean ra;
   static int sa;
   private static final int[] ta;
   static int ua;
   static int va;
   static int wa;
   static int xa;
   static int ya;
   static long za;
   static boolean aA;
   static boolean bA;
   static int cA;
   static int dA;
   static boolean eA;
   static boolean fA;
   static boolean gA;
   static long hA;
   static int iA;
   static short jA;
   static boolean kA;
   static int[][] lA;
   static int[][] mA;
   static int[][] nA;
   static int[][] oA;
   static int[][][] pA;
   static int[][][] qA;
   static int[][] rA;
   static int[][] sA;
   static int[][] tA;
   static int[] uA;
   static int[][] vA;
   static short[][] wA;
   static int[][] xA;
   static byte[][] yA;
   static int[] zA;
   static short[][] ab;
   static int bb;
   static int cb;
   static int[] db;
   static int[] eb;
   static int[] fb;
   static int[] gb;
   static int[][][] hb;
   static int ib;
   static int jb;
   static int kb;
   static int[][] lb;
   static boolean mb;
   static boolean nb;
   static int ob;
   static int[][] pb;
   static int[][] qb;
   static int[][] rb;
   public static int sb;
   public static int tb;
   public static int ub;
   public static int[][] vb;
   static short[][] wb;
   static short[][] xb;
   static int[] yb;
   static int[][] zb;
   static int aB;
   static int[] bB;
   static Vector[] cB;
   static short[] dB;
   static short[][] eB;
   static byte[] fB;
   static byte[] gB;
   static byte[][] hB;
   static byte[][] iB;
   static short[] jB;
   static short[][] kB;
   static short[] lB;
   static short mB;
   static byte[] nB;
   static short oB;
   static byte[][] pB;
   static boolean qB;
   static int rB;
   static int sB;
   static int tB;
   static int uB;
   public static int vB;
   public static int wB;
   public static int xB;
   public static int yB;
   public static int zB;
   public static int ac;
   public static int bc;
   public static int cc;
   public static int dc;
   public static int ec;
   public static int fc;
   public static int gc;
   static short[][] hc;
   static int ic;
   static int jc;
   static short[][] kc;
   static int lc;
   static int[] mc;
   static long nc;
   static long oc;
   static long pc;
   static long qc;
   static long rc;
   static int sc;
   static int tc;
   static boolean uc;
   static int vc;
   static int wc;
   static Vector xc;
   static String yc;
   static boolean zc;
   static boolean aC;
   static int bC;
   static int cC;
   static int dC;
   static int eC;
   static int fC;
   static int gC;
   static int hC;
   static int iC;
   static int jC;
   static int kC;
   static int lC;
   static int mC;
   static int nC;
   static boolean oC;
   static boolean pC;
   static int qC;
   static boolean rC;
   static int[] sC;
   static boolean tC;
   static boolean uC;
   static Image vC;
   static Graphics wC;
   static boolean xC;
   static boolean yC;
   static int zC;
   static int ad;
   static Vector bd;
   static int cd;
   static int dd;
   static int ed;
   static boolean fd;
   static int gd;
   static int hd;
   static int id;
   static int jd;
   static long kd;
   public static int ld;
   public static int md;
   public static short nd;
   static int[] od;
   static int[] pd;
   public static boolean qd;
   public static int rd;
   public static int sd;
   public static int td;
   public static int ud;
   public static long vd;
   public static int wd;
   public static int xd;
   static int yd;
   static int zd;
   static int[][] aD;
   static short[][] bD;
   static short[][] cD;
   static Image[] dD;
   static int eD;

   protected void keyPressed(int var1) {
      A();
      B();
      byte var2 = -1;
      switch (var1) {
         case -7:
            var2 = 17;
            break;
         case -6:
            var2 = 18;
            break;
         case -5:
            var2 = 4;
            break;
         case -4:
            var2 = 2;
            break;
         case -3:
            var2 = 1;
            break;
         case -2:
            var2 = 3;
            break;
         case -1:
            var2 = 0;
            break;
         case 35:
            var2 = 15;
            break;
         case 42:
            var2 = 16;
            break;
         case 48:
            var2 = 5;
            break;
         case 49:
            var2 = 6;
            break;
         case 50:
            var2 = 7;
            break;
         case 51:
            var2 = 8;
            break;
         case 52:
            var2 = 9;
            break;
         case 53:
            var2 = 10;
            break;
         case 54:
            var2 = 11;
            break;
         case 55:
            var2 = 12;
            break;
         case 56:
            var2 = 13;
            break;
         case 57:
            var2 = 14;
      }

      if (var2 >= 0) {
         if (yd != 2 && yd != 1) {
            v[var2] = 20;
            w[var2] = 0;
         } else {
            m = 0L;
         }
      }

   }

   protected void keyRepeated(int var1) {
   }

   protected void keyReleased(int var1) {
      switch (var1) {
         case -7:
            w[17] = 10;
            break;
         case -6:
            w[18] = 10;
            break;
         case -5:
            w[4] = 10;
            break;
         case -4:
            w[2] = 10;
            break;
         case -3:
            w[1] = 10;
            break;
         case -2:
            w[3] = 10;
            break;
         case -1:
            w[0] = 10;
            break;
         case 35:
            w[15] = 10;
            break;
         case 42:
            w[16] = 10;
            break;
         case 48:
            w[5] = 10;
            break;
         case 49:
            w[6] = 10;
            break;
         case 50:
            w[7] = 10;
            break;
         case 51:
            w[8] = 10;
            break;
         case 52:
            w[9] = 10;
            break;
         case 53:
            w[10] = 10;
            break;
         case 54:
            w[11] = 10;
            break;
         case 55:
            w[12] = 10;
            break;
         case 56:
            w[13] = 10;
            break;
         case 57:
            w[14] = 10;
      }

   }

   static void A() {
      for(int var0 = 0; var0 < 22; ++var0) {
         w[var0] = 10;
      }

   }

   static void B() {
      for(int var7 = 0; var7 < t; ++var7) {
         byte[] var6 = s[var7];
         byte var0 = var6[0];
         int var5 = A(var0);
         int var4 = var6.length;
         boolean var3 = false;
         boolean var2 = false;

         for(int var1 = 2; var1 < var4; ++var1) {
            var0 = var6[var1];
            if (v[var0] == 20) {
               var2 = true;
            } else if (v[var0] == 30) {
               var3 = true;
            }
         }

         if (var2) {
            u[var5] = 5;
         } else if (var3) {
            u[var5] = 10;
         } else {
            u[var5] = 0;
         }
      }

      for(int var9 = 0; var9 < 22; ++var9) {
         if (v[var9] == 20) {
            v[var9] = 30;
         }

         if (w[var9] == 10 || w[var9] == 40) {
            v[var9] = 10;
            w[var9] = 0;
         }
      }

   }

   static int A(int var0) {
      int var3 = -1;

      for(int var2 = t - 1; var2 >= 0; --var2) {
         byte[] var1 = s[var2];
         if (var0 == var1[0]) {
            var3 = var2;
            break;
         }
      }

      return var3;
   }

   static boolean B(int var0) {
      boolean var3 = false;
      int var1 = A(var0);
      if (var1 >= 0) {
         var3 = u[var1] == 5;
         if (!var3) {
            byte[] var2 = s[var1];
            var1 = u[var1] == 10;
            if (var1) {
               var1 = var2[1] == 15;
               var3 = (boolean)var1;
               if ((var0 == 55 || var0 == 60) && (!HG.EA(HG.sa) || HG.sa == 2)) {
                  var3 = false;
               }
            }
         }
      }

      return var3;
   }

   static void C() {
      int var1 = u.length;

      for(int var0 = 0; var0 < var1; ++var0) {
         u[var0] = 0;
      }

   }

   public static void A(String var0, int var1, int var2, int var3, Graphics var4) {
      int var6 = x[var3 * 10 + 4];
      short var16 = x[var3 * 10 + 0];
      short var15 = x[var3 * 10 + 1];
      int var14 = x[var3 * 10 + 2];
      int var13 = x[var3 * 10 + 3];
      int var5 = (var6 & 256) == 256;
      boolean var12 = (var6 & 128) == 128;
      boolean var11 = (var6 & 512) == 512;
      if (var5) {
         short var10 = x[var3 * 10 + 6];
         short var9 = x[var3 * 10 + 7];
         int var8 = var10 + x[var3 * 10 + 8];
         int var7 = var9 + x[var3 * 10 + 9];
         var6 = var16 + var14;
         var5 = var15 + var13;
         if (var16 < var10) {
            var16 = var10;
         }

         if (var15 < var9) {
            var15 = var9;
         }

         if (var6 > var8) {
            var14 -= var6 - var8;
         }

         if (var5 > var7) {
            var13 -= var5 - var7;
         }
      }

      var4.setClip(var16, var15, var14, var13);
      if (var3 != 9) {
         var2 += 2;
      }

      if (var12) {
         var3 = var4.getColor();
         var4.setColor(1);
         var4.drawString(var0, var1 + 2, var2 + 2, 20);
         var4.drawString(var0, var1 + 2, var2 + 1, 20);
         var4.drawString(var0, var1 + 2, var2, 20);
         var4.drawString(var0, var1 + 1, var2 + 2, 20);
         var4.drawString(var0, var1 + 1, var2, 20);
         var4.drawString(var0, var1, var2 + 2, 20);
         var4.drawString(var0, var1, var2 + 1, 20);
         var4.drawString(var0, var1, var2, 20);
         var4.setColor(var3);
         var4.drawString(var0, var1 + 1, var2 + 1, 20);
      } else if (var11) {
         var3 = var4.getColor();
         var4.setColor(1);
         var4.drawString(var0, var1 + 1, var2 + 1, 20);
         var4.setColor(var3);
         var4.drawString(var0, var1, var2, 20);
      } else {
         var4.drawString(var0, var1, var2, 20);
      }

   }

   public static void A(int var0, boolean var1) {
      if (var1) {
         x[var0 * 10 + 5] = 1;
      } else {
         x[var0 * 10 + 5] = 0;
      }

   }

   public static void A(int var0, int var1, int var2, int var3, int var4) {
      x[var0 * 10 + 6] = (short)var1;
      x[var0 * 10 + 7] = (short)var2;
      x[var0 * 10 + 8] = (short)var3;
      x[var0 * 10 + 9] = (short)var4;
   }

   public static void A(int var0, int var1, int var2, int var3, int var4, int var5) {
      x[var0 * 10 + 0] = (short)var1;
      x[var0 * 10 + 1] = (short)var2;
      x[var0 * 10 + 2] = (short)var3;
      x[var0 * 10 + 3] = (short)var4;
      x[var0 * 10 + 4] = (short)var5;
      A(var0, true);
   }

   public static void A(int var0, int var1, int var2) {
      y[var0 * 3 + 0] = (short)var1;
      y[var0 * 3 + 1] = (short)var2;
      y[var0 * 3 + 2] = 0;
   }

   public static void A(String var0, int var1, Font var2, Graphics var3) {
      if (x[var1 * 10 + 5] == 1) {
         short var4 = x[var1 * 10 + 4];
         var4 = (var4 & 32) == 32;
         String[] var6;
         if (var4) {
            var6 = HG.A(var0, var2, x[var1 * 10 + 2], 0);
         } else {
            var6 = aa;
            var6[0] = var0;
         }

         A(var6, var1, var2, var3);
      }

   }

   public static void A(String[] var0, int var1, Font var2, Graphics var3) {
      if (x[var1 * 10 + 5] == 1) {
         int var9 = x[var1 * 10 + 4];
         short var8 = x[var1 * 10 + 0];
         int var7 = x[var1 * 10 + 1];
         short var6 = x[var1 * 10 + 2];
         int var5 = x[var1 * 10 + 3];
         int var4 = var2.getHeight();
         if ((var9 & 8) == 8) {
            var7 += (var5 - var4) / 2;
         }

         String[] var24 = var0;
         int var23 = var0.length * var4;
         int var22 = var2.stringWidth(var0[0]);
         boolean var21 = (var9 & 1) == 1;
         boolean var20 = (var9 & 2) == 2;
         boolean var19 = (var9 & 4) == 4;
         int var25 = (var9 & 16) == 16;
         boolean var18 = (var9 & 64) == 64;
         if ((var9 & 128) == 128) {
            boolean var10000 = true;
         } else {
            boolean var32 = false;
         }

         if ((var9 & 512) == 512) {
            boolean var33 = true;
         } else {
            boolean var34 = false;
         }

         if ((var9 & 32) == 32) {
            boolean var35 = true;
         } else {
            boolean var36 = false;
         }

         int var17 = 0;
         boolean var16 = y[var1 * 3 + 0] != 0;
         int var15 = 0;
         short var14 = y[var1 * 3 + 0];
         short var13 = y[var1 * 3 + 1];
         boolean var12 = false;
         int var11 = -1;
         if (!var18) {
            if (var25) {
               int var10 = var22 - var6 + 20;
               var9 = y[var1 * 3 + 2];
               if (var9 < 0) {
                  var9 = -var9;
               }

               if (var22 > var6) {
                  var12 = true;
                  if (var9 >= var10) {
                     var11 = var22 + 20;
                  }
               } else if (var13 == 0) {
                  y[var1 * 3 + 2] = 0;
               }

               if (var23 > var5) {
                  var12 = true;
                  if (var23 <= var9) {
                     y[var1 * 3 + 2] = (short)var5;
                  }
               } else if (var14 == 0) {
                  y[var1 * 3 + 2] = 0;
               }
            }
         } else if (var25) {
            if (var22 > var6) {
               var12 = true;
            } else if (var13 == 0) {
               y[var1 * 3 + 2] = 0;
            }

            if (var23 > var5) {
               var12 = true;
            } else if (var14 == 0) {
               y[var1 * 3 + 2] = 0;
            }
         }

         if (var18 && var12) {
            var25 = y[var1 * 3 + 2];
            var5 -= var23;
            z[var1 * 1 + 0] = 0;
            if (var25 < var5) {
               y[var1 * 3 + 2] = (short)var5;
               z[var1 * 1 + 0] = 1;
            }

            if (var25 > 0) {
               y[var1 * 3 + 2] = 0;
               z[var1 * 1 + 0] = 2;
            }
         }

         var3.setFont(var2);

         for(int var31 = 0; var31 < var24.length; ++var31) {
            var25 = var2.stringWidth(var24[var31]);
            if (var25 > var15) {
               var15 = var25;
            }

            if (var21) {
               var17 = var8;
            } else if (var20) {
               var17 = var8 + (var6 - var25);
            } else if (var19) {
               var17 = var8 + (var6 - var25 >> 1);
               if (var17 < x[var1 * 10 + 0]) {
                  var17 = x[var1 * 10 + 0];
               }
            }

            var5 = var7;
            if (var16) {
               var14 = y[var1 * 3 + 0];
               if (var14 != 0) {
                  var17 += y[var1 * 3 + 2];
                  if (var25 > var6 && var17 + var11 <= x[var1 * 10 + 0] && var11 != -1) {
                     y[var1 * 3 + 2] = 0;
                  }
               }
            } else {
               var5 = var7 + y[var1 * 3 + 2];
            }

            A(var24[var31], var17, var5 + var31 * var4, var1, var3);
            if (var11 > 0) {
               A(var24[var31], var17 + var11, var5 + var31 * var4, var1, var3);
            }
         }

         if (var12) {
            var2.stringWidth(var24[0]);
            if (!var18) {
               if (var14 != 0) {
                  short[] var37 = y;
                  var37[var1 * 3 + 2] += var14;
               } else {
                  short[] var38 = y;
                  var38[var1 * 3 + 2] += var13;
               }
            }
         }
      }

   }

   public static boolean D() {
      if (q == 210222556L) {
         L(100000);
         va += 100000;
         return true;
      } else if (q == 210291114L) {
         long var11 = oc;
         oc = Long.MAX_VALUE;
         JA();
         oc = var11;
         pa = true;
         return true;
      } else if (q == 41231681452L) {
         for(int var14 = 0; var14 < 50; ++var14) {
            int var9 = lA[var14][5];
            if (var9 >= 0) {
               var9 = (short)((lA[var14][12] & -65536) >> 16);
               int[] var10000 = lA[var14];
               var10000[12] &= -65536;
               var10000 = lA[var14];
               var10000[12] |= (short)var9 & '\uffff';
            }
         }

         return true;
      } else if (q == 507272L) {
         OA(0);
         return true;
      } else if (q == 41790588826L) {
         mb = !mb;
         return true;
      } else if (q == 629383L) {
         int var15 = ua;
         ua = Integer.MAX_VALUE;

         for(int var13 = 0; var13 < 50; ++var13) {
            if (lA[var13][5] >= 0) {
               if (lA[var13][6] >= 0) {
                  lA[var13][6] = -1;
                  lA[var13][7] = 0;
                  MA(var13);
               }

               int var8 = L((short)(lA[var13][0] & '\uffff'), (short)((lA[var13][0] & -65536) >> 16), 2);
               if (var8 == 99) {
                  lA[var13][6] = -1;
                  lA[var13][7] = 0;
                  MA(var13);
               }
            }
         }

         ua = var15;
         return true;
      } else if (q == 160148414L) {
         for(int var2 = 0; var2 < nA.length; ++var2) {
            I(nA[var2][0], nA[var2][1], var2);
            J(nA[var2][0], nA[var2][1], var2);

            for(int var12 = 0; var12 < lA.length; ++var12) {
               int var6 = nA[var2][0];
               if (lA[var12][5] >= 0) {
                  var6 = (mA[lA[var12][5]][18] >> var6 & 1) == 1;
                  if (var6) {
                     lA[var12][10] = -1;
                     lA[var12][11] = 0;
                     lA[var12][9] = var2;
                     B(var12, false);
                  }
               }
            }
         }

         HA();
         return true;
      } else if (q == 2608769982L) {
         for(int var5 = 0; var5 < nA.length; ++var5) {
            I(nA[var5][0], nA[var5][1], var5);
         }

         return true;
      } else if (q == 862441033100L) {
         for(int var4 = 0; var4 < 30; ++var4) {
            vA[var4][22] = -1;
         }

         return true;
      } else if (q == 37473716185L) {
         nb = !nb;
         return true;
      } else if (q == 37724395933L) {
         for(int var1 = 0; var1 < yA.length; ++var1) {
            for(int var3 = 0; var3 < yA[var1].length; ++var3) {
               yA[var1][var3] = 100;
            }
         }

         xC = false;
         return true;
      } else {
         if (q == 213814492L) {
            vc = 4095;
            wc = 4095;
         } else if (q == 2377833883L) {
            for(int var0 = 0; var0 < rA.length; ++var0) {
               vB |= 1 << var0;
            }
         } else if (q == 160996218L && oa) {
            ib = 24;
            ac = 4;
         }

         return false;
      }
   }

   public static int C(int var0) {
      int var2 = 0;

      for(int var1 = 31; var1 >= 0; --var1) {
         if ((var0 >> var1 & 1) == 1) {
            ++var2;
         }
      }

      return var2;
   }

   public static final void A(int[] var0, int[] var1, int[] var2) {
      for(int var3 = 2; var3 > 0; var2[var3] = var0[var3] + var1[var3]) {
         --var3;
      }

   }

   public static final void A(int[] var0, int var1, int[] var2) {
      for(int var3 = 2; var3 > 0; var2[var3] = var0[var3] * var1) {
         --var3;
      }

   }

   public static final void B(int[] var0, int var1, int[] var2) {
      for(int var3 = 2; var3 > 0; var2[var3] = var0[var3] / var1) {
         --var3;
      }

   }

   public static final int A(int[] var0) {
      if (var0.length > 2) {
         return B(var0);
      } else {
         long var1 = (long)var0[0];
         long var3 = (long)var0[1];
         long var5 = var1 * var1;
         long var2 = var3 * var3;
         var2 = var5 + var2;
         int var7 = (int)var2;
         boolean var6 = false;
         if (var2 != (long)var7) {
            var7 = (int)(var2 + 128L >> 8);
            var6 = true;
         }

         var7 = E(var7);
         if (var6) {
            var7 <<= 4;
         }

         return var7;
      }
   }

   public static final int B(int[] var0) {
      if (var0.length <= 2) {
         return A(var0);
      } else {
         long var3 = (long)var0[0];
         long var1 = (long)var0[1];
         long var5 = (long)var0[2];
         var3 *= var3;
         long var7 = var1 * var1;
         var5 *= var5;
         long var2 = var3 + var7 + var5;
         int var9 = (int)var2;
         boolean var8 = false;
         if (var2 != (long)var9) {
            var9 = (int)(var2 + 512L >> 10);
            var8 = true;
         }

         var9 = E(var9);
         if (var8) {
            var9 <<= 5;
         }

         return var9;
      }
   }

   public static final long A(int[] var0, int[] var1) {
      long var2 = (long)(var0[0] - var1[0]);
      long var4 = (long)(var0[1] - var1[1]);
      return var2 * var2 + var4 * var4;
   }

   public static final void B(int[] var0, int[] var1) {
      int var3 = A(var0);
      if (var3 != 0) {
         for(int var2 = 0; var2 < var0.length; ++var2) {
            var1[var2] = (var0[var2] << 8) / var3;
         }
      } else {
         for(int var4 = 0; var4 < var0.length; ++var4) {
            var1[var4] = 0;
         }
      }

   }

   public static final void C(int[] var0, int var1, int[] var2) {
      B(var0, var2);

      for(int var3 = 0; var3 < var2.length; ++var3) {
         var2[var3] = var2[var3] * var1 >> 8;
      }

   }

   public static final int D(int var0) {
      return var0 > 0 ? var0 : -var0;
   }

   public static int E(int var0) {
      if (var0 >= 65536) {
         if (var0 >= 16777216) {
            if (var0 >= 268435456) {
               if (var0 >= 1073741824) {
                  var0 = ta[var0 >> 24] << 8;
               } else {
                  var0 = ta[var0 >> 22] << 7;
               }
            } else if (var0 >= 67108864) {
               var0 = ta[var0 >> 20] << 6;
            } else {
               var0 = ta[var0 >> 18] << 5;
            }

            int var8 = var0 + 1 + var0 / var0 >> 1;
            var0 = var8 + 1 + var0 / var8 >> 1;
            int var12;
            if (var0 * var0 > var0) {
               --var0;
               var12 = var0;
            } else {
               var12 = var0;
            }

            return var12;
         } else {
            if (var0 >= 1048576) {
               if (var0 >= 4194304) {
                  var0 = ta[var0 >> 16] << 4;
               } else {
                  var0 = ta[var0 >> 14] << 3;
               }
            } else if (var0 >= 262144) {
               var0 = ta[var0 >> 12] << 2;
            } else {
               var0 = ta[var0 >> 10] << 1;
            }

            var0 = var0 + 1 + var0 / var0 >> 1;
            int var11;
            if (var0 * var0 > var0) {
               --var0;
               var11 = var0;
            } else {
               var11 = var0;
            }

            return var11;
         }
      } else if (var0 >= 256) {
         if (var0 >= 4096) {
            if (var0 >= 16384) {
               var0 = ta[var0 >> 8] + 1;
            } else {
               var0 = (ta[var0 >> 6] >> 1) + 1;
            }
         } else if (var0 >= 1024) {
            var0 = (ta[var0 >> 4] >> 2) + 1;
         } else {
            var0 = (ta[var0 >> 2] >> 3) + 1;
         }

         int var10000;
         if (var0 * var0 > var0) {
            --var0;
            var10000 = var0;
         } else {
            var10000 = var0;
         }

         return var10000;
      } else {
         return var0 >= 0 ? ta[var0] >> 4 : -1;
      }
   }

   public static void E() {
   }

   public static void F() {
      wA = new short[64][64];
      xA = new int[64][64];
      yA = new byte[64][64];
      ab = new short[64][64];
      vA = new int[30][40];
      lA = new int[50][25];
   }

   public static void G() {
      for(int var1 = 0; var1 < 64; ++var1) {
         for(int var0 = 0; var0 < 64; ++var0) {
            wA[var1][var0] = -1;
            ab[var1][var0] = -1;
         }
      }

      for(int var2 = 0; var2 < lA.length; ++var2) {
         int[] var6 = lA[var2];
         AB((short)(var6[23] & '\uffff'));
         AB((short)((var6[23] & -65536) >> 16));

         for(int var3 = 0; var3 < var6.length; ++var3) {
            var6[var3] = -1;
         }

         lA[var2] = var6;
      }

      for(int var7 = 0; var7 < 64; ++var7) {
         for(int var4 = 0; var4 < 64; ++var4) {
            yA[var7][var4] = 0;
         }
      }

      AB(vb[13][0]);
      AB(vb[12][0]);
      AB(vb[11][0]);
      AB(sa);
      H();
      I();
      J();

      for(int var5 = 0; var5 < oA.length; ++var5) {
         oA[var5][8] = 0;
      }

   }

   public static void H() {
      for(int var2 = 0; var2 < vA.length; ++var2) {
         int[] var1 = vA[var2];
         AB(var1[37]);

         for(int var0 = 0; var0 < var1.length; ++var0) {
            var1[var0] = 0;
         }

         var1[26] = -1;
         var1[3] = -1;
         var1[37] = -1;
         vA[var2] = var1;
      }

   }

   public static void I() {
      for(int var1 = 0; var1 < rb.length; ++var1) {
         for(int var0 = 0; var0 < rb[var1].length; ++var0) {
            rb[var1][var0] = -1;
         }
      }

   }

   public static void J() {
      for(int var1 = 0; var1 < qb.length; ++var1) {
         for(int var0 = 0; var0 < qb[var1].length; ++var0) {
            qb[var1][var0] = -1;
         }
      }

   }

   public static void B(int var0, int var1, int var2) {
      int var4 = L();
      if (var4 >= 0) {
         int[] var3 = qb[var4];
         var3[0] = var0;
         var3[1] = var1;
         var3[2] = HG.A(-1548, 1548);
         var3[3] = HG.A(-256, -512);
         var3[4] = HG.A(128, 386);
         var3[5] = HG.A(500, 1500);
         var3[6] = var3[5];
         var3[7] = var2;
         qb[var4] = var3;
      }

   }

   public static void K() {
      for(int var1 = 0; var1 < 45; ++var1) {
         int[] var0 = qb[var1];
         if (var0[5] > 0) {
            var0[0] += var0[2];
            var0[1] += var0[3];
            var0[3] += var0[4];
            var0[5] = (int)((long)var0[5] - g);
         }
      }

   }

   public static void A(Graphics var0) {
      for(int var2 = 0; var2 < 45; ++var2) {
         int[] var1 = qb[var2];
         if (var1[5] > 0) {
            A(var0, var1[0], var1[1], var1[5], var1[6], var1[7]);
         }
      }

   }

   public static int L() {
      for(int var1 = 0; var1 < 45; ++var1) {
         int var0 = qb[var1][5];
         if (var0 <= 0) {
            return var1;
         }
      }

      return -1;
   }

   public static boolean B(int var0, int var1, int var2, int var3, int var4, int var5) {
      boolean var6 = true;
      if (var4 == 2) {
         db[0] = var2 - var0;
         db[1] = var3 - var1;
         var2 = A(db);
         C(db, 1024, eb);
         var2 = var2 / 1024 + 1;
         var0 = var0;
         int var10 = var1;
         int var9 = -1;
         int var8 = -1;
         int var7 = 0;

         while(true) {
            if (var7 >= var2) {
               return var6;
            }

            label53: {
               var0 += eb[0];
               var10 += eb[1];
               var4 = var0 >> 13;
               var3 = var10 >> 13;
               if (var9 != var4 || var8 != var3) {
                  var1 = D(var4, var3);
                  if (var1 >= 0 && var1 != var5) {
                     if (var1 >= 100) {
                        var1 -= 100;
                     }

                     var3 = lA[var1][5];
                     if (var3 < 0 || var3 >= mA.length) {
                        break;
                     }

                     var3 = mA[var3][3];
                     if (var3 != 2 && var3 != 6 && (lA[var1][13] >> 7 & 1) != 1) {
                        break;
                     }
                     break label53;
                  }
               }

               var9 = var4;
               var8 = var3;
            }

            ++var7;
         }

         var6 = false;
      }

      return var6;
   }

   public static void A(int var0, int var1, int var2, int var3, int var4, int var5, int var6, int var7, int var8) {
      var0 = B(var0, var1, var2, var3, var4, var5, var6, var7, var8);
      if (var0 >= 0 && var0 < rb.length) {
         rb[var0][13] = 5;
      }

   }

   public static int B(int var0, int var1, int var2, int var3, int var4, int var5, int var6, int var7, int var8) {
      int var10 = N();
      if (var10 >= 0) {
         int[] var9 = rb[var10];
         var9[0] = var0;
         var9[1] = var1;
         var9[16] = 0;
         var9[5] = var2;
         var9[6] = var3;
         var9[7] = var5;
         var9[8] = var6;
         var9[10] = var8;
         var9[9] = var7;
         var9[15] = 0;
         var9[14] = 0;
         int var12 = -1;
         switch (var7) {
            case 1:
               int var26 = vA[var8][3];
               if ((vA[var8][5] >> 9 & 1) == 1) {
                  var12 = 5;
               } else {
                  var12 = rA[var26][15];
               }

               var5 = 0;
               if (rA[var26][9] > 0) {
                  var5 = rA[var26][9] + vA[var8][35] * 1;
               } else if (rA[var26][8] > 0) {
                  var5 = rA[var26][8] + vA[var8][35] * 1;
               }

               var9[11] = var5;
               var9[14] = vA[var8][32];
               var9[15] = 0;
               var5 = lA[var6][5];
               if (var5 >= 0 && var5 < 100 && mA[var5][3] == 2) {
                  var5 = (short)(mA[var5][9] & '\uffff');
                  var9[15] = (short)(aD[var5][6] & '\uffff') * 8192 * -1 / 24;
               }
               break;
            case 2:
               int var11 = lA[var8][5];
               var12 = (short)(mA[var11][16] & '\uffff');
               var9[11] = A((int[])lA[var8], 0);
               var9[14] = 0;
               var9[15] = vA[var6][32];
               var5 = (short)(mA[var11][9] & '\uffff');
               var5 = (short)(aD[var5][8] & '\uffff');
               if ((var5 & 4) == 4) {
                  var5 = (short)(lA[var8][23] & '\uffff');
                  if (var5 >= 0) {
                     int[] var10000 = pb[var5];
                     var10000[3] &= -65536;
                     var10000 = pb[var5];
                     var10000[3] |= 1;
                  }
               }
         }

         var9[13] = var12;
         var9[16] = var9[14];
         if (HG.HA(1)) {
            db[0] = var0;
            db[1] = var1;
            eb[0] = da;
            eb[1] = ea;
            long var13 = A(db, eb);
            if (var13 <= 1073741824L) {
               label59:
               switch (var12) {
                  case 0:
                  case 3:
                  case 4:
                     qa.addElement(new Integer(9));
                     break;
                  case 1:
                  case 2:
                  case 7:
                  case 8:
                     qa.addElement(new Integer(19));
                     break;
                  case 5:
                     switch (var7) {
                        case 1:
                           if (vA[var8][3] == 7) {
                              qa.addElement(new Integer(20));
                           } else {
                              qa.addElement(new Integer(15));
                           }
                           break label59;
                        case 2:
                           qa.addElement(new Integer(11));
                        default:
                           break label59;
                     }
                  case 6:
                     qa.addElement(new Integer(10));
                     break;
                  case 9:
                     qa.addElement(new Integer(12));
                     break;
                  case 10:
                     qa.addElement(new Integer(11));
               }
            }
         }

         var5 = var9[15] - var9[14];
         fb[0] = var2 - var0;
         fb[1] = var3 - var1;
         fb[2] = var5;
         C(fb, 1024, gb);
         var9[2] = gb[0];
         var9[3] = gb[1];
         var9[17] = gb[2];
         var9[18] = var9[2];
         var9[19] = var9[3] - var9[17];
         var9[4] = var4 / 1024;
         var0 = 0;
         var2 = 0;
         var1 = 0;
         if (var9[2] != 0) {
            var0 = fb[0] / var9[2];
         }

         if (var9[3] != 0) {
            var2 = fb[1] / var9[3];
         }

         if (var9[17] != 0) {
            var1 = fb[2] / var9[17];
         }

         var0 = var0;
         if (var2 > var0) {
            var0 = var2;
         }

         if (var1 > var0) {
            var0 = var1;
         }

         var9[20] = var0;
      }

      return var10;
   }

   public static void M() {
      for(int var10 = 0; var10 < 80; ++var10) {
         int var1 = rb[var10][7];
         if (var1 >= 0) {
            int[] var9 = rb[var10];
            int var8 = var9[5];
            int var7 = var9[6];

            for(int var6 = 0; var6 < var9[4]; ++var6) {
               var9[0] += var9[2];
               var9[1] += var9[3];
               var9[16] += var9[17];
               int var10002 = var9[20]--;
               boolean var5 = false;
               if (var9[20] <= 0) {
                  var5 = true;
               }

               int var4 = var9[0] >> 13;
               int var3 = var9[1] >> 13;
               int var2 = D(var4, var3);
               if (var2 >= 50) {
                  var2 -= 50;
               }

               if (var2 >= 0 && var2 < 50 && (lA[var2][13] >> 7 & 1) != 1) {
                  switch (var9[7]) {
                     case 1:
                        int var11 = mA[lA[var2][5]][3];
                        if (var11 != 2 && var11 != 6 && (lA[var2][13] >> 7 & 1) != 1) {
                           label121: {
                              var11 = lA[var9[10]][14];
                              if (var11 >= 0 && var11 < vA.length) {
                                 var1 = vA[var11][0] >> 13;
                                 var11 = vA[var11][1] >> 13;
                                 if (var1 == var4 && var11 == var3) {
                                    break label121;
                                 }
                              }

                              if (var2 != var9[10] && var9[16] <= 0) {
                                 QA(var9[10]);
                                 rb[var10][7] = -1;
                                 int[] var10000 = lA[var9[10]];
                                 var10000[24] &= 65535;
                                 var10000 = lA[var9[10]];
                                 var10000[24] |= -65536;
                                 WA(var9[10]);
                              }
                           }
                        }
                        break;
                     case 2:
                        int var0 = var9[8];
                        if (var0 != var2) {
                           var9[8] = var2;
                           var8 = lA[var9[8]][17];
                           var7 = lA[var9[8]][18];
                        }
                  }
               }

               db[0] = var8;
               db[1] = var7;
               eb[0] = var9[0];
               eb[1] = var9[1];
               long var14 = A(db, eb);
               if (var14 < 4500000L) {
                  switch (var9[7]) {
                     case 1:
                        int var20 = A(var9[10], var9[8]);
                        if (!nb) {
                           if (oA[3][8] == 1) {
                              oA[3][8] = 0;
                              vA[var9[8]][22] = 0;
                           } else {
                              int[] var41 = vA[var9[8]];
                              var41[22] -= var20;
                           }
                        }

                        if (var9[13] != 6) {
                           var9[7] = -1;
                        }

                        int[] var42 = lA[var9[10]];
                        var42[24] &= 65535;
                        var42 = lA[var9[10]];
                        var42[24] |= -65536;
                        WA(var9[10]);
                        break;
                     case 2:
                        var2 = var9[11];
                        var1 = C(lA[var9[8]]) * var2;
                        int var16 = var1 / 100;
                        if (var1 % 100 >= 50) {
                           ++var16;
                        }

                        var16 = var2 - var16;
                        if (var16 <= 0) {
                           var16 = 1;
                        }

                        if (!mb && oA[7][8] <= 0) {
                           zB += var16;
                           var1 = (short)(lA[var9[8]][22] & '\uffff');
                           if (var1 > 0) {
                              var1 -= var16;
                              if (var1 < 0) {
                                 var16 = var1 * -1;
                                 var1 = 0;
                                 int[] var31 = lA[var9[8]];
                                 var31[22] &= 65535;
                                 var31 = lA[var9[8]];
                                 var31[22] |= 0;
                                 var31 = lA[var9[8]];
                                 var31[8] = (int)((long)var31[8] & -2L);
                                 var31 = lA[var9[8]];
                                 var31[8] = (int)((long)var31[8] & -3L);
                              } else {
                                 var16 = (short)((lA[var9[8]][23] & -65536) >> 16);
                                 if (var16 >= 0) {
                                    int[] var35 = pb[var16];
                                    var35[3] &= -65536;
                                    var35 = pb[var16];
                                    var35[3] |= 1;
                                 }

                                 var16 = 0;
                              }

                              int[] var37 = lA[var9[8]];
                              var37[22] &= -65536;
                              var37 = lA[var9[8]];
                              var37[22] |= (short)var1 & '\uffff';
                           }

                           var1 = (short)(lA[var9[8]][12] & '\uffff');
                           var16 = var1 - var16;
                           int[] var39 = lA[var9[8]];
                           var39[12] &= -65536;
                           var39 = lA[var9[8]];
                           var39[12] |= (short)var16 & '\uffff';
                           if (var16 <= (short)((lA[var9[8]][12] & -65536) >> 16) * 33 / 100 && var1 > (short)((lA[var9[8]][12] & -65536) >> 16) * 33 / 100) {
                              HG.M(16);
                           }
                        }

                        var9[7] = -1;
                  }

                  if (HG.A(3) == 0) {
                     B(var9[0], var9[1] - var9[16], 0);
                  }
                  break;
               }

               int var15 = var9[16];
               var1 = M(var4, var3) * 8192;
               if (var15 < var1) {
                  QA(var9[10]);
                  rb[var10][7] = -1;
               }

               if (var5) {
                  if (var9[7] == 1) {
                     int[] var29 = lA[var9[10]];
                     var29[24] &= 65535;
                     var29 = lA[var9[10]];
                     var29[24] |= -65536;
                     WA(var9[10]);
                  }

                  var9[7] = -1;
               }
            }

            rb[var10] = var9;
         }
      }

   }

   public static void B(Graphics var0) {
      var0.setClip(0, 0, i, j);

      for(int var5 = 0; var5 < 80; ++var5) {
         int var4 = rb[var5][7];
         if (var4 > 0) {
            int var3 = rb[var5][0];
            int var2 = rb[var5][1];
            int var1 = rb[var5][16];
            if (var4 != 1) {
               var0.setColor(k[12]);
            } else {
               var0.setColor(k[8]);
            }

            B(var0, var3, var2, var1, var5);
         }
      }

   }

   public static int N() {
      for(int var1 = 0; var1 < 80; ++var1) {
         int var0 = rb[var1][7];
         if (var0 <= 0) {
            return var1;
         }
      }

      return -1;
   }

   public static int A(int var0, int var1) {
      int var3 = vA[var1][3];
      if (var3 == 8 && (vA[var1][5] >> 15 & 1) != 1) {
         return 0;
      } else {
         int var2 = A((int[])lA[var0], 1);
         var1 = A((int[])lA[var0], 2);
         int var6 = A((int[])lA[var0], 3);
         if (var3 >= 0 && var3 < rA.length) {
            int[] var7 = rA[var3];
            int var5 = var7[5] * var2;
            int var4 = var7[6] * var1;
            var3 = var7[7] * var6;
            int var8 = var5 / 100;
            if (var5 % 100 >= 50) {
               ++var8;
            }

            var2 -= var8;
            var8 = var4 / 100;
            if (var4 % 100 >= 50) {
               ++var8;
            }

            var1 -= var8;
            var8 = var3 / 100;
            if (var3 % 100 >= 50) {
               ++var8;
            }

            var8 = var6 - var8;
            if (var2 < 0) {
               var2 = 0;
            }

            if (var1 < 0) {
               var1 = 0;
            }

            if (var8 < 0) {
               var8 = 0;
            }

            var8 = var2 + var1 + var8;
            if (var8 == 0) {
               var8 = 1;
            }

            return var8;
         } else {
            return 0;
         }
      }
   }

   public static void O() {
      int var0 = ya;
      int var3 = E(wa / 50) + 1;
      if (var3 > var0 && var3 % 3 == 0) {
         int var2 = C(vc);
         if (var2 >= 0 && var2 < oA.length) {
            vc |= 1 << var2;
            wc |= 1 << var2;
            int var1 = oA[var2][7];

            for(int var9 = 0; var9 < mA.length; ++var9) {
               if (var1 == mA[var9][0]) {
                  var1 = var9;
                  break;
               }
            }

            if (var2 == 0) {
               ld = 1;
               String var10 = HG.I(65548) + "\n" + HG.I(oA[var2][1]) + " (" + HG.I(mA[var1][2]) + ")";
               A(var10);
               A(HG.I(65547) + " " + HG.I(110));
            } else {
               ld = 1;
               yc = yc + HG.I(65549) + "\n" + HG.I(oA[var2][1]) + " (" + HG.I(mA[var1][2]) + ")";
            }
         }
      }

      ya = var3;

      for(int var8 = 0; var8 < oA.length; ++var8) {
         if (oA[var8][8] > 0) {
            switch (oA[var8][0]) {
               case 0:
                  int[] var27 = oA[var8];
                  var27[8] = (int)((long)var27[8] - g);
                  if (oA[var8][8] < 0) {
                     xC = false;
                  }
                  break;
               case 1:
                  sb = 1;
                  break;
               case 2:
                  sb = 0;
               case 3:
               default:
                  break;
               case 4:
                  int[] var24 = oA[var8];
                  var24[8] = (int)((long)var24[8] - g);
                  if (oA[var8][8] <= 0) {
                     for(int var14 = 0; var14 < vA.length; ++var14) {
                        if ((vA[var14][5] >> 0 & 1) == 1) {
                           var24 = vA[var14];
                           var24[2] <<= 1;
                           var24 = vA[var14];
                           var24[28] >>= 1;
                        }
                     }
                  }
                  break;
               case 5:
                  if (oA[var8][8] != 1) {
                     int[] var22 = oA[var8];
                     var22[8] = (int)((long)var22[8] - g);
                     if (oA[var8][8] == 1) {
                        oA[var8][8] = 0;
                     }

                     var0 = (short)((oA[var8][4] & -65536) >> 16);
                     short var7 = (short)(oA[var8][4] & '\uffff');
                     int var6 = ba - var0;
                     int var5 = ca - var0;
                     int var4 = ba + var0 + 1;
                     var3 = ca + var0 + 1;

                     for(int var16 = 0; var16 < vA.length; ++var16) {
                        if ((vA[var16][5] >> 0 & 1) == 1) {
                           int var15 = vA[var16][0] >> 13;
                           var0 = vA[var16][1] >> 13;
                           if (HG.A(var15, var6, var4) && HG.A(var0, var5, var3)) {
                              var22 = vA[var16];
                              var22[22] -= var7;
                           }
                        }
                     }
                     break;
                  }

                  sb = 0;
                  break;
               case 6:
                  int[] var21 = oA[var8];
                  var21[8] = (int)((long)var21[8] - g);
                  break;
               case 7:
                  int[] var20 = oA[var8];
                  var20[8] = (int)((long)var20[8] - g);
                  break;
               case 8:
                  int[] var19 = oA[var8];
                  var19[8] = (int)((long)var19[8] - g);
                  break;
               case 9:
                  int[] var18 = oA[var8];
                  var18[8] = (int)((long)var18[8] - g);
                  break;
               case 10:
                  int[] var10000 = oA[var8];
                  var10000[8] = (int)((long)var10000[8] - g);
                  if (oA[10][8] <= 0) {
                     long var11 = System.currentTimeMillis();
                     hA = var11 + 10000L;
                  }
                  break;
               case 11:
                  sb = 0;
            }
         }
      }

   }

   public static void F(int var0) {
      oA[var0][8] = oA[var0][3];
      switch (var0) {
         case 1:
         case 2:
         case 5:
         case 11:
            oA[var0][8] = 1;
            break;
         case 4:
            for(int var1 = 0; var1 < vA.length; ++var1) {
               if ((vA[var1][5] >> 0 & 1) == 1) {
                  int[] var10000 = vA[var1];
                  var10000[2] >>= 1;
                  var10000 = vA[var1];
                  var10000[28] <<= 1;
               }
            }
         case 0:
            xC = false;
      }

      wc &= ~(1 << var0);
   }

   public static void P() {
      byte var7 = 0;
      if (oA[11][8] == 1) {
         var7 = 11;
      } else if (oA[2][8] == 1) {
         var7 = 2;
      }

      int var0 = (short)((oA[var7][4] & -65536) >> 16);
      ub = (short)(oA[var7][4] & '\uffff');
      int var6 = ba - var0;
      int var5 = ca - var0;
      int var4 = ba + var0 + 1;
      int var3 = ca + var0 + 1;
      int var1 = ba;
      var0 = ca;
      int[] var10000 = vb[13];
      var10000[1] &= -65536;
      var10000 = vb[13];
      var10000[1] |= (short)var1 & '\uffff';
      var10000 = vb[13];
      var10000[1] &= 65535;
      var10000 = vb[13];
      var10000[1] |= (short)var0 << 16 & -65536;

      for(int var2 = 0; var2 < vA.length; ++var2) {
         var1 = vA[var2][0] >> 13;
         var0 = vA[var2][1] >> 13;
         if (HG.A(var1, var6, var4) && HG.A(var0, var5, var3)) {
            var10000 = vA[var2];
            var10000[5] |= 2048;
            var10000 = vA[var2];
            var10000[22] -= ub;
         }
      }

      if (var7 == 2) {
         for(int var13 = 0; var13 < lA.length; ++var13) {
            var1 = lA[var13][17] >> 13;
            var0 = lA[var13][18] >> 13;
            if ((lA[var13][13] >> 7 & 1) != 1 && HG.A(var1, var6, var4) && HG.A(var0, var5, var3) && !mb && oA[7][8] <= 0) {
               var10000 = lA[var13];
               var10000[13] |= 16;
            }
         }
      }

      var10000 = pb[vb[11][0]];
      var10000[3] &= -65536;
      var10000 = pb[vb[11][0]];
      var10000[3] |= 1;
      var10000 = pb[vb[12][0]];
      var10000[3] &= -65536;
      var10000 = pb[vb[12][0]];
      var10000[3] |= 1;
      var10000 = pb[vb[13][0]];
      var10000[3] &= -65536;
      var10000 = pb[vb[13][0]];
      var10000[3] |= 1;
      oA[11][8] = 0;
      oA[2][8] = 0;
      sb = -1;
   }

   public static void Q() {
      sb = -1;
      if (oA[1][8] == 1) {
         oA[1][8] = 0;
         wc |= 2;
      } else if (oA[2][8] == 1) {
         oA[2][8] = 0;
         wc |= 4;
      } else if (oA[5][8] == 1) {
         oA[5][8] = 0;
         wc |= 32;
      } else if (oA[11][8] == 1) {
         oA[11][8] = 0;
         wc |= 2048;
      }

   }

   public static void R() {
      tb &= -65536;
      tb |= (short)ba & '\uffff';
      tb &= 65535;
      tb |= (short)ca << 16 & -65536;
      sb = -1;
      oA[5][8] = oA[5][3];
      int var2 = (short)(tb & '\uffff');
      short var1 = (short)((tb & -65536) >> 16);
      int var0 = (short)((oA[5][4] & -65536) >> 16);
      int var5 = var2 - var0;
      int var4 = var1 - var0;
      int var3 = var2 + var0;
      var2 = var1 + var0;

      for(int var7 = 0; var7 < 10; ++var7) {
         int[] var10000 = vb[var7];
         var10000[1] &= -65536;
         var10000 = vb[var7];
         var10000[1] |= (short)HG.A(var5, var3) & '\uffff';
         var10000 = vb[var7];
         var10000[1] &= 65535;
         var10000 = vb[var7];
         var10000[1] |= (short)HG.A(var4, var2) << 16 & -65536;
         if (vb[var7][0] <= 0) {
            vb[var7][0] = CB();
         }

         var10000 = pb[vb[var7][0]];
         var10000[3] &= -65536;
         var10000 = pb[vb[var7][0]];
         var10000[3] |= 1;
         var0 = HG.A(1, 5);
         var10000 = pb[vb[var7][0]];
         var10000[2] &= -65536;
         var10000 = pb[vb[var7][0]];
         var10000[2] |= (short)var0 & '\uffff';
      }

   }

   public static void A(Graphics var0, int var1, int var2) {
      if (oA[var2][8] > 0 && oA[var2][8] != 1) {
         for(int var8 = 0; var8 < 10; ++var8) {
            short var7 = (short)(vb[var8][1] & '\uffff');
            short var6 = (short)((vb[var8][1] & -65536) >> 16);
            int var5 = ((var7 * 8192 + 4096 - jC) * 24 >> 13) - 12;
            int var4 = ((var6 * 8192 + 4096 - kC) * 24 >> 13) - 12;
            int var3 = (short)(pb[vb[var8][0]][3] & '\uffff') == 1;
            if (var3) {
               if (var7 >= 0 && var6 >= 0 && var7 + 1 < yA.length && var6 + 1 < yA[0].length && yA[var7][var6] > 0) {
                  C(var0, var1, (short)(pb[vb[var8][0]][1] & '\uffff'), var5, var4);
               }

               CA(var1, vb[var8][0]);
            } else {
               var2 = (short)(tb & '\uffff');
               var6 = (short)((tb & -65536) >> 16);
               var5 = (short)((oA[5][4] & -65536) >> 16);
               var4 = var2 - var5;
               var3 = var6 - var5;
               var2 += var5;
               var5 = var6 + var5;
               int[] var10000 = vb[var8];
               var10000[1] &= -65536;
               var10000 = vb[var8];
               var10000[1] |= (short)HG.A(var4, var2) & '\uffff';
               var10000 = vb[var8];
               var10000[1] &= 65535;
               var10000 = vb[var8];
               var10000[1] |= (short)HG.A(var3, var5) << 16 & -65536;
               var10000 = pb[vb[var8][0]];
               var10000[3] &= -65536;
               var10000 = pb[vb[var8][0]];
               var10000[3] |= 1;
               var2 = HG.A(1, 5);
               var10000 = pb[vb[var8][0]];
               var10000[2] &= -65536;
               var10000 = pb[vb[var8][0]];
               var10000[2] |= (short)var2 & '\uffff';
            }
         }
      }

   }

   public static int[] B(int var0, int var1) {
      var0 = C(var0, var1);
      return G(var0);
   }

   public static int[] G(int var0) {
      if (HG.A(var0, 0, pA[0].length)) {
         int[] var1 = pA[0][var0];
         return var1;
      } else {
         return null;
      }
   }

   public static int C(int var0, int var1) {
      return HG.A(var1, 0, 64) && HG.A(var0, 0, 64) ? wA[var0][var1] : -1;
   }

   public static int A(int var0, int var1, boolean var2) {
      if (HG.A(var1, 0, 64) && HG.A(var0, 0, 64)) {
         var0 = ab[var0][var1];
         if (var0 >= 0 && var0 <= lA.length) {
            if (var2) {
               return lA[var0][5];
            }

            if ((lA[var0][13] >> 7 & 1) != 1) {
               return lA[var0][5];
            }
         }
      }

      return -1;
   }

   public static int D(int var0, int var1) {
      return HG.A(var1, 0, 64) && HG.A(var0, 0, 64) ? ab[var0][var1] : -1;
   }

   public static boolean C(int var0, int var1, int var2) {
      if (C(var0, var1) != 16) {
         return false;
      } else {
         if (E(var0, var1)) {
            var0 = A(var0, var1, true);
            if (var0 >= 100) {
               var0 -= 100;
            }

            if (var0 < 0 || var0 > mA.length || var0 >= 0 && var0 < mA.length && mA[var0][3] != 6 && mA[var0][3] != 2) {
               return false;
            }
         }

         return true;
      }
   }

   public static boolean E(int var0, int var1) {
      if (A(var0, var1, true) >= 0) {
         return true;
      } else {
         return P(var0, var1);
      }
   }

   public static boolean F(int var0, int var1) {
      int var9 = C(var0, var1);
      int var8 = C(var0, var1 - 1);
      int var7 = C(var0 + 1, var1 - 1);
      int var6 = C(var0 - 1, var1 - 1);
      int var5 = C(var0, var1 + 1);
      int var4 = C(var0 + 1, var1 + 1);
      int var3 = C(var0 - 1, var1 + 1);
      int var2 = C(var0 + 1, var1);
      var0 = C(var0 - 1, var1);
      if (var8 < 0) {
         var8 = var9;
      }

      if (var5 < 0) {
         var5 = var9;
      }

      if (var2 < 0) {
         var2 = var9;
      }

      if (var0 < 0) {
         var0 = var9;
      }

      if (var6 < 0) {
         var6 = var9;
      }

      if (var7 < 0) {
         var7 = var9;
      }

      if (var3 < 0) {
         var3 = var9;
      }

      if (var4 < 0) {
         var4 = var9;
      }

      return var8 < var9 || var5 < var9 || var2 < var9 || var0 < var9 || var7 < var9 || var6 < var9 || var4 < var9 || var3 < var9;
   }

   public static void S() {
      int var3 = mA.length;
      int var2 = 0;
      if (uA == null) {
         for(int var1 = 0; var1 < var3; ++var1) {
            int[] var0 = mA[var1];
            int var4 = var0[1];
            if (var4 == 0) {
               ++var2;
            }
         }

         uA = new int[var2];
         var2 = 0;

         for(int var7 = 0; var7 < var3; ++var7) {
            int[] var5 = mA[var7];
            int var6 = var5[1];
            if (var6 == 0) {
               uA[var2] = var7;
               ++var2;
            }
         }
      }

   }

   public static int H(int var0) {
      int var1 = 0;
      if (HG.A(var0, 0, mA.length)) {
         int var3 = mA[var0][0];

         for(int var2 = 0; var2 < mA.length; ++var2) {
            var0 = mA[var2][0];
            if (var0 == var3) {
               ++var1;
            }
         }
      }

      return var1;
   }

   public static int[] G(int var0, int var1) {
      var0 = H(var0, var1);
      return var0 >= 0 ? mA[var0] : null;
   }

   public static int[] I(int var0) {
      return var0 >= 0 && var0 < mA.length ? mA[var0] : null;
   }

   public static int H(int var0, int var1) {
      int var2 = H(var0);
      if (var2 > 0) {
         var2 = var0 + var2;

         for(int var3 = var0; var3 <= var2; ++var3) {
            int[] var4 = mA[var3];
            int var5 = var4[1];
            if (var5 == var1) {
               return var3;
            }
         }
      }

      return -1;
   }

   public static int I(int var0, int var1) {
      int var5 = mA.length;

      for(int var4 = 0; var4 < var5; ++var4) {
         int[] var3 = mA[var4];
         int var2 = var3[0];
         if (var2 == var0) {
            var2 = var3[1];
            if (var2 == var1) {
               return var4;
            }
         }
      }

      return -1;
   }

   public static int T() {
      for(int var1 = 0; var1 < 50; ++var1) {
         int[] var0 = lA[var1];
         int var2 = var0[5];
         if (var2 < 0) {
            return var1;
         }
      }

      return -1;
   }

   public static int D(int var0, int var1, int var2) {
      int var4 = 0;
      int var3 = mA[var0][1];
      int var5 = mA[var0][0];
      var0 = 3;

      for(int var6 = var2; var6 < var3; ++var6) {
         var2 = I(var5, var6 + 1);
         if (var2 >= 0) {
            var4 += 3 * mA[var2][var1] / var0;
            var0 = 4;
         }
      }

      return var4;
   }

   public static int J(int var0) {
      return D(var0, 11, -1);
   }

   public static int J(int var0, int var1) {
      for(int var6 = 0; var6 < 50; ++var6) {
         int[] var2 = lA[var6];
         int var3 = var2[5];
         if (var3 >= 0) {
            short var5 = (short)(var2[0] & '\uffff');
            short var4 = (short)((var2[0] & -65536) >> 16);
            var3 = var2[3] >> 13;
            int var7 = var2[4] >> 13;
            var3 = var5 + var3;
            var7 = var4 + var7;
            if (HG.A(var0, var5, var3) && HG.A(var1, var4, var7)) {
               return var6;
            }
         }
      }

      return -1;
   }

   public static void K(int var0) {
      if (var0 >= 0 && var0 < lA.length) {
         short var1 = (short)(lA[var0][23] & '\uffff');
         AB(var1);
         var1 = (short)((lA[var0][23] & -65536) >> 16);
         AB(var1);
         int[] var3 = lA[var0];
         int var2 = var3.length;

         for(int var5 = 0; var5 < var2; ++var5) {
            var3[var5] = -1;
         }

         lA[var0] = var3;
         if (ga == var0 && HG.ra) {
            HG.Y(11);
         }
      }

   }

   public static int K(int var0, int var1) {
      return var0 + var1 - 1;
   }

   public static boolean L(int var0) {
      var0 = ua + var0;
      if (var0 < 0) {
         return false;
      } else {
         ua = var0;
         return true;
      }
   }

   public static int L(int var0, int var1) {
      int var2 = -1;
      if (var0 >= 0) {
         int[] var3 = mA[var0];
         switch (var1) {
            case 0:
               var2 = var3[6] + var3[7] + var3[8];
               break;
            case 1:
               var2 = var3[6];
               break;
            case 2:
               var2 = var3[7];
               break;
            case 3:
               var2 = var3[8];
         }
      }

      return var2;
   }

   public static int A(int[] var0, int var1) {
      int var6 = 0;
      int var5 = 0;
      int var4 = 0;
      int var3 = 0;
      int var2 = 0;
      if (var0 != null) {
         int var9 = var0[5];
         if (var9 >= 100) {
            var9 -= 100;
         } else if (var9 < 0) {
            return 0;
         }

         if (var1 == 0) {
            var5 = L(var9, 1);
            var4 = L(var9, 2);
            var3 = L(var9, 3);
         } else {
            var6 = L(var9, var1);
         }

         for(int var8 = 0; var8 < nA.length; var8 += 3) {
            var1 = nA[var8][0];
            int var7 = (int)((rc >> var1 & 3L) - 1L);
            var1 = (mA[var9][18] >> var1 & 1) == 1;
            if (var7 >= 0 && var1) {
               var2 += nA[var8 + var7][6];
            }
         }

         if (oA[9][8] > 0 && var6 > -1) {
            var2 += oA[9][4];
         }
      }

      if (var2 > 0) {
         if (var6 > 0) {
            var6 += var2;
         }

         if (var5 > 0) {
            var5 += var2;
         }

         if (var4 > 0) {
            var4 += var2;
         }

         if (var3 > 0) {
            var3 += var2;
         }
      }

      return var6 + var5 + var4 + var3;
   }

   public static int M(int var0) {
      return var0 >= 0 ? mA[var0][5] : -1;
   }

   public static int C(int[] var0) {
      int var1 = -1;
      if (var0 != null) {
         int var4 = var0[5];
         if (var4 >= 100) {
            var4 -= 100;
         } else if (var4 < 0) {
            return 0;
         }

         var1 = M(var4);

         for(int var3 = 0; var3 < nA.length; var3 += 3) {
            int var5 = nA[var3][0];
            int var2 = (int)((rc >> var5 & 3L) - 1L);
            var5 = (mA[var4][18] >> var5 & 1) == 1;
            if (var2 >= 0 && var5) {
               var1 += nA[var3 + var2][5];
            }
         }

         if (oA[6][8] > 0) {
            var1 += oA[6][4];
         }
      }

      return var1;
   }

   public static int N(int var0) {
      short var1 = -1;
      if (var0 >= 0) {
         int[] var2 = mA[var0];
         var1 = (short)(var2[14] & '\uffff');
      }

      return var1;
   }

   public static int D(int[] var0) {
      int var1 = -1;
      if (var0 != null) {
         int var4 = var0[5];
         if (var4 >= 100) {
            var4 -= 100;
         } else if (var4 < 0) {
            return 0;
         }

         var1 = N(var4);

         for(int var3 = 0; var3 < nA.length; var3 += 3) {
            int var5 = nA[var3][0];
            int var2 = (int)((rc >> var5 & 3L) - 1L);
            var5 = (mA[var4][18] >> var5 & 1) == 1;
            if (var2 >= 0 && var5) {
               var1 += nA[var3 + var2][7];
            }
         }

         if (oA[8][8] > 0 && var1 > -1) {
            var1 += oA[8][4];
         }
      }

      return var1;
   }

   public static void U() {
      da = (bb - 1) * 8192 + 4096;
      ea = (cb - 1) * 8192 + 4096;
      dC = da + 4096;
      eC = ea + 4096;
      ba = bb;
      ca = cb;
      qC = 20480;
      qC *= qC;
      rC = false;
   }

   public static void V() {
      vB = 1;
      wB = 75;
      xB = 0;
      yB = 0;
      zB = 0;
      cc = 0;
      va = 0;
      wa = 0;
      xa = 0;
      ya = 0;
      ib = 0;
      ac = 0;
      nc = 1L;
      oc = 1L;
      qc = 0L;
      rc = 0L;
      sc = 0;
      tc = -1;
      vc = 0;
      wc = 0;
      mc = null;
      yC = false;
      pa = false;
      ja = j;
      jd = 0;
      fA = false;
      bc = 0;
      kb = 4000;
      jA = 0;
      iA = 0;
      dA = 0;
      aB = 0;
      dc = 0;
      ec = -1;
      fc = -1;
      ra = false;
      bd.removeAllElements();
      Q();

      for(int var0 = 0; var0 < zA.length; ++var0) {
         zA[var0] = -1;
      }

   }

   public static void W() {
      jb = lb.length - 1;

      for(int var0 = 0; var0 < lb.length; ++var0) {
         if (lb[var0][0] > ib) {
            jb = var0 - 1;
            break;
         }
      }

      if (oa) {
         dc = HG.A(4);
         ec = -1;
         fc = -1;
      } else if (ib == 0) {
         dc = HG.A(4);
      }

      aB = 0;
      switch (lb[jb][1]) {
         case -2:
            int var4 = HG.A(2);
            if (var4 == 0) {
               var4 += 2;
            }

            var4 += dc;
            if (var4 >= 4) {
               var4 -= 4;
            } else if (var4 < 0) {
               var4 += 4;
            }

            if (ec == -1) {
               ec = var4;
            }

            aB |= 1 << dc;
            aB |= 1 << ec;
         case -1:
         case 0:
         default:
            break;
         case 1:
            aB |= 1 << dc;
            break;
         case 2:
            int var2 = HG.A(2);
            if (var2 == 0) {
               --var2;
            }

            var2 += dc;
            if (var2 >= 4) {
               var2 -= 4;
            } else if (var2 < 0) {
               var2 += 4;
            }

            if (ec == -1) {
               ec = var2;
            }

            aB |= 1 << dc;
            aB |= 1 << ec;
            break;
         case 3:
            int var1 = HG.A(3);
            if (oa) {
               switch (var1) {
                  case 0:
                     if (ec == -1) {
                        ec = dc - 2;
                     }

                     if (ec < 0) {
                        ec += 4;
                     }

                     if (fc == -1) {
                        fc = dc - 1;
                     }

                     if (fc < 0) {
                        fc += 4;
                     }
                     break;
                  case 1:
                     if (ec == -1) {
                        ec = dc - 1;
                     }

                     if (ec < 0) {
                        ec += 4;
                     }

                     if (fc == -1) {
                        fc = dc + 1;
                     }

                     if (fc >= 4) {
                        fc -= 4;
                     }
                     break;
                  case 2:
                     if (ec == -1) {
                        ec = dc + 1;
                     }

                     if (ec >= 4) {
                        ec -= 4;
                     }

                     if (fc == -1) {
                        fc = dc + 2;
                     }

                     if (fc >= 4) {
                        fc -= 4;
                     }
               }
            } else {
               if (dc > ec && fc == -1) {
                  fc = dc + 1;
               } else if (dc < ec && fc == -1) {
                  fc = dc - 1;
               }

               if (fc < 0) {
                  fc += 4;
               }

               if (fc >= 4) {
                  fc -= 4;
               }
            }

            aB |= 1 << dc;
            aB |= 1 << ec;
            aB |= 1 << fc;
            break;
         case 4:
            aB = 15;
      }

   }

   public static void X() {
      int var2 = 0;

      for(int var0 = 0; var0 < zb.length; ++var0) {
         zb[var0][0] = -1;
      }

      for(int var1 = 0; var1 < lA.length; ++var1) {
         int var3 = lA[var1][5];
         if (var3 >= 0) {
            if (var3 >= 100) {
               var3 -= 100;
            }

            if ((lA[var1][13] >> 7 & 1) != 1 && mA[var3][3] == 4) {
               zb[var2][0] = var3;
               zb[var2][2] = lA[var1][6];
               zb[var2][1] = lA[var1][7];
               zb[var2][3] = lA[var1][13];
               ++var2;
            }
         }
      }

   }

   public static void Y() {
      int var0 = (ib + 1) * 2000;
      int var9 = va;
      int var8 = va + var0;
      ua = Integer.MAX_VALUE;
      va = 0;
      xa = 0;
      Q();
      dA = mA[zb[0][0]][1];
      Z();
      xC = false;
      lA[0][13] = zb[0][3];
      int[] var10000 = lA[0];
      var10000[13] &= -5;
      var10000 = lA[0];
      var10000[13] &= -9;
      if (zb[0][2] > 0) {
         lA[0][6] = zb[0][2];
         lA[0][7] = zb[0][1];
      } else {
         lA[0][6] = -1;
         MA(0);
      }

      U();
      xC = false;
      short var6 = (short)(lA[0][0] & '\uffff');
      short var5 = (short)((lA[0][0] & -65536) >> 16);
      int var4 = 0;

      for(int var3 = 1; var3 < 4; ++var3) {
         if (zb[var3][0] >= 0) {
            for(var0 = HG.A(4); (var4 >> var0 & 1) == 1; var0 = HG.A(4)) {
            }

            var4 |= 1 << var0;
            int var2 = 0;
            int var1 = 0;
            switch (var0) {
               case 0:
                  var2 = HG.A(var6 - 3, var6 - 2);
                  var1 = HG.A(var5 - 3, var5 - 2);
                  break;
               case 1:
                  var2 = HG.A(var6 + 3, var6 + 4);
                  var1 = HG.A(var5 - 3, var5 - 2);
                  break;
               case 2:
                  var2 = HG.A(var6 + 3, var6 + 4);
                  var1 = HG.A(var5 + 2, var5 + 3);
                  break;
               case 3:
                  var2 = HG.A(var6 - 3, var6 - 2);
                  var1 = HG.A(var5 + 2, var5 + 3);
            }

            var0 = K(var2, var1, zb[var3][0]);
            lA[var0][13] = zb[0][3];
            var10000 = lA[var0];
            var10000[13] &= -5;
            var10000 = lA[var0];
            var10000[13] &= -9;
            A(var2, var1, 2, xb);
            if (zb[var3][2] > 0) {
               lA[var0][6] = zb[var3][2];
               lA[var0][7] = zb[var3][1];
            } else {
               lA[var0][6] = -1;
               MA(var0);
            }
         }
      }

      for(int var16 = 0; var16 < 64; ++var16) {
         for(int var12 = 0; var12 < 64; ++var12) {
            yA[var16][var12] = 0;
         }
      }

      for(int var7 = 0; var7 < zb.length; ++var7) {
         if (zb[var7][0] >= 0) {
            var6 = (short)(mA[zb[var7][0]][10] & '\uffff');
            var5 = (short)((mA[zb[var7][0]][10] & -65536) >> 16);
            var4 = (short)(lA[var7][0] & '\uffff');
            short var21 = (short)((lA[var7][0] & -65536) >> 16);
            short var19;
            if (zb[var7][2] > 0) {
               var19 = 1;
            } else {
               var19 = (short)((mA[zb[var7][0]][14] & -65536) >> 16);
            }

            for(int var17 = -var19; var17 < var6 + var19; ++var17) {
               for(int var13 = -var19; var13 < var5 + var19; ++var13) {
                  if (var4 + var17 >= 0 && var21 + var13 >= 0 && var4 + var17 < 64 && var21 + var13 < 64) {
                     ++yA[var4 + var17][var21 + var13];
                  }
               }
            }
         }
      }

      for(int var22 = 0; var22 < 32; ++var22) {
         for(int var20 = 0; var20 < 32; ++var20) {
            short var18 = xb[var22][var20];
            if (var22 != 0 && var20 != 0 && var22 + 1 != 32 && var20 + 1 != 32) {
               label99:
               for(int var14 = 0; var14 < yb.length; ++var14) {
                  if (var18 < yb[var14]) {
                     switch (var14) {
                        case 0:
                           var18 = 0;
                           break label99;
                        case 1:
                           var18 = 16;
                           break label99;
                        case 2:
                           var18 = 21;
                           break label99;
                        case 3:
                           var18 = 40;
                        default:
                           break label99;
                     }
                  }
               }
            } else {
               var18 = 16;
            }

            xb[var22][var20] = var18;
         }
      }

      AA();
      var0 = Integer.MAX_VALUE - ua;
      ua = var8 - var0;
      if (ua < var9) {
         ua = var9;
      } else {
         ua = var8 - var0;
      }

   }

   public static void Z() {
      r = new A(HG.mA, 15);
      G();

      for(int var1 = 0; var1 < 32; ++var1) {
         for(int var0 = 0; var0 < 32; ++var0) {
            xb[var1][var0] = (short)HG.A(255);
         }
      }

      for(int var4 = 1; var4 < 31; ++var4) {
         for(int var3 = 1; var3 < 31; ++var3) {
            int var2 = 0;

            for(int var16 = -1; var16 < 2; ++var16) {
               for(int var5 = -1; var5 < 2; ++var5) {
                  var2 += xb[var4 + var16][var3 + var5];
               }
            }

            int var6 = var2 / 9;
            wb[var4 - 1][var3 - 1] = (short)var6;
         }
      }

      for(int var17 = 0; var17 < 30; ++var17) {
         for(int var7 = 0; var7 < 30; ++var7) {
            xb[var17 + 1][var7 + 1] = (short)(wb[var17][var7] & 255);
         }
      }

      for(int var8 = 1; var8 < 31; ++var8) {
         xb[var8][0] = xb[var8][1];
      }

      for(int var9 = 1; var9 < 31; ++var9) {
         xb[var9][31] = xb[var9][30];
      }

      for(int var10 = 0; var10 < 32; ++var10) {
         xb[0][var10] = xb[1][var10];
      }

      for(int var11 = 0; var11 < 32; ++var11) {
         xb[31][var11] = xb[30][var11];
      }

      int var27 = 16 + HG.A(-3, 3);
      int var24 = 16 + HG.A(-3, 3);
      bb = var27 * 2;
      cb = var24 * 2;
      A(var27, var24, 3, xb);
      W(4);

      for(int var21 = 0; var21 < 4; ++var21) {
         int var18 = bb * 8192;
         int var12 = cb * 8192;
         G(var21, var18, var12);
      }

      B(var27, var24, 0, xb);
      B(var27, var24, 1, xb);
      B(var27, var24, 2, xb);
      B(var27, var24, 3, xb);
      var27 = yb.length;

      for(int var25 = 0; var25 < 32; ++var25) {
         for(int var22 = 0; var22 < 32; ++var22) {
            short var19 = xb[var25][var22];
            if (var25 != 0 && var22 != 0 && var25 + 1 != 32 && var22 + 1 != 32) {
               label97:
               for(int var13 = 0; var13 < var27; ++var13) {
                  if (var19 < yb[var13]) {
                     switch (var13) {
                        case 0:
                           var19 = 0;
                           break label97;
                        case 1:
                           var19 = 16;
                           break label97;
                        case 2:
                           var19 = 21;
                           break label97;
                        case 3:
                           var19 = 40;
                        default:
                           break label97;
                     }
                  }
               }
            } else {
               var19 = 16;
            }

            xb[var25][var22] = var19;
         }
      }

      for(int var26 = 0; var26 < 64; ++var26) {
         int var23 = var26 >> 1;

         for(int var20 = 0; var20 < 64; ++var20) {
            int var14 = var20 >> 1;
            wA[var26][var20] = xb[var23][var14];
         }
      }

      BA();
      int var15 = E(bb - 1, cb - 1, 0, dA);
      if (ib == 0) {
         lA[var15][6] = -1;
         MA(var15);
      }

      yc = "";
      zc = false;
      aC = false;
      vb[13][0] = CB();
      vb[12][0] = CB();
      vb[11][0] = CB();
      sa = CB();
   }

   public static int M(int var0, int var1) {
      short var2 = 16;
      if (var0 >= 0 && var0 < 64 && var1 >= 0 && var1 < 64) {
         var2 = wA[var0][var1];
      }

      if (var2 == 0) {
         return -1;
      } else if (var2 == 21) {
         return 1;
      } else {
         return var2 == 40 ? 2 : 0;
      }
   }

   public static byte E(int var0, int var1, int var2) {
      if (var0 >= 0 && var0 < 64 && var1 >= 0 && var1 < 64) {
         return (byte)(xA[var0][var1] >> var2 * 8 & 255);
      } else {
         return (byte)(var2 == 1 ? 16 : -1);
      }
   }

   public static void A(int var0, int var1, int var2, int var3) {
      if (var0 >= 0 && var0 < 64 && var1 >= 0 && var1 < 64) {
         if (var2 == 16) {
            int var5 = HG.A(94);
            if (var5 > 90) {
               var2 += var5 - 90;
            }
         } else if (var2 == 40 || var2 == 21) {
            int var4 = HG.A(33);
            if (var4 > 30) {
               var2 += var4 - 30;
            }
         }

         int var6 = 255 << var3 * 8;
         var6 = ~var6;
         int[] var10000 = xA[var0];
         var10000[var1] &= var6;
         var10000 = xA[var0];
         var10000[var1] |= var2 << var3 * 8;
      }

   }

   public static void AA() {
      for(int var15 = 0; var15 < 64; ++var15) {
         for(int var14 = 0; var14 < 64; ++var14) {
            int var13 = M(var15, var14);
            int var12 = M(var15 - 1, var14);
            int var11 = M(var15 - 2, var14);
            int var10 = M(var15, var14 - 1);
            M(var15, var14 - 2);
            int var9 = M(var15 + 1, var14);
            int var8 = M(var15 + 2, var14);
            int var7 = M(var15, var14 + 1);
            int var6 = M(var15, var14 + 2);
            int var5 = M(var15, var14 + 3);
            int var4 = M(var15 - 1, var14 - 1);
            int var3 = M(var15 - 1, var14 + 1);
            int var2 = M(var15 + 1, var14 - 1);
            int var1 = M(var15 + 1, var14 + 1);
            A((int)var15, (int)var14, (int)-1, (int)0);
            A((int)var15, (int)var14, (int)-1, (int)1);
            A((int)var15, (int)var14, (int)-1, (int)2);
            A((int)var15, (int)var14, (int)-1, (int)3);
            if (var13 == -1) {
               byte var0 = E(var15, var14 - 1, 1);
               if (var0 == 2) {
                  A((int)var15, (int)var14, (int)13, (int)0);
               } else if (var0 != 3 && var0 != 4 && var0 != 1) {
                  if (var0 == 5) {
                     A((int)var15, (int)var14, (int)15, (int)0);
                  }
               } else {
                  A((int)var15, (int)var14, (int)14, (int)0);
               }

               if (var10 > var13 && var12 > var13) {
                  A((int)var15, (int)var14, (int)1, (int)1);
               } else if (var10 > var13 && var12 == var13 && var9 == var13) {
                  if (var4 < var13) {
                     A((int)var15, (int)var14, (int)5, (int)1);
                  } else if (var2 < var13) {
                     A((int)var15, (int)var14, (int)2, (int)1);
                  } else {
                     A((int)var15, (int)var14, (int)3, (int)1);
                  }
               } else if (var10 > var13 && var9 > var13) {
                  A((int)var15, (int)var14, (int)4, (int)1);
               } else if (var10 < var13 && var12 > var13) {
                  A((int)var15, (int)var14, (int)9, (int)1);
               } else if (var7 > var13 && var9 < var13) {
                  A((int)var15, (int)var14, (int)9, (int)1);
               } else if (var10 < var13 && var9 > var13) {
                  A((int)var15, (int)var14, (int)12, (int)1);
               } else if (var7 > var13 && var12 < var13) {
                  A((int)var15, (int)var14, (int)12, (int)1);
               } else if (var7 < var13 && var9 > var13) {
                  A((int)var15, (int)var14, (int)5, (int)1);
               } else if (var10 > var13 && var12 < var13) {
                  A((int)var15, (int)var14, (int)5, (int)1);
               } else if (var7 < var13 && var12 > var13) {
                  A((int)var15, (int)var14, (int)2, (int)1);
               } else if (var10 > var13 && var9 < var13) {
                  A((int)var15, (int)var14, (int)2, (int)1);
               } else if (var12 > var13 && var10 == var13 && var7 == var13) {
                  if (var1 < var13) {
                     A((int)var15, (int)var14, (int)5, (int)1);
                  } else if (var2 < var13) {
                     A((int)var15, (int)var14, (int)12, (int)1);
                  } else {
                     A((int)var15, (int)var14, (int)6, (int)1);
                  }
               } else if (var9 > var13 && var10 == var13 && var7 == var13) {
                  if (var4 < var13) {
                     A((int)var15, (int)var14, (int)9, (int)1);
                  } else if (var3 < var13) {
                     A((int)var15, (int)var14, (int)2, (int)1);
                  } else {
                     A((int)var15, (int)var14, (int)7, (int)1);
                  }
               } else if (var7 > var13 && var12 > var13) {
                  A((int)var15, (int)var14, (int)8, (int)1);
               } else if (var7 > var13 && var12 == var13 && var9 == var13) {
                  if (var3 < var13) {
                     A((int)var15, (int)var14, (int)12, (int)1);
                  } else if (var1 < var13) {
                     A((int)var15, (int)var14, (int)9, (int)1);
                  } else {
                     A((int)var15, (int)var14, (int)10, (int)1);
                  }
               } else if (var7 > var13 && var9 > var13) {
                  A((int)var15, (int)var14, (int)11, (int)1);
               } else if (var9 == var13 && var7 == var13 && var10 == var13 && var12 == var13) {
                  if (var4 > var13) {
                     A((int)var15, (int)var14, (int)2, (int)1);
                  } else if (var2 > var13) {
                     A((int)var15, (int)var14, (int)5, (int)1);
                  } else if (var3 > var13) {
                     A((int)var15, (int)var14, (int)9, (int)1);
                  } else if (var1 > var13) {
                     A((int)var15, (int)var14, (int)12, (int)1);
                  } else if (E(var15, var14, 0) == -1) {
                     A((int)var15, (int)var14, (int)0, (int)0);
                  }
               }
            } else if (var13 == 0) {
               A((int)var15, (int)var14, (int)16, (int)1);
            }

            if (var13 == 1 || var13 == 2 && F(var15, var14)) {
               int var16 = var13;
               if (var13 > 1 && (var4 == 1 || var10 == 1 || var2 == 1 || var12 == 1 || var9 == 1 || var3 == 1 || var7 == 1 || var1 == 1)) {
                  var13 = 1;
               }

               if (var10 < var13 && var12 < var13) {
                  A((int)var15, (int)(var14 - 1), (int)25, (int)2);
               } else if (var10 < var13 && var12 >= var13 && var9 >= var13) {
                  A((int)var15, (int)(var14 - 1), (int)27, (int)2);
               } else if (var10 < var13 && var9 < var13) {
                  A((int)var15, (int)(var14 - 1), (int)28, (int)2);
               } else if (var12 < var13 && var10 >= var13 && var7 >= var13) {
                  A((int)var15, (int)(var14 - 1), (int)30, (int)2);
                  A((int)var15, (int)(var14 - 1), (int)16, (int)1);
               } else if (var9 < var13 && var10 >= var13 && var7 >= var13) {
                  A((int)var15, (int)(var14 - 1), (int)31, (int)2);
                  A((int)var15, (int)(var14 - 1), (int)16, (int)1);
               }

               if (var6 < var13 && var7 == var13 && var12 < var13) {
                  A((int)var15, (int)var14, (int)32, (int)2);
                  A((int)var15, (int)var14, (int)16, (int)1);
               } else if (var6 < var13 && var7 == var13 && var12 >= var13 && var9 >= var13) {
                  A((int)var15, (int)var14, (int)34, (int)2);
               } else if (var6 < var13 && var7 == var13 && var9 < var13) {
                  A((int)var15, (int)var14, (int)35, (int)2);
                  A((int)var15, (int)var14, (int)16, (int)1);
               }

               if (var7 < var13 && var12 < var13) {
                  A((int)var15, (int)var14, (int)37, (int)1);
                  if (var12 <= 0) {
                     A((int)var15, (int)var14, (int)16, (int)0);
                  }
               } else if (var7 < var13 && var12 >= var13 && var9 >= var13) {
                  A((int)var15, (int)var14, (int)38, (int)1);
               } else if (var7 < var13 && var9 < var13) {
                  A((int)var15, (int)var14, (int)39, (int)1);
                  if (var9 <= 0) {
                     A((int)var15, (int)var14, (int)16, (int)0);
                  }
               } else if (var10 >= var13 && var9 >= var13 && var2 < var13) {
                  A((int)var15, (int)(var14 - 1), (int)33, (int)2);
               } else if (var10 >= var13 && var12 >= var13 && var4 < var13) {
                  A((int)var15, (int)(var14 - 1), (int)36, (int)2);
               } else if (var7 >= var13 && var9 >= var13 && var1 < var13) {
                  A((int)var15, (int)(var14 - 1), (int)26, (int)2);
               } else if (var7 >= var13 && var12 >= var13 && var3 < var13) {
                  A((int)var15, (int)(var14 - 1), (int)29, (int)2);
               } else if (!F(var15, var14) && var16 == 1) {
                  A((int)var15, (int)(var14 - 1), (int)21, (int)2);
               }

               var13 = var16;
            }

            if (var13 == 2) {
               if (var10 < var13 && var12 < var13) {
                  A((int)var15, (int)(var14 - 2), (int)44, (int)3);
               } else if (var10 < var13 && var12 >= var13 && var9 >= var13) {
                  A((int)var15, (int)(var14 - 2), (int)46, (int)3);
               } else if (var10 < var13 && var9 < var13) {
                  A((int)var15, (int)(var14 - 2), (int)47, (int)3);
               } else if (var12 < var13 && var10 >= var13 && var7 >= var13) {
                  A((int)var15, (int)(var14 - 2), (int)49, (int)3);
                  if (var12 <= 0) {
                     A((int)var15, (int)(var14 - 2), (int)16, (int)1);
                  } else if (var12 == 1 && var11 == 1) {
                     A((int)var15, (int)(var14 - 2), (int)21, (int)2);
                  }
               } else if (var9 < var13 && var10 >= var13 && var7 >= var13) {
                  A((int)var15, (int)(var14 - 2), (int)50, (int)3);
                  if (var9 <= 0) {
                     A((int)var15, (int)(var14 - 2), (int)16, (int)1);
                  } else if (var9 == 1 && var8 == 1) {
                     A((int)var15, (int)(var14 - 2), (int)21, (int)2);
                  }
               }

               if (var5 < var13 && var7 == var13 && var12 < var13) {
                  A((int)var15, (int)(var14 - 1), (int)51, (int)3);
                  if (var12 == 1 && var11 == 1) {
                     A((int)var15, (int)(var14 - 1), (int)21, (int)2);
                  }
               } else if (var5 < var13 && var7 == var13 && var12 >= var13 && var9 >= var13) {
                  A((int)var15, (int)(var14 - 1), (int)53, (int)3);
               } else if (var5 < var13 && var7 == var13 && var9 < var13) {
                  A((int)var15, (int)(var14 - 1), (int)54, (int)3);
                  if (var9 == 1 && var8 == 1) {
                     A((int)var15, (int)(var14 - 1), (int)21, (int)2);
                  }
               } else if (var7 < var13 && var12 >= 1 && var9 >= 1) {
                  if (var7 == 1) {
                     if (var6 == 1 && M(var15 - 1, var14 + 2) >= 1 && M(var15 + 1, var14 + 2) >= 1) {
                        A((int)var15, (int)(var14 - 1), (int)21, (int)2);
                     }

                     A((int)var15, (int)(var14 - 1), (int)63, (int)3);
                  } else {
                     A((int)var15, (int)(var14 - 1), (int)60, (int)3);
                     A((int)var15, (int)var14, (int)57, (int)1);
                  }
               }

               if (var7 < var13 && var12 <= 1) {
                  if (var7 == 1) {
                     A((int)var15, (int)(var14 - 1), (int)62, (int)3);
                  } else if (var12 >= 1) {
                     if (var12 > 1) {
                        A((int)var15, (int)(var14 - 1), (int)60, (int)3);
                     } else {
                        A((int)var15, (int)(var14 - 1), (int)59, (int)3);
                        A((int)var15, (int)(var14 - 1), (int)16, (int)1);
                     }

                     A((int)var15, (int)var14, (int)57, (int)1);
                  } else {
                     A((int)var15, (int)(var14 - 1), (int)59, (int)3);
                     A((int)var15, (int)(var14 - 1), (int)16, (int)1);
                     A((int)var15, (int)var14, (int)56, (int)1);
                  }

                  if (var12 == 0) {
                     A((int)var15, (int)(var14 - 1), (int)16, (int)1);
                  } else if (var12 == 1 && M(var15 - 1, var14 + 2) == 1) {
                     A((int)var15, (int)(var14 - 1), (int)21, (int)2);
                  }
               } else if (var7 < var13 && var9 <= 1) {
                  if (var7 == 1) {
                     A((int)var15, (int)(var14 - 1), (int)64, (int)3);
                  } else if (var9 >= 1) {
                     if (var9 > 1) {
                        A((int)var15, (int)(var14 - 1), (int)60, (int)3);
                     } else {
                        A((int)var15, (int)(var14 - 1), (int)61, (int)3);
                        A((int)var15, (int)(var14 - 1), (int)16, (int)1);
                     }

                     A((int)var15, (int)var14, (int)57, (int)1);
                  } else {
                     A((int)var15, (int)(var14 - 1), (int)61, (int)3);
                     A((int)var15, (int)(var14 - 1), (int)16, (int)1);
                     A((int)var15, (int)var14, (int)58, (int)1);
                  }

                  if (var9 == 0) {
                     A((int)var15, (int)(var14 - 1), (int)16, (int)1);
                  } else if (var9 == 1 && M(var15 + 1, var14 + 2) == 1) {
                     A((int)var15, (int)(var14 - 1), (int)21, (int)2);
                  }
               } else if (var10 >= var13 && var9 >= var13 && var2 < var13) {
                  A((int)var15, (int)(var14 - 2), (int)52, (int)3);
               } else if (var10 >= var13 && var12 >= var13 && var4 < var13) {
                  A((int)var15, (int)(var14 - 2), (int)55, (int)3);
               } else if (var6 >= var13 && var9 >= var13 && var1 < var13) {
                  A((int)var15, (int)(var14 - 2), (int)45, (int)3);
               } else if (var6 >= var13 && var12 >= var13 && var3 < var13) {
                  A((int)var15, (int)(var14 - 2), (int)48, (int)3);
               } else if (!F(var15, var14)) {
                  A((int)var15, (int)(var14 - 2), (int)40, (int)3);
               }
            }
         }
      }

   }

   public static void BA() {
      for(int var10 = 0; var10 < 4; ++var10) {
         Vector var9 = X(var10);
         int var8 = var9.size();

         for(int var7 = 0; var7 < var8 - 1; ++var7) {
            int[] var1 = (int[])var9.elementAt(var7);
            int[] var0 = (int[])var9.elementAt(var7 + 1);
            db[0] = var1[0];
            db[1] = var1[1];
            eb[0] = var0[0];
            eb[1] = var0[1];
            db[0] >>= 13;
            db[1] >>= 13;
            eb[0] >>= 13;
            eb[1] >>= 13;
            int var6 = db[0];
            int var5 = db[1];
            int var14 = eb[0] - db[0];
            int var11 = eb[1] - db[1];
            byte var4;
            if (var14 > 0) {
               var4 = 1;
            } else {
               var4 = -1;
            }

            byte var3;
            if (var11 > 0) {
               var3 = 1;
            } else {
               var3 = -1;
            }

            if (D(var11) < D(var14)) {
               int var17 = -D(var14);
               var14 = D(var11) << 1;
               var11 = var17 << 1;

               while(var6 != eb[0]) {
                  N(var6, var5);
                  var6 += var4;
                  var17 += var14;
                  if (var17 > 0) {
                     N(var6, var5);
                     var5 += var3;
                     var17 += var11;
                  }
               }
            } else {
               int var2 = -D(var11);
               var14 = D(var14) << 1;
               var11 = var2 << 1;

               while(var5 != eb[1]) {
                  N(var6, var5);
                  var5 += var3;
                  var2 += var14;
                  if (var2 > 0) {
                     N(var6, var5);
                     var6 += var4;
                     var2 += var11;
                  }
               }
            }

            N(eb[0], eb[1]);
            N(db[0], db[1]);
         }
      }

   }

   public static void N(int var0, int var1) {
      if (HG.A(var0, 0, 64) && HG.A(var1, 0, 64)) {
         wA[var0][var1] = 16;
      }

   }

   public static boolean A(int var0, int var1, int var2, short[][] var3) {
      int var4 = var0 - var2;
      int var5 = var0 + var2;
      var0 = var1 - var2;
      int var8 = var1 + var2;
      short var7 = (short)(yb[1] - 5);
      boolean var6 = true;
      var2 = var3.length;
      var1 = var3[0].length;

      for(int var9 = var4; var9 < var5; ++var9) {
         for(int var13 = var0; var13 < var8; ++var13) {
            if (HG.A(var9, 0, var2) && HG.A(var13, 0, var1)) {
               var3[var9][var13] = var7;
            } else {
               var6 = false;
            }
         }
      }

      return var6;
   }

   public static void B(int var0, int var1, int var2, short[][] var3) {
      byte var5 = -1;
      byte var4 = -1;
      switch (var2) {
         case 0:
         case 1:
         default:
            break;
         case 2:
            var4 = 1;
            break;
         case 3:
            var5 = 1;
      }

      var0 = var0;
      int var8 = var1;
      boolean var7 = false;

      while(!var7) {
         switch (var2) {
            case 0:
               var0 += HG.A(var5, 1);
               --var8;
               break;
            case 1:
               ++var0;
               var8 += HG.A(var4, 1);
               break;
            case 2:
               var0 += HG.A(var5, 1);
               ++var8;
               break;
            case 3:
               --var0;
               var8 += HG.A(var4, 1);
         }

         int var6 = var0 * 2 * 8192 + 4096;
         var1 = var8 * 2 * 8192 + 4096;
         G(var2, var6, var1);
         if (HG.A(var0, 0, var3.length) && HG.A(var8, 0, var3[0].length)) {
            A(var0, var8, 1, var3);
         } else {
            var7 = true;
         }
      }

   }

   public static boolean O(int var0, int var1) {
      int[] var2 = B(var0, var1);
      if (var2 != null) {
         int var7 = var2[2];
         boolean var4 = var7 == 1;
         int var3 = A(var0, var1, true);
         var7 = var3 >= 0;
         var0 = P(var0, var1);
         if (var7 && var3 >= 0) {
            var1 = mA[var3][3];
            if (var1 == 2 || var1 == 6) {
               var7 = 0;
               var4 = true;
               var0 = 0;
            }
         }

         return var4 && !var7 && !var0;
      } else {
         return true;
      }
   }

   public static boolean P(int var0, int var1) {
      int var2 = D(var0, var1);
      if (var2 >= 100) {
         return true;
      } else {
         var0 = J(var0, var1);
         if (var0 >= 0) {
            var0 = lA[var0][6];
            if (var0 > 0) {
               return true;
            }
         }

         return false;
      }
   }

   public static void CA() {
      for(int var10 = 0; var10 < 4; ++var10) {
         Vector var9 = X(var10);
         int var8 = var9.size();

         for(int var7 = 0; var7 < var8; ++var7) {
            int[] var6 = (int[])var9.elementAt(var7);
            int var5 = var6[0] >> 13;
            int var4 = var6[1] >> 13;
            int var3 = var5;
            int var2 = var4;
            int var1 = 1;
            int var0 = 0;

            while(E(var3, var2)) {
               var3 = var5 + HG.A(-var1, var1);
               var2 = var4 + HG.A(-var1, var1);
               ++var0;
               if (var0 > 25) {
                  ++var1;
                  var0 = 0;
               }
            }

            var0 = var3 * 8192 + 4096;
            var1 = var2 * 8192 + 4096;
            var6[0] = var0;
            var6[1] = var1;
            var9.setElementAt(var6, var7);
         }

         cB[var10] = var9;
      }

   }

   public static void DA() {
      if (oA[10][8] <= 0) {
         for(int var6 = 0; var6 < 30; ++var6) {
            int var5 = vA[var6][5];
            if ((var5 >> 15 & 1) != 1) {
               int var4 = vA[var6][0] >> 13;
               int var3 = vA[var6][1] >> 13;
               if ((var5 >> 0 & 1) == 1 && (var5 >> 10 & 1) == 1) {
                  int var2 = M(var4, var3);
                  int var0 = vA[var6][3];
                  int var1 = rA[var0][11];
                  var0 = A(var4, var3, true);
                  var0 = var0 >= 0;
                  if (var0) {
                     ++var2;
                  }

                  vA[var6][33] = var1 + var2 * 8192 + vA[var6][34];
                  var0 = vA[var6][33] - vA[var6][32];
                  int[] var10000 = vA[var6];
                  var10000[32] += var0 >> 2;
                  if (D(var0) < 128) {
                     if (vA[var6][34] == 0) {
                        var0 = HG.A(0, 4096);
                        vA[var6][34] = var0;
                     } else {
                        vA[var6][34] = 0;
                     }
                  }
               }

               if ((var5 >> 0 & 1) == 1 && (vA[var6][5] >> 8 & 1) != 1) {
                  if ((vA[var6][5] >> 10 & 1) != 1) {
                     int var25 = D(var4, var3);
                     int var11 = var25 >= 0;
                     if (var11 && var25 >= 0 && var25 < 100) {
                        var11 = lA[var25][5];
                        var11 = mA[var11][3];
                        var11 = var11 == 6;
                        if (var11) {
                           Y(var25, var6);
                        }
                     }

                     var25 = vA[var6][0] >> 13;
                     var11 = vA[var6][1] >> 13;
                     if (O(var25, var11)) {
                        if ((vA[var6][5] >> 9 & 1) != 1) {
                           vA[var6][23] = vA[var6][0];
                           vA[var6][24] = vA[var6][1];
                        }
                     } else if ((vA[var6][5] >> 4 & 1) != 1) {
                        vA[var6][0] = vA[var6][23];
                        vA[var6][6] = 0;
                        vA[var6][7] = 0;
                     }
                  } else {
                     vA[var6][23] = vA[var6][0];
                     vA[var6][24] = vA[var6][1];
                  }

                  bB[0] = 0;
                  bB[1] = 0;
                  if ((vA[var6][5] >> 4 & 1) == 1) {
                     O(var6);
                  } else if ((vA[var6][5] >> 10 & 1) == 1) {
                     R(var6);
                  } else if ((vA[var6][5] >> 2 & 1) == 1) {
                     Q(var6);
                  } else {
                     R(var6);
                     int var27 = vA[var6][0] + (vA[var6][6] << 1);
                     int var16 = vA[var6][1] + (vA[var6][7] << 1);
                     var27 /= 8192;
                     var16 /= 8192;
                     var16 = !O(var27, var16);
                     int var35 = vA[var6][0] + vA[var6][6];
                     var27 = vA[var6][1] + vA[var6][7];
                     var35 /= 8192;
                     var27 /= 8192;
                     var4 = !O(var35, var27);
                     if (var4 || var16) {
                        vA[var6][0] = vA[var6][23];
                        vA[var6][1] = vA[var6][24];
                        var3 = vA[var6][0] / 8192;
                        var35 = vA[var6][1] / 8192;
                        var27 = vA[var6][16] / 8192;
                        var16 = vA[var6][17] / 8192;
                        EA();
                        B(var3, var35, var27, var16);
                        var16 = C(var3, var35, var27, var16);
                        if (var16 != 1) {
                           if (var4) {
                              if (!P(var3, var35) && (vA[var6][5] >> 7 & 1) != 1) {
                                 int[] var48 = vA[var6];
                                 var48[5] |= 8192;
                              } else {
                                 int[] var47 = vA[var6];
                                 var47[5] |= 16;
                              }
                           } else if ((vA[var6][5] >> 6 & 1) != 1 && (vA[var6][5] >> 8 & 1) != 1 && (vA[var6][5] >> 5 & 1) != 1) {
                              int[] var46 = vA[var6];
                              var46[5] |= 32;
                           }
                        } else {
                           var16 = (nB.length >> 1) + 1;
                           hb[var6] = new int[var16][2];
                           var27 = vA[var6][0] >> 13;
                           var16 = vA[var6][1] >> 13;
                           var3 = 0;
                           hb[var6][0][0] = var27 * 8192 + 4096;
                           int[] var43 = (int[])hb[var6];
                           ++var3;
                           ((Object[])var43[0])[1] = var16 * 8192 + 4096;

                           for(int var38 = 0; var38 < nB.length; var38 += 2) {
                              var27 = nB[var38];
                              var16 = nB[var38 + 1];
                              var27 = var27 * 8192 + 4096;
                              var16 = var16 * 8192 + 4096;
                              hb[var6][var3][0] = var27;
                              hb[var6][var3++][1] = var16;
                           }

                           var43 = vA[var6];
                           var43[5] |= 4;
                           vA[var6][6] = 0;
                           vA[var6][7] = 0;
                        }
                     }
                  }
               }
            }
         }

      }
   }

   public static void O(int var0) {
      bB[0] = 0;
      bB[1] = 0;
      int var2 = vA[var0][16];
      int var1 = vA[var0][17];
      int[] var3 = F(var0, var2, var1);
      A(bB, var3, bB);
      int[] var10000 = bB;
      var10000[0] += vA[var0][6];
      var10000 = bB;
      var10000[1] += vA[var0][7];
      int var4 = vA[var0][2];
      C(bB, var4 * 3 / 2, bB);
      vA[var0][6] = bB[0];
      vA[var0][7] = bB[1];
      var10000 = vA[var0];
      var10000[0] += vA[var0][6];
      var10000 = vA[var0];
      var10000[1] += vA[var0][7];
   }

   public static boolean P(int var0) {
      int var1 = vA[var0][0] >> 13;
      var0 = vA[var0][1] >> 13;
      return !O(var1, var0);
   }

   public static void Q(int var0) {
      if (P(var0)) {
         int[] var8 = vA[var0];
         var8[5] |= 8;
         var8 = vA[var0];
         var8[5] &= -5;
      } else {
         bB[0] = 0;
         bB[1] = 0;
         int var2 = vA[var0][16];
         int var1 = vA[var0][17];
         int[] var3 = F(var0, var2, var1);
         C(var3, 400, var3);
         A(bB, var3, bB);
         int[] var10000 = bB;
         var10000[0] += vA[var0][6];
         var10000 = bB;
         var10000[1] += vA[var0][7];
         int var4 = vA[var0][2];
         C(bB, var4, bB);
         vA[var0][6] = bB[0];
         vA[var0][7] = bB[1];
         var10000 = vA[var0];
         var10000[0] += vA[var0][6];
         var10000 = vA[var0];
         var10000[1] += vA[var0][7];
      }
   }

   public static void R(int var0) {
      int var1 = vA[var0][5];
      int var2 = (var1 >> 1 & 1) == 1;
      boolean var5 = (var1 >> 7 & 1) == 1;
      boolean var4 = (var1 >> 10 & 1) == 1;
      bB[0] = 0;
      bB[1] = 0;
      int var3;
      if (!var2 && !var5) {
         var1 = vA[var0][20];
         var3 = vA[var1][16];
         var2 = vA[var1][17];
      } else {
         var3 = vA[var0][16];
         var2 = vA[var0][17];
      }

      int[] var7 = F(var0, var3, var2);
      C(var7, 256, var7);
      A(bB, var7, bB);
      if (!var5 || var4) {
         var7 = U(var0);
         B(var7, 3, var7);
         A(bB, var7, bB);
         var7 = V(var0);
         A(var7, 2, var7);
         vA[var0][14] = var7[0];
         vA[var0][15] = var7[1];
         A(bB, var7, bB);
      }

      db[0] = var3 - vA[var0][0];
      db[1] = var2 - vA[var0][1];
      int var10 = vA[var0][2];
      C(bB, var10, bB);
      vA[var0][6] = (bB[0] + (vA[var0][6] << 1)) / 3;
      vA[var0][7] = (bB[1] + (vA[var0][7] << 1)) / 3;
      int[] var10000 = vA[var0];
      var10000[0] += vA[var0][6];
      var10000 = vA[var0];
      var10000[1] += vA[var0][7];
   }

   public static int[] S(int var0) {
      int[] var1 = null;
      int[][] var5 = hb[var0];
      if (var5 != null) {
         int var4 = var5.length;

         for(int var3 = 0; var3 < var4; ++var3) {
            int var2 = var5[var3][0];
            var0 = var5[var3][1];
            if (var2 >= 0 && var0 >= 0) {
               var1 = var5[var3];
               break;
            }
         }
      }

      return var1;
   }

   public static void T(int var0) {
      vA[var0][8] = 2000;
      vA[var0][9] = HG.A(16000);
      vA[var0][10] = HG.A(16000);
      db[0] = vA[var0][9];
      db[1] = vA[var0][10];
      C(db, vA[var0][8], eb);
      vA[var0][9] = eb[0];
      vA[var0][10] = eb[1];
      vA[var0][11] = 9000;
      vA[var0][12] = 0;
      vA[var0][13] = 256;
   }

   public static int[] F(int var0, int var1, int var2) {
      eb[0] = 0;
      eb[1] = 0;
      db[0] = var1 - vA[var0][0];
      db[1] = var2 - vA[var0][1];
      var2 = vA[var0][6];
      var1 = vA[var0][7];
      var0 = vA[var0][2];
      C(db, var0, eb);
      int[] var10000 = eb;
      var10000[0] -= var2;
      var10000 = eb;
      var10000[1] -= var1;
      return eb;
   }

   public static int[] U(int var0) {
      int var2 = vA[var0][8];
      int var1 = vA[var0][11];
      int[] var10000 = eb;
      var10000[0] += vA[var0][9];
      var10000 = eb;
      var10000[1] += vA[var0][10];
      C(eb, var2, eb);
      vA[var0][9] = eb[0];
      vA[var0][10] = eb[1];
      db[0] = vA[var0][6];
      db[1] = vA[var0][7];
      C(db, var1, db);
      var10000 = db;
      var10000[0] += vA[var0][0];
      var10000 = db;
      var10000[1] += vA[var0][1];
      A(db, eb, db);
      var2 = db[0];
      var1 = db[1];
      return F(var0, var2, var1);
   }

   public static int[] V(int var0) {
      db[0] = 0;
      db[1] = 0;
      int var7 = vA[var0][0] >> 4;
      int var6 = vA[var0][1] >> 4;
      int var1 = vA[var0][5];
      boolean var5 = (var1 >> 1 & 1) == 1;
      if (var5) {
         db[0] = 0;
         db[1] = 0;
      } else if (ob % 10 != 0) {
         for(int var4 = 0; var4 < 30; ++var4) {
            if ((vA[var4][5] >> 0 & 1) == 1 && var4 != var0) {
               var1 = vA[var4][5];
               boolean var3 = (var1 >> 1 & 1) == 1;
               if ((var1 >> 7 & 1) == 1) {
                  boolean var10000 = true;
               } else {
                  boolean var15 = false;
               }

               int var2 = vA[var4][0] >> 4;
               var1 = vA[var4][1] >> 4;
               eb[0] = var7 - var2;
               eb[1] = var6 - var1;
               var2 = eb[0];
               var1 = eb[1];
               var1 = var2 * var2 + var1 * var1;
               if (var1 < 1048576) {
                  var2 = E(var1);
                  var1 = 1024;
                  if (var2 > 1) {
                     var1 = 1024 / (var2 >> 1);
                  }

                  if (var1 > 1) {
                     if (var3) {
                        var1 <<= 1;
                     }

                     if (var5) {
                        var1 >>= 2;
                     }

                     C(eb, var1, eb);
                  } else {
                     eb[0] = 0;
                     eb[1] = 0;
                  }

                  int[] var16 = db;
                  var16[0] += eb[0] << 4;
                  var16 = db;
                  var16[1] += eb[1] << 4;
               }
            }
         }
      }

      return db;
   }

   public static void W(int var0) {
      if (cB != null && cB.length == var0) {
         for(int var2 = 0; var2 < var0; ++var2) {
            cB[var2].removeAllElements();
         }
      } else {
         cB = new Vector[var0];

         for(int var1 = 0; var1 < var0; ++var1) {
            cB[var1] = new Vector(1, 1);
         }
      }

   }

   public static Vector X(int var0) {
      return cB[var0];
   }

   public static int Y(int var0) {
      Vector var1 = X(var0);
      return var1.size() - 1;
   }

   public static void G(int var0, int var1, int var2) {
      int[] var3 = new int[]{var1, var2};
      cB[var0].addElement(var3);
   }

   static boolean Q(int var0, int var1) {
      return O(var0, var1);
   }

   static void EA() {
      if (!qB) {
         pB = new byte[15][15];
         dB = new short[227];
         eB = new short[16][16];
         fB = new byte[227];
         gB = new byte[227];
         hB = new byte[16][16];
         iB = new byte[16][16];
         jB = new short[227];
         kB = new short[16][16];
         lB = new short[227];
         qB = true;
      }

   }

   public static void B(int var0, int var1, int var2, int var3) {
      var0 = var2 + var0 >> 1;
      var1 = var3 + var1 >> 1;
      rB = var0 - 7;
      sB = var1 - 7;
      tB = var0 + 7;
      uB = var1 + 7;

      for(int var9 = sB; var9 < uB; ++var9) {
         var2 = var9 - sB;

         for(int var7 = rB; var7 < tB; ++var7) {
            var0 = var7 - rB;
            if (Q(var7, var9)) {
               pB[var2][var0] = 0;
            } else {
               pB[var2][var0] = 1;
            }
         }
      }

   }

   static int C(int var0, int var1, int var2, int var3) {
      return A((short)var0, (short)var1, (short)var2, (short)var3);
   }

   static short A(short var0, short var1, short var2, short var3) {
      byte var5 = 0;
      short var4 = 0;
      short var6 = (short)(var0 - rB);
      var1 = (short)(var1 - sB);
      var0 = (short)(var2 - rB);
      short var18 = (short)(var3 - sB);
      var3 = HG.A(var0, 0, 15) && HG.A(var18, 0, 15);
      var2 = HG.A(var6, 0, 15) && HG.A(var1, 0, 15);
      if (var3 && var2) {
         short var17 = var6;
         short var16 = var1;
         if (var6 == var0 && var1 == var18) {
            if (nB != null) {
               nB = null;
            }

            return 3;
         } else if (!Q(var0 + rB, var18 + sB)) {
            return 2;
         } else {
            if (oB > 1000000) {
               for(short var38 = 0; var38 < 15; ++var38) {
                  for(short var23 = 0; var23 < 15; ++var23) {
                     eB[var38][var23] = 0;
                  }
               }

               oB = 10;
            }

            oB = (short)(oB + 2);
            short var15 = (short)(oB - 1);
            mB = 0;
            kB[var6][var1] = 0;
            short var14 = 1;
            dB[1] = 1;
            fB[1] = (byte)var6;
            gB[1] = (byte)var1;
            int var13 = 0;

            label215:
            while(true) {
               if (var14 == 0) {
                  var5 = 2;
                  break;
               }

               short var12 = (short)fB[dB[1]];
               short var11 = (short)gB[dB[1]];
               eB[var12][var11] = oB;
               --var14;
               dB[1] = dB[var14 + 1];
               var3 = 1;

               while(true) {
                  var2 = var3;
                  var1 = (short)(var3 << 1);
                  if (var1 + 1 <= var14) {
                     if (jB[dB[var3]] >= jB[dB[var1]]) {
                        var3 = var1;
                     }

                     if (jB[dB[var3]] >= jB[dB[var1 + 1]]) {
                        var3 = (short)(var1 + 1);
                     }
                  } else if (var1 <= var14 && jB[dB[var3]] >= jB[dB[var1]]) {
                     var3 = var1;
                  }

                  if (var2 == var3) {
                     var1 = (short)(var11 - 1);
                     short var10 = (short)(var11 + 1);
                     short var9 = (short)(var12 - 1);
                     short var8 = (short)(var12 + 1);

                     for(short var7 = var1; var7 <= var10; ++var7) {
                        label205:
                        for(short var51 = var9; var51 <= var8; ++var51) {
                           var2 = var51 != var12;
                           var1 = var7 != var11;
                           if ((!var2 || !var1) && var51 >= 0 && var7 >= 0 && var51 < 15 && var7 < 15 && eB[var51][var7] != oB && pB[var7][var51] != 1) {
                              if (eB[var51][var7] != var15) {
                                 ++var4;
                                 var3 = (short)(var14 + 1);
                                 dB[var3] = var4;
                                 fB[var4] = (byte)var51;
                                 gB[var4] = (byte)var7;
                                 if (D(var51 - var12) == 1 && D(var7 - var11) == 1) {
                                    var1 = (short)50;
                                 } else {
                                    var1 = (short)2;
                                 }

                                 kB[var51][var7] = (short)(kB[var12][var11] + var1);
                                 lB[dB[var3]] = (short)(10 * (D(var51 - var0) + D(var7 - var18)));
                                 jB[dB[var3]] = (short)(kB[var51][var7] + lB[dB[var3]]);
                                 hB[var51][var7] = (byte)var12;

                                 for(iB[var51][var7] = (byte)var11; var3 != 1; var3 = var2) {
                                    var2 = (short)(var3 >> 1);
                                    if (jB[dB[var3]] > jB[dB[var2]]) {
                                       break;
                                    }

                                    var1 = dB[var2];
                                    dB[var2] = dB[var3];
                                    dB[var3] = var1;
                                 }

                                 ++var14;
                                 eB[var51][var7] = var15;
                              } else {
                                 if (D(var51 - var12) == 1 && D(var7 - var11) == 1) {
                                    var1 = (short)50;
                                 } else {
                                    var1 = (short)2;
                                 }

                                 var1 = (short)(kB[var12][var11] + var1);
                                 if (var1 < kB[var51][var7]) {
                                    hB[var51][var7] = (byte)var12;
                                    iB[var51][var7] = (byte)var11;
                                    kB[var51][var7] = var1;

                                    for(var1 = (short)1; var1 <= var14; ++var1) {
                                       if (fB[dB[var1]] == var51 && gB[dB[var1]] == var7) {
                                          jB[dB[var1]] = (short)(kB[var51][var7] + lB[dB[var1]]);

                                          for(short var47 = var1; var47 != 1; var47 = var2) {
                                             var2 = (short)(var47 >> 1);
                                             if (jB[dB[var47]] >= jB[dB[var2]]) {
                                                continue label205;
                                             }

                                             var1 = dB[var2];
                                             dB[var2] = dB[var47];
                                             dB[var47] = var1;
                                          }
                                          break;
                                       }
                                    }
                                 }
                              }
                           }
                        }
                     }

                     if (eB[var0][var18] == var15) {
                        var5 = 1;
                        break label215;
                     }

                     if (var13++ >= 2500) {
                        break label215;
                     }
                     break;
                  }

                  var1 = dB[var2];
                  dB[var2] = dB[var3];
                  dB[var3] = var1;
               }
            }

            if (var5 == 1) {
               var3 = var0;
               var2 = var18;

               do {
                  var1 = (short)hB[var3][var2];
                  var2 = (short)iB[var3][var2];
                  var3 = var1;
                  ++mB;
               } while(var1 != var17 || var2 != var16);

               nB = new byte[mB * 2];
               var0 = var0;
               var3 = var18;
               var2 = (short)(mB << 1);

               do {
                  var2 = (short)(var2 - 2);
                  nB[var2] = (byte)var0;
                  nB[var2 + 1] = (byte)var3;
                  var1 = (short)hB[var0][var3];
                  var3 = (short)iB[var0][var3];
                  var0 = var1;
               } while(var1 != var17 || var3 != var16);

               var1 = nB.length;

               for(int var21 = 0; var21 < var1; var21 += 2) {
                  byte[] var52 = nB;
                  var52[var21] = (byte)(var52[var21] + rB);
                  var52 = nB;
                  var52[var21 + 1] = (byte)(var52[var21 + 1] + sB);
               }
            }

            return var5;
         }
      } else {
         return 2;
      }
   }

   public static void FA() {
      xB = wB;
      wB = 3 * (xB + yB - zB) / 2;
      yB = zB;
      zB = 0;
      bc = 0;
      int var0;
      if (oa) {
         var0 = 10 + xB * 101 / 100;
      } else {
         var0 = 10 + xB * (101 + ib / 8 * 2) / 100;
      }

      if (wB > var0) {
         wB = var0;
      } else if (wB < xB) {
         wB = xB;
      }

   }

   public static void R(int var0, int var1) {
      int var9 = -1;
      int var8 = 0;
      int var7 = C(vB);
      hA = System.currentTimeMillis() + 10000L;
      boolean var6 = false;
      if (vA[0][3] <= 0) {
         var6 = true;
      }

      if (oa && var6 && ac == 5) {
         var9 = B(var0, 1, var7, gc + 10, -1);
         ++bc;
      }

      int var15;
      int var17;
      for(gc = 0; var8 < var1; var8 += var17 * var15) {
         var17 = S(0, cc);
         int var5 = cc;
         int var4 = HG.A(var7);
         var15 = vA.length - bc - 1;

         while(var15 * var17 < var1 - var8) {
            ++var5;
            var17 = S(0, var5);
            if (var5 >= cc + ib + 3) {
               break;
            }
         }

         var17 = S(var4, var5);
         var15 = (var1 - var8) / var17;
         if (var15 + 1 >= vA.length - bc) {
            var15 = vA.length - bc - 2;
         }

         if (var15 + 1 > 3) {
            var15 = 2;
         }

         var15 = HG.A(var15 / 2 + 1, var15 + 1);
         if (bc + var15 >= vA.length) {
            var15 = vA.length - bc - 1;
            if (var15 == 0) {
               break;
            }
         }

         if (var5 > gc) {
            gc = var5;
         }

         var9 = B(var0, var15, var4, var5, var9);
         bc += var15;
      }

      if (var6 && ac == 5) {
         var15 = 0;
         var0 = ib + 1;
         var1 = 0;
         if (var0 > 10) {
            var0 -= 10;
            if (var0 % 4 == 0) {
               var1 = 1;
            }
         } else {
            for(int var11 = 0; var11 < var7 + 1; ++var11) {
               var15 += var11;
            }
         }

         if (var7 < rA.length && (ib + 1 == var15 || var1)) {
            vB |= 1 << var7 + 1;
         }
      }

   }

   public static int S(int var0, int var1) {
      int[] var3 = rA[var0];
      int var2 = 1 * var1;
      var0 = 1 * var1;
      var1 = 3 * var1;
      var0 = var3[1] + var3[4] + var1 + var3[8] + var0 + var3[9] + var2;
      return var0;
   }

   public static int B(int var0, int var1, int var2, int var3, int var4) {
      Vector var6 = X(var0);
      int var5 = var6.size();
      int[] var11 = (int[])var6.elementAt(var5 - 1);
      int var10 = var11[0];
      int var9 = var11[1];
      int var8 = 0;

      for(int var12 = 0; var12 < vA.length; ++var12) {
         if (vA[var12][3] == -1) {
            var8 = var12;
            break;
         }
      }

      for(int var7 = var8; var7 < var1 + var8; ++var7) {
         vA[var7][3] = var2;
         vA[var7][35] = var3;
         vA[var7][5] = 0;
         int[] var10000 = vA[var7];
         var10000[5] |= 1;
         if (var4 == -1) {
            var10000 = vA[var7];
            var10000[5] |= 2;
            var4 = var7;
         }

         vA[var7][20] = var4;
         int var19 = var10 + HG.A(-4096, 4096);
         int var13 = var9 + HG.A(-4096, 4096);
         vA[var7][0] = var19;
         vA[var7][1] = var13;
         var19 = vA[var7][0] >> 13;
         var13 = vA[var7][1] >> 13;
         var13 = var19 << 8 | var13;
         var10000 = vA[var7];
         var10000[39] &= -65536;
         var10000 = vA[var7];
         var10000[39] |= (short)var13 & '\uffff';
         var10000 = vA[var7];
         var10000[39] &= 65535;
         var10000 = vA[var7];
         var10000[39] |= 0;
         var19 = rA[var2][0];
         var13 = HG.A(256) - 128;
         vA[var7][2] = (var19 << 8) + var13;
         vA[var7][21] = k[rA[var2][2]];
         vA[var7][22] = rA[var2][4] + var3 * 3;
         vA[var7][19] = var0;
         vA[var7][18] = Y(var0) - 1;
         vA[var7][36] = var0;
         vA[var7][37] = -1;
         var19 = rA[var2][3];
         if (var19 >= 0 && (aD[var19][1] > 1 || aD[var19][2] > 1)) {
            var13 = CB();
            vA[var7][37] = var13;
            if (var13 >= 0) {
               pb[var13][2] = aD[var19][7];
               pb[var13][3] = 0;
               pb[var13][1] = 0;
            }
         }

         var13 = rA[var2][11];
         if (var13 > 0) {
            var10000 = vA[var7];
            var10000[5] |= 1024;
         }

         if (rA[var2][3] == 70) {
            var10000 = vA[var7];
            var10000[5] |= 16384;
         }

         if (oA[4][8] > 0) {
            var10000 = vA[var7];
            var10000[2] >>= 1;
            var10000 = vA[var7];
            var10000[28] <<= 1;
         }

         T(var7);
      }

      return var4;
   }

   public static void D(int var0, int var1, int var2, int var3) {
      for(int var8 = 0; var8 < var2; ++var8) {
         int var7 = -1;

         for(int var4 = 0; var4 < vA.length; ++var4) {
            if ((vA[var4][5] >> 0 & 1) != 1 && (vA[var4][5] >> 12 & 1) != 1) {
               var7 = var4;
               break;
            }
         }

         if (var7 >= 0) {
            int var6 = vA[var3][0];
            int var5 = vA[var3][1];
            AB(vA[var7][37]);

            for(int var9 = 0; var9 < vA[var7].length; ++var9) {
               vA[var7][var9] = vA[var3][var9];
            }

            vA[var7][26] = -1;
            vA[var7][37] = -1;
            vA[var7][38] = 0;
            vA[var7][3] = var0;
            vA[var7][35] = var1;
            vA[var7][5] = 0;
            int[] var10000 = vA[var7];
            var10000[5] |= 1;
            var10000 = vA[var7];
            var10000[5] |= 128;
            vA[var7][0] = var6;
            vA[var7][1] = var5;
            var5 = vA[var8][0] >> 13;
            int var10 = vA[var8][1] >> 13;
            var10 = var5 << 8 | var10;
            var10000 = vA[var8];
            var10000[39] &= -65536;
            var10000 = vA[var8];
            var10000[39] |= (short)var10 & '\uffff';
            var10000 = vA[var8];
            var10000[39] &= 65535;
            var10000 = vA[var8];
            var10000[39] |= 0;
            var5 = rA[var0][0];
            var10 = HG.A(256) - 128;
            vA[var7][2] = (var5 << 8) + var10;
            vA[var7][21] = k[rA[var0][2]];
            vA[var7][22] = rA[var0][4] + var1 * 3;
            vA[var7][37] = -1;
            var5 = rA[var0][3];
            if (var5 >= 0 && (aD[var5][1] > 1 || aD[var5][2] > 1)) {
               var10 = CB();
               vA[var7][37] = var10;
               if (var10 >= 0) {
                  pb[var10][2] = aD[var5][7];
                  pb[var10][3] = 0;
                  pb[var10][1] = 0;
               }
            }

            if (oA[4][8] > 0) {
               var10000 = vA[var7];
               var10000[2] >>= 1;
               var10000 = vA[var7];
               var10000[28] <<= 1;
            }

            ++bc;
         }
      }

   }

   public static void GA() {
      for(int var9 = 0; var9 < 30; ++var9) {
         if ((vA[var9][5] >> 0 & 1) == 1) {
            if (oA[10][8] > 0) {
               HA(var9);
            } else {
               if ((vA[var9][5] >> 3 & 1) == 1) {
                  DA(var9);
               } else if ((vA[var9][5] >> 13 & 1) == 1) {
                  BA(var9);
               } else if ((vA[var9][5] >> 4 & 1) == 1) {
                  CA(var9);
               } else if ((vA[var9][5] >> 2 & 1) == 1) {
                  GA(var9);
               } else {
                  int[] var8 = vA[var9];
                  int var1 = var8[0] >> 13;
                  int var0 = var8[1] >> 13;
                  int var7 = var1 - 3;
                  int var6 = var0 - 3;
                  int var5 = var1 + 3 + 1;
                  int var4 = var0 + 3 + 1;
                  boolean var3 = false;

                  for(int var2 = 0; var2 < 50; ++var2) {
                     if (lA[var2][5] >= 0) {
                        var1 = lA[var2][17] >> 13;
                        var0 = lA[var2][18] >> 13;
                        if (HG.A(var1, var7, var5) && HG.A(var0, var6, var4)) {
                           var0 = lA[var2][5];
                           if (var0 >= 100) {
                              var0 -= 100;
                           }

                           var0 = mA[var0][3];
                           var1 = var8[3];
                           var1 = rA[var1][9] > 0;
                           if (var0 != 6 && (var0 != 2 || var1) && (lA[var2][13] >> 7 & 1) != 1) {
                              var3 = true;
                           }
                           break;
                        }
                     }
                  }

                  if (var3 && (vA[var9][5] >> 6 & 1) != 1 && (vA[var9][5] >> 8 & 1) != 1 && (vA[var9][5] >> 5 & 1) != 1) {
                     int[] var10000 = vA[var9];
                     var10000[5] |= 32;
                  }

                  if ((vA[var9][5] >> 5 & 1) == 1) {
                     if (!ra) {
                        ra = true;
                        if (HG.HA(0)) {
                           HG.G();
                           HG.M(HG.A(4, 5));
                        }

                        HG.M(13);
                     }

                     EA(var9);
                  } else if ((vA[var9][5] >> 6 & 1) != 1 && (vA[var9][5] >> 8 & 1) != 1 && (vA[var9][5] >> 5 & 1) != 1) {
                     FA(var9);
                  } else if ((vA[var9][5] >> 6 & 1) == 1) {
                     AA(var9);
                  } else if ((vA[var9][5] >> 8 & 1) == 1) {
                     Z(var9);
                  }
               }

               HA(var9);
            }
         }
      }

      if (gA) {
         gA = false;
      }

   }

   public static void Z(int var0) {
      int[] var10000 = vA[var0];
      var10000[39] &= 65535;
      var10000 = vA[var0];
      var10000[39] |= 65536;
      if (vA[var0][25] >= 0) {
         var10000 = vA[var0];
         var10000[25] = (int)((long)var10000[25] - g);
         int var16 = vA[var0][26];
         int var15 = vA[var0][3];
         if (var16 < 0) {
            int var2 = 0;
            int var1 = 0;
            if (rA[var15][9] > 0) {
               var2 = rA[var15][9] + vA[var0][35] * 1;
            }

            if (rA[var15][8] > 0) {
               var1 = rA[var15][8] + vA[var0][35] * 1;
            }

            boolean var14 = var2 > 0;
            var1 = var1 > 0;
            byte var13 = 2;
            var10000 = vA[var0];
            var10000[5] &= -513;
            if (!var14) {
               var13 = 1;
               var10000 = vA[var0];
               var10000[5] |= 512;
            }

            if (var14 && var1) {
               if (HG.A(2) == 0) {
                  var13 = 1;
                  var10000 = vA[var0];
                  var10000[5] |= 512;
               } else {
                  var13 = 2;
                  var10000 = vA[var0];
                  var10000[5] &= -513;
               }
            }

            if (var16 >= 0 && (lA[var16][5] < 0 || (lA[var16][13] >> 7 & 1) == 1)) {
               vA[var0][26] = -1;
               vA[var0][25] = -1;
               return;
            }

            int var12 = 0;
            vA[var0][30] = vA[var0][0];
            vA[var0][31] = vA[var0][1];
            int var11 = vA[var0][0] >> 13;
            int var10 = vA[var0][1] >> 13;

            while(var16 < 0) {
               if (var12 > 0) {
                  if (var13 != 1 || !var14) {
                     var10000 = vA[var0];
                     var10000[5] |= 512;
                     break;
                  }

                  var13 = 2;
                  var10000 = vA[var0];
                  var10000[5] &= -513;
               }

               ++var12;
               int var9 = var11 + var13;
               var1 = var11 - var13;
               int var8 = var10 + var13;
               int var7 = var10 - var13;
               if (var16 < 0) {
                  int var6 = Integer.MAX_VALUE;

                  for(int var5 = var1; var5 <= var9; ++var5) {
                     for(int var4 = var7; var4 <= var8; ++var4) {
                        int var3 = J(var5, var4);
                        if (var3 >= 0 && (lA[var3][13] >> 7 & 1) != 1) {
                           var1 = lA[var3][5];
                           var1 = mA[var1][3];
                           if (var1 != 6 && (var1 != 2 || rA[var15][9] != 0)) {
                              var2 = C(lA[var3]);
                              var1 = A((int[])lA[var3], 0);
                              var1 = var2 + var1;
                              if (var1 < var6) {
                                 var16 = var3;
                                 var6 = var1;
                              }
                           }
                        }
                     }
                  }
               }
            }
         } else if (lA[var16][5] < 0) {
            vA[var0][26] = -1;
            return;
         }

         if (var16 < 0) {
            vA[var0][25] = -1;
            var10000 = vA[var0];
            var10000[5] &= -513;
         } else {
            vA[var0][26] = var16;
            int var23 = vA[var0][28];
            if ((vA[var0][5] >> 9 & 1) == 1) {
               T(var0, var16);
            }

            var10000 = vA[var0];
            var10000[39] &= 65535;
            var10000 = vA[var0];
            var10000[39] |= 65536;
            if (var23 <= 0) {
               int var29 = vA[var0][0];
               int var28 = vA[var0][1];
               int var27 = lA[var16][17] + HG.A(-2048, 2048);
               int var26 = lA[var16][18] + HG.A(-2048, 2048);
               var23 = rA[var15][12];
               if ((vA[var0][5] >> 9 & 1) == 1) {
                  A(var29, var28, var27, var26, var23, 2, var16, 1, var0);
               } else {
                  if (vA[var0][3] == 4) {
                     int var30 = vA[var0][37];
                     var30 = (short)((pb[var30][1] & -65536) >> 16);
                     switch (var30) {
                        case 0:
                           var29 += 0;
                           var28 += 1365;
                           break;
                        case 1:
                           var29 += 4778;
                           var28 += -2048;
                           break;
                        case 2:
                           var29 += 0;
                           var28 += -6826;
                           break;
                        case 3:
                           var29 += -4778;
                           var28 += -2048;
                     }
                  } else if (vA[var0][3] == 3) {
                     int var32 = vA[var0][37];
                     var10000 = pb[var32];
                     var10000[1] &= -65536;
                     var10000 = pb[var32];
                     var10000[1] |= 0;
                     var32 = (short)((pb[var32][1] & -65536) >> 16);
                     switch (var32) {
                        case 0:
                           var29 += -1024;
                           var28 += -5120;
                           break;
                        case 1:
                           var29 += -4778;
                           var28 += -2730;
                           break;
                        case 2:
                           var29 += -1024;
                           var28 += 682;
                           break;
                        case 3:
                           var29 += 4778;
                           var28 += -2730;
                     }
                  }

                  B(var29, var28, var27, var26, var23, 2, var16, 1, var0);
               }

               var10000 = vA[var0];
               var10000[28] += rA[var15][13];
            }
         }
      } else {
         var10000 = vA[var0];
         var10000[5] &= -257;
         var10000 = vA[var0];
         var10000[5] |= 32;
         var10000 = vA[var0];
         var10000[5] &= -513;
         vA[var0][26] = -1;
      }

   }

   public static void T(int var0, int var1) {
      if ((vA[var0][5] >> 15 & 1) != 1) {
         if (lA[var1][5] >= 0) {
            int var2 = lA[var1][17] + vA[var0][23] >> 1;
            int var6 = lA[var1][18] + vA[var0][24] >> 1;
            int var5 = vA[var0][29];
            int var4 = vA[var0][25];
            int var3 = var5 >> 2;
            var1 = var5 - var4;
            if (var1 >= 0 && var1 <= var3) {
               var2 = (var2 - vA[var0][30]) * var1 / var3;
               var4 = (var6 - vA[var0][31]) * var1 / var3;
               var3 = vA[var0][0];
               var1 = vA[var0][1];
               var2 = vA[var0][30] + var2;
               var4 = vA[var0][31] + var4;
               vA[var0][0] = var2;
               vA[var0][1] = var4;
               var4 = vA[var0][30] >> 13;
               var2 = vA[var0][31] >> 13;
               if (!O(var4, var2)) {
                  vA[var0][0] = var3;
                  vA[var0][1] = var1;
               }

               vA[var0][6] = vA[var0][0] - var3;
               vA[var0][7] = vA[var0][1] - var1;
               int[] var25 = vA[var0];
               var25[5] &= -65537;
            } else if (var4 >= 0 && var4 <= var3) {
               var1 = (var2 - vA[var0][30]) * var4 / var3;
               var4 = (var6 - vA[var0][31]) * var4 / var3;
               var3 = vA[var0][0];
               var2 = vA[var0][1];
               var1 = vA[var0][30] + var1;
               var4 = vA[var0][31] + var4;
               vA[var0][0] = var1;
               vA[var0][1] = var4;
               var4 = vA[var0][0] >> 13;
               var1 = vA[var0][1] >> 13;
               if (!O(var4, var1)) {
                  vA[var0][0] = var3;
                  vA[var0][1] = var2;
               }

               vA[var0][6] = vA[var0][0] - var3;
               vA[var0][7] = vA[var0][1] - var2;
               int[] var24 = vA[var0];
               var24[5] &= -65537;
            } else {
               int[] var10000 = vA[var0];
               var10000[5] |= 65536;
            }
         } else {
            vA[var0][25] = -1;
         }

      }
   }

   public static void AA(int var0) {
      db[0] = vA[var0][0];
      db[1] = vA[var0][1];
      eb[0] = vA[var0][16];
      eb[1] = vA[var0][17];
      long var2 = A(db, eb);
      int var1 = vA[var0][2];
      var1 = var1 * var1 << 1;
      if (var2 < (long)var1) {
         int[] var10000 = vA[var0];
         var10000[5] &= -65;
         var10000 = vA[var0];
         var10000[5] &= -5;
         int var6 = vA[var0][0] >> 13;
         int var5 = vA[var0][1] >> 13;
         boolean var4 = true;

         for(int var3 = 0; var3 < 30; ++var3) {
            var1 = vA[var3][5];
            if ((var1 >> 0 & 1) == 1 && var3 != var0) {
               int var10 = vA[var3][0] >> 13;
               var1 = vA[var3][1] >> 13;
               if (var6 == var10 && var1 == var5) {
                  var10 = vA[var3][16] >> 13;
                  var3 = vA[var3][17] >> 13;
                  if (var6 == var10 && var1 == var3) {
                     var4 = false;
                  }
                  break;
               }
            }
         }

         if (!var4) {
            var10000 = vA[var0];
            var10000[5] &= -257;
            var10000 = vA[var0];
            var10000[5] &= -33;
         } else {
            var10000 = vA[var0];
            var10000[5] |= 256;
            vA[var0][25] = HG.A(2000, 4000);
            vA[var0][29] = vA[var0][25];
         }
      }

   }

   public static void BA(int var0) {
      vA[var0][19] = dc;
      vA[var0][18] = Y(dc) - 1;
      int[] var10000 = vA[var0];
      var10000[5] |= 128;
      var10000 = vA[var0];
      var10000[5] &= -8193;
      Vector var1 = X(dc);
      int[] var2 = (int[])var1.elementAt(vA[var0][18]);
      vA[var0][16] = var2[0];
      vA[var0][17] = var2[1];
   }

   public static void CA(int var0) {
      db[0] = vA[var0][0];
      db[1] = vA[var0][1];
      int var1 = O(vA[var0][16] >> 13, vA[var0][17] >> 13);
      if (!var1) {
         int[] var10000 = vA[var0];
         var10000[5] &= -17;
         DA(var0);
      }

      eb[0] = vA[var0][16];
      eb[1] = vA[var0][17];
      long var2 = A(db, eb);
      var1 = vA[var0][2];
      var1 = var1 * var1 << 1;
      if (var2 < (long)var1) {
         int[] var6 = vA[var0];
         var6[5] &= -17;
         var6 = vA[var0];
         var6[5] &= -5;
      }

   }

   public static void DA(int var0) {
      if ((vA[var0][5] >> 4 & 1) != 1) {
         int var2 = vA[var0][0];
         int var1 = vA[var0][1];
         int var9 = var2 / 8192;
         int var8 = var1 / 8192;
         int var7 = var9 - 1;
         int var6 = var8 - 1;
         int var5 = var9 + 1;
         int var4 = var8 + 1;
         int var3 = var9;
         var2 = var8;
         var1 = 0;

         while(!O(var3, var2)) {
            if (HG.A(2) == 0) {
               var3 = HG.A(var7, var5);
               var2 = var8;
            } else {
               var3 = var9;
               var2 = HG.A(var6, var4);
            }

            ++var1;
            if (var1 > 15) {
               --var7;
               ++var5;
               --var6;
               ++var4;
               var1 = 0;
            }
         }

         vA[var0][16] = var3 * 8192 + 4096;
         vA[var0][17] = var2 * 8192 + 4096;
         int[] var10000 = vA[var0];
         var10000[5] &= -9;
         var10000 = vA[var0];
         var10000[5] |= 16;
      }
   }

   public static int U(int var0, int var1) {
      short var2 = 0;
      if (HG.A(var0, 0, ic) && HG.A(var1, 0, jc)) {
         var2 = hc[var0][var1];
      }

      return var2;
   }

   public static void H(int var0, int var1, int var2) {
      if (HG.A(var0, 0, ic) && HG.A(var1, 0, jc)) {
         hc[var0][var1] = (short)var2;
      }

   }

   public static void EA(int var0) {
      int[] var26 = vA[var0];
      int var25 = var26[0] >> 13;
      int var24 = var26[1] >> 13;
      if ((var26[5] >> 5 & 1) == 1 && (var26[5] >> 6 & 1) != 1 && (var26[5] >> 8 & 1) != 1) {
         var26[5] &= -33;
         vA[var0][6] = 0;
         vA[var0][7] = 0;
         int var23 = var25 - (ic >> 1);
         int var22 = var24 - (jc >> 1);
         int var21 = var25 + (ic >> 1);
         int var20 = var24 + (jc >> 1);
         int var19 = vA[var0][3];
         int var18 = 0;
         int var17 = 0;
         if (rA[var19][9] > 0) {
            var18 = rA[var19][9] + var26[35] * 1;
         }

         if (rA[var19][8] > 0) {
            var17 = rA[var19][8] + var26[35] * 1;
         }

         int var16 = rA[var19][14];

         for(int var2 = 0; var2 < ic; ++var2) {
            for(int var1 = 0; var1 < jc; ++var1) {
               H(var2, var1, -90);
            }
         }

         for(int var15 = 0; var15 < 50; ++var15) {
            int var14 = lA[var15][5];
            if (var14 >= 0 && (lA[var15][13] >> 7 & 1) != 1) {
               int var13 = lA[var15][17] >> 13;
               int var12 = lA[var15][18] >> 13;
               int var11 = var13 - var23;
               int var10 = var12 - var22;
               if (lA[var15][6] > 0) {
                  boolean var10000 = true;
               } else {
                  boolean var106 = false;
               }

               int var9 = mA[var14][3];
               int var27 = C(lA[var15]);
               if (var9 != 6 && (var9 != 2 || rA[var19][9] != 0)) {
                  int var8 = lc;
                  if (var16 > 0) {
                     var8 -= var27;
                  }

                  var27 = var11 - 1;
                  int var7 = var10 - 1;
                  int var6 = var11 + 1;
                  int var5 = var10 + 1;

                  for(int var4 = var27; var4 <= var6; ++var4) {
                     for(int var3 = var7; var3 <= var5; ++var3) {
                        int var53 = U(var4, var3);
                        var27 = var8 + 4 * var17;
                        if (var27 > var53) {
                           H(var4, var3, var27);
                        }
                     }
                  }

                  int var68 = var11 - 2;
                  var27 = var10 - 2;
                  int var54 = var11 + 2;
                  var7 = var10 + 2;

                  for(int var90 = var68; var90 <= var54; ++var90) {
                     for(int var83 = var27; var83 <= var7; ++var83) {
                        int var77 = U(var90, var83);
                        var68 = var8 + 4 * var18;
                        if (var68 > var77) {
                           H(var90, var83, var68);
                        }
                     }
                  }

                  if (var9 == 7 && var16 < 20) {
                     for(int var91 = 0; var91 < ic; ++var91) {
                        for(int var84 = 0; var84 < jc; ++var84) {
                           var54 = var91 + var23;
                           var27 = var84 + var22;
                           var54 = var13 - var54;
                           var27 = var12 - var27;
                           int var78 = var54 * var54 + var27 * var27;
                           var27 = (short)((mA[var14][14] & -65536) >> 16);
                           var68 = var27 * var27;
                           if (var78 < var68) {
                              var54 = mA[var14][1];
                              var27 = U(var91, var84);
                              var27 += var54 * (var68 - var78);
                              H(var91, var84, var27);
                           }
                        }
                     }
                  }
               }
            }
         }

         for(int var97 = var23; var97 <= var21; ++var97) {
            for(int var92 = var22; var92 <= var20; ++var92) {
               int var36 = D(var97, var92);
               if (var36 >= 100) {
                  var36 -= 100;
               }

               if (var36 >= 0 && (lA[var36][13] >> 7 & 1) != 1) {
                  int var72 = var97 - var23;
                  int var60 = var92 - var22;
                  var36 = lA[var36][5];
                  if (var36 >= 100) {
                     var36 -= 100;
                  }

                  var36 = mA[var36][6];
                  if (var36 != 6 && var36 != 2) {
                     H(var72, var60, -99);
                  }
               } else {
                  int var85 = var97 - var23;
                  int var79 = var92 - var22;
                  int var58 = V(var97, var92);
                  var36 = U(var85, var79);
                  if (var16 < 20) {
                     var58 >>= 1;
                  } else if (var16 < 10) {
                     var58 >>= 2;
                  }

                  int var71 = var36 - var58;
                  var58 = var25 - var97;
                  var36 = var24 - var92;
                  var36 = var58 * var58 + var36 * var36;
                  if (var16 < 20) {
                     var36 <<= 1;
                  } else if (var16 < 10) {
                     var36 <<= 2;
                  }

                  var36 = var71 - (var36 >> 3);
                  H(var85, var79, var36);
               }
            }
         }

         for(int var101 = 0; var101 < 30; ++var101) {
            if ((vA[var101][5] >> 0 & 1) == 1 && var101 != var0) {
               int var43 = vA[var101][0] >> 13;
               int var98 = vA[var101][16] >> 13;
               int var93 = vA[var101][17] >> 13;
               int var86 = var43 - var23;
               int var80 = var43 - var22;
               int var73 = var98 - var23;
               int var61 = var93 - var22;
               var43 = U(var86, var80);
               var43 -= 50;
               H(var86, var80, var43);
               var43 = U(var98, var93);
               var43 -= 50;
               H(var73, var61, var43);
            }
         }

         int var105 = -1;
         int var104 = -1;
         int var103 = Integer.MIN_VALUE;

         for(int var102 = 0; var102 <= ic; ++var102) {
            for(int var99 = 0; var99 < jc; ++var99) {
               int var94 = U(var102, var99);
               int var87 = var102 + var23;
               int var81 = var99 + var22;
               boolean var74 = false;

               for(int var48 = 0; var48 < 30; ++var48) {
                  int var62 = vA[var48][5];
                  if ((var62 >> 0 & 1) == 1 && var48 != var0) {
                     var62 = vA[var48][0] >> 13;
                     var48 = vA[var48][1] >> 13;
                     if (var87 == var62 && var81 == var48) {
                        var74 = true;
                     }
                     break;
                  }
               }

               if (O(var87, var81) && !var74) {
                  if (var94 > var103) {
                     var103 = var94;
                     var105 = var102;
                     var104 = var99;
                  } else if (var94 == var103 && HG.A(2) == 0) {
                     var103 = var94;
                     var105 = var102;
                     var104 = var99;
                  }
               }
            }
         }

         if (var103 > 0) {
            int[] var107 = vA[var0];
            var107[5] |= 64;
            var107 = vA[var0];
            var107[5] |= 128;
            int var50 = (var105 + var23) * 8192 + 4096;
            int var64 = (var104 + var22) * 8192 + 4096;
            vA[var0][16] = var50;
            vA[var0][17] = var64;
         } else {
            db[0] = var26[0] >> 8;
            db[1] = var26[1] >> 8;
            int var51 = -1;

            for(int var88 = 0; var88 < 50; ++var88) {
               int var65 = lA[var88][5];
               if (var65 >= 0 && (lA[var88][13] >> 7 & 1) != 1) {
                  eb[0] = lA[var88][17] >> 8;
                  eb[1] = lA[var88][18] >> 8;
                  if (var65 >= 100) {
                     var65 -= 100;
                  }

                  long var75 = A(db, eb);
                  var65 = mA[var65][3];
                  if ((var65 != 2 || rA[var19][9] != 0) && var75 < 2147483647L) {
                     var51 = var88;
                  }
               }
            }

            if (var51 >= 0) {
               int var100 = lA[var51][17] >> 13;
               int var95 = lA[var51][17] >> 13;
               int var89 = 0;
               int var82 = var100 - 1;
               int var76 = var95 - 1;
               int var67 = var100 + 1;
               var51 = var95 + 1;

               while(!O(var100, var95)) {
                  var100 = HG.A(var82, var67);
                  var95 = HG.A(var76, var51);
                  ++var89;
                  if (var89 > 15) {
                     --var82;
                     ++var67;
                     --var76;
                     ++var51;
                     var89 = 0;
                  }
               }

               vA[var0][16] = var100 * 8192 + 4096;
               vA[var0][17] = var95 * 8192 + 4096;
               int[] var109 = vA[var0];
               var109[5] &= -33;
               var109 = vA[var0];
               var109[5] &= -65;
               var109 = vA[var0];
               var109[5] &= -257;
               var109 = vA[var0];
               var109[5] &= -5;
            }
         }
      }

   }

   public static void FA(int var0) {
      int var1;
      if ((vA[var0][5] >> 1 & 1) != 1 && (vA[var0][5] >> 7 & 1) != 1) {
         var1 = vA[var0][20];
      } else {
         var1 = var0;
      }

      int var9 = vA[var1][19];
      int var8 = vA[var1][18];
      Vector var7 = X(var9);
      int[] var6 = (int[])var7.elementAt(var8);
      if ((vA[var0][5] >> 1 & 1) == 1 || (vA[var0][5] >> 7 & 1) == 1) {
         db[0] = vA[var0][0];
         db[1] = vA[var0][1];
         long var4 = A(db, var6);
         int var3 = var6[0] >> 13;
         int var2 = var6[1] >> 13;
         var1 = vA[var0][2];
         var1 = var1 * var1 << 1;
         if (var4 < (long)var1 || !O(var3, var2)) {
            --var8;
            if (var8 < 0) {
               var8 = 0;
            }

            vA[var0][18] = var8;
            var6 = (int[])var7.elementAt(var8);
         }
      }

      vA[var0][16] = var6[0];
      vA[var0][17] = var6[1];
      vA[var0][18] = var8;
      vA[var0][19] = var9;
   }

   public static void GA(int var0) {
      int[] var3 = S(var0);
      if (var3 == null) {
         int[] var10000 = vA[var0];
         var10000[5] &= -5;
      } else {
         db[0] = vA[var0][0];
         db[1] = vA[var0][1];
         long var1 = A(db, var3);
         if (var1 < 16777216L) {
            var3[0] = -1;
            var3[1] = -1;
            GA(var0);
         } else {
            vA[var0][16] = var3[0];
            vA[var0][17] = var3[1];
         }
      }
   }

   public static void HA(int var0) {
      if (vA[var0][22] <= 0) {
         if ((vA[var0][5] >> 1 & 1) == 1) {
            for(int var2 = 0; var2 < 30; ++var2) {
               if (var2 != var0 && (vA[var2][5] >> 0 & 1) == 1) {
                  int var1 = vA[var0][20];
                  if (var1 == var0) {
                     int[] var10000 = vA[var2];
                     var10000[5] |= 2;
                  }
               }
            }
         }

         int[] var14 = vA[var0];
         var14[5] &= -2;
         int var10 = vA[var0][0] >> 13;
         int var5 = vA[var0][1] >> 13;
         if ((var10 < 0 || var10 >= yA.length || var5 < 0 || var5 >= yA[0].length || yA[var10][var5] < 1) && oA[0][8] <= 0) {
            if (vA[var0][3] == 5) {
               --bc;
            }
         } else {
            var14 = vA[var0];
            var14[5] |= 4096;
            var14 = pb[vA[var0][37]];
            var14[1] &= -65536;
            var14 = pb[vA[var0][37]];
            var14[1] |= 0;
            if (HG.HA(1)) {
               db[0] = vA[var0][0];
               db[1] = vA[var0][1];
               eb[0] = da;
               eb[1] = ea;
               long var3 = A(db, eb);
               if (var3 <= 1073741824L) {
                  HG.M(18);
               }
            }
         }

         var5 = vA[var0][3];
         var10 = rA[var5][10] + rA[var5][10] * 9 * vA[var0][35] / 100;
         var5 = var10 * 10;
         L(var5);
         va += var5;
         wa += var10;
         xa += var10;
         UA(var0);
      } else if (gA && ra) {
         short var4 = (short)(vA[var0][39] & '\uffff');
         boolean var13 = (short)((vA[var0][39] & -65536) >> 16) != 0;
         int var12 = vA[var0][0] >> 13;
         int var8 = vA[var0][1] >> 13;
         var8 = var12 << 8 | var8;
         if (!var13 && var4 == var8) {
            int[] var22 = vA[var0];
            var22[5] &= -2;
            UA(var0);
            if (vA[var0][3] == 5) {
               --bc;
            }
         } else {
            int[] var18 = vA[var0];
            var18[39] &= -65536;
            var18 = vA[var0];
            var18[39] |= (short)var8 & '\uffff';
            var18 = vA[var0];
            var18[39] &= 65535;
            var18 = vA[var0];
            var18[39] |= 0;
         }
      }

      if ((vA[var0][5] >> 11 & 1) == 1 && (short)(pb[vb[12][0]][3] & '\uffff') <= 0) {
         int[] var23 = vA[var0];
         var23[5] &= -2049;
      }

      if (vA[var0][28] > 0) {
         int[] var24 = vA[var0];
         var24[28] = (int)((long)var24[28] - g);
      }

   }

   public static int V(int var0, int var1) {
      return HG.A(var0, 0, 64) && HG.A(var1, 0, 64) && kc != null ? kc[var0][var1] : 0;
   }

   public static void HA() {
      if (kc == null) {
         kc = new short[64][64];
      } else {
         for(int var1 = 0; var1 < 64; ++var1) {
            for(int var0 = 0; var0 < 64; ++var0) {
               kc[var1][var0] = 0;
            }
         }
      }

      for(int var20 = 0; var20 < 50; ++var20) {
         int[] var21 = lA[var20];
         int var26 = var21[5];
         if (var26 >= 0) {
            var26 = mA[var26][3];
            if (var26 != 6) {
               int var19 = var21[17] >> 13;
               int var18 = var21[18] >> 13;
               int var17 = A((int[])var21, 0);
               if (var17 >= 0) {
                  var26 = D(lA[var20]);
                  int var22 = var19 - var26;
                  int var16 = var19 + var26;
                  int var15 = var18 - var26;
                  int var14 = var18 + var26;
                  if (var22 < 0) {
                     var22 = 0;
                  }

                  if (var15 < 0) {
                     var15 = 0;
                  }

                  if (var16 > 64) {
                     var16 = 64;
                  }

                  if (var14 > 64) {
                     var14 = 64;
                  }

                  int var13 = C(var19, var18);

                  for(int var12 = var22; var12 < var16; ++var12) {
                     for(int var11 = var15; var11 < var14; ++var11) {
                        boolean var10 = true;
                        int var9 = var19 * 5024;
                        int var8 = var18 * 5024;
                        var26 = var12 * 5024;
                        var22 = var11 * 5024;
                        int var7 = var26 - var9;
                        int var6 = var22 - var8;
                        int var5 = 1;
                        int var4 = var9;

                        for(int var3 = var8; var5 <= 25; ++var5) {
                           if (var7 != 0) {
                              var4 = var5 * var7 / 25 + var9;
                           }

                           if (var6 != 0) {
                              var3 = var5 * var6 / 25 + var8;
                           }

                           int var2 = var4 / 5024;
                           var26 = var3 / 5024;
                           var22 = C(var2, var26);
                           if (var22 > var13) {
                              var10 = false;
                              break;
                           }

                           var22 = D(var2, var26);
                           if (var22 >= 0 && var22 != var20) {
                              var10 = false;
                              break;
                           }
                        }

                        if (var10) {
                           short[] var10000 = kc[var12];
                           var10000[var11] = (short)(var10000[var11] + var17);
                        }
                     }
                  }
               }
            }
         }
      }

   }

   public static void IA() {
      for(int var1 = 0; var1 < mA.length; ++var1) {
         int var0 = M(var1);
         if (var0 > lc) {
            lc = var0;
         }
      }

   }

   public static void JA() {
      if (mc == null) {
         mc = new int[uA.length + 1];
      }

      xc.removeAllElements();
      yc = "";
      int var11 = mc[0] + 1;

      for(int var2 = 0; var2 < 50; ++var2) {
         int[] var1 = lA[var2];
         int var0 = var1[5];
         if (var0 >= 0) {
            if (var1[6] < 0) {
               oc |= 1L << var0;
            } else {
               int[] var12 = mA[var0];
               int var27 = var12[1];
               int var13 = var12[0];
               if (var27 > 0) {
                  --var27;
                  var13 = I(var13, var27);
                  if (var13 >= 0) {
                     oc |= 1L << var13;
                  }
               }
            }
         }
      }

      if (uA != null) {
         for(int var10 = 0; var10 < uA.length; ++var10) {
            int var9 = uA[var10];
            int var15 = mA[var9][12];
            boolean var8 = true;
            boolean var7 = true;
            if (var15 < 0) {
               if (var15 == -2) {
                  var8 = false;
                  var7 = false;
               }
            } else {
               int[][] var6 = qA[var15];

               for(int var5 = 0; var5 < var6.length; ++var5) {
                  int[] var16 = var6[var5];
                  int var4 = var16[0];
                  int var17 = var16[1] - 1;
                  int var3 = H(var4);
                  boolean var35 = false;

                  for(int var29 = var17; var29 < var3; ++var29) {
                     var17 = I(var4, var29);
                     if ((oc >> var17 & 1L) == 1L) {
                        var35 = true;
                     }
                  }

                  if (!var35) {
                     var8 = false;
                  }
               }
            }

            if (var8 && (nc >> var9 & 1L) != 1L) {
               int[] var19 = mA[var9];
               xc.addElement(HG.I(var19[2]));
               nc |= 1L << var9;
            }

            if (var8 && var7) {
               var15 = mA[var9][3];
               if (var15 != 8) {
                  boolean var38 = false;
                  int var36 = mc[0];

                  for(int var30 = 0; var30 < var36; ++var30) {
                     var15 = mc[var30 + 1];
                     if (var15 == var10) {
                        var38 = true;
                        break;
                     }
                  }

                  if (!var38) {
                     mc[var11++] = var10;
                  }
               }
            }
         }

         mc[0] = var11 - 1;
         if (xc.size() > 0) {
            ld = 1;
            String var31 = HG.I(65545) + "\n";

            for(int var22 = 0; var22 < xc.size(); ++var22) {
               var31 = var31 + "- " + xc.elementAt(var22) + "\n";
            }

            yc = var31;
         }
      }

      if (nA != null) {
         for(int var44 = 0; var44 < nA.length; ++var44) {
            int var32 = nA[var44][10];
            int var43 = nA[var44][1];
            boolean var42 = false;
            int var23 = I(14, var43);
            if ((oc >> var23 & 1L) == 1L && var32 > 0) {
               int[][] var41 = qA[var32];

               for(int var40 = 0; var40 < var41.length; ++var40) {
                  int[] var24 = var41[var40];
                  int var39 = var24[0];
                  var32 = var24[1] - 1;
                  int var37 = H(var39);

                  for(int var34 = var32; var34 < var37; ++var34) {
                     int var25 = I(var39, var34);
                     if ((oc >> var25 & 1L) == 1L) {
                        var42 = true;
                     }
                  }
               }
            }

            if (var42) {
               I(nA[var44][0], var43, var44);
            }
         }
      }

      for(int var26 = 0; var26 < mc[0]; ++var26) {
      }

   }

   public static boolean IA(int var0) {
      if (var0 >= 0) {
         return (nc >> var0 & 1L) == 1L;
      } else {
         return false;
      }
   }

   public static void JA(int var0) {
      nc |= 1L << var0;
   }

   public static void I(int var0, int var1, int var2) {
      ++var1;
      int var3 = (int)(qc >> var0 & 3L);
      if (var3 < var1) {
         qc |= (long)(var1 << var0);
         if (var3 == 0) {
            String var4;
            if (!zc) {
               var4 = HG.I(65552) + "\n - " + HG.I(nA[var2][2]) + "\n";
               zc = true;
            } else {
               var4 = "- " + HG.I(nA[var2][2]) + "\n";
            }

            yc = yc + var4;
         }

      }
   }

   public static void J(int var0, int var1, int var2) {
      rc &= ~(1L << var0);
      rc &= ~(1L << var0 + 1);
      rc |= (long)(var1 << var0);
      if (var0 == 0) {
         for(int var3 = 0; var3 < lA.length; ++var3) {
            if (lA[var3][5] >= 0 && (lA[var3][8] >> var0 & 3) > 0) {
               lA[var3][10] = -1;
               lA[var3][9] = var2;
               B(var3, false);
            }
         }

         HA();
      }

      String var4;
      if (!aC) {
         ld = 1;
         var4 = HG.I(65553) + "\n - " + HG.I(nA[var2][2]) + " (" + HG.I(76) + ": " + var1 + ")\n";
         aC = true;
      } else {
         var4 = "- " + HG.I(nA[var2][2]) + " (" + HG.I(76) + ": " + var1 + ")\n";
      }

      yc = yc + var4;
   }

   public static void KA() {
      if (tc >= 0) {
         tc = (int)((long)tc - g);
         if (tc < 0) {
            int var1 = nA[sc][0];
            int var0 = nA[sc][1] + 1;
            J(var1, var0, sc);
            tc = -1;
         }
      }

   }

   public static int E(int var0, int var1, int var2, int var3) {
      var2 = uA[var2];
      var2 = H(var2, var3);
      return K(var0, var1, var2);
   }

   public static int K(int var0, int var1, int var2) {
      int var13 = -1;
      int var12 = D(var0, var1);
      boolean var11 = var12 >= 0;
      int[] var10 = I(var2);
      if (var11) {
         var13 = mA[lA[var12][5]][1];
      }

      if (var10 == null) {
         return -1;
      } else {
         int var3 = D(var2, 13, var13);
         if (!L(-var3)) {
            eA = true;
            return -1;
         } else {
            int var9 = var12;
            if (!var11) {
               var9 = T();
            }

            if (var10 != null && var9 >= 0) {
               short var8 = (short)(var10[10] & '\uffff');
               short var7 = (short)((var10[10] & -65536) >> 16);

               for(int var6 = 0; var6 < var8; ++var6) {
                  for(int var5 = 0; var5 < var7; ++var5) {
                     int var4 = var0 + var6;
                     var3 = var1 + var5;
                     ab[var4][var3] = (short)(100 + var9);
                  }
               }

               int[] var24 = lA[var9];
               var24[0] &= -65536;
               var24[0] |= (short)var0 & '\uffff';
               var24[0] &= 65535;
               var24[0] |= (short)var1 << 16 & -65536;
               var24[5] = var2;
               if (!var11) {
                  var2 = J(var2);
               } else {
                  var2 = D(var2, 11, var13);
               }

               var24[6] = var2;
               var24[7] = var2;
               var24[1] = var0 * 8192;
               var24[2] = var1 * 8192;
               var24[3] = var8 * 8192;
               var24[4] = var7 * 8192;
               var24[8] = 0;
               var24[9] = -1;
               if (var11) {
                  var2 = var10[4] - (short)((lA[var12][12] & -65536) >> 16);
                  var2 = (short)(lA[var12][12] & '\uffff') + var2;
                  var24[12] &= -65536;
                  var24[12] |= (short)var2 & '\uffff';
               } else {
                  var24[12] &= -65536;
                  var24[12] |= (short)var10[4] & '\uffff';
               }

               var24[12] &= 65535;
               var24[12] |= (short)var10[4] << 16 & -65536;
               var24[17] = var24[1] + (var24[3] >> 1);
               var24[18] = var24[2] + (var24[3] >> 1);
               if (var11) {
                  var24[23] = lA[var12][23];
               } else {
                  var24[23] = -1;
               }

               var24[24] = 0;
               var24[24] &= 65535;
               var24[24] |= -65536;
               var3 = (short)(var10[9] & '\uffff');
               if (var24[23] == -1 && var3 >= 0 && (aD[var3][1] > 1 || aD[var3][2] > 1)) {
                  var2 = CB();
                  var24[23] &= -65536;
                  var24[23] |= (short)var2 & '\uffff';
                  if (var2 >= 0) {
                     pb[var2][2] = aD[var3][7];
                     pb[var2][3] = 0;
                     pb[var2][1] = 0;
                  }
               }

               var24[13] = 0;
               var24[20] = -1;
               var24[21] = 0;
               if (var11) {
                  if (var10[1] - var13 > 1) {
                     var24[13] |= 8;
                  } else {
                     var24[13] |= 4;
                  }
               } else {
                  var24[13] &= -5;
                  var24[13] &= -9;
               }

               lA[var9] = var24;
               var2 = var10[3];
               if (var2 != 6 && var2 != 2) {
                  CA();
               }

               if (!var11) {
                  for(int var23 = -1; var23 <= var8; ++var23) {
                     for(int var20 = -1; var20 <= var7; ++var20) {
                        if (var0 + var23 >= 0 && var1 + var20 >= 0 && var0 + var23 < 64 && var1 + var20 < 64) {
                           ++yA[var0 + var23][var1 + var20];
                        }
                     }
                  }

                  xC = false;
               }
            } else if (var9 < 0) {
               bA = true;
               var0 = D(var2, 13, -1);
               L(var0);
            }

            return var9;
         }
      }
   }

   public static void LA() {
      for(int var0 = 0; var0 < 50; ++var0) {
         MA(var0);
         B(var0, true);
         LA(var0);
         KA(var0);
      }

      if (ja > 0) {
         ja -= ja / 15 + 1;
         if (ja <= 0) {
            if (lA[0][5] < 100) {
               HG.M(8);
            }

            ja = 0;
         }
      }

   }

   public static void KA(int var0) {
      if ((lA[var0][13] >> 5 & 1) == 1 && ob % 2 == 0) {
         int var1 = lA[var0][5];
         if (var1 >= 0) {
            var1 = (short)((lA[var0][12] & -65536) >> 16);
            if ((short)(lA[var0][12] & '\uffff') >= var1) {
               int[] var10000 = lA[var0];
               var10000[12] &= -65536;
               var10000 = lA[var0];
               var10000[12] |= (short)var1 & '\uffff';
               var10000 = lA[var0];
               var10000[13] &= -33;
            } else if (L(-3)) {
               var1 = (short)(lA[var0][12] & '\uffff') + 1;
               int[] var6 = lA[var0];
               var6[12] &= -65536;
               var6 = lA[var0];
               var6[12] |= (short)var1 & '\uffff';
            } else {
               int[] var8 = lA[var0];
               var8[13] &= -33;
            }
         }
      }

   }

   public static void LA(int var0) {
      int[] var1 = lA[var0];
      if (var1[21] >= 0) {
         var1[21] = (int)((long)var1[21] - g);
      } else if (var1[20] >= 0) {
         wc |= 1 << var1[20];
         var1[20] = -1;
         var1[21] = 0;

         for(int var3 = 0; var3 < 3; ++var3) {
            if (zA[var3] == var0) {
               zA[var3] = -1;
            }
         }

         if (HG.ra && ga == var0) {
            HG.N();
         } else if (HG.ra && HG.sa == 48) {
            var0 = HG.oa;
            HG.O();
            HG.oa = var0;
         }
      }

   }

   public static void B(int var0, boolean var1) {
      int[] var5 = lA[var0];
      if (var5[5] >= 0) {
         if (var5[10] >= 0) {
            var5[10] = (int)((long)var5[10] - g);
         } else if (var5[9] >= 0) {
            var5[11] = -1;
            var5[10] = -1;
            int[] var4 = nA[var5[9]];
            int var3 = var4[0];
            int var2 = var4[1] + 1;
            var5[8] = (int)((long)var5[8] & ~(1L << var3));
            var5[8] = (int)((long)var5[8] & ~(1L << var3 + 1));
            var5[8] |= var2 << var3;
            var5[9] = -1;
            var2 = var4[4];
            var5[22] &= -65536;
            var5[22] |= (short)var2 & '\uffff';
            var5[22] &= 65535;
            var5[22] |= (short)var2 << 16 & -65536;
            var2 = (short)((var5[23] & -65536) >> 16);
            if (var2 <= 0) {
               var2 = (short)CB();
            }

            var5[23] &= 65535;
            var5[23] |= var2 << 16 & -65536;
            if (var1) {
               HA();
            }
         }

         lA[var0] = var5;
      }

      short var10 = (short)((lA[var0][22] & -65536) >> 16);
      if (var10 > 0) {
         var1 = (short)(lA[var0][22] & '\uffff');
         if (var1 > 0 && var1 < var10 && ob % 2 == 0) {
            ++var1;
            if (var1 > var10) {
               var1 = var10;
            }

            int[] var10000 = lA[var0];
            var10000[22] &= -65536;
            var10000 = lA[var0];
            var10000[22] |= (short)var1 & '\uffff';
         }
      }

   }

   public static void MA(int var0) {
      int[] var11 = lA[var0];
      if (var11[5] >= 0) {
         if ((var11[13] >> 7 & 1) == 1) {
            return;
         }

         if (var11[6] >= 0) {
            var11[6] = (int)((long)var11[6] - g);
         } else {
            short var10 = (short)(var11[0] & '\uffff');
            short var9 = (short)((var11[0] & -65536) >> 16);
            int var12 = ab[var10][var9];
            if (var12 >= 100) {
               int var8 = var12 - 100;
               int var7 = lA[var8][5];
               int[] var6 = mA[var7];
               if (var6[3] == 4) {
                  int var2 = var6[1];
                  int var1 = var7 - var2;

                  for(int var13 = 0; var13 <= var2; ++var13) {
                     pc |= 1L << var1 + var13;
                  }
               }

               short var5 = (short)(var6[10] & '\uffff');
               short var4 = (short)((var6[10] & -65536) >> 16);

               for(int var3 = 0; var3 < var5; ++var3) {
                  for(int var20 = 0; var20 < var4; ++var20) {
                     int var17 = var10 + var3;
                     var12 = var9 + var20;
                     ab[var17][var12] = (short)var8;
                  }
               }

               JA();
               JA(var7);
               kA = true;
               short var21;
               if ((lA[var8][13] >> 2 & 1) == 1) {
                  var21 = (short)((mA[var7 - 1][14] & -65536) >> 16);
               } else if ((lA[var8][13] >> 3 & 1) == 1) {
                  var21 = (short)((mA[var7 - 2][14] & -65536) >> 16);
               } else {
                  var21 = 1;
               }

               for(int var18 = -var21; var18 < (short)(var6[10] & '\uffff') + var21; ++var18) {
                  for(int var15 = -var21; var15 < (short)((var6[10] & -65536) >> 16) + var21; ++var15) {
                     if (var10 + var18 >= 0 && var9 + var15 >= 0 && var10 + var18 < 64 && var9 + var15 < 64 && yA[var10 + var18][var9 + var15] >= 1) {
                        --yA[var10 + var18][var9 + var15];
                     }
                  }
               }

               var21 = (short)((var6[14] & -65536) >> 16);

               for(int var19 = -var21; var19 < (short)(var6[10] & '\uffff') + var21; ++var19) {
                  for(int var16 = -var21; var16 < (short)((var6[10] & -65536) >> 16) + var21; ++var16) {
                     if (var10 + var19 >= 0 && var9 + var16 >= 0 && var10 + var19 < 64 && var9 + var16 < 64) {
                        ++yA[var10 + var19][var9 + var16];
                     }
                  }
               }

               xC = false;
               int[] var24 = lA[var8];
               var24[13] &= -5;
               var24 = lA[var8];
               var24[13] &= -9;
            }
         }
      }

   }

   public static int NA(int var0) {
      int[] var2 = lA[ga];
      var2[10] = 5000;
      var2[11] = 5000;
      var2[9] = var0;
      return 200;
   }

   public static int W(int var0, int var1) {
      var0 = J(var0, var1);
      return OA(var0);
   }

   public static int OA(int var0) {
      int[] var4 = lA[var0];
      int var3 = var4[5];
      int var2 = 0;
      int var1 = var4[6];
      if (var1 > 0 || var3 >= 100) {
         var2 = 1;
      }

      int[] var17 = I(var3);
      if (var17 == null) {
         return 103;
      } else {
         int var10 = var0;
         if (var0 < 0) {
            return 103;
         } else {
            if (mA[var3][0] == 14) {
               tc = -1;
               sc = -1;
            }

            short var9 = (short)(var4[0] & '\uffff');
            short var8 = (short)((var4[0] & -65536) >> 16);
            int var5 = var4[3] >> 13;
            var0 = var4[4] >> 13;
            int var7 = var9 + var5;
            int var6 = var8 + var0;

            for(int var22 = var9; var22 < var7; ++var22) {
               for(int var12 = var8; var12 < var6; ++var12) {
                  ab[var22][var12] = -1;
               }
            }

            short var21;
            if (var2) {
               if ((var4[13] >> 2 & 1) == 1) {
                  var21 = (short)((mA[var3 - 1][14] & -65536) >> 16);
               } else if ((var4[13] >> 3 & 1) == 1) {
                  var21 = (short)((mA[var3 - 2][14] & -65536) >> 16);
               } else {
                  var21 = 1;
               }
            } else {
               var21 = (short)((var17[14] & -65536) >> 16);
            }

            for(int var19 = -var21; var19 < (short)(var17[10] & '\uffff') + var21; ++var19) {
               for(int var13 = -var21; var13 < (short)((var17[10] & -65536) >> 16) + var21; ++var13) {
                  if (var9 + var19 >= 0 && var8 + var13 >= 0 && var9 + var19 < 64 && var8 + var13 < 64 && yA[var9 + var19][var8 + var13] >= 1) {
                     --yA[var9 + var19][var8 + var13];
                  }
               }
            }

            xC = false;
            K(var0);
            kA = true;

            for(var0 = 0; var0 < 3; ++var0) {
               if (zA[var0] == var10) {
                  zA[var0] = -1;
                  if (HG.ra && HG.sa == 48) {
                     var0 = HG.oa;
                     HG.O();
                     HG.oa = var0;
                  }
                  break;
               }
            }

            if (mA[var3][3] == 4) {
               var0 = mA[var3][1];
               var2 = var3 - var0;

               for(int var18 = 0; var18 <= var0; ++var18) {
                  pc &= ~(1L << var2 + var18);
               }
            }

            return 98;
         }
      }
   }

   public static int L(int var0, int var1, int var2) {
      int var3 = A(var0, var1, false);
      int[] var10 = I(var3);
      if (var10 == null) {
         return 102;
      } else {
         var0 = J(var0, var1);
         if (var0 < 0) {
            return 102;
         } else {
            int[] var5 = lA[var0];
            var1 = var10[0];
            var2 = I(var1, var2);
            if (var2 >= 0) {
               var1 = (short)(var5[0] & '\uffff');
               short var6 = (short)((var5[0] & -65536) >> 16);
               K(var1, var6, var2);
               return 99;
            } else {
               return 101;
            }
         }
      }
   }

   public static boolean X(int var0, int var1) {
      var0 = I(var0, var1);
      return var0 >= 0;
   }

   public static boolean PA(int var0) {
      int var2 = vA[var0][0] >> 13;
      int var1 = vA[var0][1] >> 13;
      if ((vA[var0][5] >> 8 & 1) == 1) {
         return false;
      } else {
         for(int var5 = 0; var5 < lA.length; ++var5) {
            var0 = D((short)(lA[var5][0] & '\uffff'), (short)((lA[var5][0] & -65536) >> 16));
            if (var0 > 0 && var0 <= mA.length && mA[lA[var5][5]][0] == 11) {
               short var4 = (short)(lA[var5][0] & '\uffff');
               short var3 = (short)((lA[var5][0] & -65536) >> 16);
               var0 = (short)((mA[lA[var5][5]][14] & -65536) >> 16);
               if (HG.A(var2, var4 - var0, var4 + var0 + 1) && HG.A(var1, var3 - var0, var3 + var0 + 1)) {
                  return false;
               }
            }
         }

         return true;
      }
   }

   public static void MA() {
      for(int var12 = 0; var12 < 50; ++var12) {
         int var0 = lA[var12][5];
         if (var0 >= 100) {
            var0 -= 100;
         }

         if (var0 >= 0) {
            int[] var11 = lA[var12];
            int var2 = var11[13];
            if ((short)(var11[12] & '\uffff') <= 0) {
               if ((var11[13] >> 7 & 1) == 1) {
                  if (yd != 12) {
                     var0 = (int)((long)((short)(lA[var12][12] & '\uffff')) - g);
                     int[] var62 = lA[var12];
                     var62[12] &= -65536;
                     var62 = lA[var12];
                     var62[12] |= (short)var0 & '\uffff';
                     if (var0 < -5000) {
                        OA(var12);
                     }
                  }
               } else {
                  if (mA[var0][3] != 2) {
                     var11[13] |= 128;
                     if (mA[var0][3] == 4) {
                        int var39 = mA[var0][1];
                        var2 = var0 - var39;

                        for(int var31 = 0; var31 <= var39; ++var31) {
                           pc &= ~(1L << var2 + var31);
                        }
                     }
                  } else {
                     OA(var12);
                  }

                  var11[13] |= 16;
                  var11[13] &= -33;
                  int[] var58 = pb[vb[11][0]];
                  var58[3] &= -65536;
                  var58 = pb[vb[11][0]];
                  var58[3] |= 1;
                  var58 = pb[vb[12][0]];
                  var58[3] &= -65536;
                  var58 = pb[vb[12][0]];
                  var58[3] |= 1;
                  if (ga == var12 && HG.ra) {
                     HG.ra = false;
                     A();
                     C();
                  }

                  if (var0 < 100 && mA[var0][0] == 14) {
                     tc = -1;
                     sc = -1;
                  }

                  HG.M(17);
                  if (mA[var0][0] == 1) {
                     HG.ra = false;
                     A();
                     C();
                     if (oa) {
                        YA(12);
                        M(131081, 42, 33);
                     } else {
                        YA(12);
                        HG.Y(42);
                     }

                     HG.M(7);
                  }
               }
            } else {
               int var1 = (short)((mA[var0][16] & -65536) >> 16);
               if (var1 >= 0) {
                  if ((var2 >> 0 & 1) == 1) {
                     if (!RA(var12)) {
                        int[] var10000 = lA[var12];
                        var10000[13] &= -2;
                        var10000 = lA[var12];
                        var10000[24] &= 65535;
                        var10000 = lA[var12];
                        var10000[24] |= -65536;
                        WA(var12);
                     } else {
                        if ((var11[13] >> 1 & 1) == 1) {
                           var11[13] &= -3;
                           int[] var47 = lA[var12];
                           var47[24] &= 65535;
                           var47 = lA[var12];
                           var47[24] |= -65536;
                           WA(var12);
                        }

                        short var7 = (short)(var11[23] & '\uffff');
                        boolean var6 = false;
                        if (var7 >= 0) {
                           if (mA[var11[5]][0] == 5) {
                              int[] var49 = pb[var7];
                              var49[3] &= -65536;
                              var49 = pb[var7];
                              var49[3] |= 1;
                              var1 = (short)(pb[var7][1] & '\uffff');
                              var0 = (short)(mA[var11[5]][9] & '\uffff');
                              var0 = aD[var0][1] - 1;
                              if (var1 == var0) {
                                 var6 = true;
                              }
                           } else {
                              int var5 = (short)((pb[var7][2] & -65536) >> 16);
                              --var5;
                              if (var5 <= 0) {
                                 var5 = (short)((aD[(short)(mA[var0][9] & '\uffff')][7] & -65536) >> 16);
                                 int var4 = lA[var12][17] + lA[var12][15];
                                 int var3 = lA[var12][18] + lA[var12][16];
                                 var2 = lA[var12][17];
                                 var1 = lA[var12][18];
                                 var0 = (short)((pb[var7][1] & -65536) >> 16);
                                 var1 = A(var2, var1, var4, var3, true);
                                 if (var1 != var0) {
                                    if (var1 < var0) {
                                       var2 = var0 - var1;
                                       var1 += 8 - var0;
                                    } else {
                                       var2 = var0 + (8 - var1);
                                       var1 -= var0;
                                    }

                                    if (var1 > var2) {
                                       var1 = -1;
                                    } else {
                                       var1 = 1;
                                    }

                                    var0 += var1;
                                    if (var0 < 0) {
                                       var0 = 7;
                                    } else if (var0 >= 8) {
                                       var0 = 0;
                                    }

                                    int[] var51 = pb[var7];
                                    var51[1] &= 65535;
                                    var51 = pb[var7];
                                    var51[1] |= (short)var0 << 16 & -65536;
                                 } else {
                                    var6 = true;
                                 }
                              }

                              int[] var53 = pb[var7];
                              var53[2] &= 65535;
                              var53 = pb[var7];
                              var53[2] |= (short)var5 << 16 & -65536;
                           }
                        } else {
                           var6 = true;
                        }

                        if (var6 && var11[6] <= 0 && var11[19] <= 0) {
                           var0 = SA(var12);
                           var11[24] &= 65535;
                           var11[24] |= (short)var0 << 16 & -65536;
                           var11[13] |= 2;
                        }
                     }
                  } else {
                     int[] var55 = lA[var12];
                     var55[24] &= 65535;
                     var55 = lA[var12];
                     var55[24] |= -65536;
                     WA(var12);
                     int var10 = var11[17];
                     int var9 = var11[18];
                     int var8 = D(lA[var12]);
                     if (var8 > 0) {
                        for(int var44 = 0; var44 < 30; ++var44) {
                           int[] var43 = vA[var44];
                           var1 = var43[5];
                           var0 = 0;
                           if ((var1 >> 14 & 1) == 1) {
                              var0 = PA(var44);
                           }

                           if ((var1 >> 0 & 1) == 1 && !var0) {
                              int var37 = var43[0];
                              var2 = var43[1];
                              int var42 = var37 >> 13;
                              int var40 = var2 >> 13;
                              var1 = var10 >> 13;
                              var0 = var9 >> 13;
                              var37 = var1 - var8;
                              var2 = var1 + var8;
                              var1 = var0 - var8;
                              var0 += var8;
                              if (HG.A(var42, var37, var2 + 1) && HG.A(var40, var1, var0 + 1)) {
                                 var0 = B(var11[17], var11[18], var43[0], var43[1], 2, var12);
                                 if (var0) {
                                    var11[14] = var44;
                                    var55 = lA[var12];
                                    var55[13] |= 1;
                                    if (!ra) {
                                       ra = true;
                                       if (HG.HA(0)) {
                                          HG.G();
                                          HG.M(HG.A(4, 5));
                                       }

                                       HG.M(13);
                                    }
                                    break;
                                 }
                              }
                           }
                        }
                     }
                  }
               }

               if (var11[19] >= 0) {
                  var11[19] = (int)((long)var11[19] - g);
               }

               lA[var12] = var11;
            }
         }
      }

   }

   public static void QA(int var0) {
      int[] var10000 = lA[var0];
      var10000[13] &= -2;
      var10000 = lA[var0];
      var10000[13] &= -3;
      var10000 = lA[var0];
      var10000[24] &= 65535;
      var10000 = lA[var0];
      var10000[24] |= -65536;
      WA(var0);
   }

   public static boolean RA(int var0) {
      int var1 = 0;
      if (var0 >= 0) {
         int[] var13 = lA[var0];
         int var12 = var13[14];
         if (var12 >= 0) {
            int[] var11 = vA[var12];
            int var10 = var11[0];
            int var9 = var11[1];
            int var8 = var13[17];
            int var7 = var13[18];
            int var6 = var10 >> 13;
            int var5 = var9 >> 13;
            var0 = var8 >> 13;
            int var4 = var7 >> 13;
            int var3 = D(var13);
            int var2 = var0 - var3;
            var1 = var0 + var3;
            var0 = var4 - var3;
            var3 = var4 + var3;
            if ((var11[5] >> 14 & 1) == 1) {
               var4 = PA(var12);
               if (var4) {
                  return false;
               }
            }

            if (HG.A(var6, var2, var1 + 1) && HG.A(var5, var0, var3 + 1) && (var11[5] >> 0 & 1) == 1) {
               var13[15] = var10 - var8;
               var13[16] = var9 - var7;
               var1 = 1;
            } else {
               var13[15] = 0;
               var13[16] = 0;
               var1 = 0;
            }
         } else {
            var1 = 0;
         }
      }

      return (boolean)var1;
   }

   public static int SA(int var0) {
      int var1 = lA[var0][5];
      var1 = mA[var1][15];
      int[] var10000 = lA[var0];
      var10000[19] += var1;
      int var8 = lA[var0][17];
      int var7 = lA[var0][18];
      int var2 = lA[var0][14];
      int var6 = vA[var2][0];
      int var5 = vA[var2][1];
      var1 = lA[var0][5];
      short var4 = (short)((mA[var1][16] & -65536) >> 16);
      var1 = vA[var2][3];
      if (var1 == 8 && (vA[var2][5] >> 15 & 1) != 1) {
         var10000 = lA[var0];
         var10000[13] &= -3;
         var10000 = lA[var0];
         var10000[24] &= 65535;
         var10000 = lA[var0];
         var10000[24] |= -65536;
         WA(var0);
         return -1;
      } else {
         return B(var8, var7, var6, var5, var4, 1, var2, 2, var0);
      }
   }

   public static void Y(int var0, int var1) {
      ra = true;
      if (lA[var0][19] <= 0) {
         int var5 = lA[var0][5];
         if (var5 >= 0) {
            int var2 = mA[var5][15];
            int[] var10000 = lA[var0];
            var10000[19] += var2;
            int var4 = A((int[])lA[var0], 0);
            int var3 = C(lA[var0]) * var4;
            var2 = var3 / 100;
            if (var3 % 100 >= 50) {
               ++var2;
            }

            var2 = var4 - var2;
            if (var2 <= 0) {
            }

            var3 = A(var0, var1);
            var2 = (short)(lA[var0][12] & '\uffff') - 25;
            var10000 = lA[var0];
            var10000[12] &= -65536;
            var10000 = lA[var0];
            var10000[12] |= (short)var2 & '\uffff';
            var10000 = vA[var1];
            var10000[22] -= var3;
            var2 = vA[var1][0] >> 13;
            var3 = vA[var1][1] >> 13;
            var1 = vb[13][0];
            var10000 = pb[var1];
            var10000[3] &= -65536;
            var10000 = pb[var1];
            var10000[3] |= 1;
            var10000 = vb[13];
            var10000[1] &= -65536;
            var10000 = vb[13];
            var10000[1] |= (short)var2 & '\uffff';
            var10000 = vb[13];
            var10000[1] &= 65535;
            var10000 = vb[13];
            var10000[1] |= (short)var3 << 16 & -65536;
            if (mA[var5][1] == 2) {
               var0 = (short)(lA[var0][23] & '\uffff');
               var10000 = pb[var0];
               var10000[3] &= -65536;
               var10000 = pb[var0];
               var10000[3] |= 1;
            }
         }
      }

   }

   public static void NA() {
      A(13, -2, 0);
      A(10, -2, 0);
      A(11, -2, 0);
      A(12, -2, 0);
      A(14, -2, 0);
      A(15, -2, 0);
      A(16, -2, 0);
      A(7, -2, 0);
   }

   public static void OA() {
      md = ld;
      nd = y[29];
      ld = -1;
      int var2 = i - aD[121][3] + 2 - 8;
      String var0;
      if (oa) {
         var0 = "" + HG.I(115) + " " + (ib + 1) + "\n" + HG.I(130) + " " + xa + "\n" + HG.I(128) + " " + wa + "\n";
      } else {
         int var3 = (int)(za / 1000L / 60L);
         int var1 = (int)(za / 1000L % 60L);
         String var5;
         if (var3 > 0) {
            var5 = "" + HG.I(143) + " " + var3 + ":";
            if (var1 < 10) {
               var5 = var5 + "0";
            }

            var5 = var5 + var1 + " " + HG.I(131080) + "\n";
         } else {
            var5 = "" + HG.I(143) + " " + var1 + " " + HG.I(131091) + "\n";
         }

         var0 = var5 + HG.I(130) + " " + wa + "\n";
      }

      var0 = var0 + HG.I(150) + " " + ya + "\n" + HG.I(176) + " " + HG.I(177 + C(vc));
      var0 = HG.A(var0, l[2], var2, 0);
      bd.addElement(var0);
      A(9, 0, -8);
      A(9, true);
   }

   public static void PA() {
      ld = md;
      y[29] = nd;
      md = -1;
      nd = 0;
      if (bd != null && bd.size() > 0) {
         bd.removeElementAt(bd.size() - 1);
      }

   }

   public static void QA() {
      bC = i * 8192 / 24;
      cC = j * 8192 / 24;
      lC = 524288;
      mC = 524288;
      ja = j;
   }

   public static void C(Graphics var0) {
      int var14 = fC;
      int var13 = gC;
      int var12 = i / 24 + 2;
      int var11 = j / 24 + 2;

      for(int var10 = iC; var10 < iC + var11; ++var10) {
         if (HG.A(var10, 0, 64)) {
            for(int var9 = hC; var9 < hC + var12; ++var9) {
               if (HG.A(var9, 0, 64) && yA[var9][var10] >= 1 && oA[0][8] <= 0) {
                  boolean var8 = var9 > 0 && yA[var9 - 1][var10] <= 0;
                  boolean var7 = var9 + 1 < yA.length && yA[var9 + 1][var10] <= 0;
                  boolean var6 = var10 > 0 && yA[var9][var10 - 1] <= 0;
                  boolean var5 = var10 + 1 < yA[0].length && yA[var9][var10 + 1] <= 0;
                  boolean var4 = var9 + 1 < yA.length && var10 > 0 && yA[var9 + 1][var10 - 1] <= 0;
                  boolean var3 = var9 > 0 && var10 > 0 && yA[var9 - 1][var10 - 1] <= 0;
                  boolean var2 = var9 + 1 < yA.length && var10 + 1 < yA[0].length && yA[var9 + 1][var10 + 1] <= 0;
                  boolean var1 = var9 > 0 && var10 + 1 < yA[0].length && yA[var9 - 1][var10 + 1] <= 0;
                  if (var8 && var6 && !var7 && !var5) {
                     C(var0, 69, 0, var14, var13);
                  } else if (var6 && !var8 && !var7 && !var5) {
                     C(var0, 69, 1, var14, var13);
                  } else if (!var8 && var6 && var7 && !var5) {
                     C(var0, 69, 2, var14, var13);
                  } else if (var8 && var5 && !var6 && !var7) {
                     C(var0, 69, 3, var14, var13);
                  } else if (var5 && !var6 && !var7 && !var8) {
                     C(var0, 69, 4, var14, var13);
                  } else if (var5 && var7 && !var6 && !var8) {
                     C(var0, 69, 5, var14, var13);
                  } else if (var8 && !var6 && !var5 && !var7) {
                     C(var0, 69, 6, var14, var13);
                  } else if (var7 && !var6 && !var5 && !var8) {
                     C(var0, 69, 7, var14, var13);
                  } else if (var2 && !var6 && !var5 && !var8 && !var7) {
                     C(var0, 69, 8, var14, var13);
                  } else if (var1 && !var6 && !var5 && !var8 && !var7) {
                     C(var0, 69, 9, var14, var13);
                  } else if (var4 && !var6 && !var5 && !var8 && !var7) {
                     C(var0, 69, 10, var14, var13);
                  } else if (var3 && !var6 && !var5 && !var8 && !var7) {
                     C(var0, 69, 11, var14, var13);
                  }

                  var0.setClip(0, 0, i, j);
                  var0.setColor(k[1]);
                  if (var8) {
                     var0.fillRect(var14 - 24, var13, 24, 24);
                  }

                  if (var7) {
                     var0.fillRect(var14 + 24, var13, 24, 24);
                  }

                  if (var6) {
                     var0.fillRect(var14, var13 - 24, 24, 24);
                  }

                  if (var5) {
                     var0.fillRect(var14, var13 + 24, 24, 24);
                  }

                  if (var3) {
                     var0.fillRect(var14 - 24, var13 - 24, 24, 24);
                  }

                  if (var4) {
                     var0.fillRect(var14 + 24, var13 - 24, 24, 24);
                  }

                  if (var1) {
                     var0.fillRect(var14 - 24, var13 + 24, 24, 24);
                  }

                  if (var2) {
                     var0.fillRect(var14 + 24, var13 + 24, 24, 24);
                  }
               }

               var14 += 24;
            }
         }

         var13 += 24;
         var14 = fC;
      }

   }

   public static void B(Graphics var0, int var1, int var2) {
      int var11 = fC;
      int var10 = gC;
      int[][] var9 = pA[0];
      int var8 = i / 24 + 2;
      int var7 = j / 24 + 2;

      for(int var6 = iC; var6 < iC + var7; ++var6) {
         if (HG.A(var6, 0, 64)) {
            for(int var5 = hC; var5 < hC + var8; ++var5) {
               if (HG.A(var5, 0, 64) && (yA[var5][var6] >= 1 || oA[0][8] >= 1)) {
                  for(int var4 = var1; var4 < var2 + 1; ++var4) {
                     int var3 = E(var5, var6, var4);
                     if (var3 >= 0) {
                        var3 = var9[var3][1];
                        C(var0, 0, var3, var11, var10);
                     }
                  }
               }

               var11 += 24;
            }
         }

         var10 += 24;
         var11 = fC;
      }

   }

   public static void D(Graphics var0) {
      int var6 = j / 24 + 4;
      SA();

      for(int var1 = iC - 1; var1 < iC + var6; ++var1) {
         if (HG.A(var1, 0, 64)) {
            A(var0, var1);
         }
      }

      for(int var7 = iC - 1; var7 < iC + var6; ++var7) {
         if (HG.A(var7, 0, 64)) {
            B(var0, var7);
         }
      }

      for(int var8 = iC - 1; var8 < iC + var6; ++var8) {
         A(var0, var8, false);
         B(var0, var8, false);
      }

      B(var0, 2, 3);

      for(int var5 = iC - 1; var5 < iC + var6; ++var5) {
         A(var0, var5, true);
         B(var0, var5, true);
         int var4 = vb[13][0];
         if (var4 >= 0 && (short)((vb[13][1] & -65536) >> 16) == var5 && (short)(pb[var4][3] & '\uffff') == 1) {
            int var3 = (((short)(vb[13][1] & '\uffff') * 8192 + 4096 - jC) * 24 >> 13) - 24;
            int var2 = (((short)((vb[13][1] & -65536) >> 16) * 8192 + 4096 - kC) * 24 >> 13) - 24;
            short var9 = (short)(pb[var4][1] & '\uffff');
            C(var0, 56, var9, var3, var2);
            CA(56, var4);
         }
      }

      CA(54, vb[11][0]);
      CA(55, vb[12][0]);
   }

   public static void A(Graphics var0, int var1) {
      for(int var8 = 0; var8 < 50; ++var8) {
         int[] var7 = lA[var8];
         if (var7[5] >= 0) {
            int var2 = K((short)((var7[0] & -65536) >> 16), var7[4] >> 13);
            if (var2 == var1) {
               int var5 = var7[1];
               int var4 = var7[2];
               int var3 = var7[3];
               var2 = var7[4];
               int[] var15 = Z(var5, var4);
               int var6 = var15[0];
               var5 = var15[1];
               int var16 = var3 * 24 >> 13;
               var3 = var2 * 24 >> 13;
               int[] var10 = I(var7[5]);
               if (var10[0] != 12 && var10[0] != 8 && var10[0] != 9) {
                  if ((short)(var10[10] & '\uffff') == 1) {
                     var16 = var6 + (var16 - aD[48][3] >> 1);
                     var3 = var5 + (var3 - aD[48][4]);
                     if (var10[0] == 3 || var10[0] == 2) {
                        var3 -= 6;
                     }

                     C(var0, 48, 0, var16, var3);
                  } else {
                     int var11 = var6 + (var16 - aD[49][3] >> 1);
                     var3 = var5 + (var3 - aD[49][4]);
                     C(var0, 49, 0, var11, var3);
                  }
               } else if ((var10[0] == 12 || var10[0] == 8) && (var7[13] >> 7 & 1) != 1) {
                  var0.setClip(0, 0, i, j);
                  var0.setColor(k[33]);
                  var0.fillArc(var6 + 6, var5 + 9, 12, 6, 0, 360);
               }
            }
         }
      }

   }

   public static void A(Graphics var0, int var1, boolean var2) {
      int var23 = var1;
      if (HG.A(var1, 0, 64)) {
         for(int var22 = 0; var22 < 50; ++var22) {
            int[] var21 = lA[var22];
            if (var21[5] >= 0) {
               int[] var20 = I(var21[5]);
               var1 = var20[3];
               if ((var1 != 2 || var2) && (var1 == 2 || !var2)) {
                  var1 = K((short)((var21[0] & -65536) >> 16), var21[4] >> 13);
                  if (var1 == var23) {
                     int var5 = var21[1];
                     int var4 = var21[2];
                     int var3 = var21[3];
                     var1 = var21[4];
                     int[] var57 = Z(var5, var4);
                     int var19 = var57[0];
                     int var18 = var57[1];
                     var3 = var3 * 24 >> 13;
                     var1 = var1 * 24 >> 13;
                     short var17 = (short)(var20[9] & '\uffff');
                     int var16 = aD[var17][4];
                     int var15 = aD[var17][3];
                     int var14 = var19 + (var3 - var15 >> 1);
                     int var13 = var18 + (var1 - var16);
                     int var12 = var21[6];
                     int var11 = var21[10];
                     int var58 = D((short)(var21[0] & '\uffff'), (short)((var21[0] & -65536) >> 16));
                     if (var58 >= 0) {
                        var58 = var20[1];
                        if (var58 > 0) {
                        }
                     }

                     boolean var10 = false;
                     if ((var20[0] == 5 || var20[0] == 4) && (var21[13] >> 7 & 1) != 1) {
                        var16 = aD[4][4];
                        var15 = aD[4][3];
                        var14 = var19 + (var3 - var15 >> 1);
                        var13 = var18 + (var1 - var16);
                        C(var0, 4, 0, var14, var13);
                     }

                     if (var12 >= 0) {
                        if ((short)(var20[10] & '\uffff') == 1) {
                           var17 = 46;
                        } else {
                           var17 = 47;
                        }

                        var16 = aD[var17][4];
                        var15 = aD[var17][3];
                        var14 = var19 + (var3 - var15 >> 1);
                        var13 = var18 + (var1 - var16);
                        var10 = true;
                     }

                     var3 = (short)(var21[23] & '\uffff');
                     int var6 = 0;
                     var5 = 0;
                     if (var3 >= 0) {
                        var6 = (short)(pb[var3][1] & '\uffff');
                        var5 = (short)((pb[var3][1] & -65536) >> 16);
                     }

                     if ((var21[13] >> 7 & 1) == 1) {
                        if ((short)((var20[10] & -65536) >> 16) != 2 && (short)(var20[10] & '\uffff') != 2) {
                           var58 = 51;
                        } else {
                           var58 = 50;
                        }

                        var3 = aD[var17][5] + (aD[var17][3] - aD[var58][3]) >> 1;
                        var1 = aD[var17][6] + aD[var17][4] - aD[var58][4];
                        C(var0, var58, var5 * aD[var17][1] + var6, var14 + var3, var13 + var1);
                     } else {
                        if (var20[0] == 8 || var20[0] == 9) {
                           var1 = (short)((var21[24] & -65536) >> 16);
                           if (var1 >= 0) {
                              C(var0, var1, true);
                           }
                        }

                        C(var0, var17, var5 * aD[var17][1] + var6, var14, var13);
                        CA(var17, var3);
                        if (var20[0] == 1 && !var10) {
                           C(var0, 38, 0, var14, var13 - ja);
                        }
                     }

                     var58 = (short)(lA[var22][12] & '\uffff');
                     var3 = (short)((lA[var22][12] & -65536) >> 16);
                     var1 = var58 <= var3 * 66 / 100;
                     boolean var9 = var58 <= var3 * 33 / 100;
                     if (var1 || var9) {
                        int var8 = cA;
                        int var7 = aD[64][2];

                        for(int var72 = 0; var72 < 15; ++var72) {
                           if (((short)(var20[17] & '\uffff') >> var72 & 1) == 1) {
                              var5 = var14 + (var15 >> 1) + sA[var72][0] + aD[var17][5];
                              var58 = var13 + (var16 >> 1) + sA[var72][1] + aD[var17][6];
                              if (var9) {
                                 C(var0, 64, var8, var5, var58);
                              }

                              var3 = aD[64][3] >> 2;
                              var1 = (aD[64][4] << 1) / 3;
                              C(var0, 65, var8, var5 - var3, var58 - var1);
                              ++var8;
                              if (var8 >= var7) {
                                 var8 = 0;
                              }

                              C(var0, 65, var8, var5 + var3, var58 - var1);
                           }
                        }
                     }

                     if ((var21[13] >> 5 & 1) == 1 && ob % 10 > 5 && yd != 8 && !c) {
                        var3 = aD[var17][4] - aD[89][4] >> 1;
                        var1 = aD[var17][3] - aD[89][3] >> 1;
                        if (var2) {
                           var3 += aD[var17][6];
                        }

                        if (var20[0] == 5 || var20[0] == 4) {
                           var1 = aD[4][4] - aD[var17][6];
                           var3 = (var1 - aD[89][4] >> 1) + aD[4][6] + aD[var17][6];
                           var1 = (aD[4][3] - aD[89][3] >> 1) + aD[4][5];
                        }

                        C(var0, 89, -1, var14 + var1, var13 + var3);
                     }

                     if (var10) {
                        var1 = (short)((var20[17] & -65536) >> 16);
                        int var75 = var1 & 255;
                        var6 = (var1 & '\uff00') >> 8;
                        if (cA == 0) {
                           var6 = var75;
                           var75 = HG.A(4);
                           var1 = var6 << 8 | var75;
                           var20[17] &= 65535;
                           var20[17] |= (short)var1 << 16 & -65536;
                        }

                        var5 = (short)(var20[10] & '\uffff');
                        var58 = var14 + (var15 >> 1) + aD[var17][5];
                        var3 = var13 + (var16 >> 1) + aD[var17][6];
                        C(var0, 67, cA, var58 + tA[var6][0] * var5, var3 + tA[var6][1] * var5);
                        C(var0, 66, cA, var58 + tA[var75][0] * var5, var3 + tA[var75][1] * var5);
                     }

                     if ((var12 >= 0 || var11 >= 0) && (var21[13] >> 7 & 1) != 1) {
                        var0.setClip(0, 0, i, j);
                        if (var11 >= 0) {
                           var1 = var21[11];
                           var58 = var1 - var11;
                        } else {
                           var1 = var21[7];
                           var58 = var1 - var12;
                        }

                        if (var58 > var1) {
                           var58 = var1;
                        }

                        A(var0, var14, var13 + var16, var15, 6, var58, var1, k[27], k[13]);
                     }

                     if ((lA[var22][13] >> 4 & 1) == 1) {
                        if ((short)((var20[10] & -65536) >> 16) != 2 && (short)(var20[10] & '\uffff') == 2) {
                        }

                        if ((short)(pb[vb[11][0]][3] & '\uffff') == 0) {
                           int[] var10000 = lA[var22];
                           var10000[13] &= -17;
                           if ((short)(lA[var22][12] & '\uffff') > 0) {
                              var1 = ub;
                              var58 = C(var21) * var1;
                              var3 = var58 / 100;
                              if (var58 % 100 >= 50) {
                                 ++var3;
                              }

                              var1 -= var3;
                              if (var1 <= 0) {
                                 var1 = 1;
                              }

                              var3 = (short)(lA[var22][22] & '\uffff');
                              if (var3 > 0) {
                                 var3 -= var1;
                                 if (var3 < 0) {
                                    var1 = var3 * -1;
                                    var3 = 0;
                                    var10000 = lA[var22];
                                    var10000[22] &= 65535;
                                    var10000 = lA[var22];
                                    var10000[22] |= 0;
                                    var10000 = lA[var22];
                                    var10000[8] = (int)((long)var10000[8] & -2L);
                                    var10000 = lA[var22];
                                    var10000[8] = (int)((long)var10000[8] & -3L);
                                 } else {
                                    var1 = (short)((lA[var22][23] & -65536) >> 16);
                                    if (var1 >= 0) {
                                       var10000 = pb[var1];
                                       var10000[3] &= -65536;
                                       var10000 = pb[var1];
                                       var10000[3] |= 1;
                                    }

                                    var1 = 0;
                                 }

                                 var10000 = lA[var22];
                                 var10000[22] &= -65536;
                                 var10000 = lA[var22];
                                 var10000[22] |= (short)var3 & '\uffff';
                              }

                              var3 = (short)(lA[var22][12] & '\uffff');
                              var1 = var3 - var1;
                              var10000 = lA[var22];
                              var10000[12] &= -65536;
                              var10000 = lA[var22];
                              var10000[12] |= (short)var1 & '\uffff';
                              if (var1 <= (short)((lA[var22][12] & -65536) >> 16) * 33 / 100 && var3 > (short)((lA[var22][12] & -65536) >> 16) * 33 / 100) {
                                 HG.M(16);
                              }
                           }
                        } else {
                           var58 = (short)(pb[vb[11][0]][1] & '\uffff');
                           var3 = ((short)((var20[10] & -65536) >> 16) * 24 >> 1) + aD[var17][6];
                           var1 = ((short)(var20[10] & '\uffff') * 24 >> 1) + aD[var17][5];
                           C(var0, 54, var58, var14 + var1, var13 + var3);
                        }
                     }

                     var58 = (short)((lA[var22][23] & -65536) >> 16);
                     if (var58 >= 0 && (short)(pb[var58][3] & '\uffff') == 1) {
                        var3 = (lA[var22][8] >> 0 & 3) - 1;
                        if (var3 >= 0) {
                           var1 = (short)((var20[10] & -65536) >> 16) * 24 - 48 >> 1;
                           var5 = (short)(var20[10] & '\uffff') * 24 - 48 >> 1;
                           if (var2) {
                              var1 += aD[var17][6];
                           }

                           var6 = (short)(nA[0 + var3][3] & '\uffff');
                           if (var6 > 0) {
                              var3 = (short)(pb[var58][1] & '\uffff');
                              C(var0, var6, var3, var19 + var5, var18 + var1);
                           }

                           CA(var6, var58);
                        }
                     }
                  }
               }
            }
         }
      }

   }

   public static void E(Graphics var0) {
      int var2 = bC >> 1;
      int var1 = cC >> 1;
      jC = dC - var2;
      kC = eC - var1;
      if (jC < 0) {
         jC = 0;
      }

      if (kC < 0) {
         kC = 0;
      }

      var2 = jC + bC;
      var1 = kC + cC;
      if (var2 >= lC) {
         jC -= var2 - lC;
      }

      if (var1 >= mC) {
         kC -= var1 - mC;
      }

      jC = jC >> 1 << 1;
      kC = kC >> 1 << 1;
      hC = jC >> 13;
      iC = kC >> 13;
      fC = (hC * 8192 - jC) * 24 >> 13;
      gC = (iC * 8192 - kC) * 24 >> 13;
      B(var0, 0, 1);
      A((Graphics)var0, 53, 5);
      var0.setClip(0, 0, i, j);
      var0.setClip(0, 0, i, j);
      D(var0);
      B(var0);
      C(var0);
      if (yd != 8 && !c) {
         int var3 = aD[64][2];
         ++cA;
         if (cA >= var3) {
            cA = 0;
         }
      }

   }

   public static void A(Graphics var0, int var1, int var2, int var3, int var4, int var5, int var6, int var7, int var8) {
      if (var6 != 0) {
         var0.setColor(var8);
         if (var4 > 2) {
            var0.fillRect(var1 + 1, var2 + 1, var3 - 2, var4 - 2);
            var0.setColor(var7);
            var0.drawRect(var1, var2, var3 - 1, var4 - 1);
         } else {
            var0.fillRect(var1, var2, var3, var4);
            var0.setColor(var7);
         }

         if (var4 > 2) {
            var3 = var5 * (var3 - 4) / var6;
            var0.fillRect(var1 + 2, var2 + 2, var3, var4 - 4);
         } else {
            var3 = var5 * var3 / var6;
            var0.fillRect(var1, var2, var3, var4);
         }

      }
   }

   public static int[] Z(int var0, int var1) {
      db[0] = (var0 * 24 >> 13) - (jC * 24 >> 13);
      db[1] = (var1 * 24 >> 13) - (kC * 24 >> 13);
      return db;
   }

   public static void F(Graphics var0) {
      var0.setClip(0, 0, i, j);
      ba = da >> 13;
      ca = ea >> 13;
      int var2 = fC + (ba - hC) * 24;
      int var1 = gC + (ca - iC) * 24;
      if (vC != null) {
         if (var2 < vC.getWidth() && var1 < vC.getHeight()) {
            boolean var7 = false;
         } else {
            boolean var10000 = true;
         }
      }

      var2 = (da - jC) * 24 >> 13;
      var1 = (ea - kC) * 24 >> 13;
      if (sb == 1) {
         C(var0, 89, 0, var2, var1);
      } else if (sb == 0) {
         C(var0, 88, 0, var2, var1);
      } else {
         var2 += aD[110][3] >> 1;
         var1 += aD[110][4] >> 1;
         C(var0, 110, 0, var2, var1);
      }
   }

   public static void G(Graphics var0) {
      var0.setClip(0, 0, i, j);
      int var1 = mc[fa + 1];
      int var2 = uA[var1];
      var1 = ha;
      int[] var6 = G(var2, var1);
      if (var6 != null) {
         short var13 = (short)(var6[10] & '\uffff');
         short var12 = (short)((var6[10] & -65536) >> 16);
         ba = da >> 13;
         ca = ea >> 13;
         int var11 = var6[3];
         oC = false;
         pC = true;

         for(int var5 = 0; var5 < 50; ++var5) {
            var1 = lA[var5][5];
            if (var1 >= 0) {
               var2 = lA[var5][17] >> 13;
               var1 = lA[var5][18] >> 13;
               int var4 = var2 - 5;
               int var3 = var2 + 5;
               var2 = var1 - 5;
               var1 += 5;
               if (HG.A(ba, var4, var3) && HG.A(ca, var2, var1)) {
                  pC = false;
               }
            }
         }

         byte var10 = -1;
         int var9 = var13 + 1;
         byte var8 = -1;
         int var7 = var12 + 1;
         if (var11 == 2 || var11 == 6) {
            var10 = 0;
            var8 = 0;
            var9 = var13;
            var7 = var12;
         }

         var1 = ba * 8192 + 4096;
         var2 = ca * 8192 + 4096;
         int var50 = fC + (ba - hC) * 24;
         int var44 = gC + (ca - iC) * 24;
         int var38 = (short)(var6[9] & '\uffff');
         var2 = aD[var38][4];
         var1 = aD[var38][3];
         if (var6[0] != 5 && var6[0] != 4) {
            var1 = var50 - (var1 - var13 * 24 >> 1);
            var2 = var44 - (var2 - var12 * 24);
         } else {
            int var32 = aD[4][4];
            int var20 = aD[4][3];
            var1 = var50 - (var20 - var13 * 24 >> 1);
            var2 = var44 - (var32 - var12 * 24);
            C(var0, 4, 0, var1, var2);
         }

         C(var0, var38, 0, var1, var2);

         for(int var52 = var10; var52 < var9; ++var52) {
            for(int var51 = var8; var51 < var7; ++var51) {
               var44 = ba + var52;
               var38 = ca + var51;
               if (var11 == 2 || var11 == 6 || (var52 != var10 || var51 != var8) && (var52 != var9 - 1 || var51 != var8) && (var52 != var10 || var51 != var7 - 1) && (var52 != var9 - 1 || var51 != var7 - 1)) {
                  var2 = !HG.A(var52, 0, var13) || !HG.A(var51, 0, var12);
                  var1 = 0;
                  if (var44 >= ba && var44 < ba + var13 && var38 >= ca && var38 < ca + var12) {
                     var1 = E(var44, var38);
                  }

                  if (!var2) {
                     if (!var1 && C(var44, var38, var11)) {
                        var2 = 1;
                     } else {
                        var1 = k[12];
                        var0.setColor(var1);
                        oC = true;
                     }
                  } else if (var1 || !C(var44, var38, var11)) {
                     var2 = 0;
                     var1 = k[12];
                     var0.setColor(var1);
                     oC = true;
                  }

                  if (!var2 || pC) {
                     var1 = fC + (var44 - hC) * 24;
                     var2 = gC + (var38 - iC) * 24;
                     C(var0, 109, 0, var1, var2);
                  }
               }
            }
         }

         var2 = fC + (ba - hC) * 24;
         var1 = gC + (ca - iC) * 24;
         var0.setClip(0, 0, i, j);
         var0.setColor(k[1]);
         if (var11 != 2 && var11 != 6) {
            var44 = var1 - 24;
            var0.drawLine(var2, var44, var2 + 24 * var13, var44);
            var0.drawLine(var2 - 24, var1, var2, var1);
            var38 = var2 + 24 * var13;
            var0.drawLine(var38, var1, var38 + 24, var1);
            var44 = var1 + 24 * var12 + 24;
            var0.drawLine(var2, var44, var2 + 24 * var13, var44);
            var44 = var1 + 24 * var12;
            var0.drawLine(var2 - 24, var44, var2, var44);
            var38 = var2 + 24 * var13;
            var0.drawLine(var38, var44, var38 + 24, var44);
            var44 = var2 - 24;
            var0.drawLine(var44, var1, var44, var1 + 24 * var12);
            var0.drawLine(var2, var1 - 24, var2, var1);
            var38 = var1 + 24 * var12;
            var0.drawLine(var2, var38, var2, var38 + 24);
            var38 = var2 + 24 * var13 + 24;
            var0.drawLine(var38, var1, var38, var1 + 24 * var12);
            var2 += 24 * var13;
            var0.drawLine(var2, var1 - 24, var2, var1);
            var1 += 24 * var12;
            var0.drawLine(var2, var1, var2, var1 + 24);
         } else {
            var0.drawRect(var2, var1, 24, 24);
         }
      }

   }

   public static void RA() {
      if (qC <= 0) {
         qC = 20480;
         qC *= qC;
      }

      if (da < 0) {
         da = 0;
      }

      if (ea < 0) {
         ea = 0;
      }

      if (da >= 524287) {
         da = 524287;
      }

      if (ea >= 524287) {
         ea = 524287;
      }

      int var3 = da + 4096 - dC;
      int var2 = ea + 4096 - eC;
      int var1 = (var3 * var3 + var2 * var2) * 3 >> 1;
      boolean var0 = false;
      if (var1 > qC) {
         rC = true;
         var0 = true;
      }

      if (var0 || rC) {
         dC += var3 >> 1;
         eC += var2 >> 1;
      }

      if (var1 < 250000) {
         rC = false;
      }

   }

   public static void SA() {
      if (sC == null) {
         sC = new int[30];

         for(int var0 = 0; var0 < 30; sC[var0] = var0++) {
         }

         SA();
      }

      boolean var3 = false;

      while(!var3) {
         var3 = true;

         for(int var2 = 1; var2 < 30; ++var2) {
            int var1 = vA[sC[var2 - 1]][1];
            int var4 = vA[sC[var2]][1];
            if (var4 < var1) {
               var3 = false;
               var4 = sC[var2 - 1];
               sC[var2 - 1] = sC[var2];
               sC[var2] = var4;
            }
         }
      }

   }

   public static void B(Graphics var0, int var1) {
      int var6 = i / 24 + 1;

      for(int var5 = 0; var5 < 30; ++var5) {
         int var4 = sC[var5];
         int var2 = vA[var4][3];
         if (var2 >= 0) {
            var2 = rA[var2][11];
            if (var2 > 0 && ((vA[var4][5] >> 0 & 1) == 1 || (vA[var4][5] >> 12 & 1) == 1)) {
               int var3 = (vA[var4][1] * 24 >> 13) / 24;
               var2 = (vA[var4][0] * 24 >> 13) / 24;
               if (var2 >= 0 && var3 >= 0 && var2 < 64 && var3 < 64 && (yA[var2][var3] > 0 || oA[0][8] > 0) && var3 == var1 && var2 >= hC - 1 && var2 <= hC + var6) {
                  var2 = vA[var4][0];
                  var3 = vA[var4][1];
                  var2 = (var2 - jC) * 24 >> 13;
                  var3 = (var3 - kC) * 24 >> 13;
                  var0.setClip(0, 0, i, j);
                  var0.setColor(k[33]);
                  var0.fillArc(var2 - 6, var3 - 3, 12, 6, 0, 360);
               }
            }
         }
      }

   }

   public static int A(Graphics var0, int var1, int var2, int var3) {
      int var6 = vA[var1][3];
      int var5 = vA[var1][37];
      if ((vA[var1][5] >> 8 & 1) == 1) {
         if ((vA[var1][5] >> 9 & 1) == 1) {
            switch (var6) {
               case 7:
                  if ((vA[var1][5] >> 16 & 1) == 1) {
                     if ((short)(pb[var5][3] & '\uffff') == 0) {
                        int[] var10000 = pb[var5];
                        var10000[3] &= -65536;
                        var10000 = pb[var5];
                        var10000[3] |= 1;
                        var10000 = pb[var5];
                        var10000[1] &= -65536;
                        var10000 = pb[var5];
                        var10000[1] |= 0;
                     }

                     short var7 = (short)((pb[vA[var1][37]][1] & -65536) >> 16);
                     switch (var7) {
                        case 0:
                           var7 = 2;
                           break;
                        case 1:
                           var7 = 3;
                           break;
                        case 2:
                           var7 = 0;
                           break;
                        case 3:
                           var7 = 1;
                     }

                     int[] var16 = pb[vA[var1][37]];
                     var16[1] &= 65535;
                     var16 = pb[vA[var1][37]];
                     var16[1] |= (short)var7 << 16 & -65536;
                     return 82;
                  }

                  return 0;
            }
         } else if (vA[var1][26] >= 0) {
            int var8 = vA[var1][26];
            int var4 = lA[var8][17];
            var3 = lA[var8][18];
            var2 = vA[var1][0];
            var8 = vA[var1][1];
            var8 = A(var2, var8, var4, var3, false);
            switch (var6) {
               case 2:
                  int[] var22 = pb[var5];
                  var22[1] &= -65536;
                  var22 = pb[var5];
                  var22[1] |= 0;
                  var22 = pb[vA[var1][37]];
                  var22[1] &= 65535;
                  var22 = pb[vA[var1][37]];
                  var22[1] |= (short)var8 << 16 & -65536;
                  return -1;
               case 3:
                  switch (var8) {
                     case 0:
                        var8 = 2;
                        break;
                     case 1:
                        var8 = 3;
                        break;
                     case 2:
                        var8 = 0;
                        break;
                     case 3:
                        var8 = 1;
                  }

                  int[] var20 = pb[vA[var1][37]];
                  var20[1] &= 65535;
                  var20 = pb[vA[var1][37]];
                  var20[1] |= (short)var8 << 16 & -65536;
                  return -2;
               case 4:
                  int[] var18 = pb[vA[var1][37]];
                  var18[1] &= 65535;
                  var18 = pb[vA[var1][37]];
                  var18[1] |= (short)var8 << 16 & -65536;
                  return 0;
            }
         }
      }

      return 0;
   }

   public static int TA(int var0) {
      int var1 = vA[var0][3];
      int[] var3 = rA[var1];
      int var2 = var3[3];
      if ((vA[var0][5] >> 12 & 1) == 1) {
         if (vA[var0][3] == 5) {
            int var4 = aD[var2][1] - 1;
            if ((short)(pb[vA[var0][37]][3] & '\uffff') == 1) {
               var2 = 58;
               if ((short)(pb[vA[var0][37]][2] & '\uffff') == (short)((aD[58][7] & -65536) >> 16)) {
                  D(0, cc, 3, var0);
                  --bc;
               }
            } else {
               int[] var10000 = pb[vA[var0][37]];
               var10000[1] &= -65536;
               var10000 = pb[vA[var0][37]];
               var10000[1] |= (short)var4 & '\uffff';
               tC = false;
               uC = true;
            }
         } else if (var3[11] == 0) {
            var2 = 57;
         } else {
            var2 = 62;
         }

         int[] var6 = pb[vA[var0][37]];
         var6[3] &= -65536;
         var6 = pb[vA[var0][37]];
         var6[3] |= 1;
         var6 = vA[var0];
         var6[5] &= -16385;
      }

      return var2;
   }

   public static void AA(int var0, int var1) {
      if (((vA[var0][5] >> 12 & 1) == 1 || oA[10][8] <= 0) && tC && yd != 8 && yd != 12 && !c) {
         CA(var1, vA[var0][37]);
      }

      if (uC) {
         int[] var10000 = pb[vA[var0][37]];
         var10000[1] &= -65536;
         var10000 = pb[vA[var0][37]];
         var10000[1] |= 0;
      }

      if ((short)(pb[vA[var0][37]][3] & '\uffff') == 0 && (vA[var0][5] >> 12 & 1) == 1) {
         int[] var3 = vA[var0];
         var3[5] &= -4097;
      }

   }

   public static void B(Graphics var0, int var1, boolean var2) {
      int var15 = i / 24 + 1;
      int var14 = j / 24 + 4;

      for(int var13 = 0; var13 < 30; ++var13) {
         int var12 = sC[var13];
         if ((vA[var12][5] >> 0 & 1) == 1 || (vA[var12][5] >> 12 & 1) == 1) {
            int var11 = vA[var12][3];
            if ((rA[var11][11] <= 0 || var2) && (rA[var11][11] != 0 || !var2)) {
               int var10 = vA[var12][32] * 24 >> 13;
               tC = true;
               uC = false;
               int var4 = (vA[var12][1] * 24 >> 13) / 24;
               int var3 = (vA[var12][0] * 24 >> 13) / 24;
               if (var3 >= 0 && var4 >= 0 && var3 < 64 && var4 < 64 && (yA[var3][var4] > 0 || oA[0][8] > 0)) {
                  int var6 = vA[var12][0];
                  int var5 = vA[var12][1];
                  int var9 = (var6 - jC) * 24 >> 13;
                  int var8 = (var5 - kC) * 24 >> 13;
                  if (var4 == var1 && var3 >= hC - 1 && var3 <= hC + var15) {
                     db[0] = vA[var12][6];
                     db[1] = vA[var12][7];
                     int var7 = TA(var12);
                     int[] var28 = pb[vA[var12][37]];
                     var28[1] &= 65535;
                     var28 = pb[vA[var12][37]];
                     var28[1] |= (short)A(var9, var8, var9 + db[0], var8 + db[1], false) << 16 & -65536;
                     var6 = 0;
                     if ((vA[var12][5] >> 12 & 1) != 1) {
                        var6 = A(var0, var12, var9, var8 - var10);
                        if (var6 == -1) {
                           tC = false;
                        } else if (var6 > 0) {
                           var7 = var6;
                        }
                     }

                     var5 = (short)(pb[vA[var12][37]][1] & '\uffff');
                     if (var6 == -2) {
                        var5 = (short)(aD[var7][1] - 1);
                     }

                     var3 = (short)((pb[vA[var12][37]][1] & -65536) >> 16);
                     if ((short)(vA[var12][27] & '\uffff') == var3) {
                        var28 = vA[var12];
                        var28[27] &= 65535;
                        var28 = vA[var12];
                        var28[27] |= (short)var3 << 16 & -65536;
                     }

                     var28 = vA[var12];
                     var28[27] &= -65536;
                     var28 = vA[var12];
                     var28[27] |= (short)var3 & '\uffff';
                     var4 = (short)((vA[var12][27] & -65536) >> 16);
                     var3 = 0;
                     if ((vA[var12][5] >> 14 & 1) == 1) {
                        var3 = PA(var12);
                     }

                     if (!var3) {
                        if (var7 == 78) {
                           if (var5 >= 0) {
                              var28 = vA[var12];
                              var28[5] |= 32768;
                              C(var0, var7 + var4, var5, var9, var8 - var10);
                           } else if (var5 == -5) {
                              var28 = vA[var12];
                              var28[5] &= -32769;
                           } else {
                              var28 = vA[var12];
                              var28[5] |= 32768;
                              C(var0, 85, -var5 - 1, var9 + bD[80 + var4][0], var8 - var10 + bD[80 + var4][1]);
                           }
                        } else {
                           C(var0, var7, var4 * aD[var7][1] + var5, var9, var8 - var10);
                        }
                     } else {
                        C(var0, 83, var4 * aD[var7][1] + var5, var9, var8 - var10);
                     }

                     if (var6 == -2) {
                        var7 = 84;
                        var3 = (short)(pb[vA[var12][37]][1] & '\uffff');
                        if (var3 >= 0 && var3 < aD[84][1]) {
                           C(var0, 84, var4 * aD[84][1] + var3, var9, var8 - var10);
                        }
                     }

                     AA(var12, var7);
                     if ((vA[var12][5] >> 11 & 1) == 1 && (short)(pb[vb[12][0]][3] & '\uffff') != 0) {
                        var3 = (short)(pb[vb[12][0]][1] & '\uffff');
                        C(var0, 55, var3, var9, var8 - var10);
                     }

                     var0.setClip(0, 0, i, j);
                     var3 = rA[var11][4];
                     var4 = vA[var12][22];
                     if (var4 < var3 >> 1 && var4 > 0) {
                        A(var0, var9 - 6, var8 - 12, 12, 5, var4, var3 >> 1, k[6], k[7]);
                     }
                  } else if (var1 == iC - 1 && (var4 < iC - 1 || var4 >= iC + var14 || var3 < hC - 1 || var3 > hC + var15)) {
                     var4 = TA(var12);
                     if (var4 == 78) {
                        var3 = (short)(pb[vA[var12][37]][1] & '\uffff');
                        if (var3 == -5) {
                           int[] var10000 = vA[var12];
                           var10000[5] &= -32769;
                        } else {
                           int[] var27 = vA[var12];
                           var27[5] |= 32768;
                        }
                     }

                     AA(var12, var4);
                  }
               }
            }
         }
      }

   }

   public static void UA(int var0) {
      int var2 = vA[var0][0];
      int var1 = vA[var0][1];
      int var5 = var2 - 4096;
      int var4 = var1 - 4096;
      int var3 = var2 + 4096;
      var2 = var1 + 4096;

      for(int var6 = 0; var6 < 8; ++var6) {
         B(HG.A(var5, var3), HG.A(var4, var2), 0);
      }

      if (vA[var0][3] != 5) {
         --bc;
      }

   }

   public static void TA() {
      int var0 = j >> 2;
      A(6, 0, j - var0, i, var0, 156);
      A(6, true);
      vC = Image.createImage(32, 32);
      wC = vC.getGraphics();
      A(17, 0, 1, i, var0, 18);
   }

   public static void H(Graphics var0) {
      var0.setClip(0, 0, i, j);
      var0.setColor(k[29]);
      var0.fillRect(0, 0, i, j);
      int var5 = aD[120][4];
      C(var0, 111, -1, 0, j - var5);
      int var4 = aD[111][3];
      int var3 = i - (var4 + aD[113][3]);
      int var2 = aD[112][3];

      for(int var1 = var4; var1 < var4 + var3; var1 += var2) {
         C(var0, 112, -1, var1, j - var5);
      }

      C(var0, 113, -1, i, j - var5);
      C(var0, 114, -1, i, j - var5);
      C(var0, 115, -1, 0, j - var5);

      for(int var6 = var4; var6 <= var4 + var3; var6 += var2) {
         C(var0, 116, -1, var6, j - var5);
      }

      C(var0, 117, -1, i + 0, j - var5);
      C(var0, 118, -1, i >> 1, j - var5 - 5);
      C(var0, 119, -1, i >> 1, j - aD[112][4] - var5);
   }

   public static void B(Graphics var0, int var1, int var2, int var3) {
      var0.setClip(0, 0, i, j);
      if (var2 > 0) {
         int var6 = var2 - aD[103][4] - aD[102][4] - aD[100][4];
         C(var0, 100, -1, 0, 0);
         int var5 = 0 + aD[100][4];

         for(int var4 = var6 + var5; var4 >= var5; var4 -= aD[101][4]) {
            C(var0, 101, -1, 0, var4);
         }

         int var11 = var5 + var6;
         C(var0, 102, -1, 0, var11);
         var5 = var2 - aD[106][4] - aD[103][4];
         if (aD[107][4] > 0) {
            for(int var12 = var5; var12 >= 0; var12 -= aD[107][4]) {
               C(var0, 107, -1, i, var12);
            }
         }

         C(var0, 106, -1, i, var5);
         var11 = var5 + aD[106][4];
         var0.setColor(k[31]);
         var0.setClip(0, 0, i, j);
         var0.fillRect(aD[102][3], 0, i - aD[106][3] - aD[102][3], var11);
         C(var0, 103, -1, 0, var2);
         var6 = i - aD[103][3] - aD[105][3];
         var5 = aD[103][3];

         for(int var14 = 0; var14 < var6; var14 += aD[104][4]) {
            C(var0, 104, -1, var14 + var5, var2);
         }

         C(var0, 105, -1, i, var2);
         var5 = -1;
         var11 = -1;
         if (var3 >= 0) {
            var5 = var3;
         } else if (var1 >= 0) {
            var5 = (short)((mA[var1][9] & -65536) >> 16);
            var11 = mA[var1][1];
         }

         if (var1 >= 0 || var3 >= 0) {
            if (HG.ra && HG.sa == 48) {
               var1 = aD[102][3] - aD[86][3] >> 1;
               var2 = var2 - aD[103][4] - aD[86][4] >> 1;
            } else {
               var1 = aD[102][3] - aD[86][3] >> 1;
               var2 = var2 - aD[103][4] - (aD[86][4] + 6) >> 1;
            }

            C(var0, 86, var5, var1, var2);
            if (var11 >= 0) {
               C(var0, 91 + var11, -1, var1, var2);
            }
         }
      } else {
         int var16 = i - aD[103][3] - aD[105][3];
         var3 = aD[103][3];
         C(var0, 103, -1, 0, var2);

         for(int var8 = 0; var8 < var16; var8 += aD[104][4]) {
            C(var0, 104, -1, var8 + var3, var2);
         }

         C(var0, 105, -1, i, var2);
      }

   }

   public static void C(Graphics var0, int var1) {
      Font var5 = l[2];
      var0.setColor(k[1]);
      String var4 = "$" + ua;
      int var3 = var5.stringWidth(var4) + 0;
      if (var3 < aD[95][3]) {
         var3 = aD[95][3];
      }

      C(var0, 97, -1, i - var3, var1);

      for(int var2 = i - var3; var2 < i - aD[95][3]; var2 += 20) {
         C(var0, 108, -1, var2, var1);
      }

      C(var0, 95, -1, i, var1);
      A(17, var3 - var3, 1 + var1, i - 2, j >> 2, 18);
      A((String)var4, 17, var5, var0);
   }

   public static void I(Graphics var0) {
      var0.setClip(0, 0, i, j);
      Font var1 = l[2];
      int var3 = var1.getHeight();
      var3 = 2 * var3 + 8;
      int var2 = aD[102][3] - aD[86][3] >> 1;
      var3 = 2 + aD[86][4] + (var3 - aD[103][4] - (aD[86][4] + 6) >> 1);
      if ((short)((lA[ga][22] & -65536) >> 16) > 0) {
         A(var0, var2, var3, aD[86][3], 2, (short)(lA[ga][22] & '\uffff'), (short)((lA[ga][22] & -65536) >> 16), k[8], k[9]);
      }

      A(var0, var2, var3 + 3 + 1, aD[86][3], 2, (short)(lA[ga][12] & '\uffff'), (short)((lA[ga][12] & -65536) >> 16), k[12], k[13]);
   }

   public static int D(Graphics var0, int var1) {
      int var3 = aD[96][4];
      if (var1 == 0) {
         ga = D(ba, ca);
         if (ga >= 100) {
            ga -= 100;
         }
      }

      if (ga >= 0 && (lA[ga][13] >> 7 & 1) == 1) {
         ga = -1;
      }

      Font var4 = l[2];
      int var6 = var4.getHeight();
      int var2 = 2 * var6 + 8;
      if (var0 == null || var1 == 0) {
         int var5 = aD[100][3] + 2;
         A(15, var5, 2, i - var5 - 2, var6 << 1, 17);
         A(16, var5, var6 + 4, i - var5 - 2, var6 << 1, 17);
         if (var0 == null) {
            return var2;
         }
      }

      if (!HG.ra && ga < 0) {
         var1 = aD[103][4] >> 1;
         C(var0, var1 - 2);
         B(var0, -1, var1, -1);
         E(var0, var1);
         String var45 = "$" + ua;
         int var53 = var4.stringWidth(var45) + aD[97][3] + 0;
         int var14 = 0;

         for(int var46 = 0; var46 < oA.length; ++var46) {
            if (oA[var46][8] > 1) {
               ++var14;
            }
         }

         if (var14 > 0) {
            int var13 = i - (aD[96][3] + var53 + 4);
            int var12 = aD[86][3] + 2;
            int var11 = aD[86][4] + 2;
            int var10 = var13 / var12;
            int var90 = var14;
            int var47 = aD[96][3] + 2;
            int var88 = aD[103][4] >> 1;
            int var84 = var47 + (var13 - var12 * var10 >> 1);
            var6 = 1;
            int var70 = 0;

            for(int var54 = 0; var54 < var14; ++var54) {
               for(int var48 = var70; var48 < oA.length; ++var48) {
                  if (oA[var48][8] > 1) {
                     var70 = var48;
                     break;
                  }
               }

               var47 = (short)(oA[var70][2] & '\uffff');
               C(var0, 86, var47, var84, var88);
               var47 = oA[var70][8] * 100 / oA[var70][3];
               HG.pa = var11 * var47 / 100;
               C(var0, 94, -1, var84, var88);
               HG.pa = 0;
               ++var70;
               if (var6 == var10) {
                  var88 += var11;
                  var47 = aD[96][3] + 2;
                  var84 = var47 + (var13 - var12 * var10 >> 1);
                  var90 -= var10;
                  if (var90 < var10) {
                     var10 = var90;
                  }

                  var6 = 1;
               } else {
                  var84 += var12 + 2;
                  ++var6;
               }
            }
         }
      } else {
         var3 = var2;
         switch (var1) {
            case 0:
            case 1:
               if (ga >= 0 && ga < lA.length) {
                  var1 = lA[ga][5];
                  C(var0, var2 - 2);
                  B(var0, var1, var2, -1);
                  I(var0);
                  var0.setColor(k[1]);
                  String var41 = HG.I(mA[var1][2]);
                  A((String)var41, 15, var4, var0);
                  var6 = A((int[])lA[ga], 0);
                  int var42 = C(lA[ga]);
                  int var69 = D(lA[ga]);
                  String var43 = HG.I(3) + ": " + (short)(lA[ga][12] & '\uffff') + " " + HG.I(2) + ": " + var42 + " ";
                  if (var6 > 0) {
                     var43 = var43 + HG.I(1) + ": " + var6 + " ";
                  }

                  if (var69 > 0) {
                     var43 = var43 + HG.I(4) + ": " + var69;
                  }

                  A((String)var43, 16, var4, var0);
               }
               break;
            case 2:
               int var89 = lA[ga][5];
               var1 = mA[var89][1];
               int var66 = HG.na[HG.oa * 4 + 2];
               int var86 = var89 - var1 + var66;
               C(var0, var2 - 2);
               B(var0, var86, var2, -1);
               I(var0);
               var0.setColor(k[1]);
               var1 = D(var86, 13, var1);
               String var37 = HG.I(21) + ": " + var1 + " $";
               A((String)var37, 15, var4, var0);
               int var83 = mA[var86][4] - mA[var89][4];
               var6 = A((int[])lA[ga], 0);
               var66 = C(lA[ga]);
               int var38 = D(lA[ga]);
               lA[ga][5] = var86;
               var6 = A((int[])lA[ga], 0) - var6;
               var66 = C(lA[ga]) - var66;
               var38 = D(lA[ga]) - var38;
               lA[ga][5] = var89;
               String var87 = "";
               if (var83 > 0) {
                  var87 = HG.I(3) + ": +" + var83 + " ";
               }

               if (var66 > 0) {
                  var87 = var87 + HG.I(2) + ": +" + var66 + " ";
               }

               if (var6 > 0) {
                  var87 = var87 + HG.I(1) + ": +" + var6 + " ";
               }

               if (var38 > 0) {
                  var87 = var87 + HG.I(4) + ": +" + var38 + " ";
               }

               A((String)var87, 16, var4, var0);
               break;
            case 3:
               int var64 = lA[ga][5];
               int var85 = -1;
               var1 = HG.oa * 4 + 2;
               if (var1 >= 0 && var1 < HG.na.length) {
                  var85 = HG.oa * 3 + HG.na[var1];
               }

               C(var0, var2 - 2);
               B(var0, var64, var2, -1);
               I(var0);
               var0.setColor(k[1]);
               String var82 = "";
               String var76 = "";
               if (tc > 0) {
                  var1 = 100 - tc * 100 / nA[var85][8];
                  if (var1 == 100) {
                     uc = true;
                  }

                  var82 = HG.I(nA[var85][2]);
                  var76 = HG.I(191) + ": " + var1 + "%";
               } else if (var85 >= 0 && var85 < nA.length) {
                  var82 = HG.I(21) + ": " + nA[var85][9] + " $";
                  var64 = nA[var85][1];
                  var1 = nA[var85][4];
                  if (var64 > 0) {
                     var1 -= nA[var85 - 1][4];
                  }

                  if (var1 > 0) {
                     var76 = HG.I(3) + ": +" + var1 + " ";
                  }

                  var1 = nA[var85][5];
                  if (var64 > 0) {
                     var1 -= nA[var85 - 1][5];
                  }

                  if (var1 > 0) {
                     var76 = var76 + HG.I(2) + ": +" + var1 + " ";
                  }

                  var1 = nA[var85][6];
                  if (var64 > 0) {
                     var1 -= nA[var85 - 1][6];
                  }

                  if (var1 > 0) {
                     var76 = var76 + HG.I(1) + ": +" + var1 + " ";
                  }

                  var1 = nA[var85][7];
                  if (var64 > 0) {
                     var1 -= nA[var85 - 1][7];
                  }

                  if (var1 > 0) {
                     var76 = var76 + HG.I(4) + ": +" + var1 + " ";
                  }
               }

               A((String)var82, 15, var4, var0);
               A((String)var76, 16, var4, var0);
               break;
            case 4:
               var1 = lA[ga][5];
               C(var0, var2 - 2);
               B(var0, var1, var2, -1);
               I(var0);
               var0.setColor(k[1]);
               int var81 = mA[var1][0];
               var6 = HG.na[HG.oa * 4 + 3];
               int var62 = -1;

               for(int var26 = 0; var26 < oA.length; ++var26) {
                  if (oA[var26][7] == var81) {
                     ++var62;
                     if (var62 == HG.oa) {
                        var62 = var26;
                        break;
                     }
                  }
               }

               String var28;
               String var63;
               if (var6 > 1) {
                  var6 = oA[var62][5];
                  int var27 = lA[ga][21];
                  var6 = 100 - var27 * 100 / var6;
                  var28 = HG.I(oA[var62][1]);
                  var63 = HG.I(175) + " " + var6 + "%";
               } else {
                  var28 = HG.I(21) + ": " + oA[var62][6] + " $";
                  var63 = HG.I(oA[var62][1] + 1);
               }

               A((String)var28, 15, var4, var0);
               A((String)var63, 16, var4, var0);
               break;
            case 5:
               var6 = -1;

               for(int var59 = 0; var59 < oA.length; ++var59) {
                  if ((wc >> var59 & 1) == 1) {
                     ++var6;
                     if (var6 == HG.oa) {
                        var6 = var59;
                        break;
                     }
                  } else {
                     for(int var23 = 0; var23 < 3; ++var23) {
                        if (zA[var23] >= 0 && lA[zA[var23]][20] == var59) {
                           ++var6;
                        }
                     }
                  }
               }

               String var60 = "";
               String var24;
               if (var6 >= 0) {
                  int var61 = oA[var6][2];
                  C(var0, var2 - 2);
                  B(var0, -1, var2, var61);
                  var24 = HG.I(oA[var6][1]);
                  var60 = HG.I(oA[var6][1] + 1);
               } else {
                  C(var0, var2 - 2);
                  B(var0, -1, var2, -1);
                  var24 = HG.I(65550);
               }

               var0.setColor(k[1]);
               A((String)var24, 15, var4, var0);
               A((String)var60, 16, var4, var0);
               break;
            case 6:
               var1 = lA[ga][5];
               C(var0, var2 - 2);
               B(var0, var1, var2, -1);
               I(var0);
               var0.setColor(k[1]);
               var1 = (int)(rc >> 0 & 3L) - 1;
               var1 = nA[0 + var1][4];
               String var58 = HG.I(21) + ": " + 1000 + " $";
               String var22 = HG.I(3) + ": +" + var1;
               A((String)var58, 15, var4, var0);
               A((String)var22, 16, var4, var0);
               break;
            case 7:
               var1 = mc[HG.oa + 1];
               int var55 = uA[var1];
               var1 = HG.na[HG.oa * 4 + 2];
               iA = var55;
               jA = (short)var1;
               var1 = var55 + var1;
               fa = HG.oa;
               C(var0, var2 - 2);
               B(var0, var1, var2, -1);
               var0.setColor(k[1]);
               String var9 = "";
               var55 = D(var1, 13, -1);
               String var8 = HG.I(21) + ": " + var55 + " $";
               int var7 = mA[var1][4];
               var6 = mA[var1][5];
               var55 = mA[var1][6] + mA[var1][7] + mA[var1][8];
               var1 = (short)(mA[var1][14] & '\uffff');
               if (var7 > 0) {
                  var9 = HG.I(3) + ": " + var7 + " ";
               }

               if (var6 > 0) {
                  var9 = var9 + HG.I(2) + ": " + var6 + " ";
               }

               if (var55 > 0) {
                  var9 = var9 + HG.I(1) + ": " + var55 + " ";
               }

               if (var1 > 0) {
                  var9 = var9 + HG.I(4) + ": " + var1;
               }

               A((String)var8, 15, var4, var0);
               A((String)var9, 16, var4, var0);
         }
      }

      var1 = 0;
      if (ra) {
         var1 = (short)(pb[sa][1] & '\uffff');
         CA(87, sa);
      }

      C(var0, 87, var1, aD[100][3] >> 1, var3);
      return var2;
   }

   public static void E(Graphics var0, int var1) {
      ad = var1;
      if (!xC) {
         for(int var5 = 0; var5 < 64; ++var5) {
            for(int var4 = 0; var4 < 64; ++var4) {
               int[] var6 = B(var5, var4);
               if (var6 != null) {
                  int var3 = var6[0];
                  int var2 = var5 >> 1;
                  int var7 = var4 >> 1;
                  if (yA[var5][var4] <= 0 && oA[0][8] <= 0) {
                     wC.setColor(k[1]);
                  } else {
                     wC.setColor(k[var3]);
                  }

                  wC.drawLine(var2, var7, var2, var7);
               }
            }
         }

         xC = true;
      }

      var0.setClip(0, 0, i, j);
      C(var0, 96, -1, 0, 0);
      zC += 2;
      --ad;
      var0.drawImage(vC, zC, ad, 20);
      var0.setClip(zC, ad, 32, 32);
      var0.setColor(k[6]);

      for(int var14 = 0; var14 < 50; ++var14) {
         var1 = lA[var14][5];
         if (var1 >= 0) {
            short var12 = (short)(lA[var14][0] & '\uffff');
            var1 = (short)((lA[var14][0] & -65536) >> 16);
            var0.fillRect(var12 + 2 >> 1, var1 - 1 >> 1, 2, 2);
         }
      }

      var0.setColor(k[12]);

      for(int var15 = 0; var15 < 30; ++var15) {
         var1 = vA[var15][5];
         if ((var1 >> 0 & 1) == 1 && ((var1 >> 1 & 1) == 1 || (var1 >> 7 & 1) == 1)) {
            int var13 = vA[var15][0] >> 13;
            var1 = vA[var15][1] >> 13;
            if (oA[0][8] > 0 || var13 >= 0 && var13 < yA.length && var1 >= 0 && var1 < yA[0].length && yA[var13][var1] > 0) {
               var0.fillRect(var13 + 2 >> 1, var1 - 1 >> 1, 2, 2);
            }
         }
      }

      var0.setColor(k[0]);
      var0.fillRect(ba + 2 >> 1, ca - 1 >> 1, 2, 2);
      if (yC && ob % 10 == 0) {
         var0.setClip(0, 0, i, j);
         var0.setColor(k[12]);
         if ((aB >> 0 & 1) == 1) {
            var0.fillRect(16, ad, 2, 2);
         }

         if ((aB >> 1 & 1) == 1) {
            var0.fillRect(32, 16, 2, 2);
         }

         if ((aB >> 2 & 1) == 1) {
            var0.fillRect(16, 32, 2, 2);
         }

         if ((aB >> 3 & 1) == 1) {
            var0.fillRect(zC, 16, 2, 2);
         }
      }

      zC -= 2;
      ++ad;
   }

   public static void J(Graphics var0) {
      if (c) {
         var0.setClip(0, 0, i, j);
         var0.setColor(k[1]);
         var0.fillRect(0, 0, i, j);
         String var5 = HG.I(148);
         String var4 = HG.I(149) + " " + HG.I(100);
         Font var3 = l[1];
         var0.setColor(k[0]);
         short[] var1 = HG.qa[HG.sa];
         if (HG.ra && (HG.sa < 0 || var1[2] != 52)) {
            int var2 = var3.getHeight() * 2;
            int var7 = (j - var2) / 2;
            A(3, 0, var7, i, j, 20);
            A(4, 0, var7 + var2, i, j, 20);
            A((String)var5, 3, var3, var0);
            A((String)var4, 4, var3, var0);
         } else {
            E(var0);
            int var6 = 0 + HG.A(var0, var5, 1, 0);
            HG.A(var0, var4, 1, var6);
            K(var0);
         }
      }

   }

   public static void M(int var0, int var1, int var2) {
      ld = var0 >> 16;
      hd = var1;
      id = var2;
      if (hd == 33) {
         HG.dA = -1;
      }

      if (id == 33) {
         HG.eA = -1;
      }

      A(HG.I(var0));
   }

   public static void A(String var0, int var1, int var2) {
      hd = var1;
      id = var2;
      if (hd == 33) {
         HG.dA = -1;
      }

      if (id == 33) {
         HG.eA = -1;
      }

      A(var0);
   }

   public static void VA(int var0) {
      ld = var0 >> 16;
      A(HG.I(var0));
   }

   public static void A(String var0) {
      ed = i;
      int var1 = ed - aD[121][3] + 2 - 8;
      var0 = HG.A(var0, l[2], var1, 0);
      bd.addElement(var0);
      A(9, 0, -8);
      A(9, true);
      fd = HG.ra;
      HG.ra = false;
      A();
      C();
      if (yd != 8) {
         gd = yd;
      }

      yd = 8;
      kd = System.currentTimeMillis() + 250L;
   }

   public static void A(Graphics var0, int var1, int var2, int var3, int var4) {
      int var9 = aD[121][3];
      int var7 = var3 + var1 - (var9 + aD[123][3]);
      int var6 = aD[122][3];
      C(var0, 121, -1, var1, var2);

      for(int var5 = var9 + var1; var5 < var9 + var7; var5 += var6) {
         C(var0, 122, -1, var5, var2);
      }

      C(var0, 123, -1, var3 + var1, var2);
      int var8 = aD[121][4];
      var7 = var4 + var2 - (var8 + aD[126][4]);
      var6 = aD[124][4];
      var0.setClip(0, 0, i, j);
      int var10 = var3 + var1 - (var9 + aD[125][3]);
      var0.setColor(k[31]);
      var0.fillRect(var9 + var1, var8 + var2, var10 - var1, var7 - var2 + aD[126][4]);

      for(int var11 = var8 + var2; var11 < var8 + var7; var11 += var6) {
         C(var0, 124, -1, var1, var11);
         C(var0, 125, -1, var3 + var1, var11);
      }

      C(var0, 126, -1, var1, var2 + var4);
      C(var0, 128, -1, var3 + var1, var2 + var4);
      if (ld == 1) {
         C(var0, 99, -1, var9 + var1, var8 + var2 + 7);
      } else if (ld == 2) {
         C(var0, 98, -1, var9 + var1, var8 + var2 + 7);
      }

   }

   public static void K(Graphics var0) {
      cd = 0 + (j >> 1);
      int var1 = 0;
      if (c) {
         var1 = bd.size() - 1;
         cd += aD[120][4];
      }

      String[] var6 = (String[])bd.elementAt(var1);
      dd = j - (j >> 1) - HG.C((Graphics)null);
      ed = i;
      int var5 = ed - aD[121][3] + 2 - 8;
      int var4 = dd - aD[121][4] - 2 - 0;
      var1 = l[2].getHeight();
      int var3 = var6.length * var1 + 0 + 8;
      if (var3 < dd) {
         dd = var3;
         var4 = dd - 16 - 0;
         cd = j - (c ? 0 : HG.C((Graphics)null)) - dd;
      }

      var3 = (var4 / var1 + 1) * var1;
      int var2 = var4 - var3;
      cd += var2;
      dd -= var2;
      A(9, 0 + aD[121][3] + 2, cd + aD[121][4] - 2, var5, var3, 113);
      var5 = y[29];
      var2 = x[93];
      var4 = var2 - var6.length * var1;
      var3 = var5 < 0;
      var2 = var5 > var4;
      var0.setClip(0, cd, ed, dd);
      A(var0, 0, cd, ed, dd);
      var0.setColor(k[1]);
      var1 = ed >> 2;
      if (var4 < 0 && (var3 || var2)) {
         var3 = cd + aD[122][4] - 4;
         var2 = cd + dd - aD[127][4] - 4;
         var1 = 0;
         if (var4 < 0) {
            var1 = (-var5 << 16) / -var4 * (var2 - var3);
         }

         var1 >>= 16;
         var1 += var3;
         if (var1 < var3) {
            var1 = var3;
         }

         if (var1 > var2) {
            var1 = var2;
         }

         C(var0, 127, 0, 1, var1);
      }

      A((String[])var6, 9, l[2], var0);
      if (!c) {
         if (System.currentTimeMillis() > kd) {
            HG.dA = 125;
            HG.eA = -1;
         } else {
            HG.dA = -1;
            HG.eA = -1;
         }

         HG.C(var0);
      }

   }

   public static void A(Graphics var0, int var1, int var2, int var3, int var4, int var5) {
      var3 = var4 - var3;
      var3 = var3 * od.length / var4;
      if (var3 < 0) {
         var3 = 0;
      }

      if (var3 >= od.length) {
         var3 = od.length - 1;
      }

      var0.setColor(k[od[var3]]);
      var1 = (var1 - jC) * 24 >> 13;
      var2 = (var2 - kC) * 24 >> 13;
      var0.fillRect(var1 - 1, var2 - 1, 2, 2);
   }

   public static int[] BA(int var0, int var1) {
      pd[0] = 0;
      pd[1] = 0;
      pd[2] = 0;
      switch (var0) {
         case 1:
            pd[0] = vA[var1][0];
            pd[1] = vA[var1][1];
            var0 = vA[var1][32];
            pd[2] = var0;
            break;
         case 2:
            pd[0] = lA[var1][17];
            pd[1] = lA[var1][18];
            pd[2] = 0;
      }

      return pd;
   }

   public static void WA(int var0) {
      int var1 = lA[var0][5];
      if (var1 >= 0 && mA[var1][0] == 5) {
         var0 = (short)(lA[var0][23] & '\uffff');
         int[] var10000 = pb[var0];
         var10000[2] &= -65536;
         var10000 = pb[var0];
         var10000[2] |= 0;
      }

   }

   public static void B(Graphics var0, int var1, int var2, int var3, int var4) {
      int[] var5 = rb[var4];
      int var8 = var5[13];
      int var7 = var1 >> 13;
      int var6 = var2 >> 13;
      if (var7 >= 0 && var6 >= 0 && var7 < yA.length && var6 < yA[var7].length && yA[var7][var6] > 0) {
         var1 = (var1 - jC) * 24 >> 13;
         var2 = (var2 - kC) * 24 >> 13;
         var3 = var3 * 24 >> 13;
         var2 -= var3;
         switch (var8) {
            case 0:
               if (lA[var5[10]][5] < 0) {
                  var5[7] = -1;
                  break;
               }
            case 1:
               int[] var14 = BA(var5[9], var5[10]);
               var3 = var14[0];
               var2 = var14[1] - var14[2];
               if (var8 == 1) {
                  int var15 = vA[var5[10]][37];
                  var15 = (short)((pb[var15][1] & -65536) >> 16);
                  var3 += bD[72 + var15][0] * 8192 / 24;
                  var2 += bD[72 + var15][1] * 8192 / 24;
               } else {
                  int var17 = lA[var5[10]][5];
                  if (var17 >= 0 && mA[var17][0] == 5) {
                     var17 = (short)(mA[var17][9] & '\uffff');
                     var3 += -341;
                     var2 += (lA[var5[10]][3] >> 1) - (aD[4][4] - aD[var17][6] - 3) * 8192 / 24;
                  }
               }

               BA(var5[7], var5[8]);
               int var19 = var5[5];
               var6 = var5[6] - var5[15];
               int var47 = (var3 - jC) * 24 >> 13;
               var4 = (var2 - kC) * 24 >> 13;
               var19 = (var19 - var3) * 24 >> 13;
               var2 = (var6 - var2) * 24 >> 13;
               if (yd != 8 && !c) {
                  var19 += HG.A(-2, 2);
                  var2 += HG.A(-2, 2);
               }

               if (var8 == 0) {
                  var0.setColor(k[8]);
               } else {
                  var0.setColor(k[12]);
               }

               var6 = 1;
               var3 = 1;
               if (D(var19) > D(var2)) {
                  var3 = 0;
               } else {
                  var6 = 0;
               }

               var0.setClip(0, 0, i, j);
               var0.drawLine(var47, var4, var47 + var19, var4 + var2);
               var0.drawLine(var47 + var3, var4 + var6, var47 + var19 + var3, var4 + var2 + var6);
               var0.drawLine(var47, var4, var47 + var19 + var3, var4 + var2 + var6);
               var0.drawLine(var47 + var3, var4 + var6, var47 + var19, var4 + var2);
               var0.drawLine(var47 - var3, var4 - var6, var47 + var19 - var3, var4 + var2 - var6);
               var0.drawLine(var47 + var3, var4 + var6, var47 + var19 + var3, var4 + var2 + var6);
               var0.drawLine(var47 - var3, var4 - var6, var47 + var19 + var3, var4 + var2 + var6);
               var0.drawLine(var47 + var3, var4 + var6, var47 + var19 - var3, var4 + var2 - var6);
               var0.setColor(k[0]);
               var0.drawLine(var47, var4, var47 + var19, var4 + var2);
               break;
            case 3:
               var3 = (short)(lA[var5[10]][23] & '\uffff');
               var3 = (short)((pb[var3][1] & -65536) >> 16);
               var1 += bD[16 + var3][0];
               var2 += bD[16 + var3][1];
            case 2:
               if (var8 == 2) {
                  var3 = vA[var5[10]][37];
                  var3 = (short)((pb[var3][1] & -65536) >> 16);
                  var1 += bD[76 + var3][0];
                  var2 += bD[76 + var3][1];
               }
            case 7:
               var3 = -1;
               if (var8 != 2 && var8 != 7) {
                  var7 = k[9];
                  var6 = k[10];
                  var4 = k[8];
                  var3 = lA[var5[10]][5];
                  var3 = mA[var3][1];
               } else {
                  var7 = k[6];
                  var6 = k[7];
                  var4 = k[5];
               }

               var0.setClip(0, 0, i, j);
               var0.setColor(var7);
               var0.fillRect(var1 - 2, var2 - 2, 4, 4);
               var0.setColor(var6);
               if (yd != 8 && !c) {
                  var0.fillRect(var1 + HG.A(-1, 1), var2 + HG.A(-1, 1), 3, 3);
                  var0.setColor(var4);
                  var0.fillRect(var1 + HG.A(-1, 1), var2 + HG.A(-1, 1), 3, 3);
               } else {
                  var0.fillRect(var1, var2, 3, 3);
                  var0.setColor(var4);
                  var0.fillRect(var1, var2, 3, 3);
               }

               if (var3 == 2) {
                  var3 = (short)(lA[var5[10]][23] & '\uffff');
                  var3 = (short)((pb[var3][1] & -65536) >> 16);
                  var1 += bD[8 + var3][0] - bD[16 + var3][0];
                  var2 += bD[8 + var3][1] - bD[16 + var3][1];
                  var0.setColor(var7);
                  var0.fillRect(var1 - 2, var2 - 2, 4, 4);
                  var0.setColor(var6);
                  if (yd != 8 && !c) {
                     var0.fillRect(var1 + HG.A(-1, 1), var2 + HG.A(-1, 1), 3, 3);
                     var0.setColor(var4);
                     var0.fillRect(var1 + HG.A(-1, 1), var2 + HG.A(-1, 1), 3, 3);
                  } else {
                     var0.fillRect(var1, var2, 3, 3);
                     var0.setColor(var4);
                     var0.fillRect(var1, var2, 3, 3);
                  }
               }
               break;
            case 4:
               if (lA[var5[10]][5] >= 0) {
                  var3 = var5[18] * 24 >> 13;
                  var4 = var5[19] * 24 >> 13;
                  var1 = var1;
                  var7 = var2;
                  var0.setClip(0, 0, i, j);

                  for(int var49 = 0; var49 < 8; var49 += 2) {
                     int var46 = var1 + var3;
                     var2 = var7 + var4;
                     var0.setColor(k[0]);
                     if (yd != 8 && !c) {
                        var0.drawLine(var1, var7, var46 + HG.A(-2, 2), var2 + HG.A(-2, 2));
                        var0.setColor(k[8]);
                        var0.drawLine(var1, var7, var46 + HG.A(-2, 2), var2 + HG.A(-2, 2));
                     } else {
                        var0.drawLine(var1, var7, var46, var2);
                        var0.setColor(k[8]);
                        var0.drawLine(var1, var7, var46, var2);
                     }

                     var1 = var46;
                     var7 = var2;
                  }
               } else {
                  var5[7] = -1;
               }
            case 5:
               break;
            case 6:
               if (lA[var5[10]][5] >= 0) {
                  int[] var57 = BA(var5[9], var5[10]);
                  var7 = (short)(lA[var5[10]][24] & '\uffff');
                  var1 = (short)(lA[var5[10]][23] & '\uffff');
                  if (var7 >= 3) {
                     var7 = 0;
                  }

                  var6 = (short)((pb[var1][1] & -65536) >> 16);
                  var4 = 0;
                  var3 = aD[60][1];
                  var2 = bD[24 + var6][0];
                  var1 = bD[24 + var6][1];
                  switch (var6) {
                     case 0:
                        var4 = 60;
                        var2 -= aD[60][3];
                        var6 = 0;
                        break;
                     case 1:
                        var4 = 61;
                        var2 -= aD[61][3];
                        var1 -= aD[61][4];
                        var6 = 3;
                        break;
                     case 2:
                        var4 = 59;
                        var1 -= aD[59][4];
                        var6 = 1;
                        break;
                     case 3:
                        var4 = 61;
                        var1 -= aD[61][4];
                        var6 = 2;
                        break;
                     case 4:
                        var4 = 60;
                        var6 = 1;
                        break;
                     case 5:
                        var4 = 61;
                        var6 = 1;
                        break;
                     case 6:
                        var4 = 59;
                        var6 = 0;
                        break;
                     case 7:
                        var4 = 61;
                        var2 -= aD[61][3];
                        var6 = 0;
                  }

                  C(var0, var4, var6 * var3 + var7, ((var57[0] - jC) * 24 >> 13) + var2, ((var57[1] - kC) * 24 >> 13) + var1);
                  if (yd != 8 && !c) {
                     ++var7;
                     int[] var10000 = lA[var5[10]];
                     var10000[24] &= -65536;
                     var10000 = lA[var5[10]];
                     var10000[24] |= (short)var7 & '\uffff';
                     if (var7 == cD[3].length) {
                        var5[7] = -1;
                        var10000 = lA[var5[10]];
                        var10000[24] &= -65536;
                        var10000 = lA[var5[10]];
                        var10000[24] |= 0;
                     }
                  }
               } else {
                  var5[7] = -1;
               }
               break;
            case 8:
               var3 = vA[var5[10]][38];
               C(var0, 63, var3, var1, var2);
               if (yd != 8 && !c) {
                  ++var3;
                  if (var3 >= aD[63][1]) {
                     var3 = 0;
                  }
               }

               vA[var5[10]][38] = var3;
               break;
            case 9:
            case 10:
               C(var0, var4, false);
               break;
            default:
               var0.fillRect(var1 - 1, var2 - 1, 2, 2);
         }

      }
   }

   public static void C(Graphics var0, int var1, boolean var2) {
      int[] var3 = rb[var1];
      int var4 = var3[13];
      if (lA[var3[10]][5] < 0) {
         var3[7] = -1;
      } else {
         var1 = (short)(lA[var3[10]][23] & '\uffff');
         var1 = (short)((pb[var1][1] & -65536) >> 16);
         if ((var1 == 3 || var1 == 1 || var1 == 2) && !var2 || var1 != 3 && var1 != 1 && var1 != 2 && var2) {
            return;
         }

         int[] var8 = BA(var3[9], var3[10]);
         int var7 = (short)(lA[var3[10]][24] & '\uffff');
         if (var7 >= 6) {
            var7 = 0;
         }

         int var6 = aD[55][1];
         int var5 = lA[var3[10]][5];
         if (var4 == 10) {
            var5 = bD[64 + var1][0] + 12;
            var4 = bD[64 + var1][1] - 12;
         } else {
            var2 = mA[var5][1];
            var5 = bD[40 + 8 * var2 + var1][0];
            var4 = bD[40 + 8 * var2 + var1][1];
         }

         var2 = var5 - aD[55][3];
         var4 -= aD[55][4];
         C(var0, 55, var1 * var6 + var7, ((var8[0] - jC) * 24 >> 13) + var2, ((var8[1] - kC) * 24 >> 13) + var4);
         if (yd != 8 && !c) {
            ++var7;
            int[] var10000 = lA[var3[10]];
            var10000[24] &= -65536;
            var10000 = lA[var3[10]];
            var10000[24] |= (short)var7 & '\uffff';
         }
      }

   }

   public static boolean UA() {
      if (sd > rd) {
         rd = sd;
      }

      if (ud > td) {
         td = ud;
      }

      sd = 0;
      ud = 0;

      try {
         HG.C();
         HG.f.writeInt(rd);
         HG.f.writeInt(wd);
         HG.f.writeInt(td);
         HG.f.writeInt(xd);
         HG.f.writeLong(vd);
         HG.E(3);
      } catch (Exception var0) {
         HG.e = null;
         HG.f = null;
         HG.g = null;
         HG.h = null;
         return false;
      }

      HG.e = null;
      HG.f = null;
      HG.g = null;
      HG.h = null;
      return true;
   }

   public static boolean VA() {
      if (XA(3)) {
         try {
            HG.F(3);
            rd = HG.h.readInt();
            wd = HG.h.readInt();
            td = HG.h.readInt();
            xd = HG.h.readInt();
            vd = HG.h.readLong();
            HG.e = null;
            HG.f = null;
            HG.g = null;
            HG.h = null;
            return true;
         } catch (Exception var0) {
            HG.e = null;
            HG.f = null;
            HG.g = null;
            HG.h = null;
            return false;
         }
      } else {
         return false;
      }
   }

   public static boolean WA() {
      try {
         HG.C();
         HG.f.writeInt(vB);
         HG.f.writeInt(wB);
         HG.f.writeInt(xB);
         HG.f.writeInt(yB);
         HG.f.writeInt(zB);
         HG.f.writeInt(cc);
         HG.f.writeInt(va);
         HG.f.writeInt(wa);
         HG.f.writeInt(ya);
         HG.f.writeInt(ib + 1);
         HG.f.writeLong(nc);
         HG.f.writeLong(oc);
         HG.f.writeLong(qc);
         HG.f.writeLong(rc);
         HG.f.writeLong(pc);
         HG.f.writeInt(sc);
         HG.f.writeInt(tc);
         HG.f.writeInt(vc);
         HG.f.writeInt(wc);

         for(int var1 = 0; var1 < zb.length; ++var1) {
            for(int var0 = 0; var0 < zb[var1].length; ++var0) {
               HG.f.writeInt(zb[var1][var0]);
            }
         }

         if (mc != null && mc.length > 0) {
            HG.f.writeInt(mc.length);

            for(int var3 = 0; var3 < mc.length; ++var3) {
               HG.f.writeInt(mc[var3]);
            }
         } else {
            HG.f.writeInt(-1);
         }

         HG.E(2);
      } catch (Exception var2) {
         HG.e = null;
         HG.f = null;
         HG.g = null;
         HG.h = null;
         return false;
      }

      HG.e = null;
      HG.f = null;
      HG.g = null;
      HG.h = null;
      return true;
   }

   public static boolean XA() {
      if (XA(2)) {
         try {
            HG.F(2);
            vB = HG.h.readInt();
            wB = HG.h.readInt();
            xB = HG.h.readInt();
            yB = HG.h.readInt();
            zB = HG.h.readInt();
            cc = HG.h.readInt();
            va = HG.h.readInt();
            wa = HG.h.readInt();
            ya = HG.h.readInt();
            ib = HG.h.readInt();
            nc = HG.h.readLong();
            oc = HG.h.readLong();
            qc = HG.h.readLong();
            rc = HG.h.readLong();
            pc = HG.h.readLong();
            sc = HG.h.readInt();
            tc = HG.h.readInt();
            vc = HG.h.readInt();
            wc = HG.h.readInt();

            for(int var1 = 0; var1 < zb.length; ++var1) {
               for(int var0 = 0; var0 < zb[var1].length; ++var0) {
                  zb[var1][var0] = HG.h.readInt();
               }
            }

            if (mc == null) {
               mc = new int[uA.length + 1];
            }

            int var4 = HG.h.readInt();

            for(int var3 = 0; var3 < var4; ++var3) {
               mc[var3] = HG.h.readInt();
            }

            HG.e = null;
            HG.f = null;
            HG.g = null;
            HG.h = null;
            return true;
         } catch (Exception var2) {
            HG.e = null;
            HG.f = null;
            HG.g = null;
            HG.h = null;
            return false;
         }
      } else {
         return false;
      }
   }

   public static boolean XA(int var0) {
      return HG.B(var0);
   }

   public static void YA() {
      HG.C(2);
   }

   public static void YA(int var0) {
      AB();
      zd = yd;
      yd = var0;
      ZA();
   }

   public static void ZA() {
      switch (yd) {
         case 1:
            try {
               o = Image.createImage("/65005.png");
            } catch (Exception var3) {
            }

            r = new A(HG.mA, 1);
            n = -1L;
            break;
         case 2:
            o = null;
            p = 0;
            HG.ra = false;
            A();
            C();
            break;
         case 4:
            o = null;
            HG.GA(0);
            break;
         case 5:
            NA();
            break;
         case 10:
            HG.G();
            HG.M(HG.A(2, 3));
            ra = false;
            if (ac == 5) {
               if (oa) {
                  X();
                  WA();
                  ja = j;
               }

               ++ib;
               ++cc;
               yC = false;
               fA = false;
               kb = 4000;
               if (oa) {
                  if (HG.ra) {
                     HG.Y(11);
                     HG.ra = false;
                     A();
                     C();
                  }

                  Y();
               }

               W();
               ac = 0;
            } else if (ac == 4) {
               kb = 100;
            }

            ka = 2000 + ib * 250 + ac * 50;
            if (ka > la) {
               ka = la;
            }

            if ((oa || ib == 0) && ac == 0) {
               ka = 10000 * ((ib + 2) / 2 + 1);
            }

            ma = 10;
            if (zd >= 5 && zd != 13) {
               YA(zd);
            } else {
               YA(5);
            }
            break;
         case 11:
            H();
            ++ac;
            ma = 11;
            if (lb[jb][2] == 1) {
               int var12;
               if (lb[jb][1] == 4) {
                  var12 = HG.A(4);
               } else {
                  var12 = HG.A(Math.abs(lb[jb][1]));
                  switch (var12) {
                     case 1:
                        var12 = ec;
                        break;
                     case 2:
                        var12 = fc;
                        break;
                     default:
                        var12 = dc;
                  }
               }

               if (var12 < 0) {
                  var12 = dc;
               }

               R(var12, wB);
            } else {
               int var1 = Math.abs(lb[jb][2]);
               int var2 = dc;
               int var0 = wB;
               label129:
               switch (var1) {
                  case 2:
                     var0 = var0 * 60 / 100;
                     R(var2, var0);
                     dc = var2;
                     var1 = wB - var0;
                     if (lb[jb][2] < 0) {
                        var0 = HG.A(3);
                        var0 = var2 + var0;
                     } else {
                        var0 = HG.A(2);
                        if (var0 == 0) {
                           var0 = -1;
                        }

                        var0 = var2 + var0;
                     }

                     if (var0 >= 4) {
                        var0 -= 4;
                     } else if (var0 < 0) {
                        var0 += 4;
                     }

                     R(var0, var1);
                     break;
                  case 3:
                     var0 = var0 * 50 / 100;
                     R(var2, var0);
                     dc = var2;
                     var1 = (wB - var0) / 2;
                     var0 = HG.A(3);
                     switch (var0) {
                        case 0:
                           var2 -= 2;
                           if (var2 < 0) {
                              var2 += 4;
                           }

                           R(var2, var1);
                           ++var2;
                           if (var2 >= 4) {
                              var2 -= 4;
                           }

                           R(var2, var1);
                           break label129;
                        case 1:
                           --var2;
                           if (var2 < 0) {
                              var2 += 4;
                           }

                           R(var2, var1);
                           var2 += 2;
                           if (var2 >= 4) {
                              var2 -= 4;
                           }

                           R(var2, var1);
                           break label129;
                        case 2:
                           var2 += 2;
                           if (var2 >= 4) {
                              var2 -= 4;
                           }

                           R(var2, var1);
                           --var2;
                           if (var2 < 0) {
                              var2 += 4;
                           }

                           R(var2, var1);
                        default:
                           break label129;
                     }
                  case 4:
                     var0 = var0 * 40 / 100;
                     R(var2, var0);
                     dc = var2;
                     var1 = (wB - var0) / 3;

                     for(int var5 = 0; var5 < 3; ++var5) {
                        ++var2;
                        if (var2 >= 4) {
                           var2 -= 4;
                        }

                        R(var2, var1);
                     }
               }
            }

            if (zd >= 5) {
               YA(zd);
            } else {
               YA(5);
            }
      }

   }

   public static void AB() {
   }

   public void BB() {
      qa.removeAllElements();
      if (HG.ra) {
         HG.V();
      } else if (kA) {
         HA();
         kA = false;
      }

      switch (yd) {
         case 1:
            if (r != null && r.c >= 100) {
               if (n < 0L) {
                  n = System.currentTimeMillis() + 1000L;
               }

               if (n < System.currentTimeMillis()) {
                  r = null;
                  YA(4);
                  HG.ra = true;
                  HG.GA(43);
               }
            }
            break;
         case 2:
            if (System.currentTimeMillis() >= m + 3000L || m == 0L) {
               m = System.currentTimeMillis();

               try {
                  if (p < 10) {
                     o = Image.createImage("/s0" + p + "." + "png");
                  } else {
                     o = Image.createImage("/s" + p + "." + "png");
                  }

                  ++p;
               } catch (Exception var3) {
                  o = null;
                  YA(1);
               }
            }
         case 3:
         case 4:
         case 8:
         default:
            break;
         case 5:
         case 6:
            if (!e) {
               M();
               GA();
               MA();
               DA();
               LA();
               K();
               KA();
               O();
               if (yc.length() > 1) {
                  A(yc);
                  yc = "";
                  zc = false;
                  aC = false;
               } else if (ja <= 0 && !fA) {
                  if (oa) {
                     if (ib > 0) {
                        int var11 = HG.A(131082, 131087);
                        VA(var11);
                        fA = true;
                     } else {
                        if (jd <= 3) {
                           VA(131092 + jd);
                        } else if (jd == 4) {
                           M(65555 + jd - 4, 27, 28);
                        } else if (65555 + jd - 4 == 65563) {
                           ld = 65555 + jd - 4 >> 16;
                           String var24 = HG.I(65555 + jd - 4);
                           int var20 = ka / 1000 / 60;
                           int var12 = ka / 1000 % 60;
                           String var13;
                           if (var20 > 0) {
                              String var21 = var24 + "\n" + HG.I(131077) + " " + var20 + ":";
                              if (var12 < 10) {
                                 var21 = var21 + "0";
                              }

                              var13 = var21 + var12 + " " + HG.I(131080);
                           } else {
                              var13 = var24 + "\n" + HG.I(131077) + " " + var12 + " " + HG.I(131091);
                           }

                           A(var13);
                           fA = true;
                           yC = true;
                        } else {
                           VA(65555 + jd - 4);
                        }

                        ++jd;
                     }
                  } else {
                     if (ib == 0) {
                        wB = 100;
                        VA(131076);
                     } else {
                        int var19 = lb.length - 1;

                        for(int var10 = 0; var10 < lb.length; ++var10) {
                           if (lb[var10][0] > ib - 1) {
                              var19 = var10 - 1;
                              break;
                           }
                        }

                        if (lb[jb][1] > lb[var19][1]) {
                           switch (lb[jb][1]) {
                              case 2:
                              case 3:
                                 VA(131074);
                                 break;
                              case 4:
                                 VA(131072);
                           }
                        }
                     }

                     yC = true;
                     fA = true;
                  }
               } else if (ma == 10 && kb < 0 && ib > 0) {
                  kb = Integer.MAX_VALUE;
                  yC = true;
                  if (oa) {
                     String var8;
                     if (ac == 4) {
                        var8 = HG.I(131078);
                        ld = 2;
                     } else {
                        String var2;
                        if (lb[jb][2] == 1) {
                           if (lb[jb][1] == 1) {
                              ld = 2;
                              var2 = HG.I(131076);
                           } else if (lb[jb][1] < 4) {
                              ld = 2;
                              var2 = HG.I(131074);
                           } else {
                              ld = 2;
                              var2 = HG.I(131072);
                           }
                        } else if (lb[jb][2] < 4) {
                           ld = 2;
                           var2 = HG.I(131075);
                        } else {
                           ld = 2;
                           var2 = HG.I(131073);
                        }

                        int var1 = ka / 1000 / 60;
                        int var9 = ka / 1000 % 60;
                        if (var1 > 0) {
                           String var18 = var2 + "\n" + HG.I(131077) + " " + var1 + ":";
                           if (var9 < 10) {
                              var18 = var18 + "0";
                           }

                           var8 = var18 + var9 + " " + HG.I(131080);
                        } else {
                           var8 = var2 + "\n" + HG.I(131077) + " " + var9 + " " + HG.I(131091);
                        }
                     }

                     A(var8);
                  }
               } else if (oa && ma == 10 && kb < 0 && ib == 0 && ac == 4) {
                  kb = Integer.MAX_VALUE;
                  String var7 = HG.I(131078);
                  ld = 2;
                  A(var7);
               } else if (bA) {
                  VA(65536);
                  bA = false;
               }

               if (ma == 10 && ja <= 0) {
                  ka = (int)((long)ka - g);
                  kb = (int)((long)kb - g);
                  if (ka <= 0) {
                     YA(11);
                  }
               }

               if (bc <= 0 && ma == 11) {
                  ra = false;
                  if (ac == 5 && oa) {
                     if (na > 0) {
                        na = (int)((long)na - g);
                        if (na < 0) {
                           na = 0;
                        }
                     } else if (na < 0) {
                        na = 2000;
                     } else if (na == 0) {
                        if (ib + 1 == 25) {
                           M(131079, 39, 33);
                           HG.M(0);
                        } else {
                           int var22 = (short)(lA[0][12] & '\uffff');
                           int var14 = (short)((lA[0][12] & -65536) >> 16);
                           var22 = var22 * 100 / var14;
                           if (var22 <= 25) {
                              var14 = 131088;
                           } else if (var22 <= 50) {
                              var14 = 131089;
                           } else if (var22 <= 75) {
                              var14 = 131090;
                           } else {
                              var14 = HG.A(65541, 65544);
                           }

                           FA();
                           M(var14, 32, 33);
                           HG.M(6);
                        }
                     }
                  } else {
                     FA();
                     na = -1;
                     YA(10);
                  }
               }
            }
            break;
         case 7:
            int var6 = mc[fa + 1];
            if (E(ba, ca, var6, ha) >= 0) {
               HG.M(14);
            }

            YA(5);
            break;
         case 9:
            int var4 = HG.na[HG.oa * 4 + 2];
            var4 = L(ba, ca, var4);
            if (var4 != 102) {
               HG.M(14);
            }

            YA(5);
      }

      if (eA) {
         VA(65537);
         eA = false;
      }

      int var16 = qa.size();
      if (var16 > 0) {
         Integer var17 = (Integer)qa.elementAt(HG.A(0, var16 - 1));
         HG.M(var17);
      }

   }

   public static void ZA(int var0) {
      if (dD == null) {
         dD = new Image[aD.length];
      }

      for(int var3 = 0; var3 < aD.length; ++var3) {
         if (dD[var3] == null || var0 >= 0 && var3 == 0) {
            try {
               String var1 = "/";
               int var2 = aD[var3][0];
               if ((var0 >= 0 || var2 >= 10) && (var0 < 0 || var2 < 10)) {
                  if (var0 >= 0) {
                     var2 = var0;
                  }

                  if (var2 < 10) {
                     var1 = "/" + "00";
                  } else if (var2 < 100) {
                     var1 = "/" + "0";
                  }

                  var1 = var1 + var2 + ".png";
                  dD[var3] = Image.createImage(var1);
                  if (dD[var3] != null || var0 == var2) {
                     if (aD[var3][3] <= 0) {
                        aD[var3][3] = dD[var3].getWidth() / aD[var3][1];
                     }

                     if (aD[var3][4] <= 0) {
                        aD[var3][4] = dD[var3].getHeight() / aD[var3][2];
                     }
                  }

                  ++eD;
                  if (r != null) {
                     r.c = 50 + var3 * 50 / aD.length;
                  }
               }
            } catch (Exception var4) {
            }
         }
      }

   }

   public static int A(int var0, int var1, int var2, int var3, boolean var4) {
      int var6 = D(var2 - var0);
      int var5 = D(var3 - var1);
      if (var4) {
         db[0] = var2;
         db[1] = var3;
         if (var6 > var5) {
            if (var2 > var0) {
               eb[0] = var0 + 900;
               eb[1] = var1 + -900;
               long var18 = A(db, eb);
               eb[0] = var0 + 1000;
               eb[1] = var1;
               long var14 = A(db, eb);
               eb[0] = var0 + 900;
               eb[1] = var1 + 900;
               long var10 = A(db, eb);
               if (var18 < var14 && var18 < var10) {
                  return 3;
               } else {
                  return var10 < var14 ? 5 : 4;
               }
            } else {
               eb[0] = var0 + -900;
               eb[1] = var1 + -900;
               long var17 = A(db, eb);
               eb[0] = var0 + -1000;
               eb[1] = var1;
               long var13 = A(db, eb);
               eb[0] = var0 + -900;
               eb[1] = var1 + 900;
               long var9 = A(db, eb);
               if (var17 < var13 && var17 < var9) {
                  return 1;
               } else {
                  return var9 < var13 ? 7 : 0;
               }
            }
         } else if (var3 < var1) {
            eb[0] = var0 + -900;
            eb[1] = var1 + -900;
            long var16 = A(db, eb);
            eb[0] = var0;
            eb[1] = var1 + -1000;
            long var12 = A(db, eb);
            eb[0] = var0 + 900;
            eb[1] = var1 + -900;
            long var8 = A(db, eb);
            if (var16 < var12 && var16 < var8) {
               return 1;
            } else {
               return var8 < var12 ? 3 : 2;
            }
         } else {
            eb[0] = var0 + -900;
            eb[1] = var1 + 900;
            long var15 = A(db, eb);
            eb[0] = var0;
            eb[1] = var1 + 1000;
            long var11 = A(db, eb);
            eb[0] = var0 + 900;
            eb[1] = var1 + 900;
            long var7 = A(db, eb);
            if (var15 < var11 && var15 < var7) {
               return 7;
            } else {
               return var7 < var15 ? 5 : 6;
            }
         }
      } else if (var6 > var5) {
         return var2 > var0 ? 1 : 3;
      } else {
         return var3 > var1 ? 0 : 2;
      }
   }

   public static void C(Graphics var0, int var1, int var2, int var3, int var4) {
      if (var1 < aD.length) {
         if (dD[var1] != null) {
            Image var5 = dD[var1];
            if (var5 != null) {
               int var6;
               int var18;
               if (var2 >= 0) {
                  int[] var11 = aD[var1];
                  int var10 = var11[1];
                  int var9 = var11[2];
                  int var8 = var11[5];
                  var18 = var11[6];
                  var6 = var11[3];
                  var1 = var11[4];
                  if (var6 <= 0 || var1 <= 0) {
                     return;
                  }

                  if (var11[9] >= 0) {
                     var8 += bD[var11[9] + var2][0];
                     var18 += bD[var11[9] + var2][1];
                  }

                  var3 += var8;
                  var18 = var4 + var18;
                  var4 = var3 - var2 % var10 * var6;
                  var2 = var18 - var2 / var10 % var9 * var1;
               } else {
                  int[] var14 = aD[var1];
                  var6 = var14[3];
                  var1 = var14[4];
                  int var19 = var14[5];
                  int var15 = var14[6];
                  var3 += var19;
                  var18 = var4 + var15;
                  var4 = var3;
                  var2 = var18;
               }

               var0.setClip(var3, var18 + HG.pa, var6, var1 - HG.pa);
               var0.drawImage(var5, var4, var2, 20);
            }

         }
      }
   }

   public static void CA(int var0, int var1) {
      if (!c && var0 >= 0 && var0 < aD.length && var1 >= 0 && var1 <= pb.length && yd != 8) {
         short var8 = (short)(aD[var0][1] & '\uffff');
         short var7 = (short)(aD[var0][7] & '\uffff');
         if (var8 > 1 && var7 > 0) {
            int var2 = (short)(aD[var0][8] & '\uffff');
            byte var6 = 0;
            if ((var2 & 1) == 1) {
               var6 = 1;
            } else if ((var2 & 2) == 2) {
               var6 = 2;
            } else if ((var2 & 4) == 4) {
               var6 = 4;
            } else if ((var2 & 8) == 8) {
               var6 = 8;
            } else if ((var2 & 16) == 16) {
               var6 = 16;
            }

            int var5 = (short)(pb[var1][2] & '\uffff');
            int var4 = (short)(pb[var1][1] & '\uffff');
            short var3 = (short)(pb[var1][3] & '\uffff');
            var2 = (short)((pb[var1][3] & -65536) >> 16);
            --var5;
            if (var5 <= 0) {
               switch (var6) {
                  case 0:
                     ++var4;
                     var4 %= var8;
                     break;
                  case 1:
                     if (var3 == 0) {
                        var3 = 1;
                     }

                     var4 += var3;
                     if (var4 < 0) {
                        var4 = 1;
                        var3 = (short)(var3 * -1);
                     } else if (var4 >= var8) {
                        var4 = var8 - 2;
                        var3 = (short)(var3 * -1);
                     }
                     break;
                  case 2:
                     ++var4;
                     if (var4 >= var8) {
                        var4 = 0;
                        ++var3;
                        if (var3 >= var2) {
                           var5 = HG.A(10, 50) - var7;
                           var2 = (short)((aD[var0][8] & -65536) >> 16);
                           if (var2 == 0) {
                              var2 = HG.A(1, 5);
                           }

                           var3 = 0;
                        }
                     }
                     break;
                  case 4:
                     if (var3 == 1) {
                        ++var4;
                        if (var4 >= var8) {
                           var3 = 0;
                           var4 = 0;
                        }
                     }
                     break;
                  case 8:
                     if (var3 == 1) {
                        ++var4;
                        if (var4 >= var8) {
                           var3 = 0;
                           var4 = 0;
                        } else if (var4 == var8 - 1) {
                           var5 += (short)((aD[var0][7] & -65536) >> 16);
                        }
                     }
                     break;
                  case 16:
                     ++var3;
                     var0 = (short)((aD[var0][8] & -65536) >> 16);
                     if (var3 >= cD[var0].length) {
                        var3 = 0;
                     }

                     var4 = cD[var0][var3];
               }

               var5 += var7;
            }

            int[] var10000 = pb[var1];
            var10000[2] &= -65536;
            var10000 = pb[var1];
            var10000[2] |= (short)var5 & '\uffff';
            var10000 = pb[var1];
            var10000[1] &= -65536;
            var10000 = pb[var1];
            var10000[1] |= (short)var4 & '\uffff';
            var10000 = pb[var1];
            var10000[3] &= -65536;
            var10000 = pb[var1];
            var10000[3] |= var3 & '\uffff';
            var10000 = pb[var1];
            var10000[3] &= 65535;
            var10000 = pb[var1];
            var10000[3] |= (short)var2 << 16 & -65536;
         }
      }
   }

   public static int CB() {
      int var1 = -1;

      for(int var0 = 0; var0 < 200; ++var0) {
         if (pb[var0][0] == 0) {
            var1 = var0;
            break;
         }
      }

      if (var1 >= 0) {
         pb[var1][0] = 1;
         pb[var1][1] = 0;
         pb[var1][2] = 0;
         pb[var1][3] = 0;
      }

      return var1;
   }

   public static void AB(int var0) {
      if (var0 >= 0 && var0 < pb.length) {
         pb[var0][0] = 0;
      }

   }

   public C(HG var1) {
      new Vector(1, 1);
      a = var1;
      ((Canvas)this).setFullScreenMode(true);
      i = ((Canvas)this).getWidth();
      j = ((Canvas)this).getHeight();
   }

   public void paint(Graphics var1) {
      if (c) {
         J(var1);
      } else {
         if (r != null && yd >= 4) {
            if (r.c >= 100) {
               r = null;
            }

            int var14 = k[1];
            int var13 = k[0];
            String var11 = HG.I(129);
            var1.setColor(var14);
            var1.fillRect(0, 0, i, j);
            var1.setFont(l[1]);
            var1.setColor(var13);
            var1.drawString(var11, i >> 1, j >> 1, 17);
         } else {
            label126: {
               var1.setColor(0);
               var1.fillRect(0, 0, i, j);
               switch (yd) {
                  case 1:
                     if (r != null) {
                        int var4 = i >> 1;
                        int var9 = l[1].getHeight();
                        int var3 = r.c;
                        if (var3 > 100) {
                           var3 = 100;
                        }

                        var1.setClip(0, 0, i, j);

                        try {
                           var1.setColor(k[0]);
                        } catch (Exception var6) {
                           var1.setColor(16777215);
                        }

                        var1.fillRect(0, 0, i, j);
                        if (o != null) {
                           var1.drawImage(o, i / 2, j / 2, 3);
                        }

                        int var12 = j - var9 - 2 * (j >> 4) + 0;
                        var1.setColor(k[1]);

                        try {
                           var1.drawString(HG.I(129), var4, var12 - var9, 17);
                        } catch (Exception var5) {
                        }

                        var9 = var12 + (j >> 4 >> 1);
                        var1.drawRect(var4 - (i >> 1) / 2, var9, i >> 1, j >> 4);
                        var1.fillRect(var4 + 2 - (i >> 1) / 2, var9 + 2, ((i >> 1) - 3) * var3 / 100, (j >> 4) - 3);
                     }
                     break label126;
                  case 2:
                     var1.setClip(0, 0, i, j);

                     try {
                        var1.setColor(k[0 + p - 1]);
                     } catch (Exception var7) {
                        var1.setColor(16777215);
                     }

                     var1.fillRect(0, 0, i, j);
                     if (o != null) {
                        var1.drawImage(o, i / 2, j / 2, 3);
                     }
                  case 3:
                  case 4:
                  case 7:
                  case 9:
                  case 10:
                  case 11:
                  default:
                     break label126;
                  case 5:
                  case 6:
                     if (!e) {
                        RA();
                        E(var1);
                        var1.setClip(0, 0, i, j);
                        A(var1);
                        if (yd == 6) {
                           G(var1);
                        } else if (ja <= 0) {
                           F(var1);
                        }

                        if (!HG.ra) {
                           D(var1, 0);
                        }
                     }
                     break label126;
                  case 8:
                     if (!e) {
                        E(var1);
                        K(var1);
                     }
                     break label126;
                  case 12:
                  case 13:
                  case 14:
               }

               var1.setClip(0, 0, i, j);
               if (yd == 12 && aA) {
                  H(var1);
               } else {
                  E(var1);
               }

               int var2 = 0;
               boolean var8 = false;
               if (yd == 12) {
                  var2 = 0 + HG.A(var1, HG.I(91), 1, 0);
               } else if (yd == 13) {
                  var2 = 0 + HG.A(var1, HG.I(28), 1, 0);
               } else if (yd == 14) {
                  var2 = 0 + HG.A(var1, HG.I(36), 1, 0);
               }

               if (oa) {
                  if (wa > rd) {
                     var8 = true;
                  }
               } else if (wa > td) {
                  var8 = true;
               }

               if (var8) {
                  HG.A(var1, HG.I(121), 1, var2);
               }

               K(var1);
               HG.bA = 1;
               HG.cA = 9;
               HG.C(var1);
            }
         }

         if (HG.ra) {
            HG.D(var1);
         }
      }

   }

   void DB() {
      if (B(90)) {
         q = 0L;
         if (c) {
            this.EB();
         } else {
            this.FB();
         }
      }

      if (!c) {
         if (HG.ra) {
            if (B(60)) {
               HG.S();
            }

            if (B(55)) {
               HG.T();
            }

            if (B(80)) {
               if (HG.za >= 0) {
                  HG.Y(HG.za);
               } else {
                  HG.U();
               }
            }

            if (B(65)) {
               if (HG.sa == 50) {
                  HG.M(21);
               }

               HG.U();
            }

            if (B(85)) {
               if (HG.aA >= 0) {
                  HG.Y(HG.aA);
               } else {
                  HG.W();
               }
            }

            if (B(52) && HG.sa == 48) {
               HG.ra = false;
               A();
               C();
            }

            if (HG.sa >= 0 && HG.ta >= 0) {
               int var6 = HG.qa[HG.sa][(HG.ta << 2) + 2];
               if (var6 == 106) {
                  if (HG.sa == 50) {
                     var6 = mc[HG.oa + 1];
                     int var5 = uA[var6];
                     int var4 = HG.na[HG.oa * 4 + 2];
                     int var3 = H(var5);
                     int var2 = 0;

                     for(int var1 = 0; var1 < var3; ++var1) {
                        var6 = H(var5, var1);
                        if (IA(var6)) {
                           var2 = var1;
                        }
                     }

                     if (B(62)) {
                        ++var4;
                        if (var4 > var2) {
                           var4 = 0;
                        }

                        HG.na[HG.oa * 4 + 2] = (short)var4;
                     }

                     if (B(61)) {
                        --var4;
                        if (var4 < 0) {
                           var4 = var2;
                        }

                        HG.na[HG.oa * 4 + 2] = (short)var4;
                     }

                     ha = var4;
                  }

                  if (B(63)) {
                     HG.Q();
                     A(15, -2, 0);
                     A(16, -2, 0);
                  }

                  if (B(64)) {
                     HG.R();
                     A(15, -2, 0);
                     A(16, -2, 0);
                  }
               }
            }
         }

         if (B(40) && sb >= 0) {
            Q();
         } else if (B(40) && !HG.ra && yd == 5) {
            HG.GA(42);
            HG.ra = true;
         } else {
            switch (yd) {
               case 5:
                  if (!HG.ra && yd != 6 && ja <= 0) {
                     if (B(52)) {
                        Q();
                        HG.ra = true;
                        HG.GA(48);
                     }

                     if (B(15) || B(16) || B(17)) {
                        ea -= 4096;
                     }

                     if (B(30) || B(17) || B(22)) {
                        da += 4096;
                     }

                     if (B(20) || B(21) || B(22)) {
                        ea += 4096;
                     }

                     if (B(25) || B(16) || B(21)) {
                        da -= 4096;
                     }

                     if (B(35)) {
                        if (oA[1][8] == 1) {
                           int var19 = D(ba, ca);
                           if (var19 >= 100) {
                              var19 -= 100;
                           }

                           if (var19 >= 0 && (lA[var19][13] >> 7 & 1) != 1) {
                              short var13 = (short)((lA[var19][12] & -65536) >> 16);
                              int[] var26 = lA[var19];
                              var26[12] &= -65536;
                              var26 = lA[var19];
                              var26[12] |= (short)var13 & '\uffff';
                              oA[1][8] = 0;
                              sb = -1;
                           }
                        } else if (oA[2][8] != 1 && oA[11][8] != 1) {
                           if (oA[5][8] == 1) {
                              R();
                           } else {
                              boolean var20 = A(ba, ca, false) >= 0;
                              int var14 = P(ba, ca);
                              if (!var20 && !var14) {
                                 HG.GA(50);
                                 HG.ra = true;
                              } else if (var20 && !var14) {
                                 var14 = J(ba, ca);
                                 int[] var16 = lA[var14];
                                 var16 = mA[var16[5]];
                                 switch (var16[0]) {
                                    case 1:
                                    case 13:
                                    case 14:
                                    case 15:
                                       HG.M(22);
                                       break;
                                    case 2:
                                       HG.M(27);
                                       break;
                                    case 3:
                                       HG.M(29);
                                       break;
                                    case 4:
                                    case 9:
                                       HG.M(25);
                                       break;
                                    case 5:
                                    case 10:
                                       HG.M(23);
                                       break;
                                    case 6:
                                    case 7:
                                       HG.M(26);
                                       break;
                                    case 8:
                                       HG.M(28);
                                       break;
                                    case 11:
                                    case 12:
                                       HG.M(24);
                                 }

                                 HG.GA(45);
                                 HG.ra = true;
                              }
                           }
                        } else {
                           P();
                        }
                     }
                  }

                  if (B(95)) {
                     U();
                  }
                  break;
               case 6:
                  if (B(15) || B(16) || B(17)) {
                     ea -= 4096;
                  }

                  if (B(30) || B(17) || B(22)) {
                     da += 4096;
                  }

                  if (B(20) || B(21) || B(22)) {
                     ea += 4096;
                  }

                  if (B(25) || B(16) || B(21)) {
                     da -= 4096;
                  }

                  if (B(35) && !oC && !pC) {
                     YA(7);
                  }

                  if (B(85)) {
                     YA(5);
                  }
               case 7:
               case 9:
               case 10:
               case 11:
               default:
                  break;
               case 8:
                  if (B(15)) {
                     short[] var24 = y;
                     var24[29] = (short)(var24[29] - -8);
                  }

                  if (B(20)) {
                     short[] var25 = y;
                     var25[29] = (short)(var25[29] + -8);
                  }

                  if (System.currentTimeMillis() > kd) {
                     if (B(50) && hd >= 0 && id != 33) {
                        bd.removeElementAt(0);
                        A(9, 0, -8);
                        if (bd.size() == 0) {
                           long var9 = System.currentTimeMillis();
                           hA = var9 + 10000L;
                           gA = false;
                           ld = -1;
                           yd = gd;
                           HG.ra = fd;
                        }

                        C();
                        if (id >= 0) {
                           int var10 = id;
                           id = -1;
                           hd = -1;
                           HG.Y(var10);
                        }
                     }

                     if (B(45)) {
                        bd.removeElementAt(0);
                        A(9, 0, -8);
                        if (bd.size() == 0) {
                           long var11 = System.currentTimeMillis();
                           hA = var11 + 10000L;
                           gA = false;
                           ld = -1;
                           yd = gd;
                           HG.ra = fd;
                        }

                        C();
                        if (hd >= 0) {
                           int var12 = hd;
                           id = -1;
                           hd = -1;
                           HG.Y(var12);
                        }
                     }
                  }
                  break;
               case 12:
               case 14:
                  if (B(35)) {
                     if (oa) {
                        sd = wa;
                        if (sd > rd) {
                           wd = C(vc);
                           UA();
                        }
                     } else {
                        ud = wa;
                        if (ud > td) {
                           vd = za;
                           xd = C(vc);
                           UA();
                        }
                     }

                     HG.ra = true;
                     HG.Y(4);
                     YA(4);
                  }

                  if (B(15)) {
                     short[] var22 = y;
                     var22[29] = (short)(var22[29] - -8);
                  } else if (B(20)) {
                     short[] var23 = y;
                     var23[29] = (short)(var23[29] + -8);
                  }
                  break;
               case 13:
                  if (B(35)) {
                     if (oa) {
                        sd = wa;
                        if (sd > rd) {
                           wd = C(vc);
                           UA();
                        }
                     }

                     bd.removeAllElements();
                     YA(10);
                  }

                  if (B(15)) {
                     short[] var10000 = y;
                     var10000[29] = (short)(var10000[29] - -8);
                  } else if (B(20)) {
                     short[] var21 = y;
                     var21[29] = (short)(var21[29] + -8);
                  }
            }

            if (da > 516096) {
               da = 516096;
            }

            if (ea > 516096) {
               ea = 516096;
            }
         }
      }

      if (c && d) {
         if (B(15)) {
            short[] var28 = y;
            var28[29] = (short)(var28[29] - -8);
         } else if (B(20)) {
            short[] var29 = y;
            var29[29] = (short)(var29[29] + -8);
         }

         for(int var18 = 0; var18 < 22; ++var18) {
            if (v[var18] == 20) {
               q = (q << 4) + (long)var18;
               if (D()) {
                  q = 0L;
               }
            }
         }
      }

      B();
   }

   public void hideNotify() {
      this.FB();
   }

   public void showNotify() {
   }

   public void EB() {
      c = false;
      PA();
      HG.I();
      long var2 = System.currentTimeMillis();
      hA = var2 + 10000L;
      gA = false;
   }

   public void FB() {
      if (yd != 2 && yd != 1) {
         if (!c && HG.sa >= 0) {
            c = true;
            short[] var1 = HG.qa[HG.sa];
            if (!HG.ra || var1[2] == 52) {
               OA();
            }
         }

         c = true;
      }

      if (HG.HA(0)) {
         HG.H();
      } else {
         HG.G();
      }

   }

   public void run() {
      while(b) {
         this.DB();
         if (!c) {
            this.BB();
         }

         ((Canvas)this).repaint();
         ((Canvas)this).serviceRepaints();
         long var1 = System.currentTimeMillis();
         g = var1 - f;
         if (var1 > hA) {
            if (oA != null && oA[10][8] <= 0) {
               gA = true;
            }

            hA = var1 + 10000L;
         }

         if (g < 100L) {
            try {
               Thread.sleep(100L - g);
            } catch (Exception var3) {
            }

            g = 100L;
         }

         f = System.currentTimeMillis();
         if (yd != 8 && yd != 12 && !c && (HG.qa == null || HG.sa < 0 || HG.qa[HG.sa][2] == 52 || !HG.ra)) {
            za += g;
         }

         ++ob;
         if (ob >= 1000) {
            ob = 0;
         }
      }

      for(int var7 = 0; var7 < t; ++var7) {
         byte[] var4 = s[var7];
         int var5 = var4[0];
         var5 = A(var5);
         if (u[var5] == 5) {
            u[var5] = 10;
         }
      }

   }

   public void sizeChanged(int var1, int var2) {
      i = var1;
      j = var2;
   }

   public void BB(int var1) {
      Runtime.getRuntime();
      if (var1 == 1) {
         HG.D();
         String var3 = System.getProperty("microedition.locale");
         if (var3 != null) {
            var3 = var3.toUpperCase();
         }

         HG.B(var3);
         VA();
      }

      switch (yd) {
         case 1:
            E();
            F();
         default:
            switch (var1) {
               case 1:
                  HG.F();

                  try {
                     InputStream var5 = HG.nA.getClass().getResourceAsStream("/a");
                     HG.qa = HG.D(var5);
                     aD = HG.B(var5);
                     bD = HG.C(var5);
                     mA = HG.B(var5);
                     nA = HG.B(var5);
                     oA = HG.B(var5);
                     pA = HG.E(var5);
                     qA = HG.E(var5);
                     rA = HG.B(var5);
                     IA();
                  } catch (Exception var2) {
                  }

                  ZA(-1);
                  QA();
                  break;
               case 15:
                  int var4 = nC;
                  nC = HG.A(1);
                  if (var4 != nC) {
                     ZA(nC);
                  }
            }

      }
   }

   static {
      t = s.length;
      u = new byte[t];
      v = new byte[22];
      w = new byte[22];
      x = new short[200];
      y = new short[60];
      z = new short[20];
      aa = new String[1];
      ba = 0;
      ca = 0;
      da = 0;
      ea = 0;
      fa = 0;
      ga = -1;
      ha = 0;
      ia = false;
      ja = 0;
      ka = 0;
      la = 7500;
      ma = -1;
      na = -1;
      oa = true;
      pa = false;
      qa = new Vector();
      ra = false;
      sa = -1;
      ta = new int[]{0, 16, 22, 27, 32, 35, 39, 42, 45, 48, 50, 53, 55, 57, 59, 61, 64, 65, 67, 69, 71, 73, 75, 76, 78, 80, 81, 83, 84, 86, 87, 89, 90, 91, 93, 94, 96, 97, 98, 99, 101, 102, 103, 104, 106, 107, 108, 109, 110, 112, 113, 114, 115, 116, 117, 118, 119, 120, 121, 122, 123, 124, 125, 126, 128, 128, 129, 130, 131, 132, 133, 134, 135, 136, 137, 138, 139, 140, 141, 142, 143, 144, 144, 145, 146, 147, 148, 149, 150, 150, 151, 152, 153, 154, 155, 155, 156, 157, 158, 159, 160, 160, 161, 162, 163, 163, 164, 165, 166, 167, 167, 168, 169, 170, 170, 171, 172, 173, 173, 174, 175, 176, 176, 177, 178, 178, 179, 180, 181, 181, 182, 183, 183, 184, 185, 185, 186, 187, 187, 188, 189, 189, 190, 191, 192, 192, 193, 193, 194, 195, 195, 196, 197, 197, 198, 199, 199, 200, 201, 201, 202, 203, 203, 204, 204, 205, 206, 206, 207, 208, 208, 209, 209, 210, 211, 211, 212, 212, 213, 214, 214, 215, 215, 216, 217, 217, 218, 218, 219, 219, 220, 221, 221, 222, 222, 223, 224, 224, 225, 225, 226, 226, 227, 227, 228, 229, 229, 230, 230, 231, 231, 232, 232, 233, 234, 234, 235, 235, 236, 236, 237, 237, 238, 238, 239, 240, 240, 241, 241, 242, 242, 243, 243, 244, 244, 245, 245, 246, 246, 247, 247, 248, 248, 249, 249, 250, 250, 251, 251, 252, 252, 253, 253, 254, 254, 255};
      ua = 0;
      va = 2500;
      wa = 0;
      xa = 0;
      ya = 1;
      za = 0L;
      aA = false;
      bA = false;
      cA = 0;
      dA = 0;
      eA = false;
      fA = false;
      gA = false;
      hA = 0L;
      iA = -1;
      jA = -1;
      kA = false;
      lA = (int[][])null;
      sA = new int[][]{{0, 0}, {-14, 14}, {10, 16}, {0, 6}, {-4, 4}, {0, 4}};
      tA = new int[][]{{-8, -4}, {6, 0}, {1, -6}, {-1, 1}};
      uA = null;
      vA = (int[][])null;
      wA = (short[][])null;
      xA = (int[][])null;
      yA = (byte[][])null;
      zA = new int[3];
      ab = (short[][])null;
      bb = 0;
      cb = 0;
      db = new int[2];
      eb = new int[2];
      fb = new int[3];
      gb = new int[3];
      hb = new int[30][][];
      ib = 0;
      jb = 0;
      kb = 4000;
      lb = new int[][]{{0, 1, 1}, {3, 2, 1}, {6, -2, 1}, {9, 3, 1}, {12, 4, 1}, {15, 4, 2}, {20, 4, -2}, {22, 4, 3}, {24, 4, 4}};
      mb = false;
      nb = false;
      ob = 0;
      pb = new int[200][4];
      qb = new int[45][8];
      rb = new int[80][21];
      sb = -1;
      tb = 0;
      ub = 0;
      vb = new int[14][2];
      wb = new short[30][30];
      xb = new short[32][32];
      yb = new int[]{100, 145, 180, 255};
      zb = new int[4][4];
      aB = 0;
      bB = new int[2];
      cB = null;
      oB = 10;
      pB = (byte[][])null;
      qB = false;
      rB = 0;
      sB = 0;
      tB = 0;
      uB = 0;
      vB = 1;
      wB = 75;
      xB = 0;
      yB = 0;
      zB = 0;
      ac = 0;
      bc = 0;
      cc = 0;
      dc = 0;
      ec = -1;
      fc = -1;
      gc = 0;
      hc = new short[11][11];
      ic = hc.length;
      jc = hc[0].length;
      kc = (short[][])null;
      lc = 0;
      mc = null;
      nc = 1L;
      oc = 1L;
      pc = 1L;
      qc = 0L;
      rc = 0L;
      sc = -1;
      tc = -1;
      uc = false;
      vc = 0;
      wc = 0;
      xc = new Vector(1, 1);
      yc = "";
      zc = false;
      aC = false;
      bC = 0;
      cC = 0;
      dC = 0;
      eC = 0;
      fC = 0;
      gC = 0;
      hC = 0;
      iC = 0;
      jC = 0;
      kC = 0;
      lC = 0;
      mC = 0;
      nC = -1;
      oC = false;
      pC = false;
      qC = 0;
      rC = false;
      sC = null;
      tC = true;
      uC = false;
      vC = null;
      wC = null;
      xC = false;
      yC = false;
      zC = 0;
      ad = 0;
      bd = new Vector(1, 1);
      cd = 0;
      dd = 0;
      ed = 0;
      fd = false;
      gd = 0;
      hd = -1;
      id = -1;
      jd = 0;
      kd = 0L;
      ld = 0;
      md = -1;
      nd = 0;
      od = new int[]{0, 11, 12, 27, 24, 25, 28, 13, 16};
      pd = new int[3];
      qd = false;
      rd = 0;
      sd = 0;
      td = 0;
      ud = 0;
      wd = 0;
      xd = 0;
      yd = -1;
      zd = -1;
      cD = new short[][]{{0, 1, 1, 2, 3}, {0, 1, 2}, {0, 1, 2, 3, 4, 5, 6, -2, -1, -5, -5, -5, -5, -5, -5, -5}, {0, 1, 2, 1, 2, 1, 0}, {0, 2, 1, 2}, {0, -1, 0, -1, 0, -1, 0, 1, 0, 1, 0, 1, 0, 1, 1}, {0, 1, 0, 2}, {1, 2, 3}};
      dD = null;
      eD = 0;
   }
}
