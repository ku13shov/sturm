import com.nokia.mid.sound.Sound;
import com.nokia.mid.sound.SoundListener;
import java.io.ByteArrayInputStream;
import java.io.ByteArrayOutputStream;
import java.io.DataInputStream;
import java.io.DataOutputStream;
import java.io.InputStream;
import java.util.Random;
import java.util.Stack;
import java.util.Vector;
import javax.microedition.lcdui.Command;
import javax.microedition.lcdui.CommandListener;
import javax.microedition.lcdui.Display;
import javax.microedition.lcdui.Displayable;
import javax.microedition.lcdui.Font;
import javax.microedition.lcdui.Graphics;
import javax.microedition.midlet.MIDlet;
import javax.microedition.rms.RecordStore;
import javax.microedition.rms.RecordStoreNotFoundException;

public class HG extends MIDlet implements CommandListener, SoundListener {
   public static char[] a = new char[]{'\n', ' ', ',', '?', '-', ':', ';', '/', '.', '!'};
   public static final Random b = new Random();
   static int c = -1;
   static int d = 0;
   static ByteArrayOutputStream e;
   static DataOutputStream f;
   static ByteArrayInputStream g;
   static DataInputStream h;
   static String[] i = new String[]{"MAIN", "FEMALE", "MALE"};
   static byte[] j = new byte[]{1, 2, 2};
   static boolean[] k;
   static String[][] l;
   static byte[] m;
   static byte n;
   static String o;
   static String[][] p;
   static String q;
   public static int[][] r;
   public static Object[] s;
   public static int[][] t;
   public static byte[] u;
   public static int[] v;
   public static long[] w;
   public static final String[] x;
   public static final String[] y;
   public static int z;
   public static B aa;
   static boolean ba;
   static int ca;
   public static int da;
   static boolean ea;
   static int fa;
   static boolean ga;
   static long ha;
   static int ia;
   static int ja;
   static int ka;
   static int la;
   static int ma;
   static short[] na;
   static int oa;
   public static int pa;
   static short[][] qa;
   static boolean ra;
   static int sa;
   static int ta;
   static Stack ua;
   static String[] va;
   static String[][] wa;
   static int xa;
   static byte[] ya;
   static int za;
   static int aA;
   static int bA;
   static int cA;
   static int dA;
   static int eA;
   static boolean fA;
   static boolean gA;
   static boolean hA;
   static int iA;
   static int jA;
   static int kA;
   private static byte[] lA;
   static C mA;
   static HG nA;

   public static DataInputStream A(String var0) throws NullPointerException {
      DataInputStream var1 = null;

      try {
         InputStream var3 = nA.getClass().getResourceAsStream(var0);
         if (var3 != null) {
            var1 = new DataInputStream(var3);
         }
      } catch (Exception var2) {
      }

      if (var1 == null) {
         throw new NullPointerException();
      } else {
         return var1;
      }
   }

   public static byte[] A(InputStream var0) {
      byte[] var3 = null;

      try {
         ByteArrayOutputStream var2 = new ByteArrayOutputStream();

         for(int var1 = var0.read(); var1 >= 0; var1 = var0.read()) {
            var2.write(var1);
         }

         var3 = var2.toByteArray();
      } catch (Exception var4) {
      }

      return var3;
   }

   public static int[][] B(InputStream var0) {
      int[][] var6 = (int[][])null;

      try {
         byte[] var1 = new byte[2];
         var0.read(var1, 0, 2);
         int var5 = var1[0] << 8 & '\uff00' | var1[1] & 255;
         var0.read(var1, 0, 2);
         int var4 = var1[0] << 8 & '\uff00' | var1[1] & 255;
         var6 = new int[var5][var4];
         byte[] var3 = new byte[4];

         for(int var2 = 0; var2 < var5; ++var2) {
            for(int var8 = 0; var8 < var4; ++var8) {
               var0.read(var3, 0, 4);
               var6[var2][var8] = var3[0] << 24 & -16777216 | var3[1] << 16 & 16711680 | var3[2] << 8 & '\uff00' | var3[3] & 255;
            }
         }
      } catch (Exception var7) {
      }

      return var6;
   }

   public static short[][] C(InputStream var0) {
      short[][] var6 = (short[][])null;

      try {
         byte[] var1 = new byte[2];
         var0.read(var1, 0, 2);
         int var5 = var1[0] << 8 & '\uff00' | var1[1] & 255;
         var0.read(var1, 0, 2);
         int var4 = var1[0] << 8 & '\uff00' | var1[1] & 255;
         var6 = new short[var5][var4];
         byte[] var3 = new byte[2];

         for(int var2 = 0; var2 < var5; ++var2) {
            for(int var8 = 0; var8 < var4; ++var8) {
               var0.read(var3, 0, 2);
               var6[var2][var8] = (short)(var3[0] << 8 & '\uff00' | var3[1] & 255);
            }
         }
      } catch (Exception var7) {
      }

      return var6;
   }

   public static short[][] D(InputStream var0) {
      short[][] var6 = (short[][])null;

      try {
         byte[] var1 = new byte[2];
         var0.read(var1, 0, 2);
         int var5 = var1[0] << 8 & '\uff00' | var1[1] & 255;
         var0.read(var1, 0, 2);
         var6 = new short[var5][];
         byte[] var4 = new byte[2];

         for(int var3 = 0; var3 < var5; ++var3) {
            var0.read(var4, 0, 2);
            int var2 = var4[0] << 8 & '\uff00' | var4[1] & 255;
            var6[var3] = new short[var2];

            for(int var8 = 0; var8 < var2; ++var8) {
               var0.read(var4, 0, 2);
               var6[var3][var8] = (short)(var4[0] << 8 & '\uff00' | var4[1] & 255);
            }
         }
      } catch (Exception var7) {
      }

      return var6;
   }

   public static int[][][] E(InputStream var0) {
      int[][][] var8 = (int[][][])null;

      try {
         byte[] var2 = new byte[2];
         var0.read(var2, 0, 2);
         int var7 = var2[0] << 8 & '\uff00' | var2[1] & 255;
         var0.read(var2, 0, 2);
         int var1 = var2[0] << 8 & '\uff00' | var2[1] & 255;
         var0.read(var2, 0, 2);
         int var6 = var2[0] << 8 & '\uff00' | var2[1] & 255;
         var8 = new int[var7][var1][];
         byte[] var5 = new byte[4];

         for(int var4 = 0; var4 < var7; ++var4) {
            var0.read(var5, 0, 2);
            int var3 = var5[0] << 8 & '\uff00' | var5[1] & 255;
            var8[var4] = new int[var3][var6];

            for(int var11 = 0; var11 < var3; ++var11) {
               for(int var10 = 0; var10 < var6; ++var10) {
                  var0.read(var5, 0, 4);
                  var8[var4][var11][var10] = var5[0] << 24 & -16777216 | var5[1] << 16 & 16711680 | var5[2] << 8 & '\uff00' | var5[3] & 255;
               }
            }
         }
      } catch (Exception var9) {
      }

      return var8;
   }

   public static String[] A(String var0, Font var1, int var2, int var3) {
      var0.length();
      int var11 = 0;
      int var10 = 0;
      String var9 = "";
      String var8 = "";
      if (var3 > 0) {
         var2 -= var3 * var1.charWidth(' ');
      }

      while(var0.length() > 0) {
         int var4 = var0.length();

         for(int var6 = 0; var6 < a.length; ++var6) {
            int var5 = var0.indexOf(a[var6]);
            if (var5 < var4 && var5 != -1) {
               var4 = var5;
            }
         }

         String var7;
         if (var4 == var0.length()) {
            var7 = var0.substring(0, var4);
            var0 = "";
         } else {
            var7 = var0.substring(0, var4 + 1);
            var0 = var0.substring(var4 + 1, var0.length());
         }

         int var20;
         if (var7.length() <= 1) {
            var20 = var1.charsWidth(var7.toCharArray(), 0, var7.length());
         } else {
            var20 = var1.charsWidth(var7.trim().toCharArray(), 0, var7.trim().length());
         }

         int var18 = 0;
         if (var7.trim().length() != var7.length()) {
            var18 = var1.charWidth(' ');
         }

         if (var11 + var20 < var2 && var9.indexOf(10) == -1) {
            var9 = var9 + var7;
            var11 += var20 + var18;
         } else {
            var4 = 0;
            if (var20 > var2) {
               while(var4 < var7.length()) {
                  if (var11 + var1.charWidth(var7.charAt(var4)) >= var2) {
                     if (var4 > 1) {
                        var9 = var9 + var7.substring(0, var4 - 1);
                        var7 = var7.substring(var4 - 1, var7.length());
                        var20 = var1.charsWidth(var7.trim().toCharArray(), 0, var7.trim().length());
                     }

                     if (var20 < var2) {
                        if (var9.indexOf(10) == 0) {
                           ++var10;
                        }

                        var8 = var8 + var9;
                        if (var9.indexOf(10) == -1 || var9.indexOf(10) == 0) {
                           var8 = var8 + '\n';
                        }

                        var9 = var7;
                        var11 = var20 + var18;
                        ++var10;
                        break;
                     }

                     if (var9.indexOf(10) == 0) {
                        ++var10;
                     }

                     var8 = var8 + var9;
                     if (var9.indexOf("\n") == -1 || var9.indexOf(10) == 0) {
                        var8 = var8 + '\n';
                     }

                     var9 = "";
                     ++var10;
                     var11 = 0;
                     var4 = 0;
                  } else {
                     var11 += var1.charWidth(var7.charAt(var4));
                     ++var4;
                  }
               }
            } else {
               if (var9.length() > 0) {
                  var8 = var8 + var9;
                  if (var9.indexOf(10) == -1 && var7.indexOf(10) != 0) {
                     var8 = var8 + '\n';
                  }

                  if (var7.indexOf(10) != 0 || var0.indexOf(10) == 0 && var7.indexOf(10) == 0 || var9.indexOf(10) != -1) {
                     ++var10;
                  }
               }

               var9 = var7;
               var11 = var20 + var18;
            }
         }

         if (var0.length() == 0 && var7.length() > 0) {
            var8 = var8 + var9;
         }
      }

      String[] var19 = new String[var10 + 1];
      String var17 = "";
      if (var3 > 0) {
         for(int var12 = 0; var12 < var3; ++var12) {
            var17 = var17 + ' ';
         }
      }

      var2 = 0;

      for(var14 = 0; var2 != -1 && var10 + 1 != var14; ++var14) {
         var2 = var8.indexOf("\n");
         if (var2 == -1) {
            var0 = var8.substring(0, var8.length());
         } else {
            var0 = var8.substring(0, var2);
         }

         var19[var14] = var0.trim();
         if (var3 > 0) {
            var19[var14] = var17 + var19[var14];
         }

         if (var2 >= var8.length() || var2 == -1) {
            var8 = "";
            break;
         }

         var8 = var8.substring(var2 + 1, var8.length());
      }

      if (var10 > 0 && var8.length() > 0) {
         if (var3 > 0) {
            var19[var14] = var17 + var8;
         } else {
            var19[var14] = var8;
         }
      }

      return var19;
   }

   public static final int A(int var0, int var1) {
      if (var1 == var0) {
         return var0;
      } else {
         if (var1 < var0) {
            int var2 = var0;
            var0 = var1;
            var1 = var2;
         }

         var1 = var1 - var0 + 1;
         return var0 + (b.nextInt() & Integer.MAX_VALUE) % var1;
      }
   }

   public static final int A(int var0) {
      return var0 <= 0 ? 0 : (b.nextInt() & Integer.MAX_VALUE) % var0;
   }

   public static final boolean A(int var0, int var1, int var2) {
      if (var0 < var1) {
         return false;
      } else {
         return var0 < var2;
      }
   }

   public static int[] A() {
      int[] var2 = null;

      try {
         DataInputStream var1 = new DataInputStream(A("c"));
         c = var1.readInt();
         var2 = new int[c];

         for(int var0 = 0; var0 < c; ++var0) {
            var2[var0] = var1.readInt();
         }
      } catch (Exception var3) {
      }

      return var2;
   }

