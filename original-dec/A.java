public class A extends Thread {
   C a;
   int b = -1;
   int c = 0;

   public A(C var1, int var2) {
      this.a = var1;
      this.b = var2;
      ((Thread)this).start();
   }

   public void run() {
      this.a.BB(this.b);
      this.c = 100;
   }
}
