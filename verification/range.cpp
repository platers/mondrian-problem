// Verifier for a consecutive range of Pegg's inequality. C++20, assertions
// required. Candidate counts use a heuristic. All certificate tests are integer
// only. For a complete run use ./range 13500 3900000. A nonzero exit is a miss.
// Returned dimensions may be rotated to restore the axis order of a parent.
// A failed search is never used to exclude a tiling.
#ifdef NDEBUG
#error Assertions must be enabled
#endif
#include <algorithm>
#include <cassert>
#include <cmath>
#include <cstdint>
#include <cstdio>
#include <cstdlib>
using namespace std;
using ll = int64_t;
constexpr int Q = 1 << 16;
constexpr ll P = 1000000000;
ll mul(ll a, ll b) { return (a * b + P - 1) / P; }
// Return an upper bound for P times log(n). See the error proof in Pegg.pdf.
ll log_upper(int n) {
  int p = 1;
  ll a = 0;
  while (2 * p <= n) {
    p *= 2;
    a += 693147181;
  }
  ll z = (P * (n - p) + n + p - 1) / (n + p), f = z;
  for (int j = 1; j <= 21; j += 2) {
    a += (2 * f + j - 1) / j;
    f = mul(mul(f, z), z);
  }
  return a + 1;
}
ll A, B;
int n, D, K, limit, calls;
int X[10000], Y[10000], linkage[10000], head[8000001], pos;
struct Cache {
  uint64_t val[Q];
  int age[Q], c;
  void clear() { c++; }
  unsigned hash(uint64_t a) { return (a * 11400714819323198485ULL) >> 48; }
  bool has(uint64_t a) {
    unsigned h = hash(a);
    return age[h] == c && val[h] == a;
  }
  void add(uint64_t a) {
    unsigned h = hash(a);
    val[h] = a;
    age[h] = c;
  }
} failed;
// Each short side indexes a stack of all long sides used with it.
void undo(int h) {
  while (pos > h) {
    head[X[pos]] = linkage[pos];
    pos--;
  }
}
bool tile(int w, int h) {
  assert(w > 0 && h > 0 && w <= n && h <= n && pos < K);
  ll a = 1LL * w * h;
  assert(A <= a && a <= B);
  int u = min(w, h), v = max(w, h);
  for (int i = head[u]; i; i = linkage[i])
    if (Y[i] == v)
      return false;
  pos++;
  X[pos] = u;
  Y[pos] = v;
  linkage[pos] = head[u];
  head[u] = pos;
  return true;
}
// Success appends a tiling. Failure leaves the prefix intact.
bool cut(int w, int h, int s) {
  if (++calls > limit)
    return false;
  if (s == 1)
    return tile(w, h);
  int old = pos;
  if (s == 2) {
    for (int i = 0; i < 2; i++) {
      int u = i ? h : w, v = i ? w : h;
      for (int a = (u - 1) / 2; 1LL * a * v >= A && 1LL * (u - a) * v <= B;
           a--) {
        if (tile(a, v) && tile(u - a, v))
          return true;
        undo(old);
      }
    }
    return false;
  }
  uint64_t key = (uint64_t(min(w, h)) << 32) + max(w, h);
  if (failed.has(key))
    return false;
  ll total = 1LL * w * h;
  for (int i = 0; i < 2; i++) {
    int u = i ? min(w, h) : max(w, h), v = i ? max(w, h) : min(w, h);
    for (int j = 0; j < s / 2; j++) {
      int r = 1 + (s * 39 / 100 + j) % (s / 2);
      if (1LL * v * v > 32 * r * B && s >= 20)
        continue;
      ll lo = (max(r * A, total - (s - r) * B) + v - 1) / v;
      ll hi = min(r * B, total - (s - r) * A) / v;
      if (lo > hi)
        continue;
      int goal = (1LL * u * r + s / 2) / s;
      for (int d = 0; d <= 2 * (hi - lo + 1); d++) {
        int a = goal + (d % 2 == 0 ? d / 2 : -(d + 1) / 2);
        if (a < lo || a > hi)
          continue;
        assert(a > 0 && a < u);
        if (cut(a, v, r) && cut(u - a, v, s - r))
          return true;
        undo(old);
        if (calls > limit)
          return false;
      }
    }
  }
  failed.add(key);
  return false;
}
bool solve(int x) {
  n = x;
  ll l = log_upper(n);
  D = int((P * n - 1) / l);
  int base = min(int(((l / 1000) * (l / 1000) / 1000 * 10 + P / 2) / P),
                 int(.83 * pow(n, 2. / 3.) + .5));
  for (int j = 0; j < 80; j++) {
    K = base + (j % 2 ? -(j + 1) / 2 : j / 2);
    assert(K > 2 && K < 9999);
    calls = 0;
    limit = K * (j < 5 ? 40 : 130);
    int off = j < 12 ? 50 : (j % 2 ? 46 : 54);
    A = (100LL * n * n - 1LL * D * off * K + 50 * K) / (100 * K);
    B = A + D;
    assert(A > 0 && D * l < P * n);
    failed.clear();
    undo(0);
    if (cut(n, n, K)) {
      assert(pos == K);
      return true;
    }
  }
  return false;
}
int main(int argc, char **argv) {
  assert(argc == 3);
  int lo = atoi(argv[1]), hi = atoi(argv[2]);
  assert(lo >= 13500 && lo <= hi && hi <= 3900000);
  ll count = 0;
  int missing = 0;
  for (int i = lo; i <= hi; i++) {
    if (!solve(i)) {
      printf("%d\n", i);
      fflush(stdout);
      missing++;
    } else
      count += K;
    if (i % 100000 == 0)
      fprintf(stderr, "reached %d\n", i);
  }
  fprintf(stderr, "interval %d-%d, missing %d, tiles %lld\n", lo, hi, missing,
          (long long)count);
  return missing > 0;
}
