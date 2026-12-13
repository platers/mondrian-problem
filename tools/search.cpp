// Research search for Pegg's ceiling on sides 3 through 3000.
// Input one or more sides on stdin. Output side, then x y w h for each box.
// Only successes are emitted. A miss has no mathematical meaning.
// The remaining region is a rectangle, possibly with a corner removed.
// Inspired by Oleg567's at-most-hexagon approach on Math Stack Exchange.
// Verification of the stored certificates is independent of this program.
#include <algorithm>
#include <chrono>
#include <cmath>
#include <cstdio>
#include <cstdlib>
#include <iostream>
#include <unordered_set>
#include <vector>
using namespace std;
struct Box {
  int x, y, w, h;
};
// Local origin, axis signs, enclosing dimensions, missing-corner dimensions.
struct L {
  int x, y, s, t, w, h, a, b;
  L transpose() const { return {y, x, t, s, h, w, b, a}; }
};
using ll = long long;
int n, k, D, A, B;
ll budget, attempts;
vector<Box> ans;

vector<int> used;
unordered_set<unsigned long long> failed;

int mark(int w, int h) { return min(w, h) * (n + 1) + max(w, h); }
bool rec(L st, int r);
bool put(int u, int v, int w, int h, const L &f, L g, bool tr, int r) {
  int id = mark(w, h);
  if (used[id])
    return false;
  used[id] = 1;
  if (r == 1 || rec(tr ? g.transpose() : g, r - 1)) {
    Box z = {f.x + f.s * u - (f.s < 0 ? w : 0),
             f.y + f.t * v - (f.t < 0 ? h : 0), w, h};
    ans.push_back(tr ? Box{z.y, z.x, h, w} : z);
    return true;
  }
  used[id] = 0;
  return false;
}
bool rec(L st, int r) {
  if (++attempts > budget)
    return false;
  auto [x, y, s, t, w, h, a, b] = st;
  if (w == a) {
    h -= b;
    a = b = 0;
  }
  if (h == b) {
    w -= a;
    a = b = 0;
  }
  if (!a || !b)
    a = b = 0;
  int total = w * h - a * b;
  if (total < r * A || total > r * B || w <= 0 || h <= 0)
    return false;
  st = {x, y, s, t, w, h, a, b};
  if (r == 1)
    return !a && put(0, 0, w, h, st, st, false, r);
  int minA = max(A, total - (r - 1) * B), maxA = min(B, total - (r - 1) * A);
  if (w < h || (w == h && a < b))
    swap(w, h), swap(a, b);
  unsigned long long key =
      ((((ll)w * (n + 1) + h) * (n + 1) + a) * (n + 1) + b);
  // Heuristic memoization ignores shapes already used, so it can miss
  // solutions.
  if (failed.count(key))
    return false;
  for (int i = 0; i < (st.w == st.h && st.a == st.b ? 1 : 2); i++) {
    L f = i ? st.transpose() : st;
    auto [x, y, s, t, w, h, a, b] = f;
    if (a) {
      for (int z = (minA + w - a - 1) / (w - a), end = min(h, maxA / (w - a));
           z <= end; z++) {
        L g = z <= b ? L{x, y, s, t, w, h - z, a, b - z}
                     : L{x + s * w, y, -s, t, w, h - b, w - a, z - b};
        if (put(0, h - z, w - a, z, f, g, i, r))
          return true;
      }
      for (int z = (minA + b - 1) / b, end = min(w - a - 1, maxA / b); z <= end;
           z++)
        if (put(w - a - z, h - b, z, b, f, {x, y, s, t, w, h, a + z, b}, i, r))
          return true;
    }
    for (int z = (minA + w - 1) / w, end = min(h - b, maxA / w); z <= end; z++)
      if (put(0, 0, w, z, f, {x, y + t * z, s, t, w, h - z, a, b}, i, r))
        return true;
    if (attempts > budget)
      return false;
  }
  if (!a) {
    auto [x, y, s, t, w, h, a, b] = st;
    for (int v = 1; v < w; v++) {
      for (int z = (minA + v - 1) / v, end = min(h - 1, maxA / v); z <= end;
           z++)
        if (put(w - v, h - z, v, z, st, {x, y, s, t, w, h, v, z}, false, r))
          return true;
      if (attempts > budget)
        return false;
    }
  }
  failed.insert(key);
  return false;
}
bool solve(int N, ll cap, bool first) {
  n = N;
  D = ceil(n / log(double(n))) + 3;
  used.assign((n + 1) * (n + 1), false);
  ans.clear();
  attempts = 0;
  int K = round(pow(n, 2. / 3.) * (first ? .87 : .75));
  for (int z = 0; z < (first ? 2 * K + 10 : 1.28 * K + 2); z++) {
    k = K + (z % 2 ? -(z + 1) / 2 : z / 2);
    if (k < 2)
      continue;
    for (int t : first ? vector<int>{50, 40, 60, 30, 70, 20, 80, 10, 90, 0, 100}
                       : vector<int>{50, 45, 55, 40, 60, 35, 65, 30, 70, 25, 75,
                                     20, 80, 15, 85}) {
      int target = round(n * n / double(k) - D * t * .01);
      if (target < 1)
        continue;
      A = target;
      B = A + D;
      budget = attempts + cap;
      failed.clear();
      if (rec({0, 0, 1, 1, n, n, 0, 0}, k))
        return true;
    }
  }
  return false;
}
int main() {
  int x;
  while (cin >> x) {
    auto st = chrono::steady_clock::now();
    if (x < 3 || x > 3000) {
      cerr << "Side out of range" << endl;
      return 2;
    }
    bool ok = (x <= 1100 && solve(x, 4000, true)) ||
              solve(x, x <= 1100 ? 65000 : 100000, false);
    double t =
        chrono::duration<double>(chrono::steady_clock::now() - st).count();
    cerr << x << " " << ok << " " << k << " " << attempts << " " << t << endl;
    if (ok) {
      cout << x;
      for (auto z : ans)
        cout << " " << z.x << " " << z.y << " " << z.w << " " << z.h;
      cout << endl;
    }
  }
}
