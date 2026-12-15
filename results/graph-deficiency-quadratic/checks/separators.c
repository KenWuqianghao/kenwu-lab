/* Table nu_k(H) = min over |S|=k of the maximum matching of the cut (S, V-S), for k <= n/2, by separators:
 * nu_k is the smallest |C| such that V-C = X u Y with no edge between X and Y, |X| <= k and |Y| <= n-k (Koenig).
 * stdin: "n m" and m edges (0-based, n <= 62). Argument: cmax. Sets C with |C| <= cmax are enumerated.
 * An entry "cmax+1" means "at least cmax+1". */
#include <stdio.h>
#include <stdlib.h>
typedef unsigned long long U;
int main(int argc, char **argv) {
  int n, m, cmax = atoi(argv[1]), nu[64];
  U adj[64] = {0};
  if (argc != 2 || scanf("%d %d", &n, &m) != 2 || n > 62) return 2;
  for (int i = 0; i < m; i++) {
    int a, b;
    if (scanf("%d %d", &a, &b) != 2 || a == b || (adj[a] >> b & 1)) return 2;
    adj[a] |= 1ULL << b; adj[b] |= 1ULL << a;
  }
  for (int k = 0; k <= n; k++) nu[k] = k ? cmax + 1 : 0;
  U full = (1ULL << n) - 1;
  for (int c = cmax; c >= 1; c--)
    for (U C = (1ULL << c) - 1; C <= full;) {
      U rest = full & ~C, sums = 1; /* bit x of sums: some union X of components of H-C has x vertices */
      while (rest) {
        U comp = rest & -rest, front = comp;
        while (front) {
          U next = 0;
          for (U x = front; x; x &= x - 1) next |= adj[__builtin_ctzll(x)];
          front = next & rest & ~comp; comp |= front;
        }
        rest &= ~comp; sums |= sums << __builtin_popcountll(comp);
      }
      for (int k = 1; k <= n / 2; k++) { /* X with k-c <= |X| <= k */
        int lo = k > c ? k - c : 0;
        if (sums >> lo & ((1ULL << (k - lo + 1)) - 1)) if (nu[k] > c) nu[k] = c;
      }
      U a = C & -C, r = C + a; C = (((r ^ C) >> 2) / a) | r;
    }
  for (int k = 1; k <= n / 2; k++) printf("%d%c", nu[k], k == n / 2 ? '\n' : ' ');
  return 0;
}