   public static Font[] B() {
      Font[] var7 = new Font[3];

      for(int var0 = 0; var0 < 3; ++var0) {
         var7[var0] = Font.getDefaultFont();
      }

      try {
         DataInputStream var6 = new DataInputStream(A("f"));
         short var5 = var6.readShort();

         for(int var4 = 0; var4 < var5; ++var4) {
            short var3 = var6.readShort();
            byte var2 = 0;
            byte var1 = 0;
            int var9 = 0;
            if ((var3 >> 0 & 1) == 1) {
               var2 = 32;
            } else if ((var3 >> 2 & 1) == 1) {
               var2 = 64;
            }

            if ((var3 >> 4 & 1) == 1) {
               var1 = 8;
            } else if ((var3 >> 5 & 1) == 1) {
               var1 = 16;
            }

            if ((var3 >> 6 & 1) == 1) {
               var9 = 1;
            }

            if ((var3 >> 7 & 1) == 1) {
               var9 |= 2;
            }

            if ((var3 >> 8 & 1) == 1) {
               var9 |= 4;
            }

            var7[var4] = Font.getFont(var2, var9, var1);
         }
      } catch (Exception var8) {
      }

      return var7;
   }

   public static final boolean B(int var0) {
      RecordStore var1;
      try {
         var1 = RecordStore.openRecordStore("RECSTR" + var0, false);
      } catch (Exception var3) {
         return false;
      }

      if (var1 != null) {
         try {
            var1.closeRecordStore();
         } catch (Exception var2) {
         }
      }

      return true;
   }

   public static final void C(int var0) {
      if (B(var0)) {
         try {
            RecordStore var1 = RecordStore.openRecordStore("RECSTR" + var0, false);
            if (var1.getNumRecords() == 1) {
               var1.deleteRecord(1);
            }

            var1.closeRecordStore();
            RecordStore.deleteRecordStore("RECSTR" + var0);
         } catch (Exception var2) {
         }

      }
   }

   public static final byte[] D(int var0) {
      d = -1;
      RecordStore var1 = null;

      try {
         var1 = RecordStore.openRecordStore("RECSTR" + var0, false);
         var4 = var1.getRecord(1);
         d = 0;
      } catch (Exception var3) {
         var4 = null;
         d = -1;
      }

      if (var1 != null) {
         try {
            var1.closeRecordStore();
         } catch (Exception var2) {
         }
      }

      return var4;
   }

   public static final int A(int var0, byte[] var1) {
      d = 0;
      RecordStore var3 = null;
      boolean var2 = false;

      try {
         var3 = RecordStore.openRecordStore("RECSTR" + var0, true);
         if (var3.getNumRecords() < 1) {
            var3.addRecord(var1, 0, 1);
            var2 = true;
         }

         if (var3.getSizeAvailable() < var1.length * 2) {
            d = -2;
         } else {
            var3.setRecord(1, var1, 0, var1.length);
            var2 = false;
         }
      } catch (RecordStoreNotFoundException var5) {
         d = -2;
      } catch (Exception var6) {
         d = -1;
      }

      if (var3 != null) {
         try {
            var3.closeRecordStore();
            if (var2) {
               C(var0);
            }
         } catch (Exception var4) {
         }
      }

      return d;
   }

   public static void C() {
      if (e == null) {
         e = new ByteArrayOutputStream();
      } else {
         e.reset();
      }

      if (f == null) {
         f = new DataOutputStream(e);
      }

   }

   public static void E(int var0) {
      if (e != null) {
         byte[] var2 = e.toByteArray();
         int var1 = var2.length;
         if (var1 > 0) {
            A(var0, var2);
         }
      }

   }

   public static void F(int var0) {
      C();
      byte[] var1 = D(var0);
      if (var1 != null) {
         g = new ByteArrayInputStream(var1);
         h = new DataInputStream(g);
      }

   }

   public static int D() {
      InputStream var3;
      try {
         var3 = nA.getClass().getResourceAsStream("/ldf");
      } catch (Exception var11) {
         return -1;
      }

      if (var3 == null) {
         return -1;
      } else {
         try {
            var3.read();
            n = (byte)var3.read();
            byte var0 = (byte)var3.read();
            byte[] var14 = new byte[var0];
            var3.read(var14);
            o = new String(var14);
            if (n == 3) {
               byte var2 = (byte)var3.read();
               p = new String[var2][2];

               for(int var1 = 0; var1 < var2; ++var1) {
                  byte var15 = (byte)var3.read();
                  byte[] var16 = new byte[var15];
                  var3.read(var16);
                  p[var1][0] = new String(var16);
                  byte var17 = (byte)var3.read();
                  byte[] var18 = new byte[var17];
                  var3.read(var18);
                  p[var1][1] = new String(var18);
               }
            }

            return 0;
         } catch (Exception var12) {
         } finally {
            try {
               var3.close();
            } catch (Exception var10) {
               return -1;
            }
         }

         return -1;
      }
   }

   public static int B(String var0) {
      int var3 = 0;
      switch (n) {
         case 0:
            var3 = -1;
            break;
         case 1:
            q = o;
            break;
         case 2:
            q = var0;
            break;
         case 3:
            int var2 = 0;

            for(boolean var1 = true; var2 < p.length && var1; ++var2) {
               if (p[var2][0].compareTo(var0) == 0) {
                  q = p[var2][1];
                  var1 = false;
               }
            }
      }

      if (var3 != -1) {
         var3 = E();
      }

      return var3;
   }

   public static int E() {
      byte var1 = 0;

      for(int var0 = 0; var0 < i.length; ++var0) {
         if (l[var0] == null) {
            if (j[var0] != 1 && j[var0] != 0) {
            }

            if (G(var0) == -1) {
               var1 = -1;
               break;
            }
         } else if (j[var0] != 1 && !k[var0]) {
            l[var0] = null;
         }
      }

      return var1;
   }

   public static int G(int var0) {
      InputStream var3 = null;

      try {
         if (q == null) {
            q = o;
         }

         String var1 = "/" + q + "." + i[var0] + "." + "lng";
         var3 = nA.getClass().getResourceAsStream(var1);
         if (var3 != null) {
            byte[] var15 = new byte[2];
            var3.read(var15, 0, 2);
            int var2 = ((var15[1] & 255) << 8 | var15[0] & 255) - 2;
            if (var2 < 0) {
               return -1;
            }

            var15 = new byte[var2];
            if (var3.read(var15) != var2) {
               l[var0] = new String[0];
               return -1;
            }

            var2 = (var15[2] & 255) << 8 | var15[1] & 255;
            m = var15;
            l[var0] = new String[var2];

            for(int var17 = 0; var17 < var2; ++var17) {
               l[var0][var17] = H(var17);
            }

            return 0;
         }
      } catch (Exception var13) {
         return 0;
      } finally {
         try {
            var3.close();
         } catch (Exception var12) {
         }

         m = null;
      }

      return -1;
   }

   public static String H(int var0) {
      String var1 = "";
      if (n == 0) {
         return "null_3";
      } else {
         ++var0;
         var0 *= 2;
         if (var0 >= 0 && var0 < m.length) {
            int var2 = (m[var0 + 4] & 255) << 8 | m[var0 + 3] & 255;
            var0 = (m[var0 + 2] & 255) << 8 | m[var0 + 1] & 255;
            if (var0 >= m.length) {
               return "";
            } else {
               byte[] var10 = new byte[var2 - var0];
               System.arraycopy(m, var0, var10, 0, var10.length);
               switch (m[0]) {
                  case 0:
                     var1 = (new String(var10, 0, var10.length)).replace('\r', '\n');
                     break;
                  case 1:
                     StringBuffer var9 = new StringBuffer(var10.length / 2);

                     for(int var8 = 0; var8 < var10.length - 1; var8 += 2) {
                        var9.append((char)((var10[var8 + 1] & 255) << 8 | var10[var8] & 255));
                     }

                     var1 = var9.toString().replace('\r', '\n');
                     break;
                  case 2:
                     byte[] var7 = new byte[var10.length + 2];
                     var7[0] = (byte)(var10.length >>> 8);
                     var7[1] = (byte)var10.length;
                     System.arraycopy(var10, 0, var7, 2, var10.length);

                     try {
                        var1 = (new DataInputStream(new ByteArrayInputStream(var7))).readUTF().replace('\r', '\n');
                     } catch (Exception var3) {
                     }
               }

               return var1;
            }
         } else {
            return "";
         }
      }
   }

   public static String I(int var0) {
      String var3 = "";
      int var2 = var0 & '\uffff';
      int var1 = (var0 & 16711680) >> 16;
      if (l != null && var1 >= 0 && var1 < l.length) {
         if (l[var1] == null) {
            if (j[var1] == 4) {
               G(var1);
               if (l[var1] != null) {
                  var3 = I(var0);
               }
            }
         } else if (var2 >= 0 && var2 < l[var1].length && l[var1][var2] != null) {
            var3 = l[var1][var2];
         }
      }

      return var3;
   }

   public static void J(int var0) {
      if (var0 >= 0) {
         int var6 = r[var0][0];
         int var5 = r[var0][1];
         int var4 = r[var0][2];
         boolean var2 = true;
         if (t[var0][1] != -1) {
            var2 = false;
         }

         if (var2) {
            for(int var1 = 0; var1 < z; ++var1) {
               if (t[var1][1] == var5) {
                  var2 = false;
                  t[var0][0] = var6;
                  t[var0][1] = t[var1][1];
                  t[var0][2] = var1;
                  break;
               }
            }
         }

         if (var2) {
            String var11 = "";
            if (var5 < 10) {
               var11 = "0";
            }

            var11 = "/" + var11 + var5 + x[var4];
            DataInputStream var3 = null;
            byte[] var15 = null;

            try {
               var3 = A(var11);
               var15 = A((InputStream)var3);
            } catch (Exception var9) {
            }

            try {
               ((InputStream)var3).close();
            } catch (Exception var8) {
            }

            try {
               byte var17;
               if (var4 != 1 && var4 != 2) {
                  var17 = 1;
               } else {
                  var17 = 5;
               }

               Sound var13 = new Sound(var15, var17);
               var13.init(var15, var17);
               if (var13 != null) {
                  s[var0] = var13;
               }
            } catch (Exception var10) {
            }

            Sound var16 = (Sound)s[var0];
            if (!ba) {
               try {
                  var16.setSoundListener(nA);
               } catch (Exception var7) {
               }
            }

            s[var0] = var16;
            t[var0][0] = var6;
            t[var0][2] = var0;
            t[var0][1] = var5;
         }

         if (s[t[var0][2]] == null) {
            for(int var14 = 0; var14 < z; ++var14) {
               if (t[var14][1] == t[var0][1]) {
                  t[var14][2] = -1;
                  t[var14][1] = -1;
                  t[var14][0] = -1;
               }
            }

            ++ca;
            if (ca <= 2) {
               J(var0);
            }
         }
      }

   }

   public static void K(int var0) {
      int var4 = R(var0);
      int var3 = Integer.MIN_VALUE;
      if (var4 >= 0) {
         for(int var2 = 0; var2 < z; ++var2) {
            if (u[var2] == 0) {
               int var1 = r[var2][3];
               if (var3 < var1) {
                  var3 = var1;
               }
            }
         }

         int var8 = 0;
         if (var4 >= 0) {
            var8 = r[var4][3];
            var8 = var8 > var3;
         }

         Sound var11 = null;
         if (var8) {
            N(var0);
            var8 = t[var4][2];

            for(var0 = 0; !var0 && da < 3; ++da) {
               if (var8 < 0) {
                  J(var4);
                  var8 = t[var4][2];
               }

               if (var8 >= 0 && s[var8] != null) {
                  var11 = (Sound)s[var8];
                  var0 = var11.getState() == 1 || var11.getState() == 0;
                  if (!var0) {
                     G();
                  }
               }
            }

            da = 0;
            if (var0) {
               try {
                  var11.play(1);
                  u[var4] = 0;
                  if (ba) {
                     int var12 = r[var4][7];
                     if (var12 > 0) {
                        long var7 = System.currentTimeMillis();
                        w[var4] = var7 + (long)var12;
                     }
                  }
               } catch (Exception var5) {
               }
            }
         }
      }

   }

