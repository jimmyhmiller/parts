// bench/guards.parts, written in C as one would: the yardstick for how fast the language is.
// It prints what comes of it, which must be what the other one gives.
#include <math.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <time.h>

typedef struct { float x, y; } Point;
typedef struct { Point at, size; } Wall;
enum { PATROLLING, SUSPICIOUS, CHASING };
typedef struct { Point at; float facing, sight; int64_t beat, next; int64_t state; double since; Point place; } Guard;
typedef struct { Point at; int sneaking; } Player;

#define GUARDS 100000
static Guard *guards;
static const Wall walls[] = {{{120, 60}, {16, 220}}, {{120, 60}, {150, 16}}, {{250, 170}, {16, 170}},
                             {{360, 40}, {16, 150}}, {{360, 260}, {170, 16}}, {{470, 100}, {16, 90}}};
static int64_t wall_count = 6;
static double now;
static float passed;
static Player player;

static Point add(Point a, Point b) { return (Point){a.x + b.x, a.y + b.y}; }
static Point sub(Point a, Point b) { return (Point){a.x - b.x, a.y - b.y}; }
static Point times(Point a, float f) { return (Point){a.x * f, a.y * f}; }
static float length(Point a) { return sqrtf(a.x * a.x + a.y * a.y); }
static float distance(Point a, Point b) { return length(sub(a, b)); }
static float angle_of(Point p) { return atan2f(p.y, p.x); }
static Point direction(float a) { return (Point){cosf(a), sinf(a)}; }
static float turn(float from, float to) {
  float x = to - from + 3.1415927f;
  return x - 6.2831855f * floorf(x / 6.2831855f) - 3.1415927f;
}
static Point toward(Point from, Point to, float far) {
  Point way = sub(to, from);
  float len = length(way);
  return len <= far ? to : add(from, times(way, far / len));
}
static int inside(Point p, const Wall *w, float margin) {
  return p.x > w->at.x - margin && p.x < w->at.x + w->size.x + margin && p.y > w->at.y - margin && p.y < w->at.y + w->size.y + margin;
}
static int is_free(Point p, float margin) {
  if (!(p.x > margin && p.x < 640.0f - margin && p.y > margin && p.y < 400.0f - margin)) return 0;
  for (int64_t i = 0; i < wall_count; i++) if (inside(p, &walls[i], margin)) return 0;
  return 1;
}
static Point walk(Point from, Point by, float margin) {
  Point both = add(from, by), across = {both.x, from.y}, along = {from.x, both.y};
  return is_free(both, margin) ? both : is_free(across, margin) ? across : is_free(along, margin) ? along : from;
}
static int clear_line(Point from, Point to) {
  for (int64_t i = 1; i < 12; i++) {
    Point p = add(from, times(sub(to, from), (float)i / 12.0f));
    for (int64_t j = 0; j < wall_count; j++) if (inside(p, &walls[j], 0.0f)) return 0;
  }
  return 1;
}
static Point stop(int64_t beat, int64_t n) {
  switch (beat) {
  case 0: return n == 0 ? (Point){60, 40} : n == 1 ? (Point){330, 30} : n == 2 ? (Point){310, 130} : (Point){330, 30};
  case 1: return n == 0 ? (Point){310, 220} : n == 1 ? (Point){310, 370} : n == 2 ? (Point){200, 370} : (Point){310, 370};
  default: return n == 0 ? (Point){560, 220} : n == 1 ? (Point){420, 220} : n == 2 ? (Point){420, 60} : (Point){420, 220};
  }
}
static int can_see(const Guard *g, const Player *p) {
  Point away = sub(p->at, g->at);
  float len = length(away);
  if (!(len < (p->sneaking ? g->sight * 0.7f : g->sight))) return 0;
  if (fabsf(turn(g->facing, angle_of(away))) < 0.6f) return clear_line(g->at, p->at);
  return len < 14.0f;
}
static void become(Guard *g, int state, Point place) { g->state = state; g->since = now; g->place = place; }
static void step(Guard *g) {
  switch (g->state) {
  case PATROLLING:
    g->facing += turn(g->facing, angle_of(sub(stop(g->beat, g->next), g->at))) * fminf(1.0f, 5.0f * passed);
    g->at = toward(g->at, stop(g->beat, g->next), 45.0f * passed);
    if (distance(g->at, stop(g->beat, g->next)) < 1.0f) g->next = (g->next + 1) % 4;
    break;
  case SUSPICIOUS:
    g->facing += turn(g->facing, angle_of(sub(g->place, g->at))) * fminf(1.0f, 4.0f * passed);
    if (now - g->since >= 2.0) become(g, PATROLLING, (Point){0, 0});
    break;
  case CHASING:
    g->facing += turn(g->facing, angle_of(sub(g->place, g->at))) * fminf(1.0f, 8.0f * passed);
    g->at = walk(g->at, times(direction(angle_of(sub(g->place, g->at))), fminf(distance(g->place, g->at), 85.0f * passed)), 8.0f);
    if (now - g->since >= 1.5) become(g, SUSPICIOUS, g->place);
    break;
  }
}
static void play(void) {
  player.at = (Point){320.0f + 200.0f * cosf((float)now), 200.0f + 150.0f * sinf((float)now)};
  for (int64_t i = 0; i < GUARDS; i++) if (can_see(&guards[i], &player)) become(&guards[i], CHASING, player.at);
  for (int64_t i = 0; i < GUARDS; i++) step(&guards[i]);
}
static int by_size(const void *a, const void *b) { double x = *(const double *)a, y = *(const double *)b; return (x > y) - (x < y); }
int main(int argc, char **argv) {
  int frames = argc > 1 ? atoi(argv[1]) : 300;
  double *took = malloc(sizeof(double) * (size_t)frames);
  guards = malloc(sizeof(Guard) * GUARDS);
  for (int64_t i = 0; i < GUARDS; i++)
    guards[i] = (Guard){stop(i % 3, i % 4), 0.001f * (float)(i % 6000), 110.0f, i % 3, (i + 1) % 4, PATROLLING, 0.0, {0, 0}};
  passed = (float)0.016666667;
  for (int f = 0; f < frames; f++) {
    struct timespec a, b;
    now += 0.016666667;
    clock_gettime(CLOCK_MONOTONIC, &a);
    play();
    clock_gettime(CLOCK_MONOTONIC, &b);
    took[f] = (double)(b.tv_sec - a.tv_sec) * 1e6 + (double)(b.tv_nsec - a.tv_nsec) / 1e3;
  }
  qsort(took, (size_t)frames, sizeof(double), by_size);
  printf("%d frames: half within %.1f us, the quickest %.1f\n", frames, took[frames / 2], took[0]);
  int64_t chasing = 0, suspicious = 0; double x = 0, y = 0, facing = 0;
  for (int64_t i = 0; i < GUARDS; i++) {
    chasing += guards[i].state == CHASING; suspicious += guards[i].state == SUSPICIOUS;
    x += guards[i].at.x; y += guards[i].at.y; facing += guards[i].facing;
  }
  printf("end = (chasing %lld suspicious %lld across %.3f along %.3f facing %.3f)\n", (long long)chasing, (long long)suspicious, x, y, facing);
}
