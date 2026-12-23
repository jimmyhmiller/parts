// bench/drops.parts, written in C as one would. It prints what comes of it, which must be what the other gives.
#include <math.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <time.h>

typedef struct { float x, y; } Point;
typedef struct { Point at; float speed; } Drop;
static Drop *drops;
static int64_t score, dice = 88172645463325252;
static float basket = 400;
static int held_left = 0, held_right = 1;

static float roll(void) {
  dice ^= (int64_t)((uint64_t)dice << 13);
  dice ^= (int64_t)((uint64_t)dice >> 7);
  dice ^= (int64_t)((uint64_t)dice << 17);
  return (float)(dice & 16777215) / 16777216.0f;
}
static float between(float low, float high) { return low + roll() * (high - low); }
static int caught(const Drop *d) { return d->at.y > 370.0f && fabsf(d->at.x - basket) < 50.0f; }
static void frame(void) {
  if (held_left) basket -= 6.0f;
  if (held_right) basket += 6.0f;
  if (basket > 640.0f) basket = 0;
  for (int64_t i = 0; i < ROWS; i++) {
    Drop *d = &drops[i];
    d->at.y += d->speed;
    if (d->at.y > 400.0f) d->at = (Point){between(0, 640), 0};
    if (caught(d)) { score++; d->at = (Point){between(0, 640), 0}; }
  }
}
static int by_size(const void *a, const void *b) { double x = *(const double *)a, y = *(const double *)b; return (x > y) - (x < y); }
int main(int argc, char **argv) {
  int frames = argc > 1 ? atoi(argv[1]) : 100;
  double *took = malloc(sizeof(double) * (size_t)frames), across = 0, along = 0;
  drops = malloc(sizeof(Drop) * ROWS);
  for (int64_t i = 0; i < ROWS; i++) { float x = between(0, 640), y = between(-400, 400), speed = between(1, 5); drops[i] = (Drop){{x, y}, speed}; }
  for (int f = 0; f < frames; f++) {
    struct timespec a, b;
    clock_gettime(CLOCK_MONOTONIC, &a);
    for (int64_t k = 0; k < TIMES; k++) frame();
    across = along = 0;
    for (int64_t i = 0; i < ROWS; i++) across += (double)drops[i].at.x;
    for (int64_t i = 0; i < ROWS; i++) along += (double)drops[i].at.y;
    clock_gettime(CLOCK_MONOTONIC, &b);
    took[f] = (double)(b.tv_sec - a.tv_sec) * 1e6 + (double)(b.tv_nsec - a.tv_nsec) / 1e3;
  }
  qsort(took, (size_t)frames, sizeof(double), by_size);
  printf("%d frames: half within %.1f us, the quickest %.1f\n", frames, took[frames / 2], took[0]);
  printf("score = %lld\nbasket = %g\nacross = %.3f\nalong = %.3f\n", (long long)score, (double)basket, across, along);
}