   public static void L(int var0) {
      if (var0 >= 0) {
         int var2 = R(var0);
         var0 = t[var2][2];
         if (var0 >= 0) {
            Sound var1 = (Sound)s[var0];
            w[var2] = -1L;

            try {
               var1.stop();
            } catch (Exception var4) {
            }

            u[var2] = 1;
            var0 = r[var2][4];
            var0 = (var0 >> 1 & 1) != 1;
            if (var0) {
               try {
                  var1.release();
               } catch (Exception var3) {
               }

               s[var2] = null;
               t[var2][0] = -1;
               t[var2][1] = -1;
               t[var2][2] = -1;
               u[var2] = -1;
            }
         }
      }

   }

   public void soundStateChanged(Sound var1, int var2) {
   }

   public static void F() {
      J();
      z = r.length;
      if (s == null) {
         s = new Object[z];
         t = new int[z][4];
         u = new byte[z];
         v = new int[z];
         w = new long[z];
      }

      for(int var0 = 0; var0 < z; ++var0) {
         t[var0][0] = -1;
         t[var0][1] = -1;
         t[var0][2] = -1;
         u[var0] = -1;
         v[var0] = -1;
         w[var0] = -1L;
         s[var0] = null;
      }

      System.gc();
      boolean var3 = false;

      for(int var2 = 0; var2 < z; ++var2) {
         int var4 = r[var2][4];
         boolean var1 = (var4 >> 2 & 1) == 1;
         var4 = (var4 >> 0 & 1) == 1;
         var4 = var4 && s[var2] == null;
         if (var4) {
            J(var2);
         }

         if (var1 || ba) {
            var3 = true;
         }

         if (C.r != null) {
            C.r.c = var2 * 50 / z;
            Thread.yield();
         }
      }

      if (var3 && aa == null) {
         aa = new B();
         aa.start();
      }

      ea = true;
   }

   public static void M(int var0) {
      if (var0 >= 0) {
         int var2 = R(var0);
         if (var2 >= 0) {
            int var1 = r[var2][4];
            if ((var1 >> 3 & 1) == 1 && !HA(0) || (var1 >> 3 & 1) != 1 && !HA(1) && var2 != 0 || HA(-1)) {
               return;
            }

            var1 = (var1 >> 2 & 1) == 1 || ba;
            int var6 = var0;
            if (r[var2][5] >= 0) {
               Vector var5 = new Vector(1, 1);
               int var4 = r[var2][5];

               for(int var3 = 0; var3 < z; ++var3) {
                  if (r[var2][5] >= 0) {
                     var0 = r[var3][5];
                     if (var0 == var4) {
                        var5.addElement(new Integer(r[var3][0]));
                     }
                  }
               }

               var0 = var5.size();
               if (var0 > 1) {
                  var6 = (Integer)var5.elementAt(A(var0));
               }
            }

            if (var1) {
               if (!B.b) {
                  aa = new B();
                  aa.start();
               }

               B.A(var6);
            } else {
               Q(var6);
            }

            if (u[var2] != 0) {
               u[var2] = 4;
            }
         }
      }

   }

   public static void N(int var0) {
      int var1 = R(var0);
      if (var1 >= 0) {
         int var7 = r[var1][3];
         var1 = r[var1][4];
         boolean var6 = (var1 >> 3 & 1) == 1;

         for(int var5 = 0; var5 < z; ++var5) {
            var1 = r[var5][3] < var7;
            if (u[var5] != 0 && u[var5] != 4) {
               var1 = 0;
            }

            if (u[var5] == 2) {
               var1 = 1;
            }

            if (var1) {
               int var4 = t[var5][0];
               var1 = r[var5][4];
               boolean var3 = (var1 >> 3 & 1) == 1;
               boolean var2 = (var1 >> 4 & 1) == 1;
               var1 = 0;
               if (!var2) {
                  var1 = 1;
               } else if (var3 && var6 || !var3 && !var6) {
                  var1 = 1;
               }

               if (var1) {
                  B(var4, var0);
               }
            }
         }
      }

   }

   public static void B(int var0, int var1) {
      var1 = R(var0);
      if (var1 > 0) {
         u[var1] = 1;
         O(var0);
      }

   }

   public static void O(int var0) {
      if (var0 >= 0) {
         int var1 = R(var0);
         var1 = r[var1][4];
         var1 = (var1 >> 2 & 1) == 1;
         if (!var1 && !ba) {
            L(var0);
         } else {
            B.B(var0);
         }
      }

   }

   public static boolean P(int var0) {
      boolean var3 = false;
      int var6 = t[var0][0];
      if (var0 >= 0) {
         int var1 = r[var0][4];
         boolean var2 = (var1 >> 3 & 1) == 1;
         var1 = u[var0] == 2;
         if (r[var0][6] > 0) {
            u[var0] = 2;
            M(r[var0][6]);
            return true;
         }

         if (var2 && var1) {
            int var5 = var6;
            if (r[var0][5] >= 0) {
               int var4 = r[var0][5];
               Vector var11 = new Vector(1, 1);

               for(int var10 = 0; var10 < z; ++var10) {
                  if (r[var0][5] >= 0) {
                     var1 = r[var10][5];
                     if (var1 == var4 && var6 != r[var10][0]) {
                        var11.addElement(new Integer(r[var10][0]));
                     }
                  }
               }

               var1 = var11.size();
               if (var1 > 1) {
                  while(var5 == var6) {
                     var5 = (Integer)var11.elementAt(A(var1));
                  }
               }
            }

            if (var5 < 0) {
               var5 = r[var0][0];
            }

            u[var0] = 2;
            M(var5);
            var3 = true;
         }
      }

      return var3;
   }

   public static void G() {
      for(int var1 = 0; var1 < z; ++var1) {
         int var0 = t[var1][0];
         O(var0);
      }

   }

   public static void Q(int var0) {
      if (!ga) {
         K(var0);
         R(fa);
      }

   }

   public static void H() {
      if (!ga) {
         ha = System.currentTimeMillis();
      }

      ga = true;

      for(int var1 = 0; var1 < z; ++var1) {
         if (u[var1] == 0 || u[var1] == 4) {
            int var0 = t[var1][0];
            v[var1] = var0;
            O(var0);
            u[var1] = 3;
         }
      }

   }

   public static void I() {
      ga = false;

      for(int var3 = 0; var3 < z; ++var3) {
         if (u[var3] == 3) {
            int var2 = v[var3];
            if (ba) {
               long var0 = System.currentTimeMillis();
               var0 -= ha;
               if (w[var3] > 0L) {
                  long[] var10000 = w;
                  var10000[var3] += var0;
               }
            }

            M(var2);
         }
      }

   }

   public static int R(int var0) {
      int var2 = -1;

      for(int var1 = 0; var1 < z; ++var1) {
         if (t[var1][0] == var0) {
            var2 = var1;
            break;
         }
      }

      if (var2 == -1) {
         for(int var3 = 0; var3 < z; ++var3) {
            if (r[var3][0] == var0) {
               var2 = var3;
               break;
            }
         }
      }

      return var2;
   }

   public static int S(int var0) {
      int var1 = R(var0);
      var0 = -1;
      if (var1 >= 0) {
         var0 = u[var1];
      }

      return var0;
   }

   private static void J() {
      int var4 = 0;
      int[][] var3 = new int[][]{{0, 0, 1, 0, 0, -1, -1, 13146}, {6, 10, 1, 5, 0, -1, -1, 2786}, {7, 11, 1, 5, 0, -1, -1, 5315}, {8, 20, 1, 1, 0, -1, -1, 2433}, {9, 21, 1, 0, 0, -1, -1, 850}, {10, 22, 1, 0, 0, -1, -1, 1160}, {11, 23, 1, 0, 0, -1, -1, 1167}, {12, 24, 1, 0, 0, -1, -1, 1371}, {13, 25, 1, 5, 0, -1, -1, 2439}, {14, 26, 1, 2, 0, -1, -1, 525}, {15, 30, 1, 0, 0, -1, -1, 454}, {16, 31, 1, 2, 0, -1, -1, 1101}, {17, 32, 1, 3, 0, -1, -1, 1635}, {18, 33, 1, 1, 0, -1, -1, 1030}, {19, 34, 1, 0, 0, -1, -1, 1408}, {20, 35, 1, 0, 0, -1, -1, 583}, {21, 40, 1, 1, 0, -1, -1, 691}, {22, 41, 1, 1, 0, -1, -1, 1231}, {23, 42, 1, 1, 0, -1, -1, 1478}, {24, 43, 1, 1, 0, -1, -1, 1490}, {25, 44, 1, 1, 0, -1, -1, 1421}, {26, 45, 1, 1, 0, -1, -1, 1385}, {27, 46, 1, 1, 0, -1, -1, 823}, {28, 47, 1, 1, 0, -1, -1, 1246}, {29, 48, 1, 1, 0, -1, -1, 1109}};
      int[] var2 = new int[var3.length];

      for(int var1 = 0; var1 < var3.length; ++var1) {
         String var0;
         if (var3[var1][1] < 10) {
            var0 = "/0" + var3[var1][1] + x[var3[var1][2]];
         } else {
            var0 = "/" + var3[var1][1] + x[var3[var1][2]];
         }

         InputStream var5 = "".getClass().getResourceAsStream(var0);
         if (var5 == null) {
            var2[var1] = 0;
         } else {
            var2[var1] = 1;
            ++var4;
         }
      }

      r = new int[var4][8];
      int var7 = 0;

      for(int var6 = 0; var6 < var3.length; ++var6) {
         if (var2[var6] == 1) {
            System.arraycopy(var3[var6], 0, r[var7], 0, var3[var6].length);
            ++var7;
         }
      }

   }

   public static void T(int var0) {
      short[] var1 = qa[var0];
      int var2 = 5;
      if (C.oa) {
         ++var2;
      }

      var2 *= 4;
      if (var1 == null || var1.length < var2) {
         qa[var0] = null;
         var1 = new short[var2];
         qa[var0] = var1;
      }

      W(var0);
      short[] var11 = qa[var0];
      int var4 = 0;
      var11[0] = 134;
      var11[1] = 3;
      var11[2] = 101;
      var4 += 4;
      var11[4] = 89;
      if (C.oa) {
         var11[5] = 56;
      } else {
         var11[5] = 57;
      }

      var11[6] = 100;
      var4 += 4;
      if (C.oa) {
         var11[8] = 137;
         var11[9] = 55;
         var11[10] = 100;
         var4 += 4;
      }

      var11[var4 + 0] = 127;
      var11[var4 + 1] = 2;
      var11[var4 + 2] = 100;
      var4 += 4;
      var11[var4 + 0] = 92;
      var11[var4 + 1] = 4;
      var11[var4 + 2] = 100;
      var4 += 4;
      var11[var4 + 1] = 3;
      var11[var4 + 2] = 2;
      var11[var4 + 3] = 0;
      var4 += 4;
      qa[var0] = var11;
   }

   public static void K() {
      int var10 = C.mc[0];
      if (na == null || na.length != var10 * 4) {
         na = null;
         na = new short[var10 * 4];
      }

      oa = 0;
      int var9 = 0;

      for(int var8 = 0; var8 < var10; ++var8) {
         int var0 = C.mc[var8 + 1];
         int var7 = C.uA[var0];
         short var6 = (short)((C.mA[var7][9] & -65536) >> 16);
         int var2 = C.H(var7);
         short var5 = 0;

         for(int var1 = 0; var1 < var2; ++var1) {
            var0 = C.H(var7, var1);
            if (C.IA(var0)) {
               var5 = (short)var1;
            }
         }

         if (C.iA >= 0 && var7 == C.iA) {
            oa = var8;
            var5 = C.jA;
         }

         byte var4 = 1;
         if (C.mA[var7][3] == 4) {
            for(int var19 = 0; var19 < C.lA.length; ++var19) {
               int var17 = C.lA[var19][5];
               if (var17 >= 0 && var17 < C.mA.length) {
                  var0 = C.mA[var17][1];
                  if (var17 - var0 == var7) {
                     var4 = 0;
                  }
               }
            }
         }

         var0 = C.mA[var7][12];
         int[][] var3 = C.qA[var0];

         for(int var20 = 0; var20 < var3.length; ++var20) {
            int[] var14 = var3[var20];
            int var18 = var14[0];
            int var15 = var14[1] - 1;
            var15 = C.I(var18, var15);
            if ((C.pc >> var15 & 1L) != 1L && !C.pa) {
               var4 = 0;
            }
         }

         if (var4 == 0 && oa == var8) {
            oa = 0;
            var5 = 0;
         }

         na[var9 + 0] = (short)C.mA[var7][2];
         na[var9 + 1] = var6;
         na[var9 + 3] = (short)var4;
         na[var9 + 2] = var5;
         var9 += 4;
      }

   }

