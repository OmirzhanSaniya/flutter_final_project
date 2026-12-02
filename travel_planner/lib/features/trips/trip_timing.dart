// R16: a derived value as a sealed state — computed in the model,
// never in build().
sealed class TripTiming {
  const TripTiming();
}

class Upcoming extends TripTiming {
  const Upcoming(this.daysLeft);
  final int daysLeft;
}

class Ongoing extends TripTiming {
  const Ongoing();
}

class Past extends TripTiming {
  const Past();
}
