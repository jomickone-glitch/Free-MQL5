//+------------------------------------------------------------------+
//| QNE_Surface3D.mqh                                                 |
//| Software 3D surface renderer for QNE force widgets.               |
//| Draws into an existing CCanvas. Standard library only: no DLL,    |
//| no web, no files, no GPU needed. Camera, view modes, quality.     |
//| The surface is an illustrative model; the marker and the trail    |
//| are the real readings of the indicator.                           |
//+------------------------------------------------------------------+
#property strict
#ifndef QNE_SURFACE3D_MQH
#define QNE_SURFACE3D_MQH
#include <Canvas\Canvas.mqh>

#define QS_N     37          // vertices per side (36 cells: divisible by 2 and 3)
#define QS_TRAIL 40

class CQneSurface3D
  {
private:
   double   m_zn[QS_N * QS_N];
   uint     m_pal[256];
   double   m_ax, m_ay;                      // placeholders for axis labels sizing
   int      m_ox, m_oy, m_w, m_h;
   double   m_scale;
   double   m_mu, m_mv, m_mz;
   double   m_tu[QS_TRAIL], m_tv[QS_TRAIL], m_tz[QS_TRAIL];
   int      m_nt;
   void     Project(const double X, const double Y, const double Z, double &sx, double &sy, double &dp)
     {
      double c = MathCos(az), s = MathSin(az);
      double x1 = X * c - Y * s, y1 = X * s + Y * c;
      double ce = MathCos(el), se = MathSin(el);
      sx = m_ox + m_w * 0.5 + panx + m_scale * x1;
      sy = m_oy + m_h * 0.54 + pany - m_scale * (Z * ce + y1 * se);
      dp = y1 * ce - Z * se;
     }
   static uint Shade(const uint col, const double f)
     {
      int r = (int)(((col >> 16) & 0xFF) * f), g = (int)(((col >> 8) & 0xFF) * f), b = (int)((col & 0xFF) * f);
      r = MathMin(255, r); g = MathMin(255, g); b = MathMin(255, b);
      return 0xFF000000 | ((uint)r << 16) | ((uint)g << 8) | (uint)b;
     }
public:
   //--- camera and view state (public so the widget can drive and persist it)
   double   az, el, zoom, panx, pany;
   int      mode;          // 0 wireframe, 1 solid, 2 hybrid
   int      stride;        // 1 high/medium, 2 low
   bool     show_trail, show_marker, show_axes;
   int      trail_len;
   string   lab_x, lab_y;
   CQneSurface3D() : m_nt(0), m_mu(0), m_mv(0), m_mz(0.5)
     {
      ResetCamera(); mode = 2; stride = 1; show_trail = true; show_marker = true; show_axes = false; trail_len = QS_TRAIL;
      lab_x = "X"; lab_y = "Y";
     }
   void Proj(const double X, const double Y, const double Z, int &sx, int &sy) { double a, b, d; Project(X, Y, Z, a, b, d); sx = (int)a; sy = (int)b; }
   void ResetCamera() { az = 0.785; el = 0.50; zoom = 1.0; panx = 0.0; pany = 0.0; }
   void View(const int v)    // 0 perspective, 1 top, 2 front, 3 side, 4 isometric
     {
      panx = 0.0; pany = 0.0;
      if(v == 0) { az = 0.785; el = 0.50; }
      else if(v == 1) { az = 0.785; el = 1.50; }
      else if(v == 2) { az = 0.0;   el = 0.10; }
      else if(v == 3) { az = 1.571; el = 0.10; }
      else            { az = 0.785; el = 0.615; }
     }
   void Rotate(const double daz, const double del) { az += daz; el = MathMin(1.50, MathMax(0.05, el + del)); }
   void Zoom(const double f) { zoom = MathMin(3.5, MathMax(0.35, zoom * f)); }
   void Pan(const double dx, const double dy) { panx = MathMin(4000.0, MathMax(-4000.0, panx + dx)); pany = MathMin(4000.0, MathMax(-4000.0, pany + dy)); }   // FIX1 m7
   void SetPalette(const double &pos[], const uint &col[], const int n)
     {
      for(int k = 0; k < 256; k++)
        {
         double t = k / 255.0; int a = 0;
         while(a < n - 2 && t > pos[a + 1]) a++;
         double u = (pos[a + 1] > pos[a]) ? (t - pos[a]) / (pos[a + 1] - pos[a]) : 0.0;
         u = MathMin(1.0, MathMax(0.0, u));
         int r0 = (int)((col[a] >> 16) & 0xFF), g0 = (int)((col[a] >> 8) & 0xFF), b0 = (int)(col[a] & 0xFF);
         int r1 = (int)((col[a + 1] >> 16) & 0xFF), g1 = (int)((col[a + 1] >> 8) & 0xFF), b1 = (int)(col[a + 1] & 0xFF);
         m_pal[k] = 0xFF000000 | ((uint)(int)(r0 + (r1 - r0) * u) << 16) | ((uint)(int)(g0 + (g1 - g0) * u) << 8) | (uint)(int)(b0 + (b1 - b0) * u);
        }
     }
   void SetSurface(const double &z[], const double lo, const double hi)
     {
      for(int k = 0; k < QS_N * QS_N; k++)
         m_zn[k] = MathIsValidNumber(z[k]) ? MathMin(1.0, MathMax(0.0, (z[k] - lo) / (hi - lo + 1e-12))) : 0.0;   // FIX1 m6
     }
   double NormZ(const double raw, const double lo, const double hi) { return(MathMin(1.0, MathMax(0.0, (raw - lo) / (hi - lo + 1e-12)))); }
   void SetMarker(const double u, const double v, const double zn) { m_mu = u; m_mv = v; m_mz = zn; }
   void SetTrail(const double &u[], const double &v[], const double &zn[], const int n)
     {
      m_nt = MathMin(n, QS_TRAIL);
      for(int k = 0; k < m_nt; k++) { m_tu[k] = u[k]; m_tv[k] = v[k]; m_tz[k] = zn[k]; }
     }
   void Draw(CCanvas &cv, const int ox, const int oy, const int w, const int h)
     {
      m_ox = ox; m_oy = oy; m_w = w; m_h = h; m_scale = MathMin(w, h) * 0.30 * zoom;
      double px[4], py[4], dd;
      double fx[4] = {-1, 1, 1, -1}, fy[4] = {-1, -1, 1, 1};
      for(int k = 0; k < 4; k++) Project(fx[k], fy[k], -0.55, px[k], py[k], dd);
      for(int k = 0; k < 4; k++) cv.LineAA((int)px[k], (int)py[k], (int)px[(k + 1) % 4], (int)py[(k + 1) % 4], 0xFF1E3A46);
      int S = stride, nc = (QS_N - 1) / S;
      int ncell = nc * nc;
      double keys[]; ArrayResize(keys, ncell);
      for(int a = 0; a < nc; a++)
         for(int b = 0; b < nc; b++)
           {
            int i = a * S, j = b * S;
            double X = ((i + 0.5 * S) / (QS_N - 1)) * 2.0 - 1.0, Y = ((j + 0.5 * S) / (QS_N - 1)) * 2.0 - 1.0;
            double Z = (m_zn[i * QS_N + j] + m_zn[(i + S) * QS_N + j] + m_zn[i * QS_N + j + S] + m_zn[(i + S) * QS_N + j + S]) * 0.25 - 0.5;
            double sx, sy, dp; Project(X, Y, Z, sx, sy, dp);
            keys[a * nc + b] = MathFloor((dp + 10.0) * 1000000.0) * 4096.0 + (a * nc + b);
           }
      ArraySort(keys);
      for(int q = ncell - 1; q >= 0; q--)
        {
         int id = (int)MathMod(keys[q], 4096.0);
         int a = id / nc, b = id % nc, i = a * S, j = b * S;
         int xs[4], ys[4]; double sx, sy, dp, zc = 0.0;
         int ci[4] = {i, i + S, i + S, i}, cj[4] = {j, j, j + S, j + S};
         for(int k = 0; k < 4; k++)
           {
            double X = (double)ci[k] / (QS_N - 1) * 2.0 - 1.0, Y = (double)cj[k] / (QS_N - 1) * 2.0 - 1.0;
            double zz = m_zn[ci[k] * QS_N + cj[k]]; zc += zz;
            Project(X, Y, zz - 0.5, sx, sy, dp);
            xs[k] = (int)sx; ys[k] = (int)sy;
           }
         zc *= 0.25;
         double dzx = (m_zn[(i + S) * QS_N + j] - m_zn[i * QS_N + j]) * (QS_N - 1) * 0.5 / S;
         double dzy = (m_zn[i * QS_N + j + S] - m_zn[i * QS_N + j]) * (QS_N - 1) * 0.5 / S;
         double nl = MathSqrt(dzx * dzx + dzy * dzy + 1.0);
         double f = MathMin(1.15, MathMax(0.45, 0.55 + 0.6 * (-dzx * 0.35 - dzy * 0.45 + 0.8) / nl));
         uint base = m_pal[(int)(zc * 255.0)];
         if(mode != 0)
           {
            uint col = Shade(base, f);
            cv.FillTriangle(xs[0], ys[0], xs[1], ys[1], xs[2], ys[2], col);
            cv.FillTriangle(xs[0], ys[0], xs[2], ys[2], xs[3], ys[3], col);
           }
         if(mode != 1)
           {
            uint ed = Shade(base, mode == 0 ? 1.1 : f * 1.35);
            cv.LineAA(xs[0], ys[0], xs[1], ys[1], ed);
            cv.LineAA(xs[0], ys[0], xs[3], ys[3], ed);
           }
        }
      if(show_axes)
        {
         double ax, ay, bx, by, d2;
         Project(-1.0, 0.0, -0.55, ax, ay, d2); Project(1.0, 0.0, -0.55, bx, by, d2);
         cv.LineAA((int)ax, (int)ay, (int)bx, (int)by, 0xFF4FC3E0);
         cv.FontSet("Arial", 10, FW_NORMAL); cv.TextOut((int)bx, (int)by, lab_x + " ", 0xFF4FC3E0);
         Project(0.0, -1.0, -0.55, ax, ay, d2); Project(0.0, 1.0, -0.55, bx, by, d2);
         cv.LineAA((int)ax, (int)ay, (int)bx, (int)by, 0xFFFFB300);
         cv.TextOut((int)bx, (int)by, lab_y + " ", 0xFFFFB300);
        }
      if(show_trail)
        {
         int n0 = MathMax(0, m_nt - trail_len);
         for(int k = n0 + 1; k < m_nt; k++)
           {
            double a0x, a0y, a1x, a1y, d2;
            Project(m_tu[k - 1], m_tv[k - 1], m_tz[k - 1] - 0.48, a0x, a0y, d2);
            Project(m_tu[k], m_tv[k], m_tz[k] - 0.48, a1x, a1y, d2);
            int al = 70 + (int)(185.0 * (k - n0) / MathMax(1, m_nt - n0));
            uint c = ((uint)al << 24) | 0x00FFFFFF;
            cv.LineAA((int)a0x, (int)a0y, (int)a1x, (int)a1y, c);
            cv.LineAA((int)a0x + 1, (int)a0y, (int)a1x + 1, (int)a1y, c);
           }
        }
      if(show_marker)
        {
         double sx, sy, dp, fx2, fy2;
         Project(m_mu, m_mv, m_mz - 0.5, sx, sy, dp);
         Project(m_mu, m_mv, -0.55, fx2, fy2, dp);
         cv.LineAA((int)sx, (int)sy, (int)fx2, (int)fy2, 0xAAFFFFFF);
         cv.FillCircle((int)sx, (int)sy, 9, 0x66FFFFFF);
         cv.FillCircle((int)sx, (int)sy, 5, 0xFFFFFFFF);
         cv.CircleAA((int)sx, (int)sy, 11, 0xFF00E5FF);
        }
     }
  };
#endif