   public static void L() {
      if (na == null || na.length != 4) {
         na = null;
         na = new short[4];
      }

      oa = 0;
      int var1 = (int)(C.rc >> 0 & 3L) - 1;
      short var0 = (short)((C.nA[0 + var1][3] & -65536) >> 16);
      na[0] = (short)C.nA[0 + var1][2];
      na[1] = var0;
      na[3] = 1;
      na[2] = (short)var1;
   }

   public static void U(int var0) {
      short[] var10 = qa[var0];
      int var1 = C.J(C.ba, C.ca);
      int[] var9 = C.lA[var1];
      int[] var8 = C.mA[var9[5]];
      C.ga = var1;
      boolean var7 = false;
      int var6 = 0;
      int var5 = 0;
      int var4 = 0;
      int var3 = 5;
      if (var8[0] == 1) {
         --var3;
      }

      if (var8[0] == 14) {
         var6 = 1;
         ++var3;
      }

      if (C.H(var9[5]) > var8[1] + 1 && (!var6 || C.tc < 0)) {
         var7 = true;
         ++var3;
      }

      int var2 = 0;

      for(int var11 = 0; var11 < C.oA.length; ++var11) {
         if (C.oA[var11][7] == var8[0] && (C.vc >> C.oA[var11][0] & 3) > 0) {
            ++var2;
         }
      }

      if (var2 > 0) {
         var5 = 1;
         ++var3;
      }

      if ((short)(var9[12] & '\uffff') < (short)((var9[12] & -65536) >> 16) && var8[3] != 6) {
         var4 = 1;
         ++var3;
      }

      if (var9[9] < 0 && (short)((var9[22] & -65536) >> 16) <= 0) {
         ++var3;
      }

      var1 = var3 * 4;
      if (var10 == null || var10.length < var1) {
         qa[var0] = null;
         short[] var13 = new short[var1];
         qa[var0] = var13;
      }

      W(var0);
      short[] var17 = qa[var0];
      var1 = 0;
      var17[2] = 52;
      var17[1] = 1;
      var1 += 4;
      if (var6) {
         var17[4] = 32;
         var17[5] = 44;
         var17[6] = 100;
         var1 += 4;
      }

      if (var5) {
         var17[var1 + 0] = 29;
         var17[var1 + 1] = 47;
         var17[var1 + 2] = 100;
         var1 += 4;
      }

      if (var4) {
         if ((var9[13] >> 5 & 1) == 1) {
            var17[var1 + 0] = 31;
            var17[var1 + 1] = 24;
            var17[var1 + 2] = 101;
            var1 += 4;
         } else {
            var17[var1 + 0] = 30;
            var17[var1 + 1] = 23;
            var17[var1 + 2] = 101;
            var1 += 4;
         }
      }

      if (var7) {
         var17[var1 + 0] = 34;
         var17[var1 + 1] = 46;
         var17[var1 + 2] = 100;
         var1 += 4;
      }

      if (var9[9] < 0 && (short)((var9[22] & -65536) >> 16) <= 0) {
         for(int var22 = 0; var22 < C.nA.length; var22 += 3) {
            var6 = C.nA[var22][0];
            var5 = (int)(C.rc >> var6 & 3L);
            var4 = var9[8] >> var6 & 3;
            var3 = (var8[18] >> var6 & 1) == 1;
            if (var4 == 0 && var5 > 0 && var3 && var6 == 0) {
               var17[var1 + 0] = (short)C.nA[var22][2];
               var17[var1 + 1] = 49;
               var17[var1 + 2] = 100;
               var17[var1 + 3] = (short)var22;
               var1 += 4;
            }
         }
      }

      if (var8[0] != 1) {
         var17[var1 + 0] = 27;
         var17[var1 + 1] = 13;
         var17[var1 + 2] = 101;
         var1 += 4;
      }

      var17[var1 + 3] = 0;
      var17[var1 + 1] = 11;
      var17[var1 + 2] = 2;
      var1 += 4;
      qa[var0] = var17;
   }

   public static void V(int var0) {
      int var4 = C.J(C.ba, C.ca);
      int var3 = C.lA[var4][5];
      if (na == null || na.length != 8) {
         na = null;
         na = new short[8];
      }

      oa = 0;
      short var2 = (short)((C.mA[C.lA[var4][5]][9] & -65536) >> 16);
      byte var1 = 1;
      var0 = 0;
      if (C.mA[C.lA[var4][5]][1] >= 1) {
         var1 = 0;
         ++oa;
      }

      na[0] = 78;
      na[1] = var2;
      na[3] = var1;
      na[2] = 1;
      var0 += 4;
      var0 = 0;
      if (C.mA[var3][1] == 1 || C.mA[var3][1] == 0 && (C.oc >> var3 + 2 & 1L) == 1L) {
         var0 = 1;
      }

      na[4] = 79;
      na[5] = var2;
      na[7] = (short)var0;
      na[6] = 2;
   }

   public static void M() {
      int var0 = C.nA.length / 3 * 4;
      if (na == null || na.length != var0) {
         na = null;
         na = new short[var0];
      }

      oa = 0;
      int var8 = 0;
      boolean var7 = false;
      int var6 = 0;

      for(int var5 = 0; var5 < C.nA.length; var5 += 3) {
         var0 = C.nA[var5][0];
         int var4 = (int)(C.qc >> var0 & 3L);
         int var3 = (int)(C.rc >> var0 & 3L);
         int var2 = C.J(C.ba, C.ca);
         int var1 = -1;
         var0 = 0;
         if (var2 > 0) {
            var1 = C.mA[C.lA[var2][5]][1];
         }

         if (var4 > var3 && var1 >= var3) {
            var0 = 1;
            ++var6;
         }

         if (C.tc >= 0) {
            if (C.sc == var5 + var3) {
               var0 = 2;
            } else {
               var0 = 0;
            }
         }

         if (var0 == 0) {
            if (!var7) {
               ++oa;
            }
         } else {
            var7 = true;
         }

         if (var0 == 2) {
            na[var8 + 0] = 33;
         } else {
            na[var8 + 0] = (short)C.nA[var5][2];
         }

         na[var8 + 1] = (short)((C.nA[var5][3] & -65536) >> 16);
         na[var8 + 3] = (short)var0;
         na[var8 + 2] = (short)var3;
         var8 += 4;
      }

      if (var6 == 0) {
         C.M(65539, 6, 33);
      }

   }

   public static void N() {
      int var5 = C.mA[C.lA[C.ga][5]][0];
      int var1 = 0;

      for(int var0 = 0; var0 < C.oA.length; ++var0) {
         if (C.oA[var0][7] == var5) {
            var1 += 4;
         }
      }

      if (na == null || na.length != var1) {
         na = null;
         na = new short[var1];
      }

      oa = 0;
      boolean var4 = false;
      int var3 = 0;
      int var2 = 0;

      for(int var7 = 0; var2 < C.oA.length; ++var2) {
         if (C.oA[var2][7] == var5) {
            byte var6 = 0;
            if ((C.vc >> var2 & 1) == 1 && (C.wc >> var2 & 1) == 0) {
               var6 = 1;
               ++var3;
            }

            if (C.lA[C.ga][20] >= 0) {
               if (var2 == C.lA[C.ga][20]) {
                  var6 = 3;
               } else {
                  var6 = 0;
               }
            }

            if (var6 >= 1) {
               var4 = true;
            } else if (var6 == 0 && !var4) {
               ++oa;
            }

            if (var6 == 3) {
               na[var7 + 0] = 33;
            } else {
               na[var7 + 0] = (short)C.oA[var2][1];
            }

            na[var7 + 1] = (short)C.oA[var2][2];
            na[var7 + 3] = (short)var6;
            na[var7 + 2] = -1;
            var7 += 4;
         }
      }

      if (var3 == 0) {
         C.A(I(65551) + " " + I(110), 6, 33);
      }

   }

   public static void O() {
      int var1 = C.C(C.wc) * 4;

      for(int var0 = 0; var0 < 3; ++var0) {
         if (C.zA[var0] >= 0) {
            var1 += 4;
         }
      }

      if (var1 == 0) {
         na = null;
         Y(11);
         ra = false;
         C.A();
         C.C();
         C.VA(65550);
      } else {
         if (na == null || na.length != var1) {
            na = null;
            na = new short[var1];
         }

         oa = 0;
         boolean var3 = false;
         int var2 = 0;

         for(int var5 = 0; var5 < C.oA.length; ++var5) {
            if ((C.wc >> var5 & 1) == 1) {
               na[var2 + 0] = (short)C.oA[var5][1];
               na[var2 + 1] = (short)C.oA[var5][2];
               na[var2 + 3] = 1;
               na[var2 + 2] = (short)var5;
               var2 += 4;
               var3 = true;
            } else {
               for(int var4 = 0; var4 < 3; ++var4) {
                  if (C.zA[var4] >= 0 && C.lA[C.zA[var4]][20] == var5) {
                     na[var2 + 0] = (short)C.oA[var5][1];
                     na[var2 + 1] = (short)C.oA[var5][2];
                     na[var2 + 3] = 4;
                     na[var2 + 2] = (short)var5;
                     var2 += 4;
                     if (!var3) {
                        ++oa;
                     }
                  }
               }
            }
         }

      }
   }

   public static void W(int var0) {
      short[] var3 = qa[var0];
      int var2 = var3.length;

      for(int var1 = 0; var1 < var2; ++var1) {
         var3[var1] = -1;
      }

      qa[var0] = var3;
   }

   static int X(int var0) {
      int var2 = 0;
      short[] var1 = qa[var0];
      xa = AA(var0);
      Font var8 = C.l[1];
      Font var3 = C.l[2];
      var8.getHeight();
      var3.getHeight();
      int var7 = 0;
      int var6 = 0;
      int var5 = ia;

      for(int var4 = 0; var4 < xa; ++var4) {
         String var21 = null;
         if (va != null && va[var4] != null) {
            var21 = va[var4];
         }

         int var9 = var1[(var4 << 2) + 2];
         switch (var9) {
            case 1:
            case 2:
            case 3:
            case 106:
               break;
            case 50:
               A((Graphics)null, (String)var21, -1, 0);
               break;
            case 52:
               var9 = C.D((Graphics)null, 1);
               var2 += var9;
               var5 += var9;
               break;
            case 68:
               String[] var16 = wa[var7];
               ++var7;
               int var17 = A((Graphics)null, var16, 0);
               var2 += var17;
               var5 += var17;
               break;
            case 102:
               var9 = var4 == ta;
               var9 = A((Graphics)null, var21, var5, (boolean)var9, var6);
               var2 += var9;
               ++var6;
               var5 += var9;
               break;
            case 103:
            case 104:
               String[] var12 = wa[var7];
               ++var7;
               int var13 = A((Graphics)null, (String[])var12, 0, -1);
               var2 += var13;
               var5 += var13;
               break;
            case 105:
               var9 = var1[(var4 << 2) + 1];
               var9 = A((Graphics)null, var9, 0, 0);
               var2 += var9;
               var5 += var9;
               break;
            default:
               var9 = var4 == ta;
               var9 = B((Graphics)null, var21, var5, (boolean)var9, 0);
               var2 += var9;
               var5 += var9;
         }
      }

      return var2;
   }

