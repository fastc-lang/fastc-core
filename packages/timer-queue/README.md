# fastc-core-timer-queue

A single-owner queue for up to 65,535 timers. Pass absolute monotonic
nanoseconds to `schedule` and the current tick to `poll`. The caller
supplies the clock. The queue does no waiting or I/O.

`create(limit)` reserves storage using `vec::with_capacity`, which can
trap on allocation failure. `schedule` returns `none` on capacity or
ID exhaustion. `cancel` removes a pending ID synchronously; repeating
it returns false. `poll` removes at most one due timer, earliest first,
with ties in registration order. Keep polling until it returns `none`.
Each operation takes O(n) time or less. `release` frees storage.

IDs start at one, never wrap, and are local to one queue. Keep fields
private by convention. This preview has no backend operations, timer
slack, or protection against mixing IDs from different queues.

The V3 check covers ID advancement and, with the integrated compiler,
vector call bounds. The 1.5 compiler checks those bounds at runtime.
Ordering, capacity, cancellation and delivery are exercised by the
[consumer](examples/timers.fc). The sorted vector is for small queues;
it does not implement a hierarchical timer wheel.
