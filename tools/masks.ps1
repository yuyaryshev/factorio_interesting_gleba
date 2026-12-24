# Branch IDs and palette are authored here. The masks contain only palette
# swatches at discrete strengths, restricted to opaque areas of the game art.
param([Parameter(Mandatory)][string]$Data)
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing
Add-Type -ReferencedAssemblies System.Drawing -TypeDefinition @'
using System;
using System.Drawing;
using System.Drawing.Imaging;
public class MineralCanopy {
  // Each point identifies a branch tip in a 640x560 variation, followed by ore index.
  static int[][] tips = {
    new[]{110,247,1, 140,195,1, 180,150,0, 196,215,0, 260,190,2, 220,283,3},
    new[]{135,231,1, 151,153,1, 200,131,0, 258,167,2, 197,238,3, 262,242,3},
    new[]{45,239,2, 102,249,3, 127,114,1, 202,146,0, 80,176,2},
    new[]{54,229,1, 133,251,3, 155,136,0, 213,88,2, 213,193,2},
    new[]{81,119,1, 42,212,1, 77,175,1, 160,177,0, 194,174,0, 264,221,2, 235,267,2, 145,248,3, 187,237,3},
    new[]{113,109,2, 180,115,1, 120,192,2, 186,242,0, 255,237,3, 275,175,3},
    new[]{100,196,1, 166,97,0, 209,155,0, 248,201,3, 164,252,2, 249,276,3},
    new[]{84,224,2, 127,166,2, 177,200,0, 160,272,3, 264,249,1}
  };
  static int[] ores={0x759ac3,0xff5e0d,0xe4a52e,0x252433};
  static int[] knots={325,296,289,295,292,322,312,325};
  public static void Paint(string file,string target) {
    using(var input=new Bitmap(file))
    using(var output=new Bitmap(input.Width,input.Height)) {
      for(int v=0;v<8;v++) {
        int[] t=tips[v];
        for(int y=0;y<400;y++) for(int x=0;x<360;x++) {
          int X=x+640*(v%4), Y=y+560*(v/4);
          Color at=input.GetPixel(X,Y);
          if(at.A<255) continue;
          bool wood=file.EndsWith("trunk.png");
          if(wood && y>=knots[v]) continue;
          double best=1e6; int pigment=0;
          double u=x+5*Math.Sin(y*.17)+3*Math.Cos((x+y)*.43);
          double w=y+6*Math.Sin(x*.14)+2*Math.Sin(y*.57);
          for(int p=0;p<t.Length;p+=3){
            double d=Math.Pow(u-t[p],2)+Math.Pow(w-t[p+1],2);
            if(d<best){best=d;pigment=t[p+2];}
          }
          int band=Math.Min(6,(at.R+at.G+at.B)/76);
          Color ore=Color.FromArgb(ores[pigment]);
          double lit=pigment==3 ? 0.42+band*.19 : 0.09+band*.15;
          int alpha=pigment==3 ? 164 : 180;
          if(wood) alpha=(int)(alpha*Math.Min(0.76,(knots[v]-y)/65.0));
          output.SetPixel(X,Y,Color.FromArgb(alpha,(int)(ore.R*lit),(int)(ore.G*lit),(int)(ore.B*lit)));
        }
      }
      output.Save(target,ImageFormat.Png);
    }
  }
}
'@
$dir = New-Item -ItemType Directory -Force "$PSScriptRoot/../mod/graphics"
[MineralCanopy]::Paint("$Data/space-age/graphics/entity/plant/planted-tree/planted-tree-trunk.png", "$($dir.FullName)/bough.png")
foreach ($suffix in @('', '-2', '-3')) {
    [MineralCanopy]::Paint("$Data/space-age/graphics/entity/plant/planted-tree/planted-tree-harvest$suffix.png", "$($dir.FullName)/branch$suffix.png")
}