   public static void A(short var0) {
      ja = C.i / 10;
      ka = 5 + C.l[1].getHeight() + 16 + 4 + 8;
      la = C.i - C.i / 10 - 4;
      ma = C.j - (5 + C.l[1].getHeight() + 16 + 4 + 8) - C.aD[120][4];
      if (!EA(sa)) {
         ma -= C.aD[118][4] + 5;
      }

      ia = ka;
      ta = CA(sa);
      C.ld = -1;
      switch (var0) {
         case 42:
            T(var0);
            C.e = true;
         case 43:
         default:
            break;
         case 44:
            M();
            break;
         case 45:
            U(var0);
            break;
         case 46:
            C.ga = C.J(C.ba, C.ca);
            V(var0);
            break;
         case 47:
            N();
            break;
         case 48:
            C.ga = -1;
            O();
            break;
         case 49:
            L();
            break;
         case 50:
            K();
      }

      if (qa[var0].length > 0 && qa[var0][2] == 52) {
         ma = C.j - 2 - C.aD[120][4];
      }

      P();
      C.A(2, -2, 0);
      C.A(5, -2, 0);
      C.A(0, ja, ka, la, ma);
      C.A(1, ja, ka, la, ma);
      C.A(6, ja, ka, la, ma);
      C.A(15, -2, 0);
      C.A(16, -2, 0);
   }

   public static void P() {
      C.A(0, 0, 0);
      C.A(6, 0, 0);
      C.A(1, -2, 0);
   }

   public static String[] A(int var0, Font var1, int var2, int var3, int var4) {
      String[] var16 = null;
      switch (var0) {
         case 1:
            char[] var14 = (new String("10-07-2007")).toCharArray();
            String var15 = "(c) 20" + var14[8] + var14[9] + ",\n" + I(201) + "\n" + I(0) + "\nv." + nA.getAppProperty("MIDlet-Version");
            var16 = A((String)var15, (Font)var1, var2, 0);
            break;
         case 5:
            var4 = (int)(C.vd / 1000L / 60L);
            int var18 = (int)(C.vd / 1000L % 60L);
            String var8 = I(116) + "\n";
            if (C.rd > 0) {
               var8 = var8 + I(130) + " " + C.rd + "\n" + I(176) + " " + I(177 + C.wd) + "\n\n";
            } else {
               var8 = var8 + I(123) + "\n\n";
            }

            var8 = var8 + I(117) + "\n ";
            if (C.td > 0) {
               var8 = var8 + I(130) + " " + C.td + "\n" + I(176) + " " + I(177 + C.xd) + "\n";
               if (var4 > 0) {
                  var8 = var8 + I(143) + " " + var4 + ":";
                  if (var18 < 10) {
                     var8 = var8 + "0";
                  }

                  var8 = var8 + var18 + " " + I(131080) + "\n";
               } else {
                  var8 = var8 + I(143) + " " + var18 + " " + I(131091);
               }
            } else {
               var8 = var8 + I(123);
            }

            var16 = A((String)var8, (Font)var1, var2, 0);
            break;
         case 6:
            String var7 = I(97) + ", " + I(104) + ": " + I(196) + "\n\n" + I(98) + ", " + I(106) + ": " + I(197) + "\n\n" + I(99) + ", " + I(102) + ": " + I(198) + "\n\n" + I(96) + ", " + I(108) + ": " + I(193) + "\n\n" + I(101) + ": " + I(199) + "\n\n" + I(103) + ": " + I(200) + "\n\n" + I(107) + ": " + I(194) + "\n\n" + I(109) + ": " + I(195) + "\n\n" + I(110) + ": " + I(29) + "\n\n" + I(111) + ": " + I(84) + "\n\n" + I(112) + ", " + I(95) + ", " + I(105) + ": " + I(192) + "\n\n" + I(113) + ": " + I(89) + ", " + I(81) + ", " + I(83) + "\n\n" + I(100) + ": " + I(148);
            var16 = A((String)var7, (Font)var1, var2, 0);
            break;
         case 7:
            byte var17 = 0;
            var0 = 0;
            switch (C.rA[var4 - 53][5]) {
               case 0:
                  var0 = 63;
                  break;
               case 50:
                  var17 = 63;
            }

            switch (C.rA[var4 - 53][6]) {
               case 0:
                  var0 = 64;
                  break;
               case 50:
                  var17 = 64;
            }

            switch (C.rA[var4 - 53][7]) {
               case 0:
                  var0 = 62;
                  break;
               case 50:
                  var17 = 62;
            }

            String var6 = I(var4) + "\n " + I(65) + " " + I(var17) + "\n" + I(66) + " " + I(var0);
            var16 = A((String)var6, (Font)var1, var2, 0);
      }

      return var16;
   }

   public static void A(Graphics var0) {
      var0.setClip(0, 0, C.i, C.j);
      String var2 = I(0);
      Font var1 = Font.getDefaultFont();
      int var3 = var1.stringWidth(var2) + 10;
      var0.setColor(C.k[0]);
      var0.fillRect(5, 5, var3, 20);
      var0.setColor(C.k[1]);
      var0.drawString(var2, 10, 5, 20);
   }

   public static int A(Graphics var0, String var1, int var2, boolean var3, int var4) {
      Font var10 = C.l[2];
      int var9 = var10.getHeight();
      int var8 = var9 + 2;
      int var7 = ja + 1;
      int var5 = C.aD[129][3];
      int var6 = (var8 - C.aD[129][4] >> 1) + var2;
      var5 += 4;
      if (var0 != null && var1 != null) {
         if (var3) {
            var0.setColor(C.k[1]);
            var0.fillRect(ja, var2, la, var9 + 2);
            var0.setColor(C.k[12]);
            C.A(1, ja + var5 - 1, var2 - 1, la - var5, var9 << 1, 401);
            C.A(var1, 1, var10, var0);
            B(var2, var8, ta);
         } else if (var2 > -var8 && var2 <= C.j) {
            var0.setColor(C.k[1]);
            C.A(6, ja + var5, var2, la - var5, var9, 273);
            C.A(var1, 6, var10, var0);
         }

         if (var2 > -var8 && var2 <= C.j) {
            if (ya[var4] == 1) {
               C.C(var0, 129, 1, var7, var6);
            } else {
               C.C(var0, 129, 0, var7, var6);
            }
         }
      }

      return var8;
   }

   public static int B(Graphics var0, String var1, int var2, boolean var3, int var4) {
      Font var9 = C.l[2];
      int var8 = var9.getHeight();
      int var7 = var8 + 2;
      int var6 = ja;
      int var5 = 0;
      if ((var4 & 1) == 1) {
         var6 = 2 * ja;
         var5 = ja;
      }

      if (var0 != null) {
         var0.setFont(var9);
         if (var3) {
            var0.setClip(0, 0, C.i, C.j);
            var0.setColor(C.k[1]);
            var0.fillRect(ja, var2, la, var7);
            var0.setColor(C.k[12]);
            C.A(1, var6 - 1, var2 - 1, la - var5 - 2, var8 << 1, var4);
            C.A(var1, 1, var9, var0);
         } else if (var2 > -var7 && var2 <= C.j) {
            var0.setColor(C.k[32]);
            C.A(0, var6, var2, la - var5 - 2, var8 << 1, var4);
            C.A(var1, 0, var9, var0);
         }
      }

      if (var3) {
         B(var2, var7, ta);
      }

      return var7;
   }

   public static void B(int var0, int var1, int var2) {
      int var3 = var0 + var1;
      var1 = ka + ma;
      if (var3 > var1) {
         var0 = var3 - var1;
         ia -= var0;
      } else if (var0 < ka) {
         var0 = ka - var0;
         ia += var0;
      }

      var0 = CA(sa);
      if (var2 == var0) {
         ia = ka;
      }

   }

   public static int A(Graphics var0, int var1, int var2, int var3) {
      int var6 = C.aD[var1][4];
      int var4 = C.aD[var1][3];
      if (var1 == 5) {
         var6 = C.aD[4][4] + 10;
      } else if (var1 == 1) {
         var6 -= C.aD[38][6];
      }

      if (var0 != null && var2 + ka > -var6 && var2 < ka + ma) {
         if (var2 < ka) {
            pa = ka - var2 - 10 + C.aD[120][4];
         }

         int var5 = ja - C.aD[var1][5] + (la - var4 >> 1);
         var4 = var2 + 10 - C.aD[var1][6];
         if (var1 != 5 && var1 != 8) {
            if (var1 == 1) {
               var4 -= C.aD[38][6];
               if (var2 < ka) {
                  pa = ka + C.aD[38][6] - var2 - 10 + C.aD[120][4];
               }

               if (pa < var6) {
                  C.C(var0, var1, var3, var5, var4);
               }

               if (var2 < ka) {
                  pa = ka - var2 - 10 + C.aD[120][4];
               }

               if (pa < var6) {
                  C.C(var0, 38, 0, var5, var4);
               }
            } else if (pa < var6) {
               C.C(var0, var1, var3, var5, var4);
            }
         } else {
            var4 += 10;
            if (pa < var6) {
               C.C(var0, 4, 0, var5, var4);
               C.C(var0, var1, var3, var5, var4);
            }
         }

         pa = 0;
      }

      return var6 + 0 + 10;
   }

   public static int A(Graphics var0, String[] var1, int var2) {
      if (var1 == null) {
         return 0;
      } else {
         Font var6 = C.l[1];
         int var5 = var6.getHeight();
         int var4 = var1.length;
         int var3 = var5 * var4;
         if (var0 != null) {
            int var7 = var2 + 10;
            var0.setClip(0, 0, C.i, C.j);
            var0.setFont(var6);
            var0.setColor(C.k[1]);
            int var9 = ja + la / 2;

            for(int var8 = 0; var8 < var4; ++var8) {
               if (var7 >= ka && var7 + var5 <= ka + ma && var1[var8] != null) {
                  var0.drawString(var1[var8], var9, var7, 17);
               }

               var7 += var5;
            }
         }

         return var3 + 0 + 10;
      }
   }

   public static int A(Graphics var0, String[] var1, int var2, int var3) {
      if (var1 == null) {
         return 0;
      } else {
         Font var6 = C.l[2];
         int var5 = var6.getHeight();
         int var4 = var1.length;
         if (var0 != null) {
            int var7 = var2;
            C.ld = -1;
            var0.setClip(0, 0, C.i, C.j);
            var0.setColor(C.k[1]);
            var0.setFont(var6);
            byte var10 = 20;
            var2 = C.aD[121][3] + 2;
            if (var3 == 2) {
               var10 = 17;
               var2 = (C.i + var2) / 2;
            }

            for(int var9 = 0; var9 < var4; ++var9) {
               if (var7 >= ka && var7 + var5 <= ka + ma && var1[var9] != null) {
                  var0.drawString(var1[var9], var2, var7 + C.aD[121][4] - 2, var10);
               }

               var7 += var5;
            }
         }

         return var4 * var5 + 10;
      }
   }

   public static int A(Graphics var0, String var1, int var2, int var3) {
      if (var2 <= -1) {
         var2 = 2;
      }

      Font var6 = C.l[1];
      int var4 = var6.getHeight();
      int var5 = var4 + 0 + 4;
      var4 = var5 + 0 + 4;
      if (var0 != null && var1 != null && var1.length() > 0) {
         var0.setClip(0, 0, C.i, C.j);
         var3 += 8;
         var0.setColor(C.k[1]);
         var0.setFont(var6);
         var0.fillRect(0, var3, C.i, var5);
         var0.setColor(C.k[32]);
         var0.drawLine(0, var3 + 1, C.i, var3 + 1);
         var0.drawLine(0, var3 + var5 - 2, C.i, var3 + var5 - 2);
         C.A(var2, 0, 1 + var3, C.i, var5, 532);
         C.A(var1, var2, var6, var0);
      }

      return var4;
   }

   public static int B(Graphics var0) {
      Font var1 = C.l[2];
      int var2 = var1.getHeight();
      var0.setClip(0, 0, C.i, C.j);
      if (var0 != null) {
         C(var0);
      }

      return var2;
   }

   public static int C(Graphics var0) {
      Font var2 = C.l[2];
      int var8 = C.aD[120][4];
      boolean var7 = false;
      boolean var6 = false;
      int var5 = 0;
      if (EA(sa)) {
         var5 = X(sa);
         if (var5 > ma) {
            int var1 = var5 - ka - ma;
            if (-ia < var1) {
               var7 = true;
            }

            if (ia < ka) {
               var6 = true;
            }
         }
      } else if (ma / (C.l[2].getHeight() + 0) <= DA(sa)) {
         if (ta > CA(sa)) {
            var6 = true;
         }

         if (ta < DA(sa)) {
            var7 = true;
         }
      }

      int var9 = C.j - var8;
      if (var0 != null) {
         var0.setClip(0, 0, C.i, C.j);
         var0.setFont(var2);
         var0.setColor(C.k[30]);
         var0.fillRect(0, var9, C.i, var8);
         var0.setColor(C.k[0]);
         int var18 = ta;
         short[] var10 = qa[sa];
         boolean var4 = false;
         if (var18 >= 0) {
            short var11 = var10[(var18 << 2) + 2];
            var4 = var11 != 103 && var11 != 104 && var11 != 105;
            if (var11 == 106) {
               var4 = false;
               if (na != null && na.length / 4 > 0) {
                  for(int var12 = 0; var12 < na.length; var12 += 4) {
                     if (na[var12 + 3] > 0) {
                        var4 = true;
                        break;
                     }
                  }
               }

               if (!var4) {
                  bA = -1;
               }
            }
         }

         int var13 = ua.size();
         int var3 = var13 > 0;
         var18 = 1;
         var13 = 0;
         if (C.yd == 8) {
            var4 = false;
            var3 = 0;
         } else {
            if (!ra) {
               var4 = false;
               var3 = 0;
            }

            if (bA >= 0) {
               if (bA == 9) {
                  var4 = false;
               } else {
                  var18 = bA;
                  var4 = true;
               }
            }

            if (cA >= 0) {
               if (cA == 9) {
                  var3 = 0;
               } else {
                  var13 = cA;
                  var3 = 1;
               }
            }
         }

         if (C.yd == 8 && System.currentTimeMillis() > C.kd) {
            if (C.hd >= 0 && C.hd != 33 || dA >= 0) {
               var4 = true;
            }

            if (C.id >= 0 && C.id != 33 || eA >= 0) {
               var3 = 1;
            }
         }

         if (var4) {
            C.C(var0, 120, var18, 0, C.j);
         }

         if (var3) {
            if (C.id >= 0) {
               C.C(var0, 120, 2, C.i - C.aD[120][3], C.j);
            } else {
               C.C(var0, 120, var13, C.i - C.aD[120][3], C.j);
            }
         }

         if (var6) {
            C.C(var0, 120, 7, C.i / 2 - C.aD[120][3] / 2 - 5, C.j);
         }

         if (var7) {
            C.C(var0, 120, 8, C.i / 2 - C.aD[120][3] / 2 + 5, C.j);
         }

         if (EA(sa) && (var7 || var6)) {
            var3 = ka + C.aD[122][4] - 4;
            var18 = ka + ma - C.aD[127][4] - 4;
            var13 = 0;
            if (var5 - ma > 0) {
               var13 = (ka - ia << 16) / (var5 - ma) * (var18 - var3);
            }

            var13 >>= 16;
            var13 += var3;
            if (var13 < var3) {
               var13 = var3;
            }

            if (var13 > var18) {
               var13 = var18;
            }

            C.C(var0, 127, 0, 1, var13);
         }
      }

      return var8;
   }

   public static int A(Graphics var0, int var1) {
      if (na != null && na.length != 0) {
         int var13 = C.aD[86][3];
         int var12 = C.aD[86][4];
         int var11 = na.length / 4;
         int var10 = (C.i + 2 * var13) / (var13 + 2);
         int var3 = 0;
         if (var10 <= 0) {
            var10 = 1;
         }

         if (var10 > var11) {
            var10 = var11;
         } else {
            var3 = 1;
         }

         if (var10 <= 0) {
            var10 = 1;
         }

         int var2 = var10 * (var13 + 2) - 2;
         var1 = C.i - var2 >> 1;
         int var9 = C.j - (C.j >> 2);
         int var8 = var1;
         int var7 = 0;
         if (var3) {
            if ((var10 >> 0 & 1) != 1) {
               var7 = oa - (var10 - 1 >> 1);
            } else {
               var7 = oa - (var10 >> 1);
            }

            if (var7 < 0) {
               var7 += var11;
            }
         }

         if (na != null) {
            Font var6 = C.l[2];
            var0.setClip(0, 0, C.i, C.j);
            var0.setColor(C.k[0]);
            var2 = -1;
            if (oa * 4 + 0 < na.length) {
               var2 = na[oa * 4 + 0];
            }

            if (var2 >= 0) {
               String var15;
               if (var3) {
                  var15 = "<-  " + I(var2) + "  ->";
               } else {
                  var15 = I(var2);
               }

               C.A(7, 0, var9 - (var6.getHeight() + 4), C.i, var6.getHeight() * 2, 148);
               C.A(var15, 7, var6, var0);
            }

            if (sa == 50) {
               var1 = C.mc[oa + 1];
               int var5 = C.uA[var1];
               int var4 = C.H(var5);
               var3 = 0;

               for(int var30 = 0; var30 < var4; ++var30) {
                  var1 = C.H(var5, var30);
                  if (C.IA(var1)) {
                     var3 = var30;
                  }
               }

               var1 = var6.getHeight() + 2;
               var5 = var9 - (var3 + 2) * var1;

               for(int var37 = 0; var37 <= var3; ++var37) {
                  var2 = 0;
                  var1 = 788;
                  if (var37 == na[oa * 4 + 2]) {
                     var2 = 1;
                     var1 = 404;
                  }

                  var5 += B(var0, I(76) + ": " + (var37 + 1), var5, (boolean)var2, var1);
               }
            }

            int var40 = var7;

            for(int var38 = 0; var38 < var10; ++var38) {
               var0.setClip(var8, var9, var13, var12);
               var1 = na[var40 * 4 + 1];
               if (var1 >= 0) {
                  C.C(var0, 86, var1, var8, var9);
               } else {
                  var0.setColor(16711680);
                  var0.fillRect(var8, var9, var13, var12);
               }

               var1 = na[var40 * 4 + 2];
               if (var1 >= 0 && na[var40 * 4 + 3] != 4 && sa != 48) {
                  C.C(var0, 91 + var1, -1, var8, var9);
               }

               if (na[var40 * 4 + 3] == 0) {
                  C.C(var0, 94, -1, var8, var9);
               } else if (na[var40 * 4 + 3] == 2) {
                  int[] var27 = C.nA[C.sc];
                  int var28 = 100 - C.tc * 100 / var27[8];
                  if (var28 == 100) {
                     C.uc = true;
                  }

                  pa = 24 * var28 / 100;
                  C.C(var0, 94, -1, var8, var9);
                  pa = 0;
               } else if (na[var40 * 4 + 3] == 3) {
                  var2 = C.oA[C.lA[C.ga][20]][5];
                  var1 = C.lA[C.ga][21];
                  var1 = 100 - var1 * 100 / var2;
                  pa = 24 * var1 / 100;
                  C.C(var0, 94, -1, var8, var9);
                  pa = 0;
               } else if (na[var40 * 4 + 3] == 4) {
                  var3 = na[var40 * 4 + 2];
                  var2 = -1;

                  for(int var22 = 0; var22 < C.zA.length; ++var22) {
                     if (C.zA[var22] >= 0 && C.lA[C.zA[var22]][20] == var3) {
                        var2 = C.zA[var22];
                        break;
                     }
                  }

                  var1 = C.oA[var3][5];
                  var2 = C.lA[var2][21];
                  var1 = 100 - var2 * 100 / var1;
                  pa = 24 * var1 / 100;
                  C.C(var0, 94, -1, var8, var9);
                  pa = 0;
               }

               if (var40 == oa) {
                  C.C(var0, 90, -1, var8, var9);
               }

               ++var40;
               if (var40 >= var11) {
                  var40 = 0;
               }

               var8 += var13 + 2;
            }
         }

         return 0;
      } else {
         return 0;
      }
   }

   public static void Q() {
      if (na != null) {
         int var2 = na.length / 4;
         int var1 = 0;

         for(int var0 = 0; var0 < var2; ++var0) {
            if (na[var0 * 4 + 3] == 1) {
               ++var1;
            }
         }

         if (var1 <= 1) {
            return;
         }

         do {
            --oa;
            if (oa < 0) {
               oa = var2 - 1;
            }
         } while(na[oa * 4 + 3] != 1);
      }

   }

   public static void R() {
      if (na != null) {
         int var2 = na.length / 4;
         int var1 = 0;

         for(int var0 = 0; var0 < var2; ++var0) {
            if (na[var0 * 4 + 3] == 1) {
               ++var1;
            }
         }

         if (var1 <= 1) {
            return;
         }

         do {
            ++oa;
            if (oa >= var2) {
               oa = 0;
            }
         } while(na[oa * 4 + 3] != 1);
      }

   }

   static void Y(int var0) {
      switch (var0) {
         case 1:
            C.za = 0L;
            C.d = true;
            C.V();
            C.ua = 2500 + C.mA[0][13];
            if (C.c) {
               mA.EB();
            }

            C.A();
            C.C();
            if (!C.ia) {
               C.TA();
               C.S();
               C.ia = true;
            }

            C.G();
            if (!C.qd) {
               C.Z();
               C.AA();
               C.JA();
            }

            if (C.qd) {
               C.XA();
               C.qd = false;
               C.ua += C.va;
               C.Y();
            }

            C.U();
            C.xC = false;
            C.W();
            C.ac = 0;
            C.YA(10);
            ua.removeAllElements();
            ra = false;
            C.A();
            C.C();
            break;
         case 2:
            nA.destroyApp(false);
            break;
         case 3:
            C.e = false;
            ua.removeAllElements();
            ra = false;
            C.A();
            C.C();
            mA.EB();
            break;
         case 4:
            G();
            M(1);
            C.ld = -1;
            C.d = false;
            C.e = false;
            C.YA(4);
            ua.removeAllElements();
            GA(0);
            C.aA = false;
         case 5:
         case 18:
         case 19:
         case 20:
         case 21:
         case 22:
         case 27:
         case 33:
         case 41:
         case 45:
         case 46:
         default:
            break;
         case 6:
            W();
            break;
         case 7:
            Y();
            if (HA(-1)) {
               G();
            } else if (S(0) != 0) {
               if (HA(0)) {
                  if ((Integer)ua.elementAt(ua.size() - 3) == 0) {
                     M(1);
                  } else if (C.ra) {
                     M(A((int)4, (int)5));
                  } else {
                     M(A((int)2, (int)3));
                  }
               } else {
                  G();
               }
            }

            W();
            break;
         case 8:
            X();
            W();
            break;
         case 9:
            if (HA(-1)) {
               D(1, 1);
               Y();
            }

            M(0);
            C.YA(4);
            ra = true;
            break;
         case 10:
            D(-1, 1);
            Y();
            C.YA(4);
            ra = true;
            break;
         case 11:
            ua.removeAllElements();
            ra = false;
            C.A();
            C.C();
            break;
         case 12:
            ra = false;
            C.A();
            C.C();
            var0 = C.A(C.ba, C.ca, false);
            int[] var38 = C.mA[var0];
            int var51 = var38[1] + 1;
            int var39 = var38[0];
            if (C.X(var39, var51)) {
               C.ha = var51;
            }
            break;
         case 13:
            var0 = C.J(C.ba, C.ca);
            if (var0 >= 0) {
               int[] var32 = C.lA[var0];
               int var54 = var32[5];
               int var49 = (short)(var32[12] & '\uffff');
               int var33 = (short)((var32[12] & -65536) >> 16);
               var33 = var49 * 100 / var33;
               var49 = C.D(var54, 13, -1) * 50 / 100;
               var33 = var49 * var33 / 100;
               String var36 = I(65538) + " " + var33 + " $";
               C.ld = 1;
               C.A(var36, 31, 6);
            }
            break;
         case 14:
            ra = false;
            C.A();
            C.C();
            C.YA(9);
            break;
         case 15:
            int var48 = oa * 3 + na[oa * 4 + 2];
            var0 = C.nA[var48][9];
            if (C.tc < 0) {
               if (C.L(-var0)) {
                  C.sc = var48;
                  C.tc = C.nA[var48][8];
                  ra = false;
                  C.A();
                  C.C();
                  C.ld = 1;
                  C.A(I(65554) + "\n - " + I(C.nA[var48][2]) + " (" + I(76) + ": " + (C.nA[var48][1] + 1) + ")");
               } else {
                  C.eA = true;
               }
            } else {
               C.L(var0);
               C.sc = -1;
               C.tc = -1;
               M();
            }
            break;
         case 16:
            if (C.wc > 0 && oa * 4 < na.length) {
               var0 = na[oa * 4 + 2];
               C.F(var0);
               Y(11);
            }
            break;
         case 17:
            short var55 = 0;
            if (oa >= 0 && oa * 4 < na.length) {
               var55 = na[oa * 4 + 3];
            }

            int var46 = C.mA[C.lA[C.ga][5]][0];
            int var53 = -1;

            for(int var25 = 0; var25 < C.oA.length; ++var25) {
               if (C.oA[var25][7] == var46) {
                  ++var53;
                  if (var53 == oa) {
                     var53 = var25;
                     break;
                  }
               }
            }

            var46 = C.oA[var53][0];
            var0 = C.oA[var46][6];
            if (var55 == 1) {
               if (C.L(-var0)) {
                  C.lA[C.ga][20] = var46;
                  C.lA[C.ga][21] = C.oA[var53][5];

                  for(int var27 = 0; var27 < 3; ++var27) {
                     if (C.zA[var27] == -1) {
                        C.zA[var27] = C.ga;
                        break;
                     }
                  }

                  ra = false;
                  C.A();
                  C.C();
               } else {
                  C.eA = true;
               }
            } else if (var55 == 3) {
               C.L(var0);
               C.lA[C.ga][20] = -1;
               C.lA[C.ga][21] = 0;

               for(int var28 = 0; var28 < 3; ++var28) {
                  if (C.zA[var28] == C.ga) {
                     C.zA[var28] = -1;
                  }
               }

               N();
            }
            break;
         case 23:
            int[] var57 = C.lA[C.ga];
            var57[13] |= 32;
            Y(11);
            break;
         case 24:
            int[] var56 = C.lA[C.ga];
            var56[13] &= -33;
            Y(11);
            break;
         case 25:
            int var45 = (int)(C.rc >> 0 & 3L);
            if (C.L(-1000)) {
               C.NA(0 + var45 - 1);
               Y(11);
            } else {
               C.eA = true;
            }
            break;
         case 26:
            var0 = C.mc[oa + 1];
            int var44 = C.uA[var0];
            var0 = na[oa * 4 + 2];
            var0 = var44 + var0;
            var0 = C.D(var0, 13, -1);
            if (C.L(-var0)) {
               C.L(var0);
               ra = false;
               C.A();
               C.C();
               C.YA(6);
            } else {
               C.eA = true;
            }
            break;
         case 28:
            C.jd = 12;
            break;
         case 29:
            C.qd = true;
            Y(34);
            break;
         case 30:
            if (C.XA(2)) {
               ua.push(new Integer(sa));
               ua.push(new Integer(ta));
               ua.push(new Integer(ia));
               GA(51);
            } else {
               Y(34);
            }
            break;
         case 31:
            ra = false;
            C.A();
            C.C();
            var0 = C.J(C.ba, C.ca);
            if (var0 >= 0) {
               int[] var16 = C.lA[var0];
               int var4 = var16[1] + (var16[3] >> 1);
               int var3 = var16[2] + (var16[4] >> 1);
               int var52 = var16[5];
               int var42 = (short)(var16[12] & '\uffff');
               int var17 = (short)((var16[12] & -65536) >> 16);
               var17 = var42 * 100 / var17;
               var42 = C.D(var52, 13, -1) * 50 / 100;
               var17 = var42 * var17 / 100;
               C.L(var17);
               var17 = A((int)1, (int)8);

               while(var17-- >= 0) {
                  C.B(var4, var3, 16777215);
               }
            }

            M(17);
            C.W(C.ba, C.ca);
            break;
         case 32:
            C.na = -1;
            ua.removeAllElements();
            ra = false;
            C.A();
            C.C();
            C.YA(13);
            C.U();
            C.ld = -1;
            int var41 = C.i - C.aD[121][3] + 2 - 8;
            C.bd.removeAllElements();
            String[] var13 = I(115) + " " + (C.ib + 1) + "\n" + I(130) + " " + C.xa + "\n" + I(128) + " " + C.wa + "\n" + I(150) + " " + C.ya + "\n" + I(176) + " " + I(177 + C.C(C.vc));
            var13 = A((String)var13, (Font)C.l[2], var41, 0);
            C.bd.addElement(var13);
            break;
         case 34:
            C.oa = true;
            Y(1);
            break;
         case 35:
            C.oa = false;
            Y(1);
            break;
         case 36:
            C.YA(12);
            break;
         case 37:
            GA(53);
            break;
         case 38:
            C.rd = 0;
            C.td = 0;
            C.vd = 0L;
            C.wd = 0;
            C.xd = 0;
            C.UA();
            GA(52);
            break;
         case 39:
            C.M(65540, 40, 33);
            break;
         case 40:
            C.YA();
            C.na = -1;
            ua.removeAllElements();
            ra = false;
            C.A();
            C.C();
            C.YA(14);
            C.U();
            C.ld = -1;
            int var40 = C.i - C.aD[121][3] + 2 - 8;
            C.bd.removeAllElements();
            String[] var11 = I(130) + " " + C.xa + "\n" + I(128) + " " + C.wa + "\n" + I(150) + " " + C.ya + "\n" + I(176) + " " + I(177 + C.C(C.vc));
            var11 = A((String)var11, (Font)C.l[2], var40, 0);
            C.bd.addElement(var11);
            break;
         case 42:
            C.ld = -1;
            C.U();
            int var2 = C.i - C.aD[121][3] + 2 - 8;
            C.bd.removeAllElements();
            String var5;
            if (C.oa) {
               var5 = "" + I(115) + " " + (C.ib + 1) + "\n" + I(128) + " " + C.wa + "\n";
            } else {
               int var6 = (int)(C.za / 1000L / 60L);
               int var1 = (int)(C.za / 1000L % 60L);
               String var8;
               if (var6 > 0) {
                  var8 = "" + I(143) + " " + var6 + ":";
                  if (var1 < 10) {
                     var8 = var8 + "0";
                  }

                  var8 = var8 + var1 + " " + I(131080) + "\n";
               } else {
                  var8 = "" + I(143) + " " + var1 + " " + I(131091) + "\n";
               }

               var5 = var8 + I(130) + " " + C.wa + "\n";
            }

            var5 = var5 + I(150) + " " + C.ya + "\n" + I(176) + " " + I(177 + C.C(C.vc));
            var5 = A((String)var5, (Font)C.l[2], var2, 0);
            C.bd.addElement(var5);
            break;
         case 43:
            if (B((int)2)) {
               C.qd = true;
            }

            C.e = false;
            Y(34);
            break;
         case 44:
            C.oa = true;
            C.YA();
            Y(1);
            break;
         case 47:
            C.aA = true;
            ua.removeAllElements();
            ra = false;
            C.A();
            C.C();
            C.YA(12);
            Y(42);
            break;
         case 48:
            GA(52);
      }

   }

   public static byte Z(int var0) {
      byte var1 = 2;
      switch (var0) {
         case 0:
            if (HA(-1)) {
               var1 = 1;
            }
            break;
         case 1:
            if (HA(0)) {
               var1 = 1;
            }
            break;
         case 2:
            if (HA(1)) {
               var1 = 1;
            }
      }

      return var1;
   }

   public static void C(int var0, int var1) {
      switch (var0) {
         case 0:
            if (var1 == 1) {
               D(-1, 1);
            }
            break;
         case 1:
            if (var1 == 1) {
               D(0, 1);
            }
            break;
         case 2:
            if (var1 == 1) {
               D(1, 1);
            }
      }

   }

   static int AA(int var0) {
      short var1 = 0;
      short[] var5 = qa[var0];
      if (var5 == null) {
         return 0;
      } else {
         int var4 = var5.length / 4;
         int var3 = 0;

         for(int var2 = 0; var2 < var4; ++var2) {
            var3 += 4;
            ++var1;
         }

         return var1;
      }
   }

   static int BA(int var0) {
      short var1 = 0;
      short[] var5 = qa[var0];
      int var4 = var5.length / 4;
      int var3 = 0;

      for(int var2 = 0; var2 < var4; ++var2) {
         var0 = var5[var3 + 2];
         var3 += 4;
         if (var0 > 99 && var0 < 200) {
            ++var1;
         }
      }

      return var1;
   }

   static String A(short var0, short var1) {
      String var2 = "";
      short[] var3 = qa[var0];
      short var4 = var3[(var1 << 2) + 0];
      if (var4 >= 0) {
         var2 = I(var4);
      }

      return var2;
   }

   static int CA(int var0) {
      int var1 = -1;
      AA(var0);
      short[] var4 = qa[var0];
      boolean var3 = false;

      for(int var2 = 0; !var3; ++var2) {
         var0 = (var2 << 2) + 2;
         if (var0 <= var4.length) {
            var0 = var4[var0];
            if (var0 > 99 && var0 < 200) {
               var1 = var2;
               var3 = true;
            }
         } else {
            var3 = true;
         }
      }

      return var1;
   }

   static int DA(int var0) {
      int var1 = -1;
      short[] var3 = qa[var0];
      var0 = var3.length / 4;

      for(int var2 = var0 - 1; var2 >= 0; --var2) {
         var0 = var3[(var2 << 2) + 2];
         if (var0 > 99 && var0 < 200) {
            var1 = var2;
            break;
         }
      }

      return var1;
   }

   static boolean EA(int var0) {
      if (var0 == 2) {
         return true;
      } else {
         short[] var4 = qa[var0];
         int var3 = var4.length / 4;
         int var2 = 0;

         for(int var1 = 0; var1 < var3; ++var1) {
            var0 = var4[var2 + 2];
            var2 += 4;
            if (var0 == 103 || var0 == 104 || var0 == 105) {
               return true;
            }
         }

         return false;
      }
   }

   static void S() {
      int var0 = BA(sa) > 0;
      if (var0) {
         short[] var2 = qa[sa];
         short var1 = var2[ta * 4 + 2];
         var0 = var2.length / 4;
         if (var1 == 103 || var1 == 104 || var1 == 105) {
            var0 = X(sa);
            var0 = var0 - ka - ma;
            if (-ia < var0) {
               ia -= C.l[2].getHeight();
            }

            if (fA) {
               if (jA >= 0) {
                  ta = jA;
               } else {
                  ++ta;
               }
            }

            return;
         }

         ++ta;
         if (ta >= var0) {
            ta = 0;
            ia = ka;
         }

         var0 = var2[ta * 4 + 2];
         if (var0 <= 99 || var0 >= 200) {
            S();
         }
      }

      P();
      X(sa);
   }

   static void T() {
      int var0 = BA(sa) > 0;
      int var3 = ta;
      if (var0) {
         short[] var2 = qa[sa];
         int var1 = var2[ta * 4 + 2];
         if (var1 != 103 && var1 != 104 && var1 != 105) {
            if (kA >= 0 && kA < ta) {
               ta = kA;
            } else {
               --ta;
            }
         } else {
            if (ia < ka) {
               ia += C.l[2].getHeight();
            } else {
               --ta;
            }

            if (gA && var3 == ta) {
               --ta;
            }
         }

         var1 = CA(sa);
         var0 = DA(sa);
         if (ta < var1) {
            ta = var0;
         }

         var0 = var2[ta * 4 + 2];
         if (var0 <= 99 || var0 >= 200) {
            T();
         }
      }

      X(sa);
   }

   static void U() {
      int var0 = qa[sa].length / 4;
      if (ta >= 0 && ta < var0) {
         short[] var2 = qa[sa];
         int var1 = ta * 4;
         short var7 = var2[var1 + 1];
         var0 = var2[var1 + 3];
         var1 = var2[var1 + 2];
         switch (var1) {
            case 100:
               ua.push(new Integer(sa));
               ua.push(new Integer(ta));
               ua.push(new Integer(ia));
               GA(var7);
               break;
            case 102:
               int var6 = -1;

               for(int var15 = 0; var15 <= ta; ++var15) {
                  short[] var12 = qa[sa];
                  short var13 = var12[(var15 << 2) + 2];
                  if (var13 == 102) {
                     ++var6;
                  }
               }

               int var5 = AA(sa);
               short var4 = (short)var0;
               if (var0 >= 0) {
                  int var3 = 0;

                  for(int var16 = 0; var16 < var5; ++var16) {
                     short[] var14 = qa[sa];
                     var0 = var14[(var16 << 2) + 2];
                     if (var0 == 102) {
                        var0 = var14[(var16 << 2) + 3];
                        if (var0 == var4) {
                           ya[var3] = 2;
                        }

                        ++var3;
                     }
                  }
               }

               ya[var6] = 1;
               C(var7, 1);
               break;
            case 106:
               if (oa * 4 >= na.length || na[oa * 4 + 3] != 1) {
                  break;
               }
            case 101:
               Y(var7);
         }
      }

   }

   static void B(short var0) {
      A(var0);
      ia = ka;
      short[] var8 = qa[sa];
      xa = AA(var0);
      if (va == null || va.length != xa) {
         va = new String[xa];
      }

      int var4 = 0;
      int var3 = 0;
      za = -1;
      aA = -1;
      bA = -1;
      cA = -1;

      for(short var2 = 0; var2 < xa; ++var2) {
         short var1 = var8[(var2 << 2) + 2];
         switch (var1) {
            case 2:
               aA = var8[(var2 << 2) + 1];
               cA = var8[(var2 << 2) + 3];
               break;
            case 3:
               za = var8[(var2 << 2) + 1];
               bA = var8[(var2 << 2) + 3];
               if (sa == 52 && C.rd == 0 && C.td == 0) {
                  za = -1;
                  bA = -1;
               }
               break;
            case 68:
            case 103:
            case 104:
               ++var4;
               break;
            case 102:
               ++var3;
            default:
               va[var2] = A(var0, var2);
         }
      }

      if (var3 > 0) {
         if (ya == null || ya.length != var3) {
            ya = new byte[var3];
         }

         var3 = 0;

         for(int var16 = 0; var16 < xa; ++var16) {
            short var9 = var8[(var16 << 2) + 2];
            if (var9 == 102) {
               var9 = var8[(var16 << 2) + 1];
               ya[var3] = Z(var9);
               ++var3;
            }
         }
      }

      if (var4 > 0) {
         wa = new String[var4][];
         int var7 = 0;
         int var6 = 0;
         int var5 = 0;

         for(short var21 = 0; var21 < xa; ++var21) {
            short var11 = var8[(var21 << 2) + 2];
            if (var11 == 103) {
               wa[var7] = A((String)A(var0, var21), (Font)C.l[2], la, 0);
               var6 += wa[var7].length;
               ++var7;
            } else if (var11 == 68) {
               wa[var7] = A((String)A(var0, var21), (Font)C.l[1], la, 0);
               var5 += wa[var7].length;
               ++var7;
            } else if (var11 == 104) {
               var3 = var8[(var21 << 2) + 1];
               short var17 = var8[(var21 << 2) + 0];
               var11 = var8[(var21 << 2) + 3];
               wa[var7] = A(var3, C.l[2], la, var11, var17);
               var6 += wa[var7].length;
               ++var7;
            }
         }

         int var13 = C.l[2].getHeight();
         int var18 = var13 * var6 + C.aD[121][4] - 2;
         var13 = C.l[1].getHeight();
         var13 = var18 + var5 * (var13 + 0);
         ka = C.j - (var13 + C.aD[121][4] - 2 + 0 + C.aD[120][4]);
         if (ka < 5 + C.l[1].getHeight() + 16 + 4 + 8) {
            ka = 5 + C.l[1].getHeight() + 16 + 4 + 8;
         }

         if (sa == 2 || sa == 24 || sa >= 9 && sa <= 23 || sa >= 29 && sa <= 40) {
            ka = 5 + C.l[1].getHeight() + 16 + 4 + 8 - C.aD[122][4] + 4;
         }

         ma = C.j - ka - C.aD[120][4];
         ia = ka;
      }

      X(var0);
      ta = CA(var0);
   }

   static void FA(int var0) {
      va = null;
      wa = (String[][])null;
      xa = 0;
   }

   static void V() {
      switch (sa) {
         case 44:
            if (C.uc) {
               B((short)44);
               C.uc = false;
            }
         default:
      }
   }

   static void D(Graphics var0) {
      if (sa != -1) {
         short[] var12 = qa[sa];
         int var11 = ia;
         int var10 = 0;
         int var9 = 0;
         fA = false;
         gA = false;
         boolean var8 = false;
         hA = false;
         jA = -1;
         kA = -1;
         if (var12[2] != 52) {
            C.H(var0);
         }

         if (EA(sa)) {
            C.A(var0, 0, ka, C.i, ma);
         }

         for(int var7 = 0; var7 < xa; ++var7) {
            short var6 = var12[(var7 << 2) + 2];
            if (var6 >= 0) {
               String var5;
               if (va != null && va[var7] != null) {
                  var5 = va[var7];
               } else {
                  var5 = "null";
               }

               var0.setClip(ja, ka, la, ma);
               switch (var6) {
                  case 1:
                     A(var0);
                  case 2:
                  case 3:
                     break;
                  case 50:
                     short var19 = var12[(var7 << 2) + 1];
                     A((Graphics)var0, (String)var5, var19, 5);
                     break;
                  case 52:
                     int var17 = var12[(var7 << 2) + 1];
                     var17 = C.D(var0, var17);
                     var11 += var17;
                     break;
                  case 68:
                     String[] var30 = wa[var10];
                     ++var10;
                     int var27 = A((Graphics)null, var30, var11);
                     int var24 = var11 + var27;
                     int var16 = ka + ma;
                     if (var24 > ka && var11 < var16) {
                        var27 = A(var0, var30, var11);
                     }

                     var11 += var27;
                     break;
                  case 103:
                  case 104:
                     short var33 = var12[(var7 << 2) + 3];
                     int var22 = var12[(var7 << 2) + 1];
                     int var14 = var12[(var7 << 2) + 0];
                     if (var33 > 0 && (var33 & 1) == 1) {
                        wa[var10] = A(var22, C.l[2], la, var33, var14);
                        if (wa[var10] == null) {
                           wa[var10] = new String[1];
                           wa[var10][0] = "blubber";
                        }
                     }

                     String[] var29 = wa[var10];
                     ++var10;
                     int var26 = A((Graphics)null, (String[])var29, var11, -1);
                     var22 = var11 + var26;
                     var14 = ka + ma;
                     if (var22 > ka && var11 < var14) {
                        A((Graphics)var0, (String[])var29, var11, var33);
                        var8 = true;
                        if (hA && iA < ta) {
                           gA = true;
                           kA = var7;
                        }
                     }

                     var11 += var26;
                     break;
                  case 105:
                     short var32 = var12[(var7 << 2) + 1];
                     short var4 = var12[(var7 << 2) + 3];
                     int var3 = A((Graphics)null, var32, var11, var4);
                     int var2 = var11 + var3;
                     int var13 = ka + ma;
                     if (var2 > ka && var11 < var13) {
                        A(var0, var32, var11, var4);
                        var8 = true;
                        if (hA && iA < ta) {
                           gA = true;
                        }
                     }

                     var11 += var3;
                     break;
                  case 106:
                     int var1 = A(var0, var11);
                     var11 += var1;
                     break;
                  default:
                     boolean var31 = var7 == ta;
                     int var28;
                     if (var6 == 102) {
                        var28 = A((Graphics)null, var5, var11, var31, var9);
                     } else {
                        var28 = B((Graphics)null, var5, var11, var31, 0);
                     }

                     hA = true;
                     int var25 = var11 + var28;
                     int var20 = ka + ma;
                     if (var25 > ka && var11 < var20 || var31) {
                        if (var6 == 102) {
                           A(var0, var5, var11, var31, var9);
                        } else {
                           if (var31) {
                              var20 = 401;
                           } else {
                              var20 = 785;
                           }

                           B(var0, var5, var11, var31, var20);
                        }

                        if (var8 && var7 > ta) {
                           fA = true;
                           if (jA < 0) {
                              jA = var7;
                           }
                        }

                        hA = true;
                        iA = var7;
                     }

                     if (var6 == 102) {
                        ++var9;
                     }

                     var11 += var28;
               }
            }
         }

         B(var0);
      }
   }

   static void W() {
      if (!ua.empty()) {
         int var2 = (Integer)ua.pop();
         int var1 = (Integer)ua.pop();
         int var0 = (Integer)ua.pop();
         GA(var0);
         ta = var1;
         ia = var2;
      }

   }

   static void GA(int var0) {
      var0 = (short)var0;
      FA(sa);
      sa = var0;
      B((short)var0);
   }

   public static void X() {
      if (B((int)1)) {
         lA = D(1);
      } else {
         lA[0] = 0;
         lA[1] = 1;
         lA[2] = 0;
         lA[3] = 0;
         Y();
      }

   }

   public static void Y() {
      A(1, lA);
   }

   public static void D(int var0, int var1) {
      if (var0 >= -1 && var0 < lA.length && (var1 == 0 || var1 == 1)) {
         if (var0 == 0 && var1 == 1) {
            lA[0] = 1;
            lA[1] = 0;
         } else if (var0 == 1 && var1 == 1) {
            lA[0] = 0;
            lA[1] = 1;
         } else if (var0 == -1 && var1 == 1) {
            lA[0] = 0;
            lA[1] = 0;
         } else {
            lA[var0] = (byte)var1;
         }

      }
   }

   public static boolean HA(int var0) {
      if (var0 >= -1 && var0 < lA.length) {
         if (var0 == -1) {
            return lA[0] == 0 && lA[1] == 0;
         } else {
            return lA[var0] == 1;
         }
      } else {
         return false;
      }
   }

   public HG() {
      nA = this;
      if (mA == null) {
         mA = new C(this);
         C.k = A();
         C.l = B();
         Display.getDisplay(this).setCurrent(mA);
         C.h = new Thread(mA);
         C.h.start();
         X();
         C.YA(2);
      }

   }

   public void destroyApp(boolean var1) {
      ((MIDlet)this).notifyDestroyed();
   }

   public void pauseApp() {
      if (mA != null) {
         mA.FB();
      }

   }

   protected void startApp() {
   }

   public void commandAction(Command var1, Displayable var2) {
   }

   static {
      k = new boolean[i.length];
      l = new String[i.length][];
      n = 0;
      o = "";
      p = (String[][])null;
      q = "";
      r = (int[][])null;
      x = new String[]{".mid", ".amr", ".wav", ".mp3", ".ott", ".mmf", ".spf"};
      y = new String[]{"audio/midi", "audio/amr", "audio/x-wav", "audio/mpeg", "", "audio/mmf", ""};
      z = 0;
      ba = true;
      ca = 0;
      da = 0;
      ea = false;
      fa = -1;
      ga = false;
      ha = 0L;
      ia = 0;
      ja = 0;
      ka = 0;
      la = 0;
      ma = 0;
      na = null;
      oa = 0;
      pa = 0;
      ra = true;
      sa = -1;
      ta = 0;
      ua = new Stack();
      va = null;
      wa = (String[][])null;
      xa = 0;
      za = -1;
      aA = -1;
      bA = -1;
      cA = -1;
      dA = -1;
      eA = -1;
      fA = false;
      gA = false;
      hA = false;
      iA = 0;
      jA = -1;
      kA = -1;
      lA = new byte[4];
      mA = null;
      nA = null;
   }
}
